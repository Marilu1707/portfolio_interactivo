import 'package:flutter/material.dart';

import '../../ml/clasificador_resenas.dart';
import '../../theme/kawaii_theme.dart';
import '../../widgets/help_modal.dart';
import '../../widgets/pastilla.dart';
import 'pantalla_curso.dart';

/// Data Science III (NLP): clasificador de reseñas en vivo y análisis por aspecto.
class ResenasScreen extends StatefulWidget {
  const ResenasScreen({super.key});

  @override
  State<ResenasScreen> createState() => _ResenasScreenState();
}

class _ResenasScreenState extends State<ResenasScreen> {
  static const _ejemplos = [
    ('Queja', 'La pizza estaba fría y tardaron una hora, no volvemos.'),
    ('Elogio', 'Riquísima la mozzarella, excelente atención!'),
    ('Tibia', 'La pizza era normal, nada especial y un poco cara.'),
  ];

  /// Aspecto, polaridad en reseñas críticas y en positivas (-1 a 1).
  static const _aspectos = [
    ('Espera', -0.40, 0.21),
    ('Precio', -0.25, 0.58),
    ('Servicio', -0.22, 0.75),
    ('Queso', -0.12, 0.56),
    ('Masa', -0.11, 0.64),
    ('Pizza', -0.02, 0.72),
    ('Ambiente', 0.42, 0.84),
  ];

  final _ctrl = TextEditingController(text: _ejemplos.first.$2);
  ClasificadorResenas? _modelo;
  bool _fallo = false;

