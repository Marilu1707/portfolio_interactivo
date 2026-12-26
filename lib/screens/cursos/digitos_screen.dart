import 'package:flutter/material.dart';

import '../../ml/red_digitos.dart';
import '../../theme/kawaii_theme.dart';
import '../../widgets/help_modal.dart';
import 'pantalla_curso.dart';

/// Data Science III (Deep Learning): dibujás un número y la red lo lee.
class DigitosScreen extends StatefulWidget {
  const DigitosScreen({super.key});

  @override
  State<DigitosScreen> createState() => _DigitosScreenState();
}

class _DigitosScreenState extends State<DigitosScreen> {
  static const _lado = 260.0;
  RedDigitos? _red;
  bool _fallo = false;
  final List<List<Offset>> _trazos = [];
  List<double>? _imagen;
  List<double>? _prob;

  @override
  void initState() {
    super.initState();
    RedDigitos.cargar().then(
      (r) {
        if (mounted) setState(() => _red = r);
      },
      onError: (_) {
        if (mounted) setState(() => _fallo = true);
      },
    );
  }

  void _agregar(Offset p, {bool nuevo = false}) {
    final q = Offset(p.dx.clamp(0, _lado), p.dy.clamp(0, _lado));
    setState(() {
      if (nuevo || _trazos.isEmpty) {
        _trazos.add([q]);
      } else {
        _trazos.last.add(q);
      }
      _imagen = RedDigitos.rasterizar(_trazos);
      _prob = _imagen == null ? null : _red?.predecir(_imagen!);
    });
  }

  void _borrar() => setState(() {
    _trazos.clear();
    _imagen = null;
    _prob = null;
  });

  @override
  Widget build(BuildContext context) {
    return PantallaCurso(
      titulo: 'Lector de lotes',
      curso: 'Data Science III · Deep Learning',
      pregunta: 'Dibujá un número y la red neuronal lo lee',
      urlEntrega: 'https://github.com/Marilu1707/diplomatura-entregas/tree/master/data-science-iii',
      ayuda: const HelpModal(
        title: 'Lector de lotes',
        whatIs: 'Una red neuronal de dos capas ocultas entrenada con 60.000 dígitos escritos a mano (MNIST).',
        howToUse:
            'Dibujá un solo número, del 0 al 9, grande y con el dedo o el mouse. La lectura se actualiza mientras dibujás.',
        whyItMatters: 'Es el primer paso para pasar a una planilla los números de lote anotados a mano.',
      ),
      children: [
        Bloque(
          titulo: 'Tu número',
          bajada: 'Un solo dígito, grande y centrado.',
          child: _fallo
              ? const Text('No se pudo cargar la red. Probá recargar la página.')
              : Wrap(
                  spacing: 32,
                  runSpacing: 20,
                  alignment: WrapAlignment.center,
                  children: [
                    _pizarra(),
                    SizedBox(width: 300, child: _lectura()),
                  ],
                ),
        ),
        const Destacados([
          ('97,3%', 'de aciertos en 10.000 imágenes nuevas'),
          ('109.386', 'parámetros: 128 y 64 neuronas ocultas'),
          ('4 y 9', 'el par que más confunde'),
        ]),
        const Bloque(
          titulo: 'Qué hay detrás',
          child: Conclusiones([
            (
              Icons.grid_on_rounded,
              'Lo que ve la red',
              'Tu dibujo se achica a 28 x 28 píxeles y se centra, igual que las imágenes con las que aprendió.',
            ),
            (
              Icons.verified_rounded,
              'Cuándo confiar',
              'Con 95% de confianza o más acierta más del 99% de las veces en MNIST. El resto lo tendría que revisar una persona.',
            ),
            (
              Icons.warning_amber_rounded,
              'Límite',
              'Siempre elige un dígito, aunque dibujes un ratón. Con tu letra puede fallar más que con las imágenes de prueba.',
            ),
          ]),
        ),
      ],
    );
  }

