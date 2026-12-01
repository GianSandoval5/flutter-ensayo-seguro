import 'package:ensayo_seguro/features/drills/domain/drill.dart';
import 'package:ensayo_seguro/features/drills/presentation/app.dart';
import 'package:ensayo_seguro/features/drills/presentation/drill_store.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/memory_repository.dart';

void main() {
  testWidgets('muestra vacío y valida formulario crítico', (tester) async {
    final store = DrillStore(MemoryDrillRepository());
    await tester.pumpWidget(EnsayoSeguroApp(store: store));
    await tester.pumpAndSettle();
    expect(find.text('Practicar también es prepararse'), findsOneWidget);
    await tester.tap(find.text('Crear primer simulacro'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Guardar simulacro'));
    await tester.pump();
    expect(find.text('Este campo es obligatorio'), findsWidgets);
  });
  testWidgets('abre detalle de un simulacro', (tester) async {
    final drill = FamilyDrill(
      id: 'd1',
      title: 'Salida familiar',
      hazard: 'Sismo',
      meetingPoint: 'Parque',
      route: 'Puerta',
      scheduledFor: DateTime(2026, 12, 7),
    );
    final store = DrillStore(MemoryDrillRepository([drill]));
    await tester.pumpWidget(EnsayoSeguroApp(store: store));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Salida familiar'));
    await tester.pumpAndSettle();
    expect(find.text('Punto de reunión'), findsOneWidget);
    expect(find.text('Ejecutar y evaluar'), findsOneWidget);
  });
}
