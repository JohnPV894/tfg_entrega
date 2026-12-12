import { spawn } from 'node:child_process';
import { fileURLToPath } from 'node:url';
import sharp from 'sharp';

const rutaPuente = fileURLToPath(new URL('../../scripts/enviar-correo-cuenta.php', import.meta.url));
const rutaLogo = fileURLToPath(new URL('../../../frontend/public/images/bituno-logo.png', import.meta.url));

function escaparContenidoHtml(valor) {
  return valor
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;')
    .replace(/'/g, '&#039;');
}

function obtenerSitioPublico() {
  const sitio = new URL(process.env.COREBYTE_PUBLIC_URL || 'http://localhost:5173');
  if (!['http:', 'https:'].includes(sitio.protocol)) {
    throw new Error('COREBYTE_PUBLIC_URL debe usar HTTP o HTTPS.');
  }
  sitio.search = '';
  sitio.hash = '';
  sitio.pathname = sitio.pathname.replace(/\/?$/, '/');
  return sitio;
}

async function generarPlantillaCorreo({ asunto, resumen, titulo, mensaje, accion, enlace, detalle = '' }) {
  const enlaceSeguro = escaparContenidoHtml(enlace);
  const logo = await sharp(rutaLogo).resize(360, 120).png().toBuffer();
  return `<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>${asunto}</title>
</head>
<body style="margin:0; padding:0; background-color:#f4f7f6; color:#08151e; font-family:Arial,sans-serif;">
  <div style="display:none; max-height:0; overflow:hidden; mso-hide:all;">${resumen}</div>
  <table role="presentation" width="100%" cellspacing="0" cellpadding="0" style="background-color:#f4f7f6;">
    <tr>
      <td align="center" style="padding:24px 12px;">
        <table role="presentation" width="100%" cellspacing="0" cellpadding="0" style="max-width:560px; background-color:#ffffff; border:1px solid #d7e2df; border-radius:10px;">
          <tr>
            <td aria-hidden="true" height="8" style="background-color:#08151e; border-bottom:4px solid #fdb44b; font-size:0; line-height:0;">&nbsp;</td>
          </tr>
          <tr>
            <td bgcolor="#ffffff" style="padding:28px 24px; background-color:#ffffff; font-size:16px; line-height:1.55;">
              <img src="data:image/png;base64,${logo.toString('base64')}" alt="BitUno" width="180" height="60" style="display:block; margin:0 0 20px; border:0; color:#08151e; font-size:26px; font-weight:bold;">
              <h1 style="margin:0 0 12px; font-size:24px; line-height:1.25;">${titulo}</h1>
              <p style="margin:0 0 22px; color:#4b5c5b;">${mensaje}</p>
              <table role="presentation" cellspacing="0" cellpadding="0">
                <tr>
                  <td bgcolor="#006f63" style="border-radius:6px; mso-padding-alt:12px 20px;">
                    <a href="${enlaceSeguro}" style="display:inline-block; padding:12px 20px; color:#ffffff; font-weight:bold; text-decoration:none;">${accion}</a>
                  </td>
                </tr>
              </table>
              ${detalle}
            </td>
          </tr>
          <tr>
            <td style="padding:16px 24px; border-top:1px solid #d7e2df; background-color:#e8f4f0; color:#4b5c5b; font-size:13px;">BitUno · Tienda de informática y componentes</td>
          </tr>
        </table>
      </td>
    </tr>
  </table>
</body>
</html>`;
}


export function enviarCorreoCuenta(to, asunto, cuerpoSolicitud, isHtml = true) {
  if (!process.env.DOLIBARR_ROOT) {
    return Promise.reject(new Error('DOLIBARR_ROOT is not configured'));
  }
  return new Promise((resolve, reject) => {
    const procesoHijo = spawn(process.env.PHP_EXECUTABLE || 'php', [rutaPuente], {
      stdio: ['pipe', 'ignore', 'pipe'],
      windowsHide: true,
      timeout: 20000,
    });
    let stderr = '';
    procesoHijo.stderr?.on('data', (chunk) => {
      stderr += chunk;
    });
    procesoHijo.once('error', (err) => reject(new Error('Could not start the mail transport: ' + err.message)));
    procesoHijo.once('close', (code) => {
      if (code === 0) resolve();
      else {
        const detalle = stderr ? ': ' + stderr.trim() : '';
        reject(new Error('Dolibarr mail transport failed (' + code + ')' + detalle));
      }
    });
    procesoHijo.stdin.once('error', () => reject(new Error('Could not pass the message to the mail transport')));
    procesoHijo.stdin.end(JSON.stringify({ to, subject: asunto, body: cuerpoSolicitud, isHtml }));
  });
}

export async function enviarBienvenida(usuario) {
  const asunto = '¡Te damos la bienvenida a BitUno!';
  const html = await generarPlantillaCorreo({
    asunto,
    resumen: 'Tu cuenta de BitUno ya está lista.',
    titulo: `¡Hola, ${escaparContenidoHtml(usuario.name)}!`,
    mensaje: 'Tu cuenta de BitUno ya está lista. Explora el catálogo, guarda tus productos favoritos y consulta tus pedidos desde tu perfil.',
    accion: 'Explorar el catálogo',
    enlace: new URL('catalogo', obtenerSitioPublico()).href,
  });
  return enviarCorreoCuenta(usuario.email, asunto, html);
}

export function enlaceRestablecimiento(token) {
  const enlace = new URL('acceso', obtenerSitioPublico());
  enlace.hash = new URLSearchParams({ token }).toString();
  return enlace.href;
}

export async function enviarRestablecimiento(correo, enlace) {
  const asunto = 'Restablece tu contraseña de BitUno';
  const enlaceSeguro = escaparContenidoHtml(enlace);
  const html = await generarPlantillaCorreo({
    asunto,
    resumen: 'Usa este enlace de un solo uso para cambiar tu contraseña.',
    titulo: 'Restablece tu contraseña',
    mensaje: 'Recibimos una solicitud para cambiar la contraseña de tu cuenta de BitUno.',
    accion: 'Cambiar mi contraseña',
    enlace,
    detalle: `
      <p style="margin:24px 0 16px; padding:12px 16px; border-left:3px solid #006f63; background-color:#e8f4f0; font-size:14px;">
        El enlace vence en <strong>30 minutos</strong> y solo se puede usar una vez. Al cambiar tu contraseña, se cerrarán las sesiones abiertas de tu cuenta.
      </p>
      <p style="margin:0 0 12px; color:#4b5c5b; font-size:14px;">
        Si el botón no funciona, copia y pega este enlace en tu navegador.<br>
        <a href="${enlaceSeguro}" style="color:#006f63; word-break:break-all;">${enlaceSeguro}</a>
      </p>
      <p style="margin:0; color:#4b5c5b; font-size:14px;">Si no solicitaste el cambio, puedes ignorar este mensaje.</p>`,
  });
  return enviarCorreoCuenta(correo, asunto, html);
}
