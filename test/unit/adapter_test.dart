import 'dart:convert';

import 'package:ensayo_seguro/features/drills/data/drill_dto.dart';
import 'package:ensayo_seguro/features/drills/data/mobilelab_repository.dart';
import 'package:ensayo_seguro/features/drills/domain/drill.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

FamilyDrill sample() => FamilyDrill(
  id: 'uno/1',
  title: 'Salida',
  hazard: 'Sismo',
  meetingPoint: 'Parque',
  route: 'Puerta',
  scheduledFor: DateTime(2026, 12, 7),
);
void main() {
  test('DTO conserva roles y retrospectiva', () {
    final source = sample()
        .upsertRole(const DrillRole(id: 'r', person: 'Ana', task: 'Mochila'))
        .complete(
          DrillResult(
            completedAt: DateTime.utc(2026, 12, 1),
            durationSeconds: 80,
            worked: 'Orden',
            improve: 'Despejar',
          ),
        );
    final decoded = DrillDto.fromJson(DrillDto(source).toJson()).drill;
    expect(decoded.roles.single.person, 'Ana');
    expect(decoded.result!.durationSeconds, 80);
  });
  test('cliente usa GET y PUT con id codificado', () async {
    final seen = <String>[];
    final client = MockClient((request) async {
      seen.add('${request.method} ${request.url.path}');
      if (request.method == 'GET') {
        return http.Response(jsonEncode([DrillDto(sample()).toJson()]), 200);
      }
      return http.Response(request.body, 200);
    });
    final repo = MobileLabDrillRepository(
      baseUrl: 'http://local',
      client: client,
    );
    expect((await repo.getAll()).single.title, 'Salida');
    expect((await repo.save(sample())).id, 'uno/1');
    expect(seen, ['GET /api/family-drills', 'PUT /api/family-drills/uno%2F1']);
  });
  test('mapea HTTP, JSON y timeout', () async {
    final bad = MobileLabDrillRepository(
      baseUrl: 'http://local',
      client: MockClient((_) async => http.Response('{}', 503)),
    );
    await expectLater(bad.getAll(), throwsA(isA<DataFailure>()));
    final json = MobileLabDrillRepository(
      baseUrl: 'http://local',
      client: MockClient((_) async => http.Response('{}', 200)),
    );
    await expectLater(json.getAll(), throwsA(isA<DataFailure>()));
    final slow = MobileLabDrillRepository(
      baseUrl: 'http://local',
      timeout: Duration.zero,
      client: MockClient((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 5));
        return http.Response('[]', 200);
      }),
    );
    await expectLater(slow.getAll(), throwsA(isA<DataFailure>()));
  });
}
