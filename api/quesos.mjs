// Lo que el ratoncito aprendió de todas las personas que visitan la página.
// Se guarda solo la situación y el queso elegido: nada que identifique a nadie.
import { get, put, BlobPreconditionFailedError } from '@vercel/blob';
import { aprender, respuestasValidas, vacio } from './_modelo.mjs';

const RUTA = `${process.env.VERCEL_ENV ?? 'local'}/modelo-quesos.json`;

async function leer() {
  const r = await get(RUTA, { access: 'private', useCache: false });
  if (!r || r.statusCode !== 200) return { modelo: vacio(), etag: null };
  return { modelo: await new Response(r.stream).json(), etag: r.blob.etag };
}

const responder = (cuerpo, estado = 200, cache = 'no-store') =>
  Response.json(cuerpo, { status: estado, headers: { 'Cache-Control': cache } });

export async function GET() {
  try {
    return responder((await leer()).modelo, 200, 'public, max-age=0, s-maxage=3');
  } catch (e) {
    console.error('leer', e);
    return responder({ error: 'sin_almacenamiento' }, 503);
  }
}

export async function POST(request) {
  if (request.headers.get('sec-fetch-site') !== 'same-origin') return responder({ error: 'origen' }, 403);
  let respuestas;
  try {
    respuestas = JSON.parse((await request.text()).slice(0, 1000)).respuestas;
  } catch {
    return responder({ error: 'formato' }, 400);
  }
  if (!respuestasValidas(respuestas)) return responder({ error: 'formato' }, 400);

  let ultimo;
  let ultimoEtag;
  for (let intento = 0; intento < 8; intento++) {
    try {
      const { modelo, etag } = await leer();
      ultimoEtag = etag;
      for (const [plan, compania, queso] of respuestas) aprender(modelo, plan, compania, queso);
      await put(RUTA, JSON.stringify(modelo), {
        access: 'private',
        addRandomSuffix: false,
        contentType: 'application/json',
        ...(etag ? { allowOverwrite: true, ifMatch: etag } : { allowOverwrite: false }),
      });
      return responder(modelo);
    } catch (e) {
      // Si otra persona guardó en el medio, vuelve a leer y prueba de nuevo.
      ultimo = e;
      if (!(e instanceof BlobPreconditionFailedError)) console.warn('reintento', e?.name, e?.message);
      await new Promise((r) => setTimeout(r, 80 + Math.random() * 250 * (intento + 1)));
    }
  }
  console.error('guardar', ultimo);
  const detalle = process.env.VERCEL_ENV === 'preview' ? { nombre: ultimo?.name, mensaje: ultimo?.message, etag: ultimoEtag } : {};
  return responder({ error: 'ocupado', ...detalle }, 503);
}
