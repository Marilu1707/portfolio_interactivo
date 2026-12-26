import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'raton_outfits.dart';

/// Parte del dibujo que se mueve sola (una oreja, la cola).
/// Las posiciones van de 0 a 1 sobre el ancho y el alto de la imagen.
class _Parte {
  final Offset centro;
  final double radio;
  final Offset pivote;
  final double giro;
  final double vueltas;
  final double fase;
  const _Parte(this.centro, this.radio, this.pivote, this.giro, this.vueltas, this.fase);
}

/// Lo que lleva puesto el ratoncito. Siempre es el mismo, cambia el outfit.
enum Outfit {
  ninguno,
  mono,
  chef,
  gorra,
  anteojos,
  mago,
  antiparras,
  galera,
  granjero,
  auriculares,
  boina,
  detective,
  corona,
}

/// El ratoncito del quesito: dónde tiene cada cosa.
class _Dibujo {
  static const imagen = 'assets/img/mouse_kawaii.png';
  static const ojos = [Offset(.385, .443), Offset(.612, .443)];
  static const ojo = Size(.034, .040);
  static const pelo = Color(0xFFF9DBB2);
  static const linea = Color(0xFF6F462A);
  static const piso = .89;
  static const partes = [
    _Parte(Offset(.28, .25), .24, Offset(.37, .37), .10, 2, 0), // oreja izquierda
    _Parte(Offset(.72, .25), .24, Offset(.63, .37), -.10, 2, .4), // oreja derecha
    _Parte(Offset(.79, .66), .20, Offset(.70, .80), .22, 4, 0), // cola
  ];
}

/// Ratoncito que respira, mueve orejas y cola, parpadea y salta al tocarlo.
/// Si la persona pidió menos movimiento en su dispositivo, queda quieto.
class RatonAnimado extends StatefulWidget {
  final Outfit outfit;
  final double alto;
  final VoidCallback? onTap;

  /// Si es false, solo se mueve al pasar el mouse (para listas con muchos ratones).
  final bool siempreVivo;

  /// Si es false no reacciona a los toques: los recibe quien lo contiene.
  final bool interactivo;
  const RatonAnimado({
    super.key,
    this.outfit = Outfit.ninguno,
    required this.alto,
    this.onTap,
    this.siempreVivo = true,
    this.interactivo = true,
  });

  /// Deja el dibujo listo antes de mostrar la primera pantalla.
  static Future<void> precargar() {
    final listo = Completer<void>();
    void fin() {
      if (!listo.isCompleted) listo.complete();
    }

    const AssetImage(
      _Dibujo.imagen,
    ).resolve(ImageConfiguration.empty).addListener(ImageStreamListener((_, _) => fin(), onError: (_, _) => fin()));
    return listo.future.timeout(const Duration(seconds: 4), onTimeout: () {});
  }

  @override
  State<RatonAnimado> createState() => _RatonAnimadoState();
}

class _RatonAnimadoState extends State<RatonAnimado> with TickerProviderStateMixin {
  late final _vida = AnimationController(vsync: this, duration: const Duration(seconds: 8));
  late final _salto = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100), value: 1);
  ImageStream? _stream;
  late final _oyente = ImageStreamListener((info, _) {
    if (!mounted) return info.dispose();
    setState(() {
      _info?.dispose();
      _info = info;
    });
  }, onError: (_, _) {});
  ImageInfo? _info;
  bool _quieto = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _quieto = MediaQuery.of(context).disableAnimations;
    _animar(widget.siempreVivo);
    if (_stream == null) {
      _stream = const AssetImage(_Dibujo.imagen).resolve(createLocalImageConfiguration(context));
      _stream!.addListener(_oyente);
    }
  }

  @override
  void dispose() {
    _stream?.removeListener(_oyente);
    _info?.dispose();
    _vida.dispose();
    _salto.dispose();
    super.dispose();
  }

  void _animar(bool si) {
    if (_quieto || !si) {
      _vida.stop();
    } else if (!_vida.isAnimating) {
      _vida.repeat();
    }
  }

  void _tocar() {
    if (!_quieto) _salto.forward(from: 0);
    widget.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    final tam = Size.square(widget.alto);
    final dibujo = RepaintBoundary(
      child: CustomPaint(
        size: tam,
        painter: _info == null ? null : _RatonPainter(_info!.image, widget.outfit, _vida, _salto, quieto: _quieto),
        child: SizedBox.fromSize(size: tam),
      ),
    );
    final conHover = MouseRegion(
      cursor: widget.interactivo ? SystemMouseCursors.click : MouseCursor.defer,
      onEnter: (_) => _animar(true),
      onExit: (_) => _animar(widget.siempreVivo),
      child: dibujo,
    );
    if (!widget.interactivo) return ExcludeSemantics(child: conHover);
    return Semantics(
      button: true,
      label: 'Ratoncito de Nido Mozzarella. Tocalo para que salte.',
      child: GestureDetector(onTap: _tocar, child: conHover),
    );
  }
}

