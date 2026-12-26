import 'dart:convert';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;

import '../../theme/kawaii_theme.dart';
import '../../widgets/help_modal.dart';
import '../../widgets/pastilla.dart';
import 'pantalla_curso.dart';

const _meses = ['Ene', 'Feb', 'Mar', 'Abr', 'May', 'Jun', 'Jul', 'Ago', 'Sep', 'Oct', 'Nov', 'Dic'];

String _coma(double v) => v.toStringAsFixed(1).replaceAll('.', ',');

/// Data Science II: producción real de quesos en Argentina y pronóstico.
class MercadoScreen extends StatefulWidget {
  const MercadoScreen({super.key});

  @override
  State<MercadoScreen> createState() => _MercadoScreenState();
}

class _MercadoScreenState extends State<MercadoScreen> {
  late final Future<Map<String, dynamic>> _datos = rootBundle
      .loadString('assets/data/mercado.json')
      .then((s) => jsonDecode(s) as Map<String, dynamic>);
  int _anios = 3;

  @override
  Widget build(BuildContext context) {
    return PantallaCurso(
      titulo: 'Mercado del queso',
      curso: 'Data Science II',
      pregunta: '¿Cuánto queso se va a producir el mes que viene?',
      urlEntrega: 'https://github.com/Marilu1707/nido-mozzarella-data-science',
      ayuda: const HelpModal(
        title: 'Mercado del queso',
        whatIs:
            'Producción mensual de quesos en Argentina (INDEC) desde 2015 y el pronóstico de un ensamble de cuatro modelos.',
        howToUse:
            'Elegí cuántos años ver y tocá la línea para conocer el valor de cada mes. La banda rosa es el error típico del modelo.',
        whyItMatters: 'Saber si viene mucha o poca oferta ayuda a planificar compras de leche, stock y precios.',
      ),
      children: [
        const Destacados([
          ('17%', 'menos error que repetir el mismo mes del año anterior'),
          ('x2', 'octubre produce el doble que abril'),
          ('27 mil t', 'pronóstico para septiembre de 2026, el pico'),
        ]),
        FutureBuilder<Map<String, dynamic>>(
          future: _datos,
          builder: (context, s) {
            if (!s.hasData) return const SizedBox(height: 300, child: Center(child: CircularProgressIndicator()));
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _pronostico(s.data!),
                const SizedBox(height: 16),
                _estacionalidad([for (final v in s.data!['promedio_mes'] as List) (v as num).toDouble()]),
              ],
            );
          },
        ),
        const Bloque(
          titulo: 'Qué significa para Nido Mozzarella',
          child: Conclusiones([
            (
              Icons.shopping_basket_rounded,
              'Compras',
              'Asegurar leche entre septiembre y noviembre, cuando hay más disponible.',
            ),
            (
              Icons.sell_rounded,
              'Precios',
              'En primavera hay más oferta: conviene apostar a volumen. En otoño hay más espacio para recomponer precios.',
            ),
            (
              Icons.warning_amber_rounded,
              'Límite',
              'El modelo no anticipa shocks, como la inundación de 2016. Su error típico es de 3,5 mil toneladas por mes.',
            ),
          ]),
        ),
      ],
    );
  }

  Widget _pronostico(Map<String, dynamic> d) {
    final todos = [for (final r in d['serie'] as List) (r[0] as String, (r[1] as num).toDouble())];
    final serie = todos.sublist(_anios == 0 ? 0 : todos.length - _anios * 12);
    final pron = [for (final r in d['pronostico'] as List) (r[0] as String, (r[1] as num).toDouble())];
    final error = (d['error'] as num).toDouble();
    final etiquetas = [...serie.map((e) => e.$1), ...pron.map((e) => e.$1)];
    final n = serie.length;

    LineChartBarData linea(List<FlSpot> p, Color c, {double ancho = 2.6, bool puntos = false}) => LineChartBarData(
      spots: p,
      color: c,
      barWidth: ancho,
      dotData: FlDotData(show: puntos),
    );
    final central = [
      FlSpot(n - 1.0, serie.last.$2),
      for (var i = 0; i < pron.length; i++) FlSpot(n + i.toDouble(), pron[i].$2),
    ];
    final alto = [for (var i = 0; i < pron.length; i++) FlSpot(n + i.toDouble(), pron[i].$2 + error)];
    final bajo = [for (var i = 0; i < pron.length; i++) FlSpot(n + i.toDouble(), pron[i].$2 - error)];
    final paso = (etiquetas.length / 6).ceilToDouble();

    return Bloque(
      titulo: 'Producción y pronóstico',
      bajada: 'Miles de toneladas por mes. En rosa, el pronóstico de julio a diciembre de 2026.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (v, t) in const [(3, '3 años'), (5, '5 años'), (0, 'Desde 2015')])
                Pastilla(t, elegida: _anios == v, onTap: () => setState(() => _anios = v)),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 280,
            child: LineChart(
              LineChartData(
                minY: 0,
                maxY: 40,
                lineBarsData: [
                  linea([for (var i = 0; i < n; i++) FlSpot(i.toDouble(), serie[i].$2)], KawaiiTheme.onAccent),
                  linea(central, kRosa, ancho: 3),
                  linea(alto, Colors.transparent, ancho: 0),
                  linea(bajo, Colors.transparent, ancho: 0),
                ],
                betweenBarsData: [BetweenBarsData(fromIndex: 2, toIndex: 3, color: kRosaClaro.withValues(alpha: 0.6))],
                gridData: FlGridData(
                  drawVerticalLine: false,
                  horizontalInterval: 10,
                  getDrawingHorizontalLine: (_) => const FlLine(color: Color(0xFFF1E7D3), strokeWidth: 1),
                ),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(),
                  rightTitles: const AxisTitles(),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      interval: 10,
                      reservedSize: 32,
                      getTitlesWidget: (v, _) => Text(v.toInt().toString(), style: const TextStyle(fontSize: 12)),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      interval: paso,
                      reservedSize: 28,
                      getTitlesWidget: (v, meta) {
                        final i = v.toInt();
                        if (i >= etiquetas.length || i % paso != 0) return const SizedBox.shrink();
                        final p = etiquetas[i].split('-');
                        return SideTitleWidget(
                          meta: meta,
                          child: Text(
                            '${_meses[int.parse(p[1]) - 1]} ${p[0].substring(2)}',
                            style: const TextStyle(fontSize: 11),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                lineTouchData: LineTouchData(
                  touchTooltipData: LineTouchTooltipData(
                    fitInsideHorizontally: true,
                    fitInsideVertically: true,
                    getTooltipColor: (_) => KawaiiTheme.onAccent,
                    getTooltipItems: (tocados) => [
                      for (final t in tocados)
                        if (t.barIndex > 1 || (t.barIndex == 1 && t.x < n))
                          null
                        else
                          LineTooltipItem(
                            '${t.barIndex == 1 ? 'Pronóstico ' : ''}${_meses[int.parse(etiquetas[t.x.toInt()].substring(5)) - 1]} '
                            '${etiquetas[t.x.toInt()].substring(0, 4)}\n${_coma(t.y)} mil t',
                            const TextStyle(color: Colors.white, fontSize: 12),
                          ),
                    ],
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

  Widget _estacionalidad(List<double> prom) {
    return Bloque(
      titulo: 'El queso es estacional',
      bajada: 'Producción promedio de cada mes, 2015 a 2026 (miles de toneladas).',
      child: SizedBox(
        height: 220,
        child: BarChart(
          BarChartData(
            maxY: 32,
            alignment: BarChartAlignment.spaceBetween,
            barGroups: [
              for (var i = 0; i < 12; i++)
                BarChartGroupData(
                  x: i,
                  showingTooltipIndicators: const [0],
                  barRods: [
                    BarChartRodData(
                      toY: prom[i],
                      width: 18,
                      color: (i == 8 || i == 9) ? kRosa : kRosaClaro,
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                    ),
                  ],
                ),
            ],
            barTouchData: BarTouchData(
              enabled: false,
              touchTooltipData: BarTouchTooltipData(
                getTooltipColor: (_) => Colors.transparent,
                tooltipPadding: EdgeInsets.zero,
                tooltipMargin: 4,
                getTooltipItem: (_, _, rod, _) => BarTooltipItem(
                  rod.toY.round().toString(),
                  const TextStyle(fontSize: 12, color: KawaiiTheme.onAccent),
                ),
              ),
            ),
            gridData: const FlGridData(show: false),
            borderData: FlBorderData(show: false),
            titlesData: FlTitlesData(
              topTitles: const AxisTitles(),
              rightTitles: const AxisTitles(),
              leftTitles: const AxisTitles(),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 24,
                  getTitlesWidget: (v, meta) => SideTitleWidget(
                    meta: meta,
                    child: Text(_meses[v.toInt()], style: const TextStyle(fontSize: 11)),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
