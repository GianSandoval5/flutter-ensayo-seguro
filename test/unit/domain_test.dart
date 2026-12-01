import 'package:ensayo_seguro/features/drills/domain/drill.dart';
import 'package:flutter_test/flutter_test.dart';

FamilyDrill sample() => FamilyDrill(
  id: 'd1',
  title: 'Salida',
  hazard: 'Sismo',
  meetingPoint: 'Parque',
  route: 'Puerta',
  scheduledFor: DateTime(2026, 12, 7),
);
void main() {
  test('valida campos y evita roles duplicados', () {
    expect(
      () => sample().copyWith(title: '').validated(),
      throwsFormatException,
    );
    final role = const DrillRole(id: 'r1', person: 'Ana', task: 'Mochila');
    expect(
      () => sample().copyWith(roles: [role, role]).validated(),
      throwsFormatException,
    );
  });
  test('agrega y alterna un rol', () {
    final drill = sample().upsertRole(
      const DrillRole(id: 'r1', person: 'Ana', task: 'Mochila'),
    );
    expect(drill.roles.single.done, isFalse);
    expect(drill.toggleRole('r1').roles.single.done, isTrue);
  });
  test('cierra una sola vez con resultado válido', () {
    final result = DrillResult(
      completedAt: DateTime.utc(2026, 12, 1),
      durationSeconds: 94,
      worked: 'Orden',
      improve: 'Despejar salida',
    );
    final closed = sample().complete(result);
    expect(closed.status, DrillStatus.completed);
    expect(() => closed.complete(result), throwsStateError);
  });
  test('rechaza duración cero y mejora vacía', () {
    expect(
      () => DrillResult(
        completedAt: DateTime.now(),
        durationSeconds: 0,
        worked: '',
        improve: '',
      ).validated(),
      throwsFormatException,
    );
  });
}