class _RatonPainter extends CustomPainter {
  final ui.Image imagen;
  final Outfit outfit;
  final Animation<double> vida;
  final Animation<double> salto;
  final bool quieto;
  _RatonPainter(this.imagen, this.outfit, this.vida, this.salto, {required this.quieto})
    : super(repaint: Listenable.merge([vida, salto]));

  static const _n = 22; // celdas de la malla por lado

  static final Uint16List _indices = () {
    final l = <int>[];
    for (var y = 0; y < _n; y++) {
      for (var x = 0; x < _n; x++) {
        final a = y * (_n + 1) + x;
        l.addAll([a, a + 1, a + _n + 1, a + 1, a + _n + 2, a + _n + 1]);
      }
    }
    return Uint16List.fromList(l);
  }();

  /// 0 = ojos abiertos, 1 = cerrados. Parpadea tres veces por ciclo, una de ellas doble.
  double _parpadeo(double t) {
    for (final m in const [.18, .55, .59, .88]) {
      final d = (t - m).abs() / .011;
      if (d < 1) return 1 - d * d;
    }
    return 0;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final t = quieto ? 0.0 : vida.value;
    final s = salto.value;
    const v = 2 * math.pi;

    // Salto: se agacha, sube y rebota al caer.
    var subida = 0.0, estirar = 0.0;
    if (s < 1) {
      if (s < .15) {
        estirar = -.12 * math.sin(s / .15 * math.pi / 2);
      } else if (s < .65) {
        final k = (s - .15) / .5;
        subida = math.sin(k * math.pi) * .16;
        estirar = -.12 * (1 - math.min(1, k * 6)) + .06 * math.sin(k * math.pi);
      } else {
        final k = (s - .65) / .35;
        estirar = -.10 * math.sin(k * math.pi * 2) * (1 - k);
      }
    }
    final respira = quieto ? 0.0 : .014 * math.sin(v * t * 3);
    final sy = 1 + respira + estirar, sx = 1 - (respira + estirar) * .7;
    final ladeo = quieto ? 0.0 : .022 * math.sin(v * t);

    canvas.save();
    final pie = Offset(size.width * .5, size.height * _Dibujo.piso);
    canvas.translate(pie.dx, pie.dy - subida * size.height);
    canvas.rotate(ladeo);
    canvas.scale(sx, sy);
    canvas.translate(-pie.dx, -pie.dy);

    final pos = Float32List((_n + 1) * (_n + 1) * 2);
    final tex = Float32List(pos.length);
    final aspecto = size.height / size.width;
    var i = 0;
    for (var y = 0; y <= _n; y++) {
      for (var x = 0; x <= _n; x++, i += 2) {
        final u = x / _n, w = y / _n;
        tex[i] = u * imagen.width;
        tex[i + 1] = w * imagen.height;
        var px = u, py = w;
        for (final p in _Dibujo.partes) {
          final d = math.sqrt(math.pow(u - p.centro.dx, 2) + math.pow((w - p.centro.dy) * aspecto, 2)) / p.radio;
          if (d >= 1) continue;
          final f = (1 - d) * (1 - d) * (1 + 2 * d); // suave en el borde
          final giro =
              f *
              p.giro *
              (quieto ? 0 : math.sin(v * (t * p.vueltas + p.fase)) + (s < 1 ? 1.6 * math.sin(v * s * 3) * (1 - s) : 0));
          final dx = px - p.pivote.dx, dy = (py - p.pivote.dy) * aspecto;
          px = p.pivote.dx + dx * math.cos(giro) - dy * math.sin(giro);
          py = p.pivote.dy + (dx * math.sin(giro) + dy * math.cos(giro)) / aspecto;
        }
        pos[i] = px * size.width;
        pos[i + 1] = py * size.height;
      }
    }
    final malla = ui.Vertices.raw(ui.VertexMode.triangles, pos, textureCoordinates: tex, indices: _indices);
    canvas.drawVertices(
      malla,
      BlendMode.srcOver,
      Paint()
        ..isAntiAlias = false
        ..shader = ui.ImageShader(
          imagen,
          TileMode.decal,
          TileMode.decal,
          Matrix4.identity().storage,
          filterQuality: FilterQuality.medium,
        ),
    );
    malla.dispose();

    // Párpados: una elipse del color del pelo y una rayita.
    final contento = s < .75;
    final cierre = quieto ? 0.0 : (contento ? 1.0 : _parpadeo(t));
    if (cierre > 0) {
      for (final o in _Dibujo.ojos) {
        final c = Offset(o.dx * size.width, o.dy * size.height);
        final rx = _Dibujo.ojo.width * size.width, ry = _Dibujo.ojo.height * size.height;
        if (cierre > .35) {
          canvas.drawOval(Rect.fromCenter(center: c, width: rx * 2, height: ry * 2), Paint()..color = _Dibujo.pelo);
          final curva = contento ? -ry * .9 : ry * .6;
          canvas.drawPath(
            Path()
              ..moveTo(c.dx - rx * .8, c.dy - curva * .3)
              ..quadraticBezierTo(c.dx, c.dy + curva, c.dx + rx * .8, c.dy - curva * .3),
            Paint()
              ..color = _Dibujo.linea
              ..style = PaintingStyle.stroke
              ..strokeCap = StrokeCap.round
              ..strokeWidth = size.width * .016,
          );
        } else {
          canvas.drawRect(Rect.fromLTWH(c.dx - rx, c.dy - ry, rx * 2, ry * 2 * cierre), Paint()..color = _Dibujo.pelo);
        }
      }
    }
    pintarOutfit(canvas, size, outfit, quieto ? 0 : t);
    canvas.restore();

    if (s > .15 && s < 1) _quesitos(canvas, size, (s - .15) / .85);
  }

