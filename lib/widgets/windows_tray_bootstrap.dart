// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:fluffychat/l10n/l10n.dart';
import 'package:fluffychat/utils/desktop_window_service.dart';
import 'package:fluffychat/utils/platform_infos.dart';
import 'package:material_ui/material_ui.dart';

class WindowsTrayBootstrap extends StatefulWidget {
  final Widget child;

  const WindowsTrayBootstrap({super.key, required this.child});

  @override
  State<WindowsTrayBootstrap> createState() => _WindowsTrayBootstrapState();
}

class _WindowsTrayBootstrapState extends State<WindowsTrayBootstrap> {
  @override
  void initState() {
    super.initState();
    if (PlatformInfos.isWindows) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _localizeTray());
    }
  }

  void _localizeTray() {
    if (!mounted || !PlatformInfos.isWindows) return;
    final l10n = L10n.of(context);
    DesktopWindowService.instance.updateTrayLabels(
      show: l10n.trayShowWindow,
      quit: l10n.quitApplication,
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}