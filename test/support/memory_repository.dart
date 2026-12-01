import 'package:ensayo_seguro/features/drills/domain/drill.dart';

class MemoryDrillRepository implements DrillRepository {
  MemoryDrillRepository([Iterable<FamilyDrill> seed = const []])
    : values = {for (final value in seed) value.id: value};
  final Map<String, FamilyDrill> values;
  bool fail = false;
  @override
  Future<List<FamilyDrill>> getAll() async {
    if (fail) throw StateError('fallo de prueba');
    return values.values.toList();
  }

  @override
  Future<FamilyDrill> save(FamilyDrill drill) async {
    if (fail) throw StateError('fallo de prueba');
    values[drill.id] = drill;
    return drill;
  }

  @override
  Future<void> remove(String id) async {
    if (fail) throw StateError('fallo de prueba');
    values.remove(id);
  }
}
