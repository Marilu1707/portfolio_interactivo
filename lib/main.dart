import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import 'screens/home/home_screen.dart';
import 'screens/welcome_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/level1_game_screen.dart';
import 'screens/level2_eda_screen.dart';
import 'screens/level3_inventory_screen.dart';
import 'screens/level4_mlprediction_screen.dart';
import 'screens/level5_abtest_screen.dart';
import 'services/data_service.dart';
import 'data/recorrido.dart';
import 'screens/cursos/digitos_screen.dart';
import 'screens/cursos/mercado_screen.dart';
import 'screens/cursos/resenas_screen.dart';
import 'state/ab_result_state.dart';
import 'state/app_state.dart';
import 'state/orders_state.dart';
import 'state/player_state.dart';
import 'theme/kawaii_theme.dart';
import 'widgets/barra_recorrido.dart';
import 'widgets/raton_animado.dart';

/// Dirección con la que se abrió la página, antes de que la pantalla de carga la cambie.
String _rutaPedida = '/';

void main() {
  // Asegura que el motor de Flutter esté listo antes de usar canales nativos.
  WidgetsFlutterBinding.ensureInitialized();
  // Redirigimos los errores globales para imprimirlos en consola con stacktrace.
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    debugPrint('FLUTTER ERROR: ${details.exceptionAsString()}');
    if (details.stack != null) {
      debugPrint(details.stack.toString());
    }
  };
  if (kIsWeb) {
    // Usa rutas limpias sin hash cuando se ejecuta en navegador.
    setUrlStrategy(PathUrlStrategy());
    _rutaPedida = WidgetsBinding.instance.platformDispatcher.defaultRouteName;
  }
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final Future<_AppDependencies> _initFuture;

  @override
  void initState() {
    super.initState();
    // Pre-cargamos los servicios y estado global antes de construir la UI.
    _initFuture = _loadDependencies();
  }

  Future<_AppDependencies> _loadDependencies() async {
    // Configura el locale por defecto para formatos y fechas.
    Intl.defaultLocale = 'es_AR';
    final seed = await DataService.loadInventory();

    await RatonAnimado.precargar();

    // Espera la tipografía (hasta 3 s) para que los textos no se acomoden dos veces.
    for (final peso in const [FontWeight.w400, FontWeight.w600, FontWeight.w700, FontWeight.w800, FontWeight.w900]) {
      GoogleFonts.notoSans(fontWeight: peso);
    }
    await GoogleFonts.pendingFonts().timeout(const Duration(seconds: 3), onTimeout: () => const []).catchError((_) => const <void>[]);

    // Estados compartidos que se inyectarán con Provider.
    final appState = AppState()..initInventory(seed);
    final ordersState = OrdersState();
    await ordersState.load();
    final abState = ABResultState();
    await abState.load();
    final playerState = PlayerState();
    await playerState.load();

    return _AppDependencies(
      appState: appState,
      ordersState: ordersState,
      abState: abState,
      playerState: playerState,
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_AppDependencies>(
      future: _initFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          // Splash mínimo mientras se inicializa la aplicación.
          return const MaterialApp(
            debugShowCheckedModeBanner: false,
            home: Scaffold(
              backgroundColor: Color(0xFFFFF9E8),
              body: Center(child: CircularProgressIndicator()),
            ),
          );
        }

        if (snapshot.hasError) {
          // Mensaje de error amigable si falló la carga inicial.
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            home: Scaffold(
              backgroundColor: const Color(0xFFFFF6E5),
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    'Ups... ocurrió un error al iniciar.\n${snapshot.error}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.brown, fontSize: 16),
                  ),
                ),
              ),
            ),
          );
        }

        final deps = snapshot.data!;
        // Inyectamos los estados compartidos en el árbol de widgets.
        return MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: deps.appState),
            ChangeNotifierProvider.value(value: deps.ordersState),
            ChangeNotifierProvider.value(value: deps.abState),
            ChangeNotifierProvider.value(value: deps.playerState),
          ],
          child: const MariluApp(),
        );
      },
    );
  }
}

class _AppDependencies {
  final AppState appState;
  final OrdersState ordersState;
  final ABResultState abState;
  final PlayerState playerState;

  const _AppDependencies({
    required this.appState,
    required this.ordersState,
    required this.abState,
    required this.playerState,
  });
}

class MariluApp extends StatelessWidget {
  const MariluApp({super.key});

  @override
  Widget build(BuildContext context) {
    ErrorWidget.builder = (details) => Material(
          color: const Color(0xFFFFF9E8),
          child: Center(
            child: Text(
              'Ups... ${details.exception}',
              style: const TextStyle(color: Colors.brown),
              textAlign: TextAlign.center,
            ),
          ),
        );

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      locale: const Locale('es', 'AR'),
      supportedLocales: const [
        Locale('es', 'AR'),
        Locale('es'),
        Locale('en'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) {
        final media = MediaQuery.of(context);
        // Limita la escala de texto del sistema para preservar el diseño.
        return MediaQuery(
          data: media.copyWith(
            textScaler:
                media.textScaler.clamp(minScaleFactor: 0.9, maxScaleFactor: 1.15),
          ),
          child: child!,
        );
      },
      title: 'María Luján Massironi — Nido Mozzarella',
      // Evita el efecto glow de scroll en web/desktop.
      scrollBehavior: const _NoGlowScrollBehavior(),
      theme: KawaiiTheme.materialTheme(),
      // Un link directo a una parada abre esa parada; el resto entra por la bienvenida.
      initialRoute: kRecorrido.any((p) => p.ruta == _rutaPedida) ? _rutaPedida : '/welcome',
      onGenerateRoute: (settings) {
        Widget page;
        switch (settings.name) {
          case '/welcome':
            page = const WelcomeScreen();
            break;
          case '/':
            page = const HomeScreen();
            break;
          case '/level1':
            page = const Level1GameScreen();
            break;
          case '/level2':
            page = const Level2EdaScreen();
            break;
          case '/level3':
            page = const Level3InventoryScreen();
            break;
          case '/level4':
            page = const Level4MlPredictionScreen();
            break;
          case '/level5':
            page = const AbTestScreen();
            break;
          case '/dashboard':
            page = const DashboardScreen();
            break;
          case '/mercado':
            page = const MercadoScreen();
            break;
          case '/resenas':
            page = const ResenasScreen();
            break;
          case '/digitos':
            page = const DigitosScreen();
            break;
          default:
            page = const HomeScreen();
        }
        final ruta = settings.name;
        if (kRecorrido.any((p) => p.ruta == ruta)) {
          page = ConRecorrido(ruta: ruta!, child: page);
        }
        return PageRouteBuilder(
          settings: settings,
          transitionDuration: const Duration(milliseconds: 300),
          transitionsBuilder: (_, animation, __, child) => FadeTransition(
            opacity: CurvedAnimation(parent: animation, curve: Curves.easeInOut),
            child: child,
          ),
          pageBuilder: (_, __, ___) => page,
        );
      },
    );
  }
}

class _NoGlowScrollBehavior extends ScrollBehavior {
  const _NoGlowScrollBehavior();

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    // Devuelve el child directamente para eliminar la animación por defecto.
    return child;
  }
}
