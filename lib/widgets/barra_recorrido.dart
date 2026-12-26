import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/recorrido.dart';
import '../state/player_state.dart';
import '../theme/kawaii_theme.dart';
import 'raton_animado.dart';

/// Envuelve una pantalla del recorrido: anota la visita y muestra abajo
/// en qué parada estás, de dónde salen los datos y cómo seguir.
class ConRecorrido extends StatefulWidget {
  final String ruta;
  final Widget child;
  const ConRecorrido({super.key, required this.ruta, required this.child});

  @override
  State<ConRecorrido> createState() => _ConRecorridoState();
}

class _ConRecorridoState extends State<ConRecorrido> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<PlayerState>().visitar(widget.ruta);
    });
  }

  @override
  Widget build(BuildContext context) {
    final i = kRecorrido.indexWhere((p) => p.ruta == widget.ruta);
    final parada = kRecorrido[i];
    final ultima = i == kRecorrido.length - 1;
    return Column(
      children: [
        Expanded(
          child: MediaQuery.removePadding(context: context, removeBottom: true, child: widget.child),
        ),
        Material(
          color: KawaiiTheme.accent,
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 6),
              child: Row(
                children: [
                  RatonAnimado(outfit: parada.outfit, alto: 48),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${i + 1}/${kRecorrido.length} · ${parada.tecnica}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: KawaiiTheme.onAccent,
                          ),
                        ),
                        Text(
                          'Datos: ${parada.datos}',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12, height: 1.2, color: KawaiiTheme.onAccent),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  TextButton.icon(
                    onPressed: () => ultima
                        ? Navigator.of(context).popUntil((r) => r.isFirst)
                        : Navigator.of(context).pushReplacementNamed(kRecorrido[i + 1].ruta),
                    style: TextButton.styleFrom(
                      foregroundColor: KawaiiTheme.onAccent,
                      textStyle: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    iconAlignment: IconAlignment.end,
                    icon: Icon(ultima ? Icons.home_rounded : Icons.arrow_forward_rounded, size: 18),
                    label: Text(ultima ? 'Inicio' : 'Seguir'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
