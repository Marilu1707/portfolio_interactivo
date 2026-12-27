import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../ml/modelo_quesos.dart';

enum Conexion { cargando, compartido, soloLocal }

/// Lo que el ratoncito aprendió entre todas las visitas. Cada respuesta se aprende
/// en el momento y se manda al servidor sin ningún dato de quien contestó.
class RatonAprende extends ChangeNotifier {
  RatonAprende._();
  static final RatonAprende instance = RatonAprende._();

  ModeloQuesos modelo = ModeloQuesos.vacio();
  Conexion conexion = Conexion.cargando;
  final List<List<int>> _pendientes = [];
  Timer? _espera;
  bool _enviando = false;

  Uri get _url => Uri.base.resolve('/api/quesos');

  Future<void> cargar() async {
    try {
      final r = await http.get(_url).timeout(const Duration(seconds: 10));
      if (r.statusCode != 200) throw StateError('estado ${r.statusCode}');
      _recibir(r.body);
    } catch (_) {
      conexion = Conexion.soloLocal;
    }
    notifyListeners();
  }

  void _recibir(String cuerpo) {
    final nuevo = ModeloQuesos.fromJson(jsonDecode(cuerpo) as Map<String, dynamic>);
    for (final r in _pendientes) {
      nuevo.aprender(r[0], r[1], r[2]);
    }
    modelo = nuevo;
    conexion = Conexion.compartido;
  }

  void responder(int plan, int compania, int queso) {
    modelo.aprender(plan, compania, queso);
    _pendientes.add([plan, compania, queso]);
    notifyListeners();
    // Junta las respuestas seguidas en un solo envío.
    _espera?.cancel();
    _espera = Timer(const Duration(milliseconds: 2500), enviar);
  }

  Future<void> enviar() async {
    _espera?.cancel();
    if (_enviando || _pendientes.isEmpty) return;
    _enviando = true;
    final tanda = _pendientes.take(20).toList();
    try {
      final r = await http
          .post(_url, headers: {'Content-Type': 'application/json'}, body: jsonEncode({'respuestas': tanda}))
          .timeout(const Duration(seconds: 12));
      if (r.statusCode != 200) throw StateError('estado ${r.statusCode}');
      _pendientes.removeRange(0, tanda.length);
      _recibir(r.body);
    } catch (_) {
      // No se reintenta: si el envío llegó pero se perdió la respuesta, contaría doble.
      _pendientes.removeRange(0, tanda.length);
      conexion = Conexion.soloLocal;
    } finally {
      _enviando = false;
    }
    notifyListeners();
    if (_pendientes.isNotEmpty) unawaited(enviar());
  }
}
