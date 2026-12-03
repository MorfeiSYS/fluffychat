// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:fluffychat/config/setting_keys.dart';
import 'package:fluffychat/config/themes.dart';
import 'package:fluffychat/l10n/l10n.dart';
import 'package:fluffychat/utils/desktop_window_service.dart';
import 'package:fluffychat/widgets/layouts/max_width_body.dart';
import 'package:material_ui/material_ui.dart';
import 'package:matrix/matrix.dart';

import 'settings_windows.dart';

class SettingsWindowsView extends StatelessWidget {
  final SettingsWindowsController controller;

  const SettingsWindowsView(this.controller, {super.key});

  Future<void> _onLaunchAtStartupChanged(
    BuildContext context,
    bool value,
  ) async {
    await AppSettings.launchAtWindowsStartup.setItem(value);
    controller.refresh();
    try {
      await DesktopWindowService.instance.syncLaunchAtStartupRegistry(value);
    } catch (e, s) {
      Logs().w('launchAtWindowsStartup', e, s);
      await AppSettings.launchAtWindowsStartup.setItem(!value);
      controller.refresh();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(L10n.of(context).launchAtWindowsStartupFailed),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: !FluffyThemes.isColumnMode(context),
        centerTitle: FluffyThemes.isColumnMode(context),
        title: Text(l10n.windowsDesktopSettings),
      ),
      body: MaxWidthBody(
        child: Column(
          children: [
            SwitchListTile.adaptive(
              value: AppSettings.launchAtWindowsStartup.value,
              title: Text(l10n.launchAtWindowsStartup),
              subtitle: Text(
                l10n.launchAtWindowsStartupDescription(
                  AppSettings.applicationName.value,
                ),
              ),
              onChanged: (value) => _onLaunchAtStartupChanged(context, value),
            ),
            SwitchListTile.adaptive(
              value: AppSettings.minimizeToSystemTray.value,
              title: Text(l10n.minimizeToSystemTray),
              subtitle: Text(l10n.minimizeToSystemTrayDescription),
              onChanged: (value) async {
                await DesktopWindowService.instance.applyMinimizeToTray(value);
                controller.refresh();
              },
            ),
            SwitchListTile.adaptive(
              value: AppSettings.allowMultipleAppInstances.value,
              title: Text(l10n.allowMultipleAppInstances),
              subtitle: Text(l10n.allowMultipleAppInstancesDescription),
              onChanged: (value) async {
                await AppSettings.allowMultipleAppInstances.setItem(value);
                controller.refresh();
              },
            ),
          ],
        ),
      ),
    );
  }
}