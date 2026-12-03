// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:io';

import 'package:matrix/matrix.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:fluffychat/utils/windows_show_signal.dart';
import 'package:window_to_front/window_to_front.dart';

/// Keeps one process when multi-instance is disabled.
abstract final class WindowsSingleInstance {
  static RandomAccessFile? _lock;

  /// Returns `true` if this process should continue starting the GUI.
  static Future<bool> tryStart() async {
    final supportDir = await getApplicationSupportDirectory();
    final lockPath = p.join(supportDir.path, 'single_instance.lock');
    final lockFile = File(lockPath);
    try {
      if (!lockFile.parent.existsSync()) {
        await lockFile.parent.create(recursive: true);
      }
      _lock = await lockFile.open(mode: FileMode.write);
      await _lock!.lock(FileLock.exclusive);
      return true;
    } on FileSystemException catch (e, s) {
      Logs().d('Another instance is running', e, s);
      await WindowsShowSignal.notifyRunningInstance();
      try {
        await WindowToFront.activate();
      } catch (e, s) {
        Logs().w('Unable to raise existing window', e, s);
      }
      return false;
    }
  }
}