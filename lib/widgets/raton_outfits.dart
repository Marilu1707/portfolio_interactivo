import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'raton_animado.dart';

const _linea = Color(0xFF6F462A);
const _rosa = Color(0xFFE0528A);
const _azul = Color(0xFF5AA9E6);
const _amarillo = Color(0xFFFFC93C);

/// Dibuja el outfit encima del ratoncito. Las medidas van de 0 a 1.
void pintarOutfit(Canvas canvas, Size size, Outfit outfit, double t) {
  if (outfit == Outfit.ninguno) return;
  canvas.save();
  canvas.scale(size.width, size.height);
  final borde = Paint()
    ..color = _linea
    ..style = PaintingStyle.stroke
    ..strokeWidth = .017
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  Paint relleno(Color c) => Paint()..color = c;
  void forma(Path p, Color c) {
    canvas.drawPath(p, relleno(c));
    canvas.drawPath(p, borde);
  }

  Path ovalo(double x, double y, double rx, double ry) =>
      Path()..addOval(Rect.fromCenter(center: Offset(x, y), width: rx * 2, height: ry * 2));

  switch (outfit) {
    case Outfit.ninguno:
      break;

    case Outfit.mono:
      for (final d in [-1.0, 1.0]) {
        forma(
          Path()
            ..moveTo(.60, .225)
            ..quadraticBezierTo(.60 + d * .06, .135, .60 + d * .115, .165)
            ..quadraticBezierTo(.60 + d * .135, .235, .60 + d * .105, .29)
            ..quadraticBezierTo(.60 + d * .05, .29, .60, .225)
            ..close(),
          _rosa,
        );
      }
      forma(ovalo(.60, .225, .028, .032), const Color(0xFFF48FB1));

    case Outfit.chef:
      final copa = Path()
        ..moveTo(.41, .20)
        ..lineTo(.40, .11)
        ..cubicTo(.29, .10, .30, -.03, .41, -.01)
        ..cubicTo(.44, -.10, .57, -.10, .60, -.01)
        ..cubicTo(.71, -.03, .72, .10, .61, .11)
        ..lineTo(.60, .20)
        ..close();
      forma(copa, Colors.white);
      canvas.drawLine(const Offset(.47, .05), const Offset(.475, .13), borde);
      canvas.drawLine(const Offset(.54, .05), const Offset(.535, .13), borde);
      forma(
        Path()..addRRect(RRect.fromLTRBR(.395, .155, .615, .235, const Radius.circular(.02))),
        const Color(0xFFFFE79A),
      );

    case Outfit.gorra:
      forma(
        Path()
          ..moveTo(.36, .245)
          ..cubicTo(.35, .06, .65, .06, .645, .245)
          ..close(),
        _azul,
      );
      forma(
        Path()
          ..moveTo(.35, .235)
          ..quadraticBezierTo(.50, .19, .655, .235)
          ..quadraticBezierTo(.62, .315, .50, .305)
          ..quadraticBezierTo(.38, .315, .35, .235)
          ..close(),
        const Color(0xFF3D86C0),
      );
      forma(ovalo(.50, .10, .016, .013), Colors.white);

    case Outfit.anteojos:
      for (final x in [.385, .612]) {
        canvas.drawOval(
          Rect.fromCenter(center: Offset(x, .443), width: .175, height: .175),
          relleno(Colors.white.withValues(alpha: .28)),
        );
        canvas.drawOval(Rect.fromCenter(center: Offset(x, .443), width: .175, height: .175), borde);
        canvas.drawLine(Offset(x - .045, .405), Offset(x - .02, .385), borde..color = Colors.white);
        borde.color = _linea;
      }
      canvas.drawPath(
        Path()
          ..moveTo(.473, .435)
          ..quadraticBezierTo(.50, .415, .525, .435),
        borde,
      );

    case Outfit.mago:
      forma(
        Path()
          ..moveTo(.375, .225)
          ..quadraticBezierTo(.45, .05, .46, -.10)
          ..quadraticBezierTo(.52, -.16, .60, -.09)
          ..quadraticBezierTo(.54, -.07, .555, .02)
          ..quadraticBezierTo(.58, .13, .635, .225)
          ..close(),
        const Color(0xFF8E6BC9),
      );
      forma(ovalo(.505, .235, .19, .035), const Color(0xFF7552B0));
      final brillo = .75 + .25 * math.sin(t * math.pi * 12);
      _estrella(canvas, const Offset(.50, .10), .038 * brillo, _amarillo);
      _estrella(canvas, const Offset(.50, -.03), .020 * brillo, _amarillo);

    case Outfit.antiparras:
      canvas.drawPath(
        Path()
          ..moveTo(.30, .33)
          ..quadraticBezierTo(.50, .20, .70, .33),
        borde..strokeWidth = .035,
      );
      borde.strokeWidth = .017;
      forma(ovalo(.42, .27, .072, .062), const Color(0xFFF8BBD0));
      forma(ovalo(.58, .27, .072, .062), const Color(0xFFBBDEFB));
      _letra(canvas, 'A', const Offset(.42, .27), .075, _rosa);
      _letra(canvas, 'B', const Offset(.58, .27), .075, const Color(0xFF1E88E5));

    case Outfit.galera:
      forma(
        Path()
          ..moveTo(.40, .22)
          ..lineTo(.385, -.04)
          ..quadraticBezierTo(.50, -.075, .615, -.04)
          ..lineTo(.60, .22)
          ..close(),
        const Color(0xFF4A3B47),
      );
      canvas.drawPath(
        Path()
          ..moveTo(.398, .165)
          ..quadraticBezierTo(.50, .185, .602, .165),
        borde
          ..color = _rosa
          ..strokeWidth = .04,
      );
      borde
        ..color = _linea
        ..strokeWidth = .017;
      forma(ovalo(.50, .225, .175, .030), const Color(0xFF4A3B47));
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(.612, .443), width: .15, height: .15),
        borde..color = const Color(0xFFC98F1B),
      );
      canvas.drawPath(
        Path()
          ..moveTo(.68, .475)
          ..quadraticBezierTo(.73, .56, .69, .64),
        borde..strokeWidth = .010,
      );

    case Outfit.granjero:
      forma(
        Path()
          ..moveTo(.39, .20)
          ..cubicTo(.38, .02, .62, .02, .61, .20)
          ..close(),
        const Color(0xFFF2CF7A),
      );
      canvas.drawPath(
        Path()
          ..moveTo(.395, .165)
          ..quadraticBezierTo(.50, .185, .605, .165),
        borde
          ..color = _rosa
          ..strokeWidth = .032,
      );
      borde
        ..color = _linea
        ..strokeWidth = .017;
      forma(
        Path()
          ..moveTo(.20, .205)
          ..quadraticBezierTo(.50, .165, .80, .205)
          ..quadraticBezierTo(.70, .275, .50, .27)
          ..quadraticBezierTo(.30, .275, .20, .205)
          ..close(),
        const Color(0xFFF2CF7A),
      );

    case Outfit.auriculares:
      canvas.drawPath(
        Path()
          ..moveTo(.275, .43)
          ..cubicTo(.27, .10, .73, .10, .725, .43),
        borde..strokeWidth = .036,
      );
      borde
        ..color = _rosa
        ..strokeWidth = .016;
      canvas.drawPath(
        Path()
          ..moveTo(.275, .43)
          ..cubicTo(.27, .10, .73, .10, .725, .43),
        borde,
      );
      borde
        ..color = _linea
        ..strokeWidth = .017;
      for (final x in [.265, .735]) {
        forma(
          Path()..addRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(center: Offset(x, .455), width: .075, height: .13),
              const Radius.circular(.035),
            ),
          ),
          _rosa,
        );
      }
      canvas.drawPath(
        Path()
          ..moveTo(.27, .52)
          ..quadraticBezierTo(.30, .585, .42, .555),
        borde,
      );
      forma(ovalo(.43, .55, .025, .019), _linea);

    case Outfit.boina:
      forma(
        Path()
          ..moveTo(.37, .235)
          ..cubicTo(.24, .20, .30, .07, .48, .07)
          ..cubicTo(.68, .06, .74, .17, .635, .235)
          ..quadraticBezierTo(.50, .205, .37, .235)
          ..close(),
        _rosa,
      );
      canvas.drawLine(const Offset(.49, .07), const Offset(.505, .025), borde);
      canvas.save();
      canvas.translate(.735, .415);
      canvas.rotate(-.7);
      forma(Path()..addRect(const Rect.fromLTRB(-.10, -.016, .06, .016)), _amarillo);
      forma(
        Path()
          ..moveTo(.06, -.016)
          ..lineTo(.10, 0)
          ..lineTo(.06, .016)
          ..close(),
        const Color(0xFFF9DBB2),
      );
      canvas.restore();

    case Outfit.detective:
      forma(
        Path()
          ..moveTo(.355, .235)
          ..cubicTo(.35, .06, .65, .06, .65, .235)
          ..close(),
        const Color(0xFFC79A6B),
      );
      canvas.drawLine(const Offset(.50, .105), const Offset(.50, .22), borde..strokeWidth = .010);
      canvas.drawLine(const Offset(.40, .17), const Offset(.60, .17), borde);
      borde.strokeWidth = .017;
      forma(
        Path()
          ..moveTo(.30, .235)
          ..quadraticBezierTo(.50, .175, .70, .235)
          ..quadraticBezierTo(.50, .305, .30, .235)
          ..close(),
        const Color(0xFFB08258),
      );
      final sube = .015 * math.sin(t * math.pi * 8);
      _letra(canvas, '?', Offset(.93, .20 - sube), .34, _rosa, contorno: Colors.white);

    case Outfit.corona:
      forma(
        Path()
          ..moveTo(.385, .225)
          ..lineTo(.355, .055)
          ..lineTo(.44, .125)
          ..lineTo(.50, .02)
          ..lineTo(.56, .125)
          ..lineTo(.645, .055)
          ..lineTo(.615, .225)
          ..quadraticBezierTo(.50, .20, .385, .225)
          ..close(),
        _amarillo,
      );
      forma(ovalo(.50, .165, .020, .022), _rosa);
      forma(ovalo(.355, .05, .016, .016), Colors.white);
      forma(ovalo(.50, .015, .016, .016), Colors.white);
      forma(ovalo(.645, .05, .016, .016), Colors.white);
  }
  canvas.restore();
}