  /// Quesitos que saltan alrededor al tocarlo.
  void _quesitos(Canvas canvas, Size size, double k) {
    final lado = size.height * .085;
    for (var j = 0; j < 6; j++) {
      final a = math.pi * (1.08 + .84 * j / 5);
      final r = size.height * (.30 + .28 * Curves.easeOut.transform(k));
      final c = Offset(
        size.width / 2 + math.cos(a) * r,
        size.height * .5 + math.sin(a) * r + size.height * .22 * k * k,
      );
      final alfa = (k < .6 ? 1.0 : (1 - k) / .4).clamp(0.0, 1.0);
      canvas.save();
      canvas.translate(c.dx, c.dy);
      canvas.rotate((j.isEven ? 1 : -1) * k * 1.4);
      final cuna = Path()
        ..moveTo(-lado / 2, lado * .3)
        ..lineTo(lado / 2, lado * .3)
        ..lineTo(lado / 2, -lado * .1)
        ..lineTo(-lado * .1, -lado * .4)
        ..lineTo(-lado / 2, -lado * .1)
        ..close();
      canvas.drawPath(cuna, Paint()..color = const Color(0xFFFFC93C).withValues(alpha: alfa));
      canvas.drawPath(
        cuna,
        Paint()
          ..color = _Dibujo.linea.withValues(alpha: alfa)
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = lado * .1,
      );
      canvas.drawCircle(
        Offset(lado * .15, lado * .08),
        lado * .09,
        Paint()..color = const Color(0xFFE59A2F).withValues(alpha: alfa),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_RatonPainter old) => old.imagen != imagen || old.quieto != quieto || old.outfit != outfit;
}
