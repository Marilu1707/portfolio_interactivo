import '../widgets/raton_animado.dart';

/// Una parada del recorrido: qué se hace, de dónde salen los datos y qué outfit regala.
class ParadaRecorrido {
  final String ruta;
  final String titulo;
  final String queHaces;
  final String tecnica;
  final String datos;
  final Outfit outfit;
  const ParadaRecorrido(this.ruta, this.titulo, this.queHaces, this.tecnica, this.datos, this.outfit);
}

const kRecorrido = [
  ParadaRecorrido(
    '/level1',
    'Atendé la quesería',
    'Jugás un minuto: cada pedido que atendés se convierte en un dato.',
    'Recolección de datos',
    'Acá se generan: pedido, acierto y tiempo.',
    Outfit.chef,
  ),
  ParadaRecorrido(
    '/level3',
    'Cuidá el depósito',
    'Ves qué quesos quedan y reponés los que están por agotarse.',
    'Control de stock',
    'Stock de ejemplo, menos lo que serviste jugando.',
    Outfit.gorra,
  ),
  ParadaRecorrido(
    '/level2',
    'Mirá qué pidieron',
    'Descubrís cuál es el queso estrella en gráficos.',
    'Análisis exploratorio (EDA)',
    'Los pedidos de tus partidas.',
    Outfit.anteojos,
  ),
  ParadaRecorrido(
    '/level4',
    'Adiviná el futuro',
    'El ratoncito apuesta qué queso vas a elegir y aprende de tu respuesta.',
    'Machine Learning',
    'lo que eligió cada persona que entró, sin saber quién fue.',
    Outfit.mago,
  ),
  ParadaRecorrido(
    '/level5',
    'Hacé pelear dos ideas',
    'Comparás dos estrategias y ves si la diferencia es real o suerte.',
    'A/B testing',
    'Los números que escribas vos.',
    Outfit.antiparras,
  ),
  ParadaRecorrido(
    '/dashboard',
    'Tomá decisiones',
    'Todo junto en un tablero, como lo vería quien dirige el negocio.',
    'Dashboard ejecutivo',
    'El resumen de todas tus partidas.',
    Outfit.galera,
  ),
  ParadaRecorrido(
    '/mercado',
    'Salí al mercado real',
    'Cuánto queso produce la Argentina y cuánto viene en los próximos meses.',
    'Pronóstico con ML',
    'producción oficial del INDEC, 2015 a 2026.',
    Outfit.granjero,
  ),
  ParadaRecorrido(
    '/resenas',
    'Escuchá a los clientes',
    'Escribís una reseña y el modelo dice si es un elogio o una queja.',
    'Procesamiento de lenguaje (NLP)',
    '6.379 reseñas reales de restaurantes.',
    Outfit.auriculares,
  ),
  ParadaRecorrido(
    '/digitos',
    'Dibujá un número',
    'Lo dibujás con el dedo y una red neuronal intenta leerlo.',
    'Deep Learning',
    '60.000 dígitos escritos a mano (MNIST).',
    Outfit.boina,
  ),
];
