import 'package:ensayo_seguro/features/drills/data/mobilelab_repository.dart';
import 'package:ensayo_seguro/features/drills/domain/drill.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

void main() {
  const url = String.fromEnvironment('MOBILELAB_TEST_URL');
  const phase = String.fromEnvironment('MOBILELAB_TEST_PHASE');
  final repo = MobileLabDrillRepository(baseUrl: url, client: http.Client());
  test('adaptador real conserva CRUD tras reinicio', () async {
    const id = 'integration-drill';
    if (phase == 'create') {
      final drill =
          FamilyDrill(
                id: id,
                title: 'Integración',
                hazard: 'Sismo',
                meetingPoint: 'Patio',
                route: 'Pasillo',
                scheduledFor: DateTime(2026, 12, 8),
              )
              .upsertRole(
                const DrillRole(id: 'r1', person: 'Demo', task: 'Mochila'),
              )
              .complete(
                DrillResult(
                  completedAt: DateTime.utc(2026, 12, 1),
                  durationSeconds: 73,
                  worked: 'Orden',
                  improve: 'Despejar',
                ),
              );
      final saved = await repo.save(drill);
      expect(saved.result!.durationSeconds, 73);
    } else {
      final values = await repo.getAll();
      final saved = values.singleWhere((value) => value.id == id);
      expect(saved.roles.single.task, 'Mochila');
      expect(saved.result!.improve, 'Despejar');
      await repo.remove(id);
      expect((await repo.getAll()).where((value) => value.id == id), isEmpty);
    }
  });
}
