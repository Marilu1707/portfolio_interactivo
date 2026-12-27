import 'dart:async';
import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../ml/modelo_quesos.dart';
import '../services/raton_aprende.dart';
import '../theme/kawaii_theme.dart';
import '../utils/help_sheet.dart';
import '../widgets/help_modal.dart';
import '../widgets/pastilla.dart';
import '../widgets/raton_animado.dart';
import 'cursos/pantalla_curso.dart';

String _pct(double v) => '${(v * 100).round()}%';
String _num(double v) => '${v < 0 ? '−' : '+'}${v.abs().toStringAsFixed(2).replaceAll('.', ',')}';

/// El ratoncito adivina qué queso vas a elegir y aprende de la respuesta.
/// El modelo es uno solo, compartido entre todas las personas que entran.
class Level4MlPredictionScreen extends StatefulWidget {
  const Level4MlPredictionScreen({super.key});

  @override
  State<Level4MlPredictionScreen> createState() => _Level4MlPredictionScreenState();
}

class _Level4MlPredictionScreenState extends State<Level4MlPredictionScreen> {
  final _azar = math.Random();
  final _raton = RatonAprende.instance;
  late int _plan = _azar.nextInt(kPlanes.length);
  late int _compania = _azar.nextInt(kCompanias.length);

  int? _elegido;
  int _apuesta = 0;
  List<double> _antes = const [];
  List<double> _despues = const [];

  // Situación que se mira en "La cuenta".
  int _verPlan = 0;
  int _verCompania = 0;
  bool _jugo = false;

  @override
  void initState() {
    super.initState();
    unawaited(_raton.cargar());
  }

  @override
  void dispose() {
    unawaited(_raton.enviar());
    super.dispose();
  }

  void _elegir(int queso) {
    final antes = _raton.modelo.probabilidades(_plan, _compania);
    _raton.responder(_plan, _compania, queso);
    setState(() {
      _elegido = queso;
      _antes = antes;
      _apuesta = antes.indexOf(antes.reduce(math.max));
      _despues = _raton.modelo.probabilidades(_plan, _compania);
      _verPlan = _plan;
      _verCompania = _compania;
      _jugo = true;
    });
  }

