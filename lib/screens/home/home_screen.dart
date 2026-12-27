import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_portfolio/utils/download_cv.dart';
import 'package:flutter_portfolio/state/player_state.dart';
import 'package:provider/provider.dart';

import 'guia_raton.dart';
import 'recorrido_section.dart';

/// Home: el ratoncito explica la página, sigue el recorrido interactivo
/// y después el perfil de Marilu, sus proyectos y cursos.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  // Paleta kawaii
  static const bg = Color(0xFFFFF9E8);
  static const accent = Color(0xFFFFE79A);
  static const onAccent = Color(0xFF5B4E2F);
  static const card = Colors.white;

  // Links
  static const githubUrl = 'https://github.com/Marilu1707';
  static const linkedinUrl = 'https://www.linkedin.com/in/maria-lujan-massironi/';
  static const entregasUrl = 'https://github.com/Marilu1707/diplomatura-entregas';
  static const nidoDsUrl = 'https://github.com/Marilu1707/nido-mozzarella-data-science';

  static String _entrega(String carpeta) => '$entregasUrl/tree/master/$carpeta';

  /// Cursos terminados, con su certificado (en web/certificados) y la entrega final.
  static final List<_Curso> _cursos = [
    _Curso('SQL', '44 horas · diciembre de 2026', 'Certificado_SQL.pdf', _entrega('sql')),
    _Curso(
      'Metodologías Ágiles',
      '16 horas · diciembre de 2026',
      'Certificado_Metodologias_Agiles.pdf',
      _entrega('metodologias-agiles'),
    ),
    _Curso('Oratoria', '6 horas · noviembre de 2026', 'Certificado_Oratoria.pdf', 'https://canva.link/klc03cz9of7dmj3'),
  ];

  static Future<void> _open(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Widget _buildAboutSection(bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _HomeCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _H3('✨ Sobre mí'),
              SizedBox(height: 8),
              Text(
                'Estudiante de Ingeniería en Inteligencia Artificial (UP) con base en Negocios Digitales (UADE) y foco en Data Analytics. '
                'Construyo pipelines de análisis end-to-end en SQL y Python, diseño dashboards en Power BI y Tableau, '
                'y desarrollo aplicaciones de datos full-stack desplegadas en producción. Inglés C1.',
              ),
              SizedBox(height: 12),
              _Dot('Análisis de datos (SQL, Python, Pandas, EDA)'),
              _Dot('BI y visualización (Power BI, Tableau, dashboards ejecutivos)'),
              _Dot('Desarrollo (Django, Flutter, REST APIs, Git)'),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _buildResponsiveCardsRow(
          isMobile: isMobile,
          cards: const [
            _HomeCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _H3('🛠️ Skills'),
                  SizedBox(height: 8),
                  _Chips([
                    '🗄️ SQL (CTEs, Window Functions)',
                    '🐍 Python (Pandas, Scikit-learn)',
                    '📊 Power BI (DAX, Power Query)',
                    '📈 Tableau',
                    '🧪 A/B Testing (Z-test)',
                    '🤖 ML (Regresión Logística, SGD)',
                    '📉 EDA & Estadística Descriptiva',
                    '🎨 Django',
                    '📱 Flutter',
                    '🔗 Git/GitHub',
                    '🤖 IA Generativa',
                    '📋 Excel Avanzado',
                    'Looker Studio + GA4',
                    'MySQL (vistas, SP, triggers)',
                    'XGBoost, LightGBM y SHAP',
                    'Validación cruzada temporal',
                    'NLP (spaCy, TF-IDF, transformers)',
                    'Deep Learning (Keras)',
                    'Prompt Engineering',
                    'Linux y bash',
                    'Lenguaje C',
                    'Scrum',
                  ]),
                ],
              ),
            ),
            _HomeCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _H3('🎓 Educación'),
                  SizedBox(height: 8),
                  _Chips([
                    '🎓 UP — Ing. en Inteligencia Artificial (inicio 08/2026)',
                    '🎓 UADE — Lic. en Negocios Digitales (20 materias)',
                    '📊 Diplomatura Data Science — Coderhouse (en curso)',
                    '🐍 Python Avanzado — Educación IT (2024)',
                    '🎨 Desarrollo Web Django — Educación IT (2024)',
                    '🔗 Git Colaborativo — Educación IT (2024)',
                    '🗄️ Bases de Datos y SQL — Educación IT (2023)',
                  ]),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildResponsiveCardsRow({required bool isMobile, required List<Widget> cards}) {
    if (isMobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < cards.length; i++) ...[cards[i], if (i != cards.length - 1) const SizedBox(height: 16)],
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < cards.length; i++) ...[
          Expanded(child: cards[i]),
          if (i != cards.length - 1) const SizedBox(width: 16),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final player = context.watch<PlayerState>();
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: player.hasPlayer
            ? Text(
                'Hola, ${player.playerName}',
                style: const TextStyle(fontWeight: FontWeight.w700, color: onAccent, fontSize: 18),
              )
            : const Text('María Luján Massironi — Data Science'),
        actions: [
          if (player.hasPlayer)
            IconButton(
              tooltip: 'Cambiar jugador',
              icon: const Icon(Icons.person_outline_rounded, color: onAccent),
              onPressed: () async {
                await context.read<PlayerState>().logout();
                if (!context.mounted) return;
                Navigator.pushReplacementNamed(context, '/welcome');
              },
            ),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, cons) {
            final isMobile = cons.maxWidth < 720;
            return Align(
              alignment: Alignment.topCenter,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1100),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildHeroSection(context, isMobile),
                        const SizedBox(height: 28),
                        const RecorridoSection(),
                        const SizedBox(height: 28),
                        const SizedBox(
                          width: double.infinity,
                          child: _HomeCard(child: LoQueSeDeVos()),
                        ),
                        const SizedBox(height: 28),

                        // La persona detrás del ratoncito
                        _buildAboutSection(isMobile),
                        const SizedBox(height: 24),

                        const _H3('Proyectos'),
                        const SizedBox(height: 10),
                        Grilla(
                          anchoMinimo: 240,
                          children: [
                            _LevelCard(
                              icon: Icons.insights_rounded,
                              title: 'Nido Mozzarella · ML',
                              subtitle: 'Pronóstico de producción de quesos: ensamble con 17% menos error que la base',
                              onTap: () => _open(nidoDsUrl),
                            ),
                            _LevelCard(
                              icon: Icons.reviews_rounded,
                              title: 'Nido Mozzarella · NLP',
                              subtitle: 'Clasificador de reseñas que detecta el 81% de las críticas',
                              onTap: () => _open(_entrega('data-science-iii')),
                            ),
                            _LevelCard(
                              icon: Icons.storage_rounded,
                              title: 'Feria del Automóvil · SQL',
                              subtitle: 'Base MySQL en estrella con vistas, funciones, SP y triggers',
                              onTap: () => _open(_entrega('sql')),
                            ),
                            _LevelCard(
                              icon: Icons.dashboard_customize_rounded,
                              title: 'Feria del Automóvil · BI',
                              subtitle: 'Dashboards en Power BI, Tableau y Looker Studio',
                              onTap: () => _open(_entrega('data-analytics')),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),

                        const _H3('Cursos con certificado · Coderhouse'),
                        const SizedBox(height: 4),
                        const Text('Tocá un curso para abrir su certificado.'),
                        const SizedBox(height: 10),
                        Grilla(
                          anchoMinimo: 260,
                          children: [for (final c in _cursos) _CursoCard(curso: c, abrir: _open)],
                        ),
                        const SizedBox(height: 24),

                        // Materias de la facultad
                        _buildFacultadSection(isMobile),
                        const SizedBox(height: 24),

                        // Contacto
                        _HomeCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const _H3('Contacto'),
                              const SizedBox(height: 12),
                              Wrap(
                                spacing: 12,
                                runSpacing: 12,
                                children: [
                                  _contactBtn(Icons.business_rounded, 'LinkedIn', () => _open(linkedinUrl)),
                                  _contactBtn(Icons.code_rounded, 'GitHub', () => _open(githubUrl)),
                                  _contactBtn(Icons.picture_as_pdf_rounded, 'Descargar CV', () => _abrirCV(context)),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        // Footer
                        Container(
                          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFE7A6),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          alignment: Alignment.center,
                          child: const Text(
                            '© 2026 María Luján Massironi — Data Analytics & AI',
                            style: TextStyle(color: onAccent, fontSize: 13),
                          ),
                        ),
                        const SizedBox(height: 8),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // ---------- Secciones helpers ----------

  Widget _buildFacultadSection(bool isMobile) {
    return _buildResponsiveCardsRow(
      isMobile: isMobile,
      cards: const [
        _HomeCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _H3('UP · Ingeniería en Inteligencia Artificial'),
              SizedBox(height: 8),
              _Materia(
                'Sistemas Digitales I',
                'Sistemas de numeración, complemento a 2, IEEE 754, álgebra de Boole, Karnaugh, decodificadores y multiplexores',
              ),
              _Materia(
                'Computación Aplicada',
                'GNU/Linux, shell y bash, jerarquía de directorios, permisos, usuarios, procesos y redes',
              ),
            ],
          ),
        ),
        _HomeCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _H3('También en la facu'),
              SizedBox(height: 8),
              _Materia(
                'Estructura y Algoritmos',
                'Programación en C: listas simplemente enlazadas, memoria dinámica, funciones con parámetros, inserción y eliminación de nodos',
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHeroSection(BuildContext context, bool isMobile) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(color: accent, borderRadius: BorderRadius.circular(24)),
      padding: EdgeInsets.all(isMobile ? 18 : 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Hola, soy María Luján Massironi',
            style: TextStyle(fontSize: isMobile ? 30 : 40, height: 1.15, fontWeight: FontWeight.w900, color: onAccent),
          ),
          const SizedBox(height: 8),
          const Text('Data Analytics · IA · Desarrollo Full-Stack', style: TextStyle(fontSize: 18, color: onAccent)),
          const SizedBox(height: 16),
          GuiaRaton(angosto: isMobile),
          const SizedBox(height: 18),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              FilledButton.icon(
                onPressed: () => Navigator.pushNamed(context, '/level1'),
                style: FilledButton.styleFrom(
                  backgroundColor: onAccent,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                icon: const Icon(Icons.play_arrow_rounded),
                label: const Text('Jugar un minuto', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
              ),
              _contactBtn(Icons.picture_as_pdf_rounded, 'Descargar CV', () => _abrirCV(context)),
            ],
          ),
        ],
      ),
    );
  }

  static Future<void> _abrirCV(BuildContext context) async {
    final ok = await descargarCV();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(ok ? 'Abriendo CV…' : 'No se logró abrir el CV.'), behavior: SnackBarBehavior.floating),
    );
  }

  // Botón de contacto
  static Widget _contactBtn(IconData icon, String label, VoidCallback onTap) {
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        foregroundColor: onAccent,
        side: const BorderSide(color: onAccent),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}

// ---------- Widgets base ----------

class _Curso {
  final String nombre;
  final String detalle;
  final String certificado;
  final String entrega;
  const _Curso(this.nombre, this.detalle, this.certificado, this.entrega);
}

class _Materia extends StatelessWidget {
  final String nombre;
  final String temas;
  const _Materia(this.nombre, this.temas);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            nombre,
            style: const TextStyle(fontWeight: FontWeight.w800, color: HomeScreen.onAccent),
          ),
          const SizedBox(height: 2),
          Text(temas),
        ],
      ),
    );
  }
}

