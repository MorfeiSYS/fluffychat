// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:fluffychat/config/setting_keys.dart';
import 'package:fluffychat/l10n/l10n.dart';
import 'package:fluffychat/utils/desktop_window_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:matrix/matrix.dart';

class WindowsDesktopSettingsTiles extends StatefulWidget {
  const WindowsDesktopSettingsTiles({super.key});

  @override
  State<WindowsDesktopSettingsTiles> createState() =>
      _WindowsDesktopSettingsTilesState();
}

class _WindowsDesktopSettingsTilesState
    extends State<WindowsDesktopSettingsTiles> {
  Future<void> _onLaunchAtStartupChanged(bool value) async {
    await AppSettings.launchAtWindowsStartup.setItem(value);
    setState(() {});
    try {
      await DesktopWindowService.instance.syncLaunchAtStartupRegistry(value);
    } catch (e, s) {
      Logs().w('launchAtWindowsStartup', e, s);
      await AppSettings.launchAtWindowsStartup.setItem(!value);
      setState(() {});
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(L10n.of(context).launchAtWindowsStartupFailed),
        ),
      );
    }
  }

  Future<void> _onMinimizeToTrayChanged(bool value) async {
    await DesktopWindowService.instance.applyMinimizeToTray(value);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = L10n.of(context);
    return Column(
      children: [
        Divider(color: theme.dividerColor),
        ListTile(
          leading: const Icon(Icons.desktop_windows_outlined),
          title: Text(
            l10n.windowsDesktopSettings,
            style: TextStyle(
              color: theme.colorScheme.secondary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        SwitchListTile.adaptive(
          value: AppSettings.launchAtWindowsStartup.value,
          title: Text(l10n.launchAtWindowsStartup),
          subtitle: Text(
            l10n.launchAtWindowsStartupDescription(
              AppSettings.applicationName.value,
            ),
          ),
          onChanged: (value) => _onLaunchAtStartupChanged(value),
        ),
        SwitchListTile.adaptive(
          value: AppSettings.minimizeToSystemTray.value,
          title: Text(l10n.minimizeToSystemTray),
          subtitle: Text(l10n.minimizeToSystemTrayDescription),
          onChanged: (value) => _onMinimizeToTrayChanged(value),
        ),
      ],
    );
  }
}