// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:material_ui/material_ui.dart';

import 'settings_windows_view.dart';

class SettingsWindows extends StatefulWidget {
  const SettingsWindows({super.key});

  @override
  State<SettingsWindows> createState() => SettingsWindowsController();
}

class SettingsWindowsController extends State<SettingsWindows> {
  void refresh() => setState(() {});

  @override
  Widget build(BuildContext context) => SettingsWindowsView(this);
}