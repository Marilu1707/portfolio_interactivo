import 'dart:math' as math;

const kPlanes = ['pizza', 'una picada', 'un sándwich', 'pasta', 'una hamburguesa'];
const kCompanias = ['para vos solo/a', 'en familia', 'con amigos'];
const kQuesos = ['Mozzarella', 'Cheddar', 'Provolone', 'Gouda', 'Brie', 'Parmesano'];

/// Regresión logística multiclase (softmax) que aprende con una respuesta por vez.
/// Las mismas cuentas están en el servidor: api/_modelo.mjs.
class ModeloQuesos {
  static const entradas = 1 + 5 + 3;
  int n;
  final List<List<double>> pesos;
  final List<List<int>> conteos;
  List<int> ultimos;
  final List<double> curva;

  ModeloQuesos._(this.n, this.pesos, this.conteos, this.ultimos, this.curva);

  factory ModeloQuesos.vacio() => ModeloQuesos._(
    0,
    [for (final _ in kQuesos) List.filled(entradas, 0.0)],
    [for (var i = 0; i < kPlanes.length * kCompanias.length; i++) List.filled(kQuesos.length, 0)],
    [],
    [],
  );

  factory ModeloQuesos.fromJson(Map<String, dynamic> j) => ModeloQuesos._(
    j['n'] as int,
    [
      for (final w in j['pesos'] as List) [for (final v in w as List) (v as num).toDouble()],
    ],
    [
      for (final c in j['conteos'] as List) [for (final v in c as List) (v as num).toInt()],
    ],
    [for (final v in j['ultimos'] as List) (v as num).toInt()],
    [for (final v in j['curva'] as List) (v as num).toDouble()],
  );

  /// Los tres puntajes que se suman para un queso: general, por el plan y por la compañía.
  List<double> partes(int plan, int compania, int queso) => [
    pesos[queso][0],
    pesos[queso][1 + plan],
    pesos[queso][1 + kPlanes.length + compania],
  ];

  double puntaje(int plan, int compania, int queso) => partes(plan, compania, queso).reduce((a, b) => a + b);

  List<double> probabilidades(int plan, int compania) {
    final z = [for (var q = 0; q < kQuesos.length; q++) puntaje(plan, compania, q)];
    final maximo = z.reduce(math.max);
    final e = [for (final v in z) math.exp(v - maximo)];
    final total = e.reduce((a, b) => a + b);
    return [for (final v in e) v / total];
  }

  List<int> conteo(int plan, int compania) => conteos[plan * kCompanias.length + compania];

  /// Aciertos de las últimas 50 apuestas, siempre hechas antes de ver la respuesta.
  double get aciertos => ultimos.isEmpty ? 0 : ultimos.reduce((a, b) => a + b) / ultimos.length;

  void aprender(int plan, int compania, int queso) {
    final p = probabilidades(plan, compania);
    final apuesta = p.indexOf(p.reduce(math.max));
    final paso = math.max(0.03, 0.35 / math.sqrt(1 + n / 25));
    for (var q = 0; q < kQuesos.length; q++) {
      final error = p[q] - (q == queso ? 1 : 0);
      for (final i in [0, 1 + plan, 1 + kPlanes.length + compania]) {
        pesos[q][i] -= paso * (error + 0.001 * pesos[q][i]);
      }
    }
    n++;
    conteo(plan, compania)[queso]++;
    ultimos = [...ultimos, apuesta == queso ? 1 : 0];
    if (ultimos.length > 50) ultimos = ultimos.sublist(ultimos.length - 50);
    if (n % 10 == 0) curva.add((aciertos * 1000).round() / 1000);
  }
}
