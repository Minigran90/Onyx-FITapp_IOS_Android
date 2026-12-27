import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'local_store.dart';

class BackupService {
  BackupService(this._store);

  final LocalStore _store;

  Map<String, dynamic> exportMap() => {
        'version': 1,
        'exportedAt': DateTime.now().toIso8601String(),
        'user_email': _store.email,
        'user_password': _store.password,
        'user_name': _store.userName,
        'user_weight': _store.weight?.toString(),
        'user_height': _store.height?.toString(),
        'user_age': _store.age?.toString(),
        'fitness_goal': _store.fitnessGoal,
        'experience_level': _store.experienceLevel,
        'weight_unit': _store.weightUnit,
        'exercise_sort_type': _store.exerciseSortType,
        'is_setup_completed': _store.isSetupCompleted,
        'rest_seconds': _store.restSeconds,
        'warmup_rest_seconds': _store.warmupRestSeconds,
        'bar_weight': _store.barWeight,
        'exercise_list':
            _store.loadExercises().map((e) => e.toJson()).toList(),
        'workout_list': _store.loadWorkouts().map((w) => w.toJson()).toList(),
        'history_entries':
            _store.loadHistory().map((h) => h.toJson()).toList(),
        'automation_configs':
            _store.loadAutomations().map((a) => a.toJson()).toList(),
      };

  String historyCsv() {
    final rows = <String>[
      'date,workout,exerciseId,set,kind,weight,reps',
    ];
    for (final h in _store.loadHistory()) {
      h.exerciseSets.forEach((exerciseId, sets) {
        for (var i = 0; i < sets.length; i++) {
          final s = sets[i];
          rows.add(
            [
              h.date,
              _csv(h.workoutName),
              exerciseId,
              '${i + 1}',
              s.kind.name,
              '${s.weight}',
              '${s.reps}',
            ].join(','),
          );
        }
      });
    }
    return rows.join('\n');
  }

  Future<void> shareJsonBackup() async {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/onyx_backup.json');
    await file.writeAsString(
      const JsonEncoder.withIndent('  ').convert(exportMap()),
    );
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'application/json')],
        fileNameOverrides: const ['onyx_backup.json'],
      ),
    );
  }

  Future<void> shareHistoryCsv() async {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/onyx_history.csv');
    await file.writeAsString(historyCsv());
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'text/csv')],
        fileNameOverrides: const ['onyx_history.csv'],
      ),
    );
  }

  Future<bool> importFromPicker() async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['json'],
    );
    if (files.isEmpty) return false;
    final raw = utf8.decode(await files.first.readAsBytes());
    final data = jsonDecode(raw);
    if (data is! Map<String, dynamic>) {
      throw const FormatException('Backup is not a JSON object');
    }
    await _store.importBackup(data);
    return true;
  }

  String _csv(String value) {
    if (value.contains(',') || value.contains('"')) {
      return '"${value.replaceAll('"', '""')}"';
    }
    return value;
  }
}
