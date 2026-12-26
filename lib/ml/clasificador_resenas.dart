import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/services.dart' show rootBundle;

/// Resultado de analizar una reseña.
class AnalisisResena {
  /// Probabilidad (0 a 1) de que la reseña sea crítica (1 a 3 estrellas).
  final double probCritica;

  /// Términos reconocidos con su aporte: positivo empuja a crítica, negativo a positiva.
  final List<MapEntry<String, double>> aportes;

  const AnalisisResena(this.probCritica, this.aportes);

  bool get esCritica => probCritica >= 0.5;
}

/// TF-IDF + regresión logística entrenados en Data Science III y exportados a JSON.
/// Repite en Dart los mismos pasos que scikit-learn.
class ClasificadorResenas {
  final double intercepto;
  final Map<String, List<double>> _terminos; // término -> [idf, coeficiente]
  final double f1;
  final double precision;
  final double recall;

  ClasificadorResenas._(this.intercepto, this._terminos, this.f1, this.precision, this.recall);

  int get cantidadTerminos => _terminos.length;

  factory ClasificadorResenas.fromJson(Map<String, dynamic> j) {
    final m = j['metricas'] as Map<String, dynamic>;
    return ClasificadorResenas._(
      (j['intercepto'] as num).toDouble(),
      (j['terminos'] as Map<String, dynamic>).map(
        (k, v) => MapEntry(k, [for (final x in v as List) (x as num).toDouble()]),
      ),
      (m['f1'] as num).toDouble(),
      (m['precision'] as num).toDouble(),
      (m['recall'] as num).toDouble(),
    );
  }

  static Future<ClasificadorResenas> cargar() async => ClasificadorResenas.fromJson(
    jsonDecode(await rootBundle.loadString('assets/data/modelo_resenas.json')) as Map<String, dynamic>,
  );

  static final _palabra = RegExp(r'[\p{L}\p{N}_]+', unicode: true);

  static String limpiar(String t) => t
      .replaceAll(RegExp(r'https?://\S+|www\.\S+'), ' ')
      .replaceAll(RegExp(r'\.{2,}'), '. ')
      .toLowerCase()
      .replaceAllMapped(RegExp(r'(.)\1{2,}'), (m) => m[1]!)
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();

  /// Devuelve null si el modelo no conoce ninguna de las palabras.
  AnalisisResena? analizar(String texto) {
    final tokens = _palabra.allMatches(limpiar(texto)).map((m) => m[0]!).toList();
    final conteo = <String, int>{};
    for (var i = 0; i < tokens.length; i++) {
      conteo.update(tokens[i], (v) => v + 1, ifAbsent: () => 1);
      if (i + 1 < tokens.length) {
        conteo.update('${tokens[i]} ${tokens[i + 1]}', (v) => v + 1, ifAbsent: () => 1);
      }
    }
    final pesos = <String, double>{};
    var norma = 0.0;
    conteo.forEach((t, n) {
      final p = _terminos[t];
      if (p == null) return;
      final w = (1 + math.log(n)) * p[0];
      pesos[t] = w;
      norma += w * w;
    });
    if (pesos.isEmpty) return null;
    norma = math.sqrt(norma);

    var z = intercepto;
    final aportes = <MapEntry<String, double>>[];
    pesos.forEach((t, w) {
      final a = w / norma * _terminos[t]![1];
      z += a;
      aportes.add(MapEntry(t, a));
    });
    aportes.sort((a, b) => b.value.abs().compareTo(a.value.abs()));
    return AnalisisResena(1 / (1 + math.exp(-z)), aportes);
  }
}