  Widget _pizarra() {
    return Column(
      children: [
        Semantics(
          label: 'Zona para dibujar un número',
          child: _ZonaDeDibujo(
            alEmpezar: (p) => _agregar(p, nuevo: true),
            alMover: _agregar,
            child: Container(
              width: _lado,
              height: _lado,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: KawaiiTheme.bg,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: KawaiiTheme.border, width: 2),
              ),
              child: CustomPaint(
                painter: _TrazoPainter(_trazos),
                child: _trazos.isEmpty ? const Center(child: Text('Dibujá acá')) : null,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: _trazos.isEmpty ? null : _borrar,
          icon: const Icon(Icons.refresh_rounded, size: 18),
          label: const Text('Borrar'),
        ),
      ],
    );
  }

  Widget _lectura() {
    final p = _prob;
    final mejor = p == null ? null : List.generate(10, (i) => i).reduce((a, b) => p[a] >= p[b] ? a : b);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(color: KawaiiTheme.accent, borderRadius: BorderRadius.circular(18)),
              alignment: Alignment.center,
              child: Text(
                mejor?.toString() ?? '?',
                style: const TextStyle(
                  fontSize: 48,
                  height: 1,
                  fontWeight: FontWeight.w900,
                  color: KawaiiTheme.onAccent,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                mejor == null
                    ? 'Esperando tu dibujo'
                    : p![mejor] >= 0.95
                    ? 'Estoy segura: es un $mejor'
                    : p[mejor] >= 0.6
                    ? 'Creo que es un $mejor'
                    : 'No estoy segura, ¿un $mejor?',
                style: const TextStyle(fontWeight: FontWeight.w800, color: KawaiiTheme.onAccent),
              ),
            ),
            if (_imagen != null)
              Tooltip(
                message: 'Así lo ve la red',
                child: CustomPaint(size: const Size(56, 56), painter: _PixelesPainter(_imagen!)),
              ),
          ],
        ),
        const SizedBox(height: 14),
        for (var d = 0; d < 10; d++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Row(
              children: [
                SizedBox(
                  width: 18,
                  child: Text('$d', style: const TextStyle(fontWeight: FontWeight.w700)),
                ),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: p?[d] ?? 0,
                      minHeight: 12,
                      color: d == mejor ? kRosa : kRosaClaro,
                      backgroundColor: const Color(0xFFF6EFE0),
                    ),
                  ),
                ),
                SizedBox(
                  width: 44,
                  child: Text(
                    p == null ? '' : '${(p[d] * 100).round()}%',
                    textAlign: TextAlign.right,
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Captura el dedo o el mouse sin que la página se desplace mientras se dibuja.
class _ZonaDeDibujo extends StatelessWidget {
  final ValueChanged<Offset> alEmpezar;
  final ValueChanged<Offset> alMover;
  final Widget child;
  const _ZonaDeDibujo({required this.alEmpezar, required this.alMover, required this.child});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      // Gana el gesto vertical y horizontal para que no lo tome el scroll.
      onVerticalDragUpdate: (_) {},
      onHorizontalDragUpdate: (_) {},
      child: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: (e) => alEmpezar(e.localPosition),
        onPointerMove: (e) => alMover(e.localPosition),
        child: child,
      ),
    );
  }
}

class _TrazoPainter extends CustomPainter {
  final List<List<Offset>> trazos;
  _TrazoPainter(this.trazos);

  @override
  void paint(Canvas canvas, Size size) {
    final pincel = Paint()
      ..color = KawaiiTheme.onAccent
      ..strokeWidth = 18
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    for (final t in trazos) {
      final camino = Path()..moveTo(t.first.dx, t.first.dy);
      for (final p in t.skip(1)) {
        camino.lineTo(p.dx, p.dy);
      }
      if (t.length == 1) camino.lineTo(t.first.dx + 0.1, t.first.dy);
      canvas.drawPath(camino, pincel);
    }
  }

  @override
  bool shouldRepaint(_TrazoPainter old) => true;
}

class _PixelesPainter extends CustomPainter {
  final List<double> imagen;
  _PixelesPainter(this.imagen);

  @override
  void paint(Canvas canvas, Size size) {
    const n = RedDigitos.lado;
    final l = size.width / n;
    canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xFF2E2416));
    for (var i = 0; i < imagen.length; i++) {
      if (imagen[i] == 0) continue;
      canvas.drawRect(
        Rect.fromLTWH((i % n) * l, (i ~/ n) * l, l, l),
        Paint()..color = Colors.white.withValues(alpha: imagen[i]),
      );
    }
  }

  @override
  bool shouldRepaint(_PixelesPainter old) => old.imagen != imagen;
}
