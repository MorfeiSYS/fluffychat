// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:win32_registry/win32_registry.dart';

/// Registers FluffyChat in HKCU\\...\\Run for Windows sign-in autostart.
abstract final class WindowsLaunchAtStartup {
  static const _runKeyPath = r'Software\Microsoft\Windows\CurrentVersion\Run';

  static bool isEnabled({
    required String valueName,
    required String appPath,
  }) {
    final stored = _readValue(valueName);
    if (stored == null) return false;
    return stored.toLowerCase() == appPath.toLowerCase();
  }

  static void enable({
    required String valueName,
    required String appPath,
  }) {
    _withRunKey((key) {
      key.setValue(valueName, RegistryValue.string(appPath));
    });
  }

  static void disable({required String valueName}) {
    _withRunKey((key) {
      try {
        key.removeValue(valueName);
      } on Object {
        // Value may already be absent.
      }
    });
  }

  static String? _readValue(String valueName) {
    String? result;
    _withRunKey((key) {
      result = key.getString(valueName);
    });
    return result;
  }

  static void _withRunKey(void Function(RegistryKey key) action) {
    final root = RegistryKey.openCurrentUser(RegistryAccess.readWrite);
    try {
      final runKey = root.open(
        _runKeyPath,
        config: const RegistryOpenConfig(
          access: RegistryAccess.readWrite,
          create: true,
        ),
      );
      try {
        action(runKey);
      } finally {
        runKey.close();
      }
    } finally {
      root.close();
    }
  }
}