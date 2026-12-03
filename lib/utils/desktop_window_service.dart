// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:async';
import 'dart:io';

import 'package:fluffychat/config/setting_keys.dart';
import 'package:fluffychat/utils/platform_infos.dart';
import 'package:fluffychat/utils/windows_launch_at_startup.dart';
import 'package:flutter/foundation.dart';
import 'package:matrix/matrix.dart';
import 'package:path/path.dart' as p;
import 'package:tray_manager/tray_manager.dart';
import 'package:window_manager/window_manager.dart';

/// Windows-only tray, close/minimize handling, and startup registration.
class DesktopWindowService with WindowListener, TrayListener {
  DesktopWindowService._();

  static final DesktopWindowService instance = DesktopWindowService._();

  bool _initialized = false;
  bool _trayActive = false;
  bool _quitting = false;

  String _labelShow = 'Show window';
  String _labelQuit = 'Quit';

  Future<void> init() async {
    if (!PlatformInfos.isWindows || _initialized) return;
    _initialized = true;

    await windowManager.ensureInitialized();
    windowManager.addListener(this);
    trayManager.addListener(this);

    await applyMinimizeToTray(
      AppSettings.minimizeToSystemTray.value,
    );
    await _syncLaunchAtStartupFromSettings();
  }

  Future<void> showMainWindow() async {
    if (!PlatformInfos.isWindows) return;
    await windowManager.show();
    await windowManager.focus();
  }

  Future<void> updateTrayLabels({
    required String show,
    required String quit,
  }) async {
    if (!PlatformInfos.isWindows) return;
    _labelShow = show;
    _labelQuit = quit;
    if (_trayActive) {
      await _setTrayMenu();
    }
  }

  Future<void> syncLaunchAtStartupRegistry(bool enabled) async {
    if (!PlatformInfos.isWindows) return;
    final name = _launchAtStartupValueName;
    final path = Platform.resolvedExecutable;
    if (enabled) {
      WindowsLaunchAtStartup.enable(valueName: name, appPath: path);
    } else {
      WindowsLaunchAtStartup.disable(valueName: name);
    }
  }

  String get _launchAtStartupValueName => AppSettings.applicationName.value;

  Future<void> applyMinimizeToTray(bool enabled) async {
    if (!PlatformInfos.isWindows) return;
    await AppSettings.minimizeToSystemTray.setItem(enabled);
    await windowManager.setPreventClose(enabled);
    if (enabled) {
      await _ensureTray();
    } else {
      await _destroyTray();
    }
  }

  Future<void> _syncLaunchAtStartupFromSettings() async {
    final desired = AppSettings.launchAtWindowsStartup.value;
    final name = _launchAtStartupValueName;
    final path = Platform.resolvedExecutable;
    try {
      final registered = WindowsLaunchAtStartup.isEnabled(
        valueName: name,
        appPath: path,
      );
      if (desired && !registered) {
        WindowsLaunchAtStartup.enable(valueName: name, appPath: path);
      } else if (!desired && registered) {
        WindowsLaunchAtStartup.disable(valueName: name);
      }
    } catch (e, s) {
      Logs().w('Unable to sync Windows launch at startup', e, s);
    }
  }

  Future<void> _ensureTray() async {
    if (_trayActive) return;
    final iconPath = _resolveTrayIconPath();
    if (iconPath == null) {
      Logs().w('Tray icon not found; minimize-to-tray disabled');
      await windowManager.setPreventClose(false);
      await AppSettings.minimizeToSystemTray.setItem(false);
      return;
    }
    try {
      await trayManager.setIcon(iconPath);
      await trayManager.setToolTip(AppSettings.applicationName.value);
      await _setTrayMenu();
      _trayActive = true;
    } catch (e, s) {
      Logs().w('Unable to initialize system tray', e, s);
    }
  }

  Future<void> _destroyTray() async {
    if (!_trayActive) return;
    try {
      await trayManager.destroy();
    } catch (e, s) {
      Logs().d('Tray destroy failed', e, s);
    }
    _trayActive = false;
  }

  Future<void> _setTrayMenu() async {
    await trayManager.setContextMenu(
      Menu(
        items: [
          MenuItem(key: 'show', label: _labelShow),
          MenuItem.separator(),
          MenuItem(key: 'quit', label: _labelQuit),
        ],
      ),
    );
  }

  String? _resolveTrayIconPath() {
    final exeDir = File(Platform.resolvedExecutable).parent;
    final candidates = <String>[
      p.join(exeDir.path, 'resources', 'app_icon.ico'),
      p.join(exeDir.path, 'app_icon.ico'),
      p.join(exeDir.path, 'data', 'flutter_assets', 'assets', 'tray', 'tray_icon.ico'),
      if (kDebugMode)
        p.join(Directory.current.path, 'windows', 'runner', 'resources', 'app_icon.ico'),
    ];
    for (final path in candidates) {
      if (File(path).existsSync()) return path;
    }
    return null;
  }

  Future<void> _hideToTray() async {
    if (!AppSettings.minimizeToSystemTray.value || _quitting) return;
    await windowManager.hide();
  }

  @override
  void onWindowClose() {
    _hideToTray();
  }

  @override
  void onWindowMinimize() {
    _hideToTray();
  }

  @override
  void onTrayIconMouseDown() {
    if (_trayActive) {
      unawaited(showMainWindow());
    }
  }

  @override
  void onTrayIconRightMouseDown() {
    if (_trayActive) {
      trayManager.popUpContextMenu();
    }
  }

  @override
  Future<void> onTrayIconDoubleClick() async {
    await showMainWindow();
  }

  @override
  void onTrayMenuItemClick(MenuItem menuItem) {
    unawaited(_handleTrayMenuItem(menuItem));
  }

  Future<void> _handleTrayMenuItem(MenuItem menuItem) async {
    switch (menuItem.key) {
      case 'show':
        await showMainWindow();
      case 'quit':
        _quitting = true;
        await windowManager.setPreventClose(false);
        await _destroyTray();
        await windowManager.destroy();
    }
  }
}