// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:async';
import 'dart:io';

import 'package:matrix/matrix.dart';

/// Loopback signal so a second process can ask the first to show its window.
abstract final class WindowsShowSignal {
  static const _port = 38441;

  static ServerSocket? _server;

  static Future<void> startServer(Future<void> Function() onShow) async {
    if (!Platform.isWindows || _server != null) return;
    try {
      _server = await ServerSocket.bind(
        InternetAddress.loopbackIPv4,
        _port,
      );
    } catch (e, s) {
      Logs().d('Show-signal server not started', e, s);
      return;
    }
    _server!.listen((socket) {
      unawaited(_handleClient(socket, onShow));
    });
  }

  static Future<void> _handleClient(
    Socket socket,
    Future<void> Function() onShow,
  ) async {
    try {
      await socket.first.timeout(const Duration(seconds: 5));
      await onShow();
    } catch (e, s) {
      Logs().w('Show-signal handler failed', e, s);
    } finally {
      await socket.close();
    }
  }

  static Future<void> notifyRunningInstance() async {
    if (!Platform.isWindows) return;
    for (var attempt = 0; attempt < 15; attempt++) {
      try {
        final socket = await Socket.connect(
          InternetAddress.loopbackIPv4,
          _port,
          timeout: const Duration(milliseconds: 300),
        );
        socket.add([1]);
        await socket.flush();
        await socket.close();
        return;
      } catch (_) {
        await Future<void>.delayed(const Duration(milliseconds: 120));
      }
    }
    Logs().w('Show-signal: no listener on port $_port');
  }
}