import 'package:flutter/material.dart';

import '../theme/kawaii_theme.dart';

/// Botón redondeado para elegir opciones o hacer preguntas.
class Pastilla extends StatelessWidget {
  final String texto;
  final bool elegida;
  final VoidCallback onTap;
  const Pastilla(this.texto, {super.key, this.elegida = false, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: elegida,
      child: Material(
        color: elegida ? KawaiiTheme.accent : KawaiiTheme.bg,
        shape: const StadiumBorder(side: BorderSide(color: KawaiiTheme.border, width: 1.4)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
            child: Text(texto, style: const TextStyle(fontWeight: FontWeight.w700, color: KawaiiTheme.onAccent)),
          ),
        ),
      ),
    );
  }
}
