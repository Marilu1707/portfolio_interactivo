import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../theme/kawaii_theme.dart';
import '../../utils/help_sheet.dart';
import '../../widgets/help_modal.dart';
import '../../widgets/kawaii_card.dart';
import '../../widgets/raton_animado.dart';

/// Colores de los gráficos de los cursos (los mismos de los notebooks).
const kRosa = Color(0xFFC2185B);
const kRosaClaro = Color(0xFFF8BBD0);
const kAzul = Color(0xFF1E88E5);

/// Estructura común de las pantallas que muestran proyectos de los cursos.
class PantallaCurso extends StatelessWidget {
  final String titulo;
  final String curso;
  final String pregunta;
  final HelpModal ayuda;
  final String urlEntrega;
  final List<Widget> children;

  const PantallaCurso({
    super.key,
    required this.titulo,
    required this.curso,
    required this.pregunta,
    required this.ayuda,
    required this.urlEntrega,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(titulo),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Ayuda',
            icon: const RatonAnimado(outfit: Outfit.detective, alto: 38, interactivo: false),
            onPressed: () => showHelpSheet(context, child: ayuda),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1000),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    curso,
                    style: const TextStyle(color: kRosa, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    pregunta,
                    style: const TextStyle(
                      fontSize: 24,
                      height: 1.25,
                      fontWeight: FontWeight.w900,
                      color: KawaiiTheme.onAccent,
                    ),
                  ),
                  const SizedBox(height: 16),
                  for (final c in children) ...[c, const SizedBox(height: 16)],
                  Align(
                    alignment: Alignment.centerLeft,
                    child: OutlinedButton.icon(
                      onPressed: () => launchUrl(Uri.parse(urlEntrega), mode: LaunchMode.externalApplication),
                      icon: const Icon(Icons.open_in_new_rounded, size: 18),
                      label: const Text('Ver la entrega completa'),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Tarjeta blanca con título y bajada.
class Bloque extends StatelessWidget {
  final String titulo;
  final String? bajada;
  final Widget child;
  const Bloque({super.key, required this.titulo, this.bajada, required this.child});

  @override
  Widget build(BuildContext context) {
    return KawaiiCard(
      backgroundColor: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            titulo,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: KawaiiTheme.onAccent),
          ),
          if (bajada != null) ...[
            const SizedBox(height: 4),
            Text(bajada!, style: const TextStyle(color: KawaiiTheme.textDark)),
          ],
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

/// Fila de números destacados: tres en escritorio, una debajo de otra en el celular.
class Destacados extends StatelessWidget {
  final List<(String, String)> items;
  const Destacados(this.items, {super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final columnas = c.maxWidth < 620 ? 1 : items.length;
        final ancho = (c.maxWidth - 12 * (columnas - 1)) / columnas;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final (numero, texto) in items)
              Container(
                width: ancho,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: KawaiiTheme.accent, borderRadius: BorderRadius.circular(18)),
                child: Row(
                  children: [
                    Text(
                      numero,
                      style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: KawaiiTheme.onAccent),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(texto, style: const TextStyle(color: KawaiiTheme.onAccent)),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Lista de conclusiones cortas.
class Conclusiones extends StatelessWidget {
  final List<(IconData, String, String)> items;
  const Conclusiones(this.items, {super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final (icono, titulo, texto) in items)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icono, color: kRosa, size: 22),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        titulo,
                        style: const TextStyle(fontWeight: FontWeight.w800, color: KawaiiTheme.onAccent),
                      ),
                      Text(texto),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
