import 'dart:developer' as dev;
import 'dart:io';

import 'package:flutter/foundation.dart';

/// App log. On desktop (Linux, Windows) it is also written to a local file the player can
/// copy from Ajustes and paste into a bug report. Nothing is ever sent anywhere.
class AppLogger {
  static final AppLogger _instance = AppLogger._();
  factory AppLogger() => _instance;
  AppLogger._();

  /// Rotates to `.old.log` past this size, so a long session never fills the disk.
  static const maxFileBytes = 2 * 1024 * 1024;

  File? _file;
  int _written = 0;

  /// Where the log file lives, or null where there is none (mobile, tests).
  String? get filePath => _file?.path;

  /// Linux: $XDG_STATE_HOME (or ~/.local/state; inside Flatpak this is the app's own
  /// folder). Windows: %LOCALAPPDATA%.
  static String? defaultDir() {
    final env = Platform.environment;
    if (Platform.isLinux) {
      final state = env['XDG_STATE_HOME'] ?? (env['HOME'] == null ? null : '${env['HOME']}/.local/state');
      return state == null ? null : '$state/poker_dice_dash';
    }
    if (Platform.isWindows) {
      final local = env['LOCALAPPDATA'];
      return local == null ? null : '$local\\poker_dice_dash';
    }
    return null;
  }

  /// Opens the log file in [dir] (default [defaultDir]) and writes a header with the
  /// versions a bug report needs. Logging keeps working if the file cannot be opened.
  void startFile(String version, {String? dir}) {
    final d = dir ?? defaultDir();
    if (d == null) return;
    try {
      Directory(d).createSync(recursive: true);
      final f = File('$d${Platform.pathSeparator}poker_dice_dash.log');
      if (f.existsSync() && f.lengthSync() > maxFileBytes) _rotate(f);
      _file = f;
      _written = f.existsSync() ? f.lengthSync() : 0;
      _write('==== Poker Dice Dash $version · ${Platform.operatingSystem} ${Platform.operatingSystemVersion}'
          ' · Dart ${Platform.version.split(' ').first} · ${Platform.localeName}');
    } catch (e) {
      _file = null;
      dev.log('Log file unavailable: $e', name: 'AppLogger');
    }
  }

  /// The last [lines] lines of the log (older file included), for "Copiar registro".
  String tail([int lines = 400]) {
    final f = _file;
    if (f == null) return '';
    try {
      final old = File(f.path.replaceFirst(RegExp(r'\.log$'), '.old.log'));
      final all = [
        if (old.existsSync()) ...old.readAsLinesSync(),
        if (f.existsSync()) ...f.readAsLinesSync(),
      ];
      return all.skip(all.length > lines ? all.length - lines : 0).join('\n');
    } catch (_) {
      return '';
    }
  }

  void _rotate(File f) {
    final old = File(f.path.replaceFirst(RegExp(r'\.log$'), '.old.log'));
    if (old.existsSync()) old.deleteSync();
    f.renameSync(old.path);
  }

  void _write(String line) {
    final f = _file;
    if (f == null) return;
    try {
      final text = '${DateTime.now().toIso8601String()} $line\n';
      f.writeAsStringSync(text, mode: FileMode.append);
      _written += text.length;
      if (_written > maxFileBytes) {
        _rotate(f);
        _written = 0;
      }
    } catch (_) {
      // A log write must never break the game.
    }
  }

  void log(String message) {
    dev.log(message, name: 'AppLogger');
    // Debug builds also print, so `flutter run` and `adb logcat` show it live.
    if (kDebugMode) debugPrint('[AppLogger] $message');
    _write(message);
  }

  void event(String name, {Map<String, Object>? params}) {
    dev.log('EVENT: $name $params', name: 'AppLogger');
    if (kDebugMode) debugPrint('[AppLogger] EVENT: $name $params');
    _write('EVENT: $name ${params ?? ''}');
  }

  void error(String message, [StackTrace? stack]) {
    dev.log(message, name: 'AppLogger.error', level: 1000);
    if (kDebugMode) debugPrint('[AppLogger] ERROR: $message');
    if (stack != null) {
      dev.log(stack.toString(), name: 'AppLogger.error_stack', level: 1000);
    }
    _write('ERROR: $message${stack == null ? '' : '\n$stack'}');
  }
}