class _HomeCard extends StatelessWidget {
  final Widget child;
  const _HomeCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: HomeScreen.card,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8, offset: const Offset(0, 4))],
      ),
      padding: const EdgeInsets.all(16),
      child: child,
    );
  }
}

/// Cursos terminados: al tocar la tarjeta se abre el certificado.
class _CursoCard extends StatelessWidget {
  final _Curso curso;
  final ValueChanged<String> abrir;
  const _CursoCard({required this.curso, required this.abrir});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: Color(0xFFEFE3CC), width: 1.2),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => abrir(Uri.base.resolve('/certificados/${curso.certificado}').toString()),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.workspace_premium_rounded, color: Color(0xFFC2185B), size: 30),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      curso.nombre,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: HomeScreen.onAccent),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(curso.detalle),
              const SizedBox(height: 8),
              const Text(
                'Ver certificado',
                style: TextStyle(fontWeight: FontWeight.w800, color: Color(0xFFC2185B)),
              ),
              TextButton(
                onPressed: () => abrir(curso.entrega),
                style: TextButton.styleFrom(foregroundColor: HomeScreen.onAccent, padding: EdgeInsets.zero),
                child: const Text('Ver mi entrega'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _H3 extends StatelessWidget {
  final String text;
  const _H3(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: HomeScreen.onAccent),
    );
  }
}

