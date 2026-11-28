import 'package:flutter_test/flutter_test.dart';

import 'package:road_damage_app/main.dart';

void main() {
  testWidgets('La pantalla principal muestra el título y los botones', (WidgetTester tester) async {
    await tester.pumpWidget(const RoadDamageApp());
    await tester.pumpAndSettle();

    expect(find.text('Road Damage Detection'), findsOneWidget);
    expect(find.text('Cámara'), findsOneWidget);
    expect(find.text('Galería'), findsOneWidget);
  });
}
