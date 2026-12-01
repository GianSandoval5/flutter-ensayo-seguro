import 'package:flutter/foundation.dart';

import '../domain/drill.dart';

class DrillStore extends ChangeNotifier {
  DrillStore(this._repository);
  final DrillRepository _repository;
  List<FamilyDrill> drills = const [];
  bool busy = false;
  String? error;
  FamilyDrill? byId(String id) {
    for (final value in drills) {
      if (value.id == id) return value;
    }
    return null;
  }

  List<FamilyDrill> planned() =>
      drills.where((value) => value.status == DrillStatus.planned).toList()
        ..sort((a, b) => a.scheduledFor.compareTo(b.scheduledFor));
  List<FamilyDrill> completed() =>
      drills.where((value) => value.status == DrillStatus.completed).toList()
        ..sort(
          (a, b) => b.result!.completedAt.compareTo(a.result!.completedAt),
        );
  int averageSeconds() {
    final values = completed();
    if (values.isEmpty) return 0;
    return values
            .map((value) => value.result!.durationSeconds)
            .reduce((a, b) => a + b) ~/
        values.length;
  }

  Future<void> refresh() => _run(() async {
    drills = await _repository.getAll();
  });
  Future<bool> save(FamilyDrill drill) async {
    var ok = false;
    await _run(() async {
      final saved = await _repository.save(drill);
      final next = [...drills];
      final index = next.indexWhere((value) => value.id == saved.id);
      if (index < 0) {
        next.add(saved);
      } else {
        next[index] = saved;
      }
      drills = next;
      ok = true;
    });
    return ok;
  }

  Future<bool> remove(String id) async {
    var ok = false;
    await _run(() async {
      await _repository.remove(id);
      drills = drills.where((value) => value.id != id).toList();
      ok = true;
    });
    return ok;
  }

  Future<void> _run(Future<void> Function() operation) async {
    if (busy) return;
    busy = true;
    error = null;
    notifyListeners();
    try {
      await operation();
    } catch (exception) {
      error = exception.toString();
    } finally {
      busy = false;
      notifyListeners();
    }
  }
}
