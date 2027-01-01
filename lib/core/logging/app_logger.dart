import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

/// Lightweight persistent diagnostics for field testing.
class AppLogger {
  AppLogger._();

  static const int _maxBytes = 512 * 1024;
  static File? _file;
  static Future<void> _pendingWrites = Future<void>.value();

  static Future<void> initialize() async {
    final directory = await getApplicationDocumentsDirectory();
    _file = File('${directory.path}/app_logs.txt');
    await info('Logger initialized');
  }

  static Future<void> info(String message) => _write('INFO', message);
  static Future<void> warning(String message, [Object? error, StackTrace? stack]) =>
      _write('WARNING', message, error, stack);
  static Future<void> error(String message, Object error, StackTrace stack) =>
      _write('ERROR', message, error, stack);

  static Future<void> _write(
    String level,
    String message, [
    Object? error,
    StackTrace? stack,
  ]) {
    final file = _file;
    if (file == null) return Future<void>.value();

    final timestamp = DateTime.now().toIso8601String();
    final buffer = StringBuffer('[$timestamp] $level\n$message\n');
    if (error != null) buffer.writeln('Exception: $error');
    if (stack != null) buffer.writeln('StackTrace:\n$stack');
    buffer.writeln();

    _pendingWrites = _pendingWrites.then((_) async {
      try {
        if (await file.exists() && await file.length() > _maxBytes) {
          final previous = File('${file.path}.1');
          if (await previous.exists()) await previous.delete();
          await file.rename(previous.path);
        }
        await file.writeAsString(buffer.toString(), mode: FileMode.append, flush: true);
      } catch (writeError, writeStack) {
        debugPrint('AppLogger write failed: $writeError\n$writeStack');
      }
    });
    return _pendingWrites;
  }

  static Future<String> readAll() async {
    final file = _file;
    if (file == null) return '';
    await _pendingWrites;
    final previous = File('${file.path}.1');
    final sections = <String>[];
    if (await previous.exists()) {
      sections.add('--- LOG PRECEDENTE ---\\n${await previous.readAsString()}');
    }
    if (await file.exists()) {
      sections.add('--- LOG CORRENTE ---\\n${await file.readAsString()}');
    }
    return sections.join('\\n\\n');
  }

  static Future<void> clear() async {
    await _pendingWrites;
    final file = _file;
    if (file == null) return;
    for (final candidate in [file, File('${file.path}.1')]) {
      if (await candidate.exists()) await candidate.delete();
    }
    await info('Log cancellato dalla diagnostica');
  }

  static String? get logPath => _file?.path;
}
