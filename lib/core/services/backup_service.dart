import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../data/providers/app_state.dart';
import '../../widgets/animated_overlay.dart';
import 'sync_service.dart';

/// Local JSON snapshot export/import via the OS share sheet / file picker.
/// Snapshots use [SyncService.buildSnapshot] format and are restored with
/// [SyncService.restoreSnapshot], so backups round-trip through the exact
/// same schema used for cloud sync.
class BackupService {
  /// Guards against double-taps launching concurrent pickers/shares.
  static bool _busy = false;

  /// Serializes [state] to an indented JSON file in temp storage and opens
  /// the share sheet. Errors surface as a neutral toast.
  static Future<void> export(BuildContext context, AppState state) async {
    if (_busy) return;
    _busy = true;
    try {
      final encoder = const JsonEncoder.withIndent('  ');
      final json = encoder.convert(SyncService.buildSnapshot(state));
      final stamp = DateTime.now()
          .toIso8601String()
          .substring(0, 19)
          .replaceAll(RegExp(r'[:.]'), '-');
      final dir = await getTemporaryDirectory();
      final file = File(
          '${dir.path}${Platform.pathSeparator}strive-backup-$stamp.json');
      await file.writeAsString(json);
      await Share.shareXFiles([XFile(file.path)], text: 'Strive backup');
    } catch (_) {
      if (context.mounted) {
        AnimatedOverlay.showInfo(context, 'Backup export failed');
      }
    } finally {
      _busy = false;
    }
  }

  /// Lets the user pick a .json backup, validates its shape, and restores
  /// it into [state]. Invalid/corrupt files produce a neutral toast.
  static Future<void> import(BuildContext context, AppState state) async {
    if (_busy) return;
    _busy = true;
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
      );
      final path = result?.files.single.path;
      if (path == null) return; // user cancelled
      final raw = await File(path).readAsString();
      final decoded = jsonDecode(raw);
      if (decoded is! Map ||
          !decoded.keys
              .toSet()
              .containsAll(const ['user', 'tasks', 'habits', 'rpg'])) {
        if (context.mounted) {
          AnimatedOverlay.showInfo(context, 'Not a valid Strive backup');
        }
        return;
      }
      await SyncService.restoreSnapshot(
          state, Map<String, dynamic>.from(decoded));
      if (context.mounted) {
        AnimatedOverlay.showSuccess(context, 'Backup imported');
      }
    } catch (_) {
      if (context.mounted) {
        AnimatedOverlay.showInfo(context, 'Backup import failed');
      }
    } finally {
      _busy = false;
    }
  }
}
