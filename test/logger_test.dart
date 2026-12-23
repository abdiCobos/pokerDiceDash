import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:poker_dice_dash/services/logger_service.dart';

void main() {
  test('desktop log file: header, errors with stack, rotation and the copy tail', () {
    final dir = Directory.systemTemp.createTempSync('pdd_log_');
    addTearDown(() => dir.deleteSync(recursive: true));
    final log = AppLogger()..startFile('9.9.9', dir: dir.path);
    final file = File(log.filePath!);

    log.log('hello table');
    log.error('boom', StackTrace.fromString('#0 main (x.dart:1)'));
    final text = file.readAsStringSync();
    expect(text, contains('==== Poker Dice Dash 9.9.9'), reason: 'version and OS for the bug report');
    expect(text, contains('hello table'));
    expect(text, contains('ERROR: boom'));
    expect(text, contains('#0 main (x.dart:1)'));

    // A long session rotates instead of growing forever; the copy keeps the newest lines.
    final line = 'x' * 1000;
    for (var i = 0; i < AppLogger.maxFileBytes ~/ 1000 + 50; i++) {
      log.log('$i $line');
    }
    expect(File('${dir.path}${Platform.pathSeparator}poker_dice_dash.old.log').existsSync(), isTrue);
    expect(file.lengthSync(), lessThan(AppLogger.maxFileBytes));
    final tail = log.tail(10).split('\n');
    expect(tail.length, 10);
    expect(tail.last, contains('${AppLogger.maxFileBytes ~/ 1000 + 49} '));
  });
}