/// Pills multilínea
class _Chips extends StatelessWidget {
  final List<String> items;
  const _Chips(this.items);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, cons) {
        final maxPillWidth = cons.maxWidth < 600 ? cons.maxWidth * 0.9 : 320.0;
        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: items
              .map(
                (text) => ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxPillWidth),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: Colors.brown.shade200.withValues(alpha: 0.5)),
                    ),
                    child: Text(text, softWrap: true, style: const TextStyle(height: 1.2)),
                  ),
                ),
              )
              .toList(),
        );
      },
    );
  }
}

class _Dot extends StatelessWidget {
  final String text;
  const _Dot(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('•  '),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}

/// Tarjeta clickeable para sección/flujo.
/// Se usa para los proyectos.
class _LevelCard extends StatelessWidget {
  final Widget leading;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _LevelCard._({required this.leading, required this.title, required this.subtitle, required this.onTap});

  factory _LevelCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return _LevelCard._(
      leading: Icon(icon, size: 30, color: HomeScreen.onAccent),
      title: title,
      subtitle: subtitle,
      onTap: onTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: Colors.white,
            border: Border.all(color: Theme.of(context).dividerColor.withValues(alpha: 0.4)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              leading,
              const SizedBox(height: 8),
              Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.w900, color: HomeScreen.onAccent),
              ),
              Text(subtitle),
            ],
          ),
        ),
      ),
    );
  }
}
