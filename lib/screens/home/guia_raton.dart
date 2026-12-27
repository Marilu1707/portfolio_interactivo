import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/recorrido.dart';
import '../../state/player_state.dart';
import '../../theme/kawaii_theme.dart';
import '../../widgets/pastilla.dart';
import '../../widgets/raton_animado.dart';

/// El ratoncito que recibe a la persona: contesta preguntas y se cambia de outfit.
class GuiaRaton extends StatefulWidget {
  final bool angosto;
  const GuiaRaton({super.key, required this.angosto});

  @override
  State<GuiaRaton> createState() => _GuiaRatonState();
}

class _GuiaRatonState extends State<GuiaRaton> {
  static const _respuestas = {
    '¿Qué es esto?':
        'Es el portfolio de Marilu disfrazado de quesería. En vez de contarte qué es Data Science, te lo hace jugar: '
        'atendés pedidos y después ves qué se puede descubrir con esos datos.',
    '¿Cómo funciona?':
        'Son 9 paradas. En las primeras 6 los datos los generás vos, y en la 4 aprendo de todas las personas que entran. '
        'Las últimas 3 usan datos reales: producción de queso, reseñas de clientes y números escritos a mano. Cada parada me regala un outfit.',
    '¿Qué datos guarda?':
        'Tu nombre (si me lo decís), tus puntos, los pedidos que atendiste, tus tiempos y las paradas que visitaste. '
        'Todo eso queda en este navegador. Lo único que se comparte es qué queso elegís cuando intento adivinarte, sin nombre ni nada que diga quién fuiste. '
        'Lo que escribas o dibujes para probar los otros modelos no se guarda.',
    '¿Quién es Marilu?':
        'María Luján Massironi estudia Ingeniería en Inteligencia Artificial y analiza datos con Python, SQL y Power BI. '
        'Más abajo están sus proyectos y su CV.',
  };

  Timer? _tecleo;
  String _texto = '';
  int _letras = 0;
  int _toques = 0;
  Outfit? _elegido;

  @override
  void initState() {
    super.initState();
    final nombre = context.read<PlayerState>().playerName;
    _texto =
        '¡Hola${nombre.isEmpty ? '' : ', $nombre'}! Soy el ratoncito de Nido Mozzarella. Preguntame lo que quieras o tocame.';
    _letras = _texto.length;
  }

  @override
  void dispose() {
    _tecleo?.cancel();
    super.dispose();
  }

  void _decir(String t) {
    _tecleo?.cancel();
    final directo = MediaQuery.of(context).disableAnimations;
    setState(() {
      _texto = t;
      _letras = directo ? t.length : 0;
    });
    if (directo) return;
    _tecleo = Timer.periodic(const Duration(milliseconds: 16), (timer) {
      if (_letras >= _texto.length) return timer.cancel();
      setState(() => _letras = (_letras + 2).clamp(0, _texto.length));
    });
  }

  void _tocar() {
    final visitadas = context.read<PlayerState>().visitadas;
    final ropero = [
      Outfit.mono,
      for (final p in kRecorrido)
        if (visitadas.contains(p.ruta)) p.outfit,
      if (visitadas.length >= kRecorrido.length) Outfit.corona,
    ];
    _toques++;
    if (ropero.length == 1) {
      const frases = [
        '¡Uy, cosquillas!',
        '¡Cuidado con mi quesito!',
        'Visitá una parada y te muestro mi primer outfit.',
      ];
      _decir(frases[(_toques - 1) % frases.length]);
      return;
    }
    setState(() => _elegido = ropero[_toques % ropero.length]);
    final p = kRecorrido.where((p) => p.outfit == _elegido).firstOrNull;
    _decir(
      _elegido == Outfit.corona
          ? '¡Corona! La ganaste por completar todo el recorrido.'
          : p == null
          ? 'Mi moño de siempre. ¿Me queda bien?'
          : 'Este outfit es de «${p.titulo}».',
    );
  }

  @override
  Widget build(BuildContext context) {
    final completo = context.watch<PlayerState>().visitadas.length >= kRecorrido.length;
    final raton = RatonAnimado(
      outfit: _elegido ?? (completo ? Outfit.corona : Outfit.mono),
      alto: widget.angosto ? 190 : 230,
      onTap: _tocar,
    );

    final globo = Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            liveRegion: true,
            label: _texto,
            child: ExcludeSemantics(
              // El texto completo reserva el lugar, así el globo no salta mientras escribe.
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: _texto.substring(0, _letras)),
                    TextSpan(
                      text: _texto.substring(_letras),
                      style: const TextStyle(color: Colors.transparent),
                    ),
                  ],
                ),
                style: const TextStyle(fontSize: 16, height: 1.4, color: KawaiiTheme.onAccent),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [for (final e in _respuestas.entries) Pastilla(e.key, onTap: () => _decir(e.value))],
          ),
        ],
      ),
    );

    return widget.angosto
        ? Column(children: [raton, const SizedBox(height: 8), globo])
        : Row(
            children: [
              raton,
              const SizedBox(width: 20),
              Expanded(child: globo),
            ],
          );
  }
}
