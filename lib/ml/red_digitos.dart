import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' show Offset;

import 'package:flutter/services.dart' show rootBundle;

class _Capa {
  final int entradas;
  final int salidas;
  final double escala;
  final Int8List pesos; // salidas x entradas
  final List<double> sesgos;
  const _Capa(this.entradas, this.salidas, this.escala, this.pesos, this.sesgos);
}

/// Red densa 784 -> 128 -> 64 -> 10 entrenada con MNIST en Data Science III.
/// Los pesos están guardados en 8 bits para que la página cargue rápido.
class RedDigitos {
  static const lado = 28;
  final List<_Capa> _capas;
  final double exactitud;

  RedDigitos._(this._capas, this.exactitud);

  factory RedDigitos.fromJson(Map<String, dynamic> j) => RedDigitos._([
    for (final c in j['capas'] as List)
      _Capa(
        c['entradas'] as int,
        c['salidas'] as int,
        (c['escala'] as num).toDouble(),
        Int8List.sublistView(base64Decode(c['pesos'] as String)),
        [for (final b in c['sesgos'] as List) (b as num).toDouble()],
      ),
  ], (j['exactitud'] as num).toDouble());

  static Future<RedDigitos> cargar() async => RedDigitos.fromJson(
    jsonDecode(await rootBundle.loadString('assets/data/red_digitos.json')) as Map<String, dynamic>,
  );

  /// Recibe 784 valores entre 0 y 1 y devuelve la probabilidad de cada dígito.
  List<double> predecir(List<double> imagen) {
    var x = imagen;
    for (var k = 0; k < _capas.length; k++) {
      final c = _capas[k];
      final y = List<double>.filled(c.salidas, 0);
      for (var s = 0; s < c.salidas; s++) {
        var suma = 0.0;
        final base = s * c.entradas;
        for (var e = 0; e < c.entradas; e++) {
          if (x[e] != 0) suma += x[e] * c.pesos[base + e];
        }
        final z = suma * c.escala + c.sesgos[s];
        y[s] = k < _capas.length - 1 ? math.max(0, z) : z;
      }
      x = y;
    }
    final maximo = x.reduce(math.max);
    final e = [for (final v in x) math.exp(v - maximo)];
    final total = e.reduce((a, b) => a + b);
    return [for (final v in e) v / total];
  }

  /// Convierte los trazos en una imagen como las de MNIST: el dibujo entra en
  /// 20x20 píxeles y se centra por su centro de masa dentro de 28x28.
  static List<double>? rasterizar(List<List<Offset>> trazos) {
    final puntos = trazos.expand((t) => t).toList();
    if (puntos.isEmpty) return null;
    final x0 = puntos.map((p) => p.dx).reduce(math.min), x1 = puntos.map((p) => p.dx).reduce(math.max);
    final y0 = puntos.map((p) => p.dy).reduce(math.min), y1 = puntos.map((p) => p.dy).reduce(math.max);
    final largo = math.max(x1 - x0, y1 - y0);
    if (largo < 8) return null; // un punto suelto no es un número
    final f = 18 / largo; // deja lugar para el grosor del trazo

    List<double> dibujar(double dx, double dy) {
      final img = List<double>.filled(lado * lado, 0);
      const radio = 1.1;
      for (final t in trazos) {
        for (var i = 0; i < t.length; i++) {
          final a = t[i], b = t[i + 1 < t.length ? i + 1 : i];
          final ax = a.dx * f + dx, ay = a.dy * f + dy, bx = b.dx * f + dx, by = b.dy * f + dy;
          final desdeX = math.max(0, (math.min(ax, bx) - 2).floor()),
              hastaX = math.min(lado - 1, (math.max(ax, bx) + 2).ceil());
          final desdeY = math.max(0, (math.min(ay, by) - 2).floor()),
              hastaY = math.min(lado - 1, (math.max(ay, by) + 2).ceil());
          final vx = bx - ax, vy = by - ay, l2 = vx * vx + vy * vy;
          for (var y = desdeY; y <= hastaY; y++) {
            for (var x = desdeX; x <= hastaX; x++) {
              final u = l2 == 0 ? 0.0 : (((x - ax) * vx + (y - ay) * vy) / l2).clamp(0.0, 1.0);
              final ex = x - (ax + u * vx), ey = y - (ay + u * vy);
              final v = (radio + 0.5 - math.sqrt(ex * ex + ey * ey)).clamp(0.0, 1.0);
              if (v > img[y * lado + x]) img[y * lado + x] = v;
            }
          }
        }
      }
      return img;
    }

    final cx = 14 - (x0 + x1) / 2 * f, cy = 14 - (y0 + y1) / 2 * f;
    final previa = dibujar(cx, cy);
    var masa = 0.0, mx = 0.0, my = 0.0;
    for (var y = 0; y < lado; y++) {
      for (var x = 0; x < lado; x++) {
        final v = previa[y * lado + x];
        masa += v;
        mx += v * x;
        my += v * y;
      }
    }
    return dibujar(cx + 14 - mx / masa, cy + 14 - my / masa);
  }
}
