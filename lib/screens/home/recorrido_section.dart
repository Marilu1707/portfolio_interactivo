import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/recorrido.dart';
import '../../state/player_state.dart';
import '../../theme/kawaii_theme.dart';
import '../../utils/recargar.dart';
import '../../widgets/raton_animado.dart';

/// Filas de tarjetas del mismo ancho y alto.
class Grilla extends StatelessWidget {
  final double anchoMinimo;
  final List<Widget> children;
  const Grilla({super.key, this.anchoMinimo = 300, required this.children});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final n = ((c.maxWidth + 14) / (anchoMinimo + 14)).floor().clamp(1, 4);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < children.length; i += n) ...[
              if (i > 0) const SizedBox(height: 14),
              if (n == 1)
                children[i]
              else
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var j = i; j < i + n; j++) ...[
                        if (j > i) const SizedBox(width: 14),
                        Expanded(child: j < children.length ? children[j] : const SizedBox()),
                      ],
                    ],
                  ),
                ),
            ],
          ],
        );
      },
    );
  }
}

/// Las nueve paradas, con el progreso y un quesito por cada una visitada.
class RecorridoSection extends StatelessWidget {
  const RecorridoSection({super.key});

  @override
  Widget build(BuildContext context) {
    final visitadas = context.watch<PlayerState>().visitadas;
    final total = kRecorrido.length;
    final siguiente = kRecorrido.where((p) => !visitadas.contains(p.ruta)).firstOrNull;
    Widget subtitulo(String t, String b) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            t,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: KawaiiTheme.onAccent),
          ),
          Text(b),
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          visitadas.isEmpty
              ? 'El recorrido'
              : siguiente == null
              ? '¡Recorrido completo!'
              : 'El recorrido: ${visitadas.length} de $total quesitos',
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: KawaiiTheme.onAccent),
        ),
        const SizedBox(height: 8),
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: visitadas.length / total),
          duration: const Duration(milliseconds: 700),
          curve: Curves.easeOutCubic,
          builder: (_, v, _) => ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: v,
              minHeight: 12,
              color: const Color(0xFFFFC93C),
              backgroundColor: Colors.white,
            ),
          ),
        ),
        const SizedBox(height: 18),
        subtitulo('Con tus propios datos', 'Empezá por la quesería: lo que hagas ahí alimenta a las otras.'),
        Grilla(
          children: [
            for (var i = 0; i < 6; i++)
              _TarjetaParada(i, visitada: visitadas.contains(kRecorrido[i].ruta), sigue: kRecorrido[i] == siguiente),
          ],
        ),
        const SizedBox(height: 22),
        subtitulo('Con datos del mundo real', 'Lo que Marilu investigó en la diplomatura, para probarlo en vivo.'),
        Grilla(
          children: [
            for (var i = 6; i < total; i++)
              _TarjetaParada(i, visitada: visitadas.contains(kRecorrido[i].ruta), sigue: kRecorrido[i] == siguiente),
          ],
        ),
      ],
    );
  }
}

class _TarjetaParada extends StatelessWidget {
  final int i;
  final bool visitada;
  final bool sigue;
  const _TarjetaParada(this.i, {required this.visitada, required this.sigue});

  @override
  Widget build(BuildContext context) {
    final p = kRecorrido[i];
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: sigue ? const Color(0xFFE0528A) : const Color(0xFFEFE3CC), width: sigue ? 2.5 : 1.2),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.pushNamed(context, p.ruta),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 16, 14, 14),
          child: Row(
            children: [
              RatonAnimado(outfit: p.outfit, alto: 84, siempreVivo: sigue, interactivo: false),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${i + 1}. ${p.titulo}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 15.5,
                              height: 1.2,
                              color: KawaiiTheme.onAccent,
                            ),
                          ),
                        ),
                        if (visitada)
                          const Tooltip(
                            message: 'Ya la visitaste',
                            child: Text('🧀', style: TextStyle(fontSize: 18)),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(p.queHaces, style: const TextStyle(fontSize: 13.5, height: 1.3)),
                    const SizedBox(height: 6),
                    Text(
                      p.tecnica,
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFFC2185B)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Muestra, sin vueltas, todo lo que la página guardó de la persona.
class LoQueSeDeVos extends StatelessWidget {
  const LoQueSeDeVos({super.key});

  Future<void> _borrar(BuildContext context) async {
    final si = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('¿Borrar tus datos?'),
        content: const Text(
          'Se borran tu nombre, tus puntos y tu recorrido de este navegador. No se puede deshacer. '
          'Los quesos de la parada 4 quedan: no guardamos cuáles son tuyos.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Borrar')),
        ],
      ),
    );
    if (si != true) return;
    await (await SharedPreferences.getInstance()).clear();
    recargarPagina();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<PlayerState>();
    final datos = [
      ('Tu nombre', p.hasPlayer ? p.playerName : 'No me lo dijiste'),
      ('Pedidos que atendiste', '${p.totalOrders}'),
      ('Tu queso más servido', p.topCheese ?? 'Todavía no jugaste'),
      (
        'Tu tiempo por pedido',
        p.avgResponseMs > 0
            ? '${(p.avgResponseMs / 1000).toStringAsFixed(1).replaceAll('.', ',')} s'
            : 'Todavía no jugaste',
      ),
      ('Paradas visitadas', '${p.visitadas.length} de ${kRecorrido.length}'),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Lo que la página sabe de vos',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: KawaiiTheme.onAccent),
        ),
        const SizedBox(height: 4),
        const Text(
          'Se guarda solo en este navegador. Los quesos que elegís en la parada 4 se suman aparte, sin tu nombre.',
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 28,
          runSpacing: 14,
          children: [
            for (final (nombre, valor) in datos)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    valor,
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: KawaiiTheme.onAccent),
                  ),
                  Text(nombre, style: const TextStyle(fontSize: 12.5)),
                ],
              ),
          ],
        ),
        const SizedBox(height: 8),
        TextButton.icon(
          onPressed: () => _borrar(context),
          style: TextButton.styleFrom(foregroundColor: KawaiiTheme.onAccent, padding: EdgeInsets.zero),
          icon: const Icon(Icons.delete_outline_rounded, size: 18),
          label: const Text('Borrar mis datos'),
        ),
      ],
    );
  }
}