  void _otra() {
    final anterior = _plan * kCompanias.length + _compania;
    var nueva = anterior;
    while (nueva == anterior) {
      nueva = _azar.nextInt(kPlanes.length * kCompanias.length);
    }
    setState(() {
      _plan = nueva ~/ kCompanias.length;
      _compania = nueva % kCompanias.length;
      _elegido = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Adiviná el futuro'),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Ayuda',
            icon: const RatonAnimado(outfit: Outfit.detective, alto: 38, interactivo: false),
            onPressed: () => showHelpSheet(
              context,
              child: const HelpModal(
                title: 'Adiviná el futuro',
                whatIs:
                    'Un modelo de Machine Learning que predice qué queso va a elegir una persona según qué va a comer y con quién.',
                howToUse:
                    'Elegí el queso que pondrías vos. El ratoncito ya apostó antes: vas a ver si acertó y cómo cambia lo que sabe.',
                whyItMatters: 'Una quesería que anticipa lo que le van a pedir puede tener listo el queso justo.',
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _raton,
          builder: (context, _) => SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 820),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      '¿Puedo adivinar qué queso vas a elegir?',
                      style: TextStyle(
                        fontSize: 24,
                        height: 1.25,
                        fontWeight: FontWeight.w900,
                        color: KawaiiTheme.onAccent,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Apuesto antes de que contestes. Después miro tu respuesta y aprendo. Todas las personas que entran me enseñan.',
                    ),
                    const SizedBox(height: 16),
                    _juego(),
                    const SizedBox(height: 16),
                    _cuenta(),
                    const SizedBox(height: 16),
                    _progreso(),
                    const SizedBox(height: 16),
                    const Bloque(
                      titulo: 'En difícil',
                      child: Conclusiones([
                        (
                          Icons.memory_rounded,
                          'El modelo',
                          'Regresión logística multiclase (softmax), entrenada en línea con descenso de gradiente: un paso por cada respuesta.',
                        ),
                        (
                          Icons.fact_check_rounded,
                          'Cómo se evalúa',
                          'Cada apuesta se hace antes de ver la respuesta, así que los aciertos son sobre casos nuevos.',
                        ),
                        (
                          Icons.lock_rounded,
                          'Qué se guarda',
                          'Solo la situación y el queso elegido. Ni nombre, ni quién fue.',
                        ),
                        (
                          Icons.warning_amber_rounded,
                          'Límite',
                          'Con pocas respuestas se equivoca mucho, y nunca va a acertar siempre: no a todos nos gusta el mismo queso.',
                        ),
                      ]),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _juego() {
    final elegido = _elegido;
    final acerto = elegido == _apuesta;
    final sinDatos = _antes.isNotEmpty && _antes.every((p) => (p - _antes.first).abs() < 1e-9);
    final situacion = '${kPlanes[_plan]}, ${kCompanias[_compania]}';
    return Bloque(
      titulo: elegido == null ? 'Imaginá: $situacion' : (acerto ? '¡Adiviné!' : 'Uy, le erré'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const RatonAnimado(outfit: Outfit.mago, alto: 104),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  elegido == null
                      ? 'Ya hice mi apuesta. ¿Qué queso elegís?'
                      : sinDatos
                      ? 'Todavía no sabía nada: a los seis les daba lo mismo, 1 en 6 (17%). Ahora ya tengo una pista.'
                      : acerto
                      ? 'Aposté a ${kQuesos[_apuesta]} con ${_pct(_antes[_apuesta])}. Ahora estoy más seguro.'
                      : 'Aposté a ${kQuesos[_apuesta]} (${_pct(_antes[_apuesta])}) y elegiste ${kQuesos[elegido]}, al que le daba ${_pct(_antes[elegido])}. Lo corrijo.',
                  style: const TextStyle(fontSize: 16, height: 1.4, color: KawaiiTheme.onAccent),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (elegido == null)
            if (_raton.conexion == Conexion.cargando)
              const Padding(
                padding: EdgeInsets.all(12),
                child: Center(child: CircularProgressIndicator()),
              )
            else
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [for (var q = 0; q < kQuesos.length; q++) Pastilla(kQuesos[q], onTap: () => _elegir(q))],
              )
          else ...[
            Text(
              'Lo que creo ahora para $situacion:',
              style: const TextStyle(fontWeight: FontWeight.w700, color: KawaiiTheme.onAccent),
            ),
            const SizedBox(height: 8),
            for (var q = 0; q < kQuesos.length; q++)
              _Barra(kQuesos[q], _despues[q], antes: _antes[q], resaltada: q == elegido),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: _otra,
              style: FilledButton.styleFrom(
                backgroundColor: KawaiiTheme.onAccent,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Otra ronda', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
            ),
          ],
          if (_raton.conexion == Conexion.soloLocal) ...[
            const SizedBox(height: 10),
            const Text(
              'No pude conectarme con lo que aprendí de los demás. Por ahora aprendo solo de tus respuestas.',
              style: TextStyle(fontSize: 12.5),
            ),
          ],
        ],
      ),
    );
  }

  Widget _cuenta() {
    const titulo = '¿De dónde sale el porcentaje?';
    if (!_jugo) {
      return const Bloque(
        titulo: titulo,
        child: Text('Jugá una ronda y te muestro la cuenta. Si te la muestro antes, ves mi apuesta.'),
      );
    }
    final m = _raton.modelo;
    final p = m.probabilidades(_verPlan, _verCompania);
    final mejor = p.indexOf(p.reduce(math.max));
    final conteo = m.conteo(_verPlan, _verCompania);
    final veces = conteo.reduce((a, b) => a + b);
    final partes = m.partes(_verPlan, _verCompania, mejor);
    final puntaje = partes.reduce((a, b) => a + b);
    const fuerte = TextStyle(fontWeight: FontWeight.w800, color: KawaiiTheme.onAccent);
    return Bloque(
      titulo: titulo,
      bajada: 'De lo que eligieron las personas. Tocá para ver otra situación.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 0; i < kPlanes.length; i++)
                Pastilla(kPlanes[i], elegida: i == _verPlan, onTap: () => setState(() => _verPlan = i)),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 0; i < kCompanias.length; i++)
                Pastilla(kCompanias[i], elegida: i == _verCompania, onTap: () => setState(() => _verCompania = i)),
            ],
          ),
          const SizedBox(height: 16),
          for (var q = 0; q < kQuesos.length; q++) _Barra(kQuesos[q], p[q], resaltada: q == mejor),
          const SizedBox(height: 14),
          const Text('1. Miro lo que ya vi', style: fuerte),
          Text(
            veces == 0
                ? 'Nadie contestó todavía esta situación exacta. Uso lo que aprendí de las parecidas.'
                : '$veces ${veces == 1 ? 'respuesta' : 'respuestas'} para esta situación: '
                      '${[for (var q = 0; q < kQuesos.length; q++)
                        if (conteo[q] > 0) '${kQuesos[q]} ${conteo[q]}'].join(', ')}.',
          ),
          const SizedBox(height: 10),
          const Text('2. Le pongo un puntaje a cada queso', style: fuerte),
          Text(
            'El de ${kQuesos[mejor]}: ${_num(partes[0])} por lo que gusta en general, ${_num(partes[1])} por ${kPlanes[_verPlan]} '
            'y ${_num(partes[2])} por ser ${kCompanias[_verCompania]}. Total: ${_num(puntaje)}.',
          ),
          const SizedBox(height: 10),
          const Text('3. Comparo los puntajes', style: fuerte),
          Text('Paso los seis puntajes a porcentajes que suman 100. A ${kQuesos[mejor]} le toca ${_pct(p[mejor])}.'),
          const SizedBox(height: 10),
          const Text('4. Cuando contestás, corrijo', style: fuerte),
          const Text(
            'Sube el puntaje del queso que elegiste y baja el de los otros. Cuanto más errada mi apuesta, más grande la corrección.',
          ),
        ],
      ),
    );
  }

  Widget _progreso() {
    final m = _raton.modelo;
    return Bloque(
      titulo: '¿Está aprendiendo de verdad?',
      bajada: _raton.conexion == Conexion.soloLocal
          ? 'Con tus respuestas de ahora.'
          : 'Con las respuestas de todas las personas que entraron.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Destacados([
            ('${m.n}', m.n == 1 ? 'respuesta aprendida' : 'respuestas aprendidas'),
            (
              m.ultimos.isEmpty ? '–' : _pct(m.aciertos),
              'de aciertos en las últimas ${math.max(1, m.ultimos.length)} apuestas',
            ),
            ('17%', 'acertaría alguien que elige al azar'),
          ]),
          const SizedBox(height: 16),
          if (m.curva.length < 2)
            Text(
              'Cada 10 respuestas sumo un punto a mi curva de aprendizaje. Faltan ${20 - m.n} para dibujarla: ¡jugá otra ronda!',
            )
          else
            SizedBox(
              height: 200,
              child: LineChart(
                LineChartData(
                  minY: 0,
                  maxY: 1,
                  minX: 1,
                  lineBarsData: [
                    LineChartBarData(
                      spots: [for (var i = 0; i < m.curva.length; i++) FlSpot(i + 1, m.curva[i])],
                      color: kRosa,
                      barWidth: 3,
                      dotData: FlDotData(show: m.curva.length < 15),
                    ),
                  ],
                  extraLinesData: ExtraLinesData(
                    horizontalLines: [
                      HorizontalLine(
                        y: 1 / 6,
                        color: KawaiiTheme.onAccent,
                        strokeWidth: 1.4,
                        dashArray: [6, 5],
                        label: HorizontalLineLabel(
                          show: true,
                          alignment: Alignment.topRight,
                          labelResolver: (_) => 'al azar',
                          style: const TextStyle(fontSize: 12, color: KawaiiTheme.onAccent),
                        ),
                      ),
                    ],
                  ),
                  gridData: FlGridData(
                    drawVerticalLine: false,
                    horizontalInterval: .25,
                    getDrawingHorizontalLine: (_) => const FlLine(color: Color(0xFFF1E7D3), strokeWidth: 1),
                  ),
                  borderData: FlBorderData(show: false),
                  lineTouchData: const LineTouchData(enabled: false),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(),
                    rightTitles: const AxisTitles(),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: .25,
                        reservedSize: 42,
                        getTitlesWidget: (v, _) => Text(_pct(v), style: const TextStyle(fontSize: 12)),
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      axisNameWidget: const Text('Respuestas aprendidas', style: TextStyle(fontSize: 12)),
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: math.max(1, (m.curva.length / 5).ceilToDouble()),
                        reservedSize: 24,
                        getTitlesWidget: (v, meta) => v != v.roundToDouble()
                            ? const SizedBox.shrink()
                            : SideTitleWidget(
                                meta: meta,
                                child: Text(
                                  '${(m.n ~/ 10 - m.curva.length + v.toInt()) * 10}',
                                  style: const TextStyle(fontSize: 11),
                                ),
                              ),
                      ),
                    ),
                  ),
                ),
                duration: Duration.zero,
              ),
            ),
        ],
      ),
    );
  }
}

