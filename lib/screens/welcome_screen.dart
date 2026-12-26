import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/player_state.dart';
import '../widgets/raton_animado.dart';

/// Pantalla de bienvenida: pide el nombre del jugador.
/// Si ya hay un nombre guardado, redirige directamente al home.
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  static const bg = Color(0xFFFFF9E8);
  static const onAccent = Color(0xFF5B4E2F);

  final _ctrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final player = context.read<PlayerState>();
      if (player.hasPlayer) {
        Navigator.pushReplacementNamed(context, '/');
      }
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _comenzar() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _loading = true);
    await context.read<PlayerState>().setName(_ctrl.text);
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const RatonAnimado(outfit: Outfit.mono, alto: 170),
                    const SizedBox(height: 16),
                    const Text(
                      '\u00a1Bienvenido/a a Nido Mozzarella!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 28, fontWeight: FontWeight.w900, color: onAccent, height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Atendé una quesería por un minuto y descubrí qué cuentan los datos de tu partida.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: onAccent, fontSize: 15),
                    ),
                    const SizedBox(height: 24),
                    TextFormField(
                      controller: _ctrl,
                      autofocus: true,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _comenzar(),
                      decoration: InputDecoration(
                        labelText: '\u00bfCon qu\u00e9 nombre quer\u00e9s jugar?',
                        hintText: 'Ej: Mozzarella Fan',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                      ),
                      validator: (v) {
                        final trimmed = (v ?? '').trim();
                        if (trimmed.length < 2) return 'Ingres\u00e1 al menos 2 caracteres';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: FilledButton(
                        onPressed: _loading ? null : _comenzar,
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFFFFD76B),
                          foregroundColor: onAccent,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        child: _loading
                            ? const SizedBox(
                                width: 22, height: 22,
                                child: CircularProgressIndicator(strokeWidth: 2.5, color: onAccent),
                              )
                            : const Text('Comenzar',
                                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: _loading ? null : () => Navigator.pushReplacementNamed(context, '/'),
                      style: TextButton.styleFrom(foregroundColor: onAccent),
                      child: const Text('Entrar sin dar mi nombre'),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Tu nombre y tus puntos se guardan solo en este navegador.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: onAccent, fontSize: 12.5),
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
}
