import 'package:ensayo_seguro/features/drills/domain/drill.dart';
import 'package:ensayo_seguro/features/drills/presentation/drill_store.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/memory_repository.dart';

FamilyDrill sample(String id, {DrillResult? result}) => FamilyDrill(
  id: id,
  title: 'Salida $id',
  hazard: 'Sismo',
  meetingPoint: 'Parque',
  route: 'Puerta',
  scheduledFor: DateTime(2026, 12, 7),
  status: result == null ? DrillStatus.planned : DrillStatus.completed,
  result: result,
);
void main() {
  test('carga, guarda, elimina y calcula promedio', () async {
    final result = DrillResult(
      completedAt: DateTime.utc(2026, 12, 1),
      durationSeconds: 60,
      worked: '',
      improve: 'Ruta',
    );
    final repo = MemoryDrillRepository([sample('a', result: result)]);
    final store = DrillStore(repo);
    await store.refresh();
    expect(store.completed(), hasLength(1));
    expect(store.averageSeconds(), 60);
    await store.save(sample('b'));
    expect(store.planned(), hasLength(1));
    await store.remove('b');
    expect(store.byId('b'), isNull);
  });
  test('expone error y libera estado ocupado', () async {
    final repo = MemoryDrillRepository()..fail = true;
    final store = DrillStore(repo);
    await store.refresh();
    expect(store.error, contains('fallo de prueba'));
    expect(store.busy, isFalse);
  });
}