void _estrella(Canvas canvas, Offset c, double r, Color color) {
  final p = Path();
  for (var i = 0; i < 10; i++) {
    final a = -math.pi / 2 + i * math.pi / 5, q = i.isEven ? r : r * .45;
    final o = c + Offset(math.cos(a) * q, math.sin(a) * q);
    i == 0 ? p.moveTo(o.dx, o.dy) : p.lineTo(o.dx, o.dy);
  }
  canvas.drawPath(p..close(), Paint()..color = color);
}

void _letra(Canvas canvas, String letra, Offset centro, double alto, Color color, {Color? contorno}) {
  // El texto se dibuja grande y se achica: con tamaños menores a 1 no se ve.
  const base = 100.0;
  canvas.save();
  canvas.translate(centro.dx, centro.dy);
  canvas.scale(alto / base);
  for (final capa in [if (contorno != null) contorno, color]) {
    final tp = TextPainter(
      textDirection: TextDirection.ltr,
      text: TextSpan(
        text: letra,
        style: TextStyle(
          fontFamily: 'Noto Sans',
          fontSize: base,
          height: 1,
          fontWeight: FontWeight.w900,
          foreground: capa == contorno
              ? (Paint()
                  ..color = capa
                  ..style = PaintingStyle.stroke
                  ..strokeJoin = StrokeJoin.round
                  ..strokeWidth = 22)
              : (Paint()..color = capa),
        ),
      ),
    )..layout();
    tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
    tp.dispose();
  }
  canvas.restore();
}
