import { obtenerGrupoConexiones } from '../configuracion/baseDeDatos.js';

const tabla = 'corebyte_dolibar.corebyte_product_reviews';
export const resenasPorPagina = 10;

export async function resumenesResenas(ids) {
  const resumenes = new Map(ids.map(id => [id, {
    rating: 0, reviewsCount: 0, distribution: [0, 0, 0, 0, 0],
  }]));
  if (!ids.length) return resumenes;
  const [rows] = await obtenerGrupoConexiones().query(
    `SELECT product_id, rating, COUNT(*) AS count FROM ${tabla}
     WHERE product_id IN (?) GROUP BY product_id, rating`,
    [ids],
  );
  for (const { product_id, rating: calificacion, count: conteo } of rows) {
    const resumen = resumenes.get(String(product_id));
    resumen.distribution[calificacion - 1] = Number(conteo);
    resumen.reviewsCount += Number(conteo);
    resumen.rating += calificacion * Number(conteo);
  }
  for (const resumen of resumenes.values()) {
    if (resumen.reviewsCount) resumen.rating /= resumen.reviewsCount;
  }
  return resumenes;
}

export async function listarResenas(id, desplazamiento) {
  const [reviews] = await obtenerGrupoConexiones().execute(
    `SELECT COALESCE(u.nick, SUBSTRING_INDEX(u.name, ' ', 1)) AS author,
            r.rating, r.comment, r.updated_at AS updatedAt
     FROM ${tabla} r JOIN users u ON u.id = r.user_id
     WHERE r.product_id = ? AND r.comment <> ''
     ORDER BY r.updated_at DESC, r.user_id DESC LIMIT ? OFFSET ?`,
    [id, resenasPorPagina + 1, desplazamiento],
  );
  return {
    reviews: reviews.slice(0, resenasPorPagina),
    nextOffset: reviews.length > resenasPorPagina ? desplazamiento + resenasPorPagina : null,
  };
}

export async function obtenerResenaPropia(id, idUsuario) {
  const [rows] = await obtenerGrupoConexiones().execute(
    `SELECT rating, title, comment FROM ${tabla} WHERE product_id = ? AND user_id = ?`,
    [id, idUsuario],
  );
  return rows[0] ?? null;
}

export async function guardarResena(id, idUsuario, calificacion, titulo, comentario) {
  await obtenerGrupoConexiones().execute(
    `INSERT INTO ${tabla} (product_id, user_id, rating, title, comment)
     VALUES (?, ?, ?, COALESCE(?, ''), ?) ON DUPLICATE KEY UPDATE rating = ?, title = COALESCE(?, title), comment = ?`,
    [id, idUsuario, calificacion, titulo, comentario, calificacion, titulo, comentario],
  );
}
