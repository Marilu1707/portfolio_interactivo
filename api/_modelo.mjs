// Regresión logística multiclase (softmax) que aprende con una respuesta por vez.
// Las mismas cuentas están en lib/ml/modelo_quesos.dart.
export const PLANES = 5; // pizza, picada, sándwich, pasta, hamburguesa
export const COMPANIAS = 3; // solo, en familia, con amigos
export const QUESOS = 6; // mozzarella, cheddar, provolone, gouda, brie, parmesano
export const ENTRADAS = 1 + PLANES + COMPANIAS;
const POR_PUNTO = 10; // cada cuántas respuestas se agrega un punto a la curva

export function vacio() {
  return {
    n: 0,
    pesos: Array.from({ length: QUESOS }, () => Array(ENTRADAS).fill(0)),
    conteos: Array.from({ length: PLANES * COMPANIAS }, () => Array(QUESOS).fill(0)),
    ultimos: [],
    curva: [],
  };
}

export function probabilidades(m, plan, compania) {
  const z = m.pesos.map((w) => w[0] + w[1 + plan] + w[1 + PLANES + compania]);
  const max = Math.max(...z);
  const e = z.map((v) => Math.exp(v - max));
  const total = e.reduce((a, b) => a + b, 0);
  return e.map((v) => v / total);
}

export function aprender(m, plan, compania, queso) {
  const p = probabilidades(m, plan, compania); // primero apuesta, después mira la respuesta
  const acierto = p.indexOf(Math.max(...p)) === queso ? 1 : 0;
  const paso = Math.max(0.03, 0.35 / Math.sqrt(1 + m.n / 25));
  for (let q = 0; q < QUESOS; q++) {
    const error = p[q] - (q === queso ? 1 : 0);
    for (const i of [0, 1 + plan, 1 + PLANES + compania]) m.pesos[q][i] -= paso * (error + 0.001 * m.pesos[q][i]);
  }
  m.n++;
  m.conteos[plan * COMPANIAS + compania][queso]++;
  m.ultimos = [...m.ultimos, acierto].slice(-50);
  if (m.n % POR_PUNTO === 0) {
    m.curva.push(Math.round((m.ultimos.reduce((a, b) => a + b, 0) / m.ultimos.length) * 1000) / 1000);
    if (m.curva.length > 300) m.curva = m.curva.slice(-300);
  }
}

export function respuestasValidas(r) {
  const entero = (v, tope) => Number.isInteger(v) && v >= 0 && v < tope;
  return (
    Array.isArray(r) &&
    r.length > 0 &&
    r.length <= 20 &&
    r.every((x) => Array.isArray(x) && x.length === 3 && entero(x[0], PLANES) && entero(x[1], COMPANIAS) && entero(x[2], QUESOS))
  );
}
