import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:road_damage_app/main.dart';
import 'package:road_damage_app/tema.dart';

Widget _envolver(Widget hijo) => MaterialApp(theme: temaClaro(), home: Scaffold(body: hijo));

void main() {
  testWidgets('La pantalla principal muestra el título y los botones', (WidgetTester tester) async {
    await tester.pumpWidget(const RoadDamageApp());
    await tester.pumpAndSettle();

    expect(find.text('Road Damage Detection'), findsOneWidget);
    expect(find.text('Cámara'), findsOneWidget);
    expect(find.text('Galería'), findsOneWidget);
  });

  testWidgets('El resumen cuenta los baches por clase', (WidgetTester tester) async {
    await tester.pumpWidget(_envolver(
      const TarjetaResumen(leves: 2, severos: 1, modelo: 'YOLO', tiempoMs: 412, umbral: 0.45),
    ));

    expect(find.text('3 baches detectados'), findsOneWidget);
    expect(find.text('2 leves'), findsOneWidget);
    expect(find.text('1 severo'), findsOneWidget);
    expect(find.text('YOLO · 412 ms · umbral 0,45'), findsOneWidget);
    expect(find.text('Bache severo'), findsNothing); // la imagen no se etiqueta con una sola clase
  });

  testWidgets('El resumen usa singular y oculta las clases sin baches', (WidgetTester tester) async {
    await tester.pumpWidget(_envolver(
      const TarjetaResumen(leves: 1, severos: 0, modelo: 'U-Net', tiempoMs: 90, umbral: 0.5),
    ));

    expect(find.text('1 bache detectado'), findsOneWidget);
    expect(find.text('1 leve'), findsOneWidget);
    expect(find.textContaining('severo'), findsNothing);
  });

  testWidgets('Sin baches muestra el estado verde', (WidgetTester tester) async {
    await tester.pumpWidget(_envolver(
      const TarjetaResumen(leves: 0, severos: 0, modelo: 'Faster R-CNN', tiempoMs: 1500, umbral: 0.3),
    ));

    expect(find.text('Sin baches detectados'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
    expect(find.byType(ChipConteo), findsNothing);
  });

  test('Resultado lee el conteo y ordena los baches por confianza', () {
    final r = Resultado({
      'modelo': 'Mask R-CNN',
      'pesos_entrenados': true,
      'umbral': 0.45,
      'conteo': {'bache_leve': 1, 'bache_severo': 1},
      'total_baches': 2,
      'diagnostico': 'bache_severo',
      'detecciones': [
        {'clase': 'bache_leve', 'confianza': 0.6, 'caja': [0, 0, 10, 10]},
        {'clase': 'bache_severo', 'confianza': 0.9, 'caja': [5, 5, 20, 20]},
      ],
      'imagen_anotada': '',
      'tiempo_ms': 123.4,
    });

    expect(r.leves, 1);
    expect(r.severos, 1);
    expect(r.umbral, 0.45);
    expect(r.detecciones.map((d) => d.confianza), [0.9, 0.6]);
  });
}
