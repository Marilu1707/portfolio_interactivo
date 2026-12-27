import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_portfolio/ml/clasificador_resenas.dart';
import 'package:flutter_portfolio/ml/modelo_quesos.dart';
import 'package:flutter_portfolio/ml/red_digitos.dart';
import 'package:flutter_portfolio/data/cheese_catalog.dart';
import 'package:flutter_portfolio/screens/home/home_screen.dart';
import 'package:flutter_portfolio/state/player_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

dynamic _json(String ruta) => jsonDecode(File(ruta).readAsStringSync());

void main() {
  for (final ancho in [390.0, 1280.0]) {
    testWidgets('La home se dibuja sin errores a $ancho px', (tester) async {
      tester.view.physicalSize = Size(ancho, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => PlayerState(),
          child: const MaterialApp(home: HomeScreen()),
        ),
      );
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  test('El clasificador de reseñas da lo mismo que scikit-learn', () {
    final modelo = ClasificadorResenas.fromJson(_json('assets/data/modelo_resenas.json'));
    for (final caso in _json('test/fixtures/resenas_prueba.json') as List) {
      expect(modelo.analizar(caso[0] as String)!.probCritica, closeTo(caso[1] as double, 0.003));
    }
    expect(modelo.analizar('xqzwk'), isNull);
  });

  test('La red lee los dígitos igual que en Python', () {
    final red = RedDigitos.fromJson(_json('assets/data/red_digitos.json'));
    for (final caso in _json('test/fixtures/digitos_prueba.json') as List) {
      final img = [for (final b in base64Decode(caso['x'] as String)) b / 255];
      final p = red.predecir(img);
      expect(List.generate(10, (i) => i).reduce((a, b) => p[a] >= p[b] ? a : b), caso['p']);
    }
  });

  test('Lee un 1 y un 7 dibujados con trazos', () {
    final red = RedDigitos.fromJson(_json('assets/data/red_digitos.json'));
    int leer(List<List<Offset>> t) {
      final p = red.predecir(RedDigitos.rasterizar(t)!);
      return List.generate(10, (i) => i).reduce((a, b) => p[a] >= p[b] ? a : b);
    }

    expect(
      leer([
        [const Offset(130, 40), const Offset(125, 220)],
      ]),
      1,
    );
    expect(
      leer([
        [const Offset(60, 50), const Offset(200, 50), const Offset(110, 220)],
      ]),
      7,
    );
    expect(
      RedDigitos.rasterizar([
        [const Offset(5, 5)],
      ]),
      isNull,
    );
  });

  test('El modelo de quesos aprende igual que el del servidor', () {
    final d = _json('test/fixtures/quesos_prueba.json');
    final m = ModeloQuesos.vacio();
    expect(m.probabilidades(0, 0), everyElement(closeTo(1 / 6, 1e-12)));
    for (final r in d['respuestas'] as List) {
      m.aprender(r[0] as int, r[1] as int, r[2] as int);
    }
    final p = m.probabilidades(2, 1);
    for (var i = 0; i < p.length; i++) {
      expect(p[i], closeTo((d['esperado'][i] as num).toDouble(), 1e-9));
    }
    expect(m.curva, (d['curva'] as List).map((v) => (v as num).toDouble()).toList());
  });

  test('Cada queso conserva su nombre', () {
    for (final q in kCheeses) {
      expect(cheeseById(normalizeCheese(q.nombre))?.nombre, q.nombre);
    }
  });
}