class _Barra extends StatelessWidget {
  final String queso;
  final double valor;
  final double? antes;
  final bool resaltada;
  const _Barra(this.queso, this.valor, {this.antes, this.resaltada = false});

  @override
  Widget build(BuildContext context) {
    final a = antes;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          SizedBox(
            width: 88,
            child: Text(
              queso,
              style: TextStyle(fontWeight: resaltada ? FontWeight.w900 : FontWeight.w500, color: KawaiiTheme.onAccent),
            ),
          ),
          Expanded(
            child: TweenAnimationBuilder<double>(
              key: ValueKey('$queso$a'),
              tween: Tween(begin: a ?? valor, end: valor),
              duration: const Duration(milliseconds: 900),
              curve: Curves.easeOutCubic,
              builder: (_, v, _) => ClipRRect(
                borderRadius: BorderRadius.circular(7),
                child: LinearProgressIndicator(
                  value: v,
                  minHeight: 14,
                  color: resaltada ? kRosa : kRosaClaro,
                  backgroundColor: const Color(0xFFF6EFE0),
                ),
              ),
            ),
          ),
          SizedBox(
            width: a == null ? 48 : 92,
            child: Text(
              a == null ? _pct(valor) : '${_pct(a)} → ${_pct(valor)}',
              textAlign: TextAlign.right,
              style: TextStyle(fontSize: 13, fontWeight: resaltada ? FontWeight.w800 : FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}