  @override
  void initState() {
    super.initState();
    ClasificadorResenas.cargar().then(
      (m) {
        if (mounted) setState(() => _modelo = m);
      },
      onError: (_) {
        if (mounted) setState(() => _fallo = true);
      },
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PantallaCurso(
      titulo: 'Voz del cliente',
      curso: 'Data Science III · NLP',
      pregunta: '¿De qué se quejan los que comen pizza?',
      urlEntrega: 'https://github.com/Marilu1707/diplomatura-entregas/tree/master/data-science-iii',
      ayuda: const HelpModal(
        title: 'Voz del cliente',
        whatIs:
            'Un modelo de lenguaje clásico (TF-IDF + regresión logística) entrenado con 6.379 reseñas reales de restaurantes que mencionan pizza o queso.',
        howToUse: 'Escribí una reseña o elegí un ejemplo. El modelo dice si es crítica y muestra qué palabras pesaron.',
        whyItMatters: 'Permite detectar quejas sin leer las reseñas una por una y saber qué mejorar primero.',
      ),
      children: [
        const Destacados([
          ('6.379', 'reseñas reales en español'),
          ('81%', 'de las críticas detectadas'),
          ('Espera', 'el aspecto peor valorado, no el queso'),
        ]),
        _probar(),
        _porAspecto(),
        const Bloque(
          titulo: 'Qué aprendimos',
          child: Conclusiones([
            (
              Icons.schedule_rounded,
              'El queso no es el problema',
              'Las quejas más duras son por la espera, el precio y el servicio.',
            ),
            (
              Icons.block_rounded,
              'El «no» importa',
              'Aparece en el 70% de las críticas. Si se borra junto con las palabras comunes, el modelo empeora.',
            ),
            (
              Icons.emoji_events_rounded,
              'Lo simple le ganó a lo grande',
              'El modelo clásico logró un F1 de 0,76. RoBERTuito, un transformer preentrenado, llegó a 0,66.',
            ),
            (
              Icons.public_rounded,
              'Límite',
              'Son reseñas de restaurantes de México: habría que repetirlo con reseñas argentinas.',
            ),
          ]),
        ),
      ],
    );
  }

  Widget _probar() {
    final modelo = _modelo;
    final r = modelo?.analizar(_ctrl.text);
    return Bloque(
      titulo: 'Probá el modelo',
      bajada: 'Escribí como si dejaras una reseña. Se calcula en tu navegador y no se guarda.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _ctrl,
            minLines: 2,
            maxLines: 4,
            maxLength: 300,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(labelText: 'Tu reseña'),
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (nombre, texto) in _ejemplos)
                Pastilla(nombre, onTap: () => setState(() => _ctrl.text = texto)),
            ],
          ),
          const SizedBox(height: 16),
          if (_fallo)
            const Text('No se pudo cargar el modelo. Probá recargar la página.')
          else if (modelo == null)
            const Center(child: CircularProgressIndicator())
          else if (r == null)
            const Text('Escribí algunas palabras más para que el modelo pueda opinar.')
          else
            _resultado(r),
          if (modelo != null) ...[
            const SizedBox(height: 12),
            Text(
              'Versión liviana para la web: ${modelo.cantidadTerminos} términos, F1 de ${modelo.f1.toStringAsFixed(2).replaceAll('.', ',')}. Aprendió con reseñas largas, así que en frases cortas puede fallar.',
              style: TextStyle(fontSize: 12, color: KawaiiTheme.textDark.withValues(alpha: 0.8)),
            ),
          ],
        ],
      ),
    );
  }

  Widget _resultado(AnalisisResena r) {
    final color = r.esCritica ? kRosa : kAzul;
    final p = ((r.esCritica ? r.probCritica : 1 - r.probCritica) * 100).round().clamp(50, 99);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(
              r.esCritica ? Icons.sentiment_dissatisfied_rounded : Icons.sentiment_very_satisfied_rounded,
              color: color,
              size: 34,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                '${r.esCritica ? 'Reseña crítica' : 'Reseña positiva'} · $p%',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: color),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: LinearProgressIndicator(
            value: p / 100,
            minHeight: 10,
            color: color,
            backgroundColor: const Color(0xFFF6EFE0),
          ),
        ),
        const SizedBox(height: 14),
        const Text(
          'Lo que más pesó',
          style: TextStyle(fontWeight: FontWeight.w800, color: KawaiiTheme.onAccent),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final a in r.aportes.take(8))
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  color: (a.value > 0 ? kRosa : kAzul).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      a.value > 0 ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded,
                      size: 15,
                      color: a.value > 0 ? kRosa : kAzul,
                    ),
                    const SizedBox(width: 4),
                    Text(a.key, style: const TextStyle(color: KawaiiTheme.onAccent)),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        const Text(
          'Rosa con flecha abajo: empuja a crítica. Azul con flecha arriba: a positiva.',
          style: TextStyle(fontSize: 12),
        ),
      ],
    );
  }

  Widget _porAspecto() {
    Widget punto(Color c) => Container(
      width: 14,
      height: 14,
      decoration: BoxDecoration(color: c, shape: BoxShape.circle),
    );
    return Bloque(
      titulo: 'Cómo se habla de cada aspecto',
      bajada: 'Polaridad promedio de las oraciones que lo nombran, de -1 (muy negativa) a 1 (muy positiva).',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 18,
            runSpacing: 6,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [punto(kRosa), const SizedBox(width: 6), const Text('En reseñas críticas')],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [punto(kAzul), const SizedBox(width: 6), const Text('En reseñas positivas')],
              ),
            ],
          ),
          const SizedBox(height: 10),
          for (final (nombre, mala, buena) in _aspectos)
            Semantics(
              label: '$nombre: $mala en críticas, $buena en positivas',
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(
                  children: [
                    SizedBox(
                      width: 76,
                      child: Text(
                        nombre,
                        style: const TextStyle(fontWeight: FontWeight.w700, color: KawaiiTheme.onAccent),
                      ),
                    ),
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, c) {
                          double x(double v) => (v + 1) / 2 * (c.maxWidth - 14);
                          return SizedBox(
                            height: 22,
                            child: Stack(
                              children: [
                                Positioned(
                                  left: x(0) + 6.5,
                                  top: 0,
                                  bottom: 0,
                                  child: Container(width: 1, color: KawaiiTheme.border),
                                ),
                                Positioned(
                                  left: x(mala) + 7,
                                  width: x(buena) - x(mala),
                                  top: 9.5,
                                  child: Container(height: 3, color: const Color(0xFFEFE3CC)),
                                ),
                                Positioned(left: x(mala), top: 4, child: punto(kRosa)),
                                Positioned(left: x(buena), top: 4, child: punto(kAzul)),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                    SizedBox(
                      width: 46,
                      child: Text(
                        mala.toStringAsFixed(2).replaceAll('.', ','),
                        textAlign: TextAlign.right,
                        style: const TextStyle(color: kRosa, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
