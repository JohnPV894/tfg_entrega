<?php

if (PHP_SAPI !== 'cli') {
	http_response_code(404);
	exit(1);
}

$raiz = getenv('DOLIBARR_ROOT');
$cuenta = getenv('DOLIBARR_ORDER_USER');
if (!$raiz || !is_file($raiz.'/master.inc.php') || !$cuenta) {
	fwrite(STDERR, "Configura DOLIBARR_ROOT y DOLIBARR_ORDER_USER.\n");
	exit(1);
}

require $raiz.'/master.inc.php';
require_once DOL_DOCUMENT_ROOT.'/commande/class/commande.class.php';
require_once DOL_DOCUMENT_ROOT.'/product/class/product.class.php';
require_once __DIR__.'/existencias-pedido.php';
require_once DOL_DOCUMENT_ROOT.'/societe/class/societe.class.php';
require_once DOL_DOCUMENT_ROOT.'/compta/facture/class/facture.class.php';
require_once DOL_DOCUMENT_ROOT.'/margin/lib/margins.lib.php';
require_once DOL_DOCUMENT_ROOT.'/core/class/CMailFile.class.php';

function guardarPedidoBitUno($db, $user, array $datos)
{
	$usuarioId = (int) $datos['usuarioId'];
	$clave = $db->escape($datos['clave']);
	$citar = static function ($valor) use ($db) {
		return "'".$db->escape($valor)."'";
	};
	$codificar = static function ($valor) {
		return json_encode($valor, JSON_UNESCAPED_UNICODE | JSON_THROW_ON_ERROR);
	};

	// La cuenta serializa las confirmaciones y la creación del tercero asociado.
	$clienteActivo = $db->query('SELECT id FROM users WHERE id = '.$usuarioId.' AND is_active = 1 FOR UPDATE');
	if (!$clienteActivo || !$db->fetch_object($clienteActivo)) {
		throw new RuntimeException('La cuenta de la tienda no está activa.');
	}
	$existente = $db->query("SELECT id FROM corebyte_pedidos WHERE usuario_id = ".$usuarioId." AND clave_confirmacion = '".$clave."'");
	if (!$existente) {
		throw new RuntimeException('No se pudo verificar la confirmación.');
	}
	if ($db->fetch_object($existente)) {
		return;
	}

	$envio = $datos['direccionEnvio'];
	$facturacion = $datos['direccionFacturacion'];
	$lineas = $datos['lineas'];
	$campos = array($usuarioId, $citar($datos['clave']), $citar($datos['correo']), $citar($codificar($envio)),
		$citar($codificar($facturacion)), $citar($codificar($lineas)), $citar($datos['entrega']), $citar($datos['pago']),
		(int) $datos['totalCentavos'], 'UTC_TIMESTAMP()');
	if (!$db->query('INSERT INTO corebyte_pedidos (usuario_id, clave_confirmacion, correo, direccion_envio, direccion_facturacion,'
		.' articulos, entrega, pago, total_centavos, creado_en) VALUES ('.implode(', ', $campos).')')) {
		throw new RuntimeException('No se pudo guardar el pedido en la tienda.');
	}
	$pedidoId = $db->last_insert_id('corebyte_pedidos');
	descontarExistenciasPedido($db, $user, (int) $pedidoId, $lineas);
	$factura = facturarPedido($db, $user, $pedidoId, $datos);
	if (!$db->query("UPDATE corebyte_pedidos SET factura_proximo_intento=UTC_TIMESTAMP() WHERE id=".(int) $pedidoId)) {
		throw new RuntimeException('No se pudo programar el envío de la factura.');
	}
	return (int) $pedidoId;
}

function facturarPedido($db, $user, $pedidoId, $datos, $soloLectura = false)
{
	$resultado = $db->query("SELECT c.rowid, e.fk_target FROM ".MAIN_DB_PREFIX."commande c
		LEFT JOIN ".MAIN_DB_PREFIX."element_element e ON e.fk_source=c.rowid AND e.sourcetype='commande' AND e.targettype='facture'
		WHERE c.ref_ext='corebyte-pedido-".$pedidoId."' AND c.entity=".(int) $GLOBALS['conf']->entity);
	if (!$resultado || $db->num_rows($resultado) > 1) {
		throw new RuntimeException('No se pudo identificar una única factura del pedido.');
	}
	$vinculo = $db->fetch_object($resultado);
	if ($soloLectura && empty($vinculo->fk_target)) {
		throw new RuntimeException('Factura no disponible.');
	}
	$pedido = $vinculo ? new Commande($db) : crearPedidoDolibarr($db, $user, $pedidoId, $datos);
	$id = $vinculo ? $vinculo->rowid : $pedido->id;
	if ($pedido->fetch($id) <= 0 || (int) round($pedido->total_ttc * 100) !== (int) $datos['totalCentavos']) {
		throw new RuntimeException('El total de Dolibarr no coincide con el de la tienda.');
	}
	$factura = new Facture($db);
	if (!empty($vinculo->fk_target)) {
		if ($factura->fetch($vinculo->fk_target) <= 0 || !in_array((int) $factura->statut, [1, 2], true)
			|| $factura->socid != $pedido->socid || $factura->entity != $pedido->entity
			|| (int) round($factura->total_ttc * 100) !== (int) $datos['totalCentavos']) {
			throw new RuntimeException('Revisa la factura vinculada en Dolibarr.');
		}
		return $factura;
	}
	if ($factura->createFromOrder($pedido, $user) <= 0 || $factura->fetch($factura->id) <= 0
		|| (int) round($factura->total_ttc * 100) !== (int) $datos['totalCentavos']) {
		throw new RuntimeException('No se pudo crear la factura con el total del pedido.');
	}
	if ($factura->validate($user) <= 0 || $factura->fetch($factura->id) <= 0) {
		throw new RuntimeException('No se pudo validar la factura en Dolibarr.');
	}
	return $factura;
}


function crearPedidoDolibarr($db, $user, $pedidoId, $datos)
{
	$usuarioId = $datos['usuarioId'];
	$envio = $datos['direccionEnvio'];
	$facturacion = $datos['direccionFacturacion'];
	$lineas = $datos['lineas'];
	// Dolibarr vuelve a leer el tercero al generar el PDF de cada factura.
	$referenciaCliente = 'corebyte-cliente-'.$usuarioId.'-'.hash('sha256', json_encode($facturacion, JSON_UNESCAPED_UNICODE | JSON_THROW_ON_ERROR));
	$nombreFiscal = $facturacion['nombreEmpresa'] ?? ($facturacion['nombre'].' '.$facturacion['apellidos']);
	$cliente = new Societe($db);
	$encontrado = $cliente->fetch(0, '', $referenciaCliente);
	if ($encontrado < 0) {
		throw new RuntimeException('No se pudo buscar el tercero en Dolibarr.');
	}
	if (!$encontrado) {
		$cliente->ref_ext = $referenciaCliente;
		$cliente->name = dol_substr($nombreFiscal, 0, 128);
		$cliente->client = 1;
		$cliente->code_client = '-1';
		$cliente->email = $datos['correo'];
		$cliente->address = $facturacion['direccion']."\n".$facturacion['provincia'].', '.$facturacion['pais'];
		$cliente->idprof1 = $facturacion['dniNie'] ?? $facturacion['cifNif'] ?? '';
		$cliente->zip = $facturacion['codigoPostal'];
		$cliente->town = dol_substr($facturacion['poblacion'], 0, 50);
		$cliente->phone = dol_substr($facturacion['movil'], 0, 30);
		if ($cliente->create($user, 1) <= 0) {
			throw new RuntimeException('No se pudo crear el tercero en Dolibarr.');
		}
	}

	$pedido = new Commande($db);
	$pedido->socid = $cliente->id;
	$pedido->date = dol_now();
	$pedido->ref_ext = 'corebyte-pedido-'.$pedidoId;
	$pedido->ref_client = 'DEMO-'.$pedidoId;
	$nota = array(
		'Pedido de BitUno. Entrega: '.$datos['entrega'].'. Preferencia de pago: '.$datos['pago'].'.',
		'Correo de contacto: '.$datos['correo'],
		'Envío: '.implode(', ', array_filter($envio)),
		'Facturación: '.$nombreFiscal.', '.$facturacion['direccion'].', '.$facturacion['codigoPostal'].' '
			.$facturacion['poblacion'].', '.$facturacion['provincia'].', '.$facturacion['pais'].', '.$facturacion['movil'],
	);
	$documento = $facturacion['dniNie'] ?? $facturacion['cifNif'] ?? '';
	if ($documento !== '') {
		$nota[] = 'Identificación fiscal: '.$documento;
	}
	$pedido->note_private = dol_htmlentitiesbr(implode("\n", $nota));
	if ($pedido->create($user, 1) <= 0) {
		throw new RuntimeException('No se pudo crear el pedido en Dolibarr.');
	}
	foreach ($lineas as $linea) {
		$producto = new Product($db);
		if ($producto->fetch((int) $linea['id']) <= 0 || $pedido->addline('', 0, (int) $linea['cantidad'], (float) $producto->tva_tx,
			fk_product: $producto->id, price_base_type: 'TTC', pu_ttc: $linea['precioCentavos'] / 100) <= 0) {
			throw new RuntimeException('No se pudo copiar una línea del pedido a Dolibarr.');
		}
	}
	if ($datos['envioCentavos'] > 0 && $pedido->addline('Envío', $datos['envioCentavos'] / 100, 1, 0, type: 1) <= 0) {
		throw new RuntimeException('No se pudo copiar el costo de envío a Dolibarr.');
	}
	return $pedido;
}

function archivoFactura(Facture $factura)
{
	global $conf, $langs;

	$langs->loadLangs(array('bills', 'companies', 'products', 'main'));
	$modelo = getDolGlobalString('FACTURE_ADDON_PDF', 'crabe');
	$referencia = dol_sanitizeFileName($factura->ref);
	$archivo = $conf->facture->multidir_output[$factura->entity].'/'.$referencia.'/'.$referencia.'.pdf';
	if ((!is_file($archivo) && $factura->generateDocument($modelo, $langs) <= 0) || !is_readable($archivo) || !filesize($archivo)) {
		throw new RuntimeException('No se pudo generar el PDF.');
	}

	return $archivo;
}

function enviarFacturaBitUno(Facture $factura, string $correo)
{
	global $conf;
	$archivo = archivoFactura($factura);
	$referencia = dol_sanitizeFileName($factura->ref);
	$remitente = getDolGlobalString('MAIN_MAIL_EMAIL_FROM');
	if (getDolGlobalInt('MAIN_DISABLE_ALL_MAILS') || !filter_var($remitente, FILTER_VALIDATE_EMAIL)) {
		throw new RuntimeException('El envío de correo no está configurado.');
	}
	$conf->global->MAIN_MAIL_FORCE_SENDTO = '';
	$conf->global->MAIN_MAIL_AUTOCOPY_TO = '';
	$conf->global->MAIN_MAIL_SENDMODE_COREBYTE = 'default';
	$asunto = 'Tu factura '.$referencia.' de BitUno';
	$mensaje = "Gracias por tu compra en BitUno.\n\nAdjuntamos la factura ".$referencia." de tu pedido ".$factura->ref_client." en formato PDF.";
	$envio = new CMailFile($asunto, $correo, $remitente, $mensaje, array($archivo), array('application/pdf'),
		array($referencia.'.pdf'), '', '', 0, 0, '', '', '', '', 'corebyte');
	if (!$envio->sendfile()) {
		throw new RuntimeException('El servidor de correo rechazó el envío.');
	}
}

// Reserva el envío para que dos procesos no manden la misma factura a la vez.
function procesarEnvio($db, $user, int $id)
{
	$consulta = $db->query("SELECT correo, total_centavos FROM corebyte_pedidos
		WHERE id=$id AND factura_proximo_intento <= UTC_TIMESTAMP() FOR UPDATE");
	if (!$consulta) {
		throw new RuntimeException('No se pudo consultar el envío.');
	}
	$fila = $db->fetch_object($consulta);
	if (!$fila) {
		$db->commit();
		return;
	}
	if (!$db->query("UPDATE corebyte_pedidos SET factura_intentos=factura_intentos+1,
		factura_proximo_intento=DATE_ADD(UTC_TIMESTAMP(), INTERVAL 10 MINUTE) WHERE id=$id") || !$db->commit()) {
		throw new RuntimeException('No se pudo reservar el envío.');
	}
	$factura = facturarPedido($db, $user, $id, ['totalCentavos' => $fila->total_centavos], true);
	enviarFacturaBitUno($factura, $fila->correo);
	if (!$db->query("UPDATE corebyte_pedidos SET factura_enviada_en=UTC_TIMESTAMP(),
		factura_proximo_intento=NULL WHERE id=$id")) {
		throw new RuntimeException('No se pudo registrar la aceptación del correo.');
	}
}

function registrarIncidencia($db, $user, array $datos)
{
	require_once DOL_DOCUMENT_ROOT.'/ticket/class/ticket.class.php';
	if (!isModEnabled('ticket') || !$user->hasRight('ticket', 'write')) {
		throw new RuntimeException('Habilita el módulo de tickets y el permiso de escritura de la cuenta de integración.');
	}
	$id = (int) $datos['id'];
	$consulta = $db->query("SELECT p.correo, c.rowid, c.fk_soc FROM corebyte_pedidos p
		JOIN ".MAIN_DB_PREFIX."commande c ON c.ref_ext='corebyte-pedido-$id'
		WHERE p.id=$id AND p.usuario_id=".(int) $datos['usuarioId']." AND c.entity=".(int) $GLOBALS['conf']->entity);
	if (!$consulta || $db->num_rows($consulta) !== 1) {
		throw new RuntimeException('No se pudo identificar el pedido en Dolibarr.');
	}
	$pedido = $db->fetch_object($consulta);
	$ticket = new Ticket($db);
	$ticket->fk_soc = $pedido->fk_soc;
	$ticket->origin_email = $pedido->correo;
	$ticket->ref = $ticket->getDefaultRef();
	$ticket->type_code = 'ISSUE';
	$ticket->category_code = 'OTHER';
	$ticket->severity_code = $datos['prioridad'];
	$ticket->subject = "Pedido #$id · ".$datos['motivo'].' · '.$datos['asunto'];
	$ticket->message = dol_escape_htmltag($datos['articulo']."\n\n".$datos['descripcion']);
	$ticket->notify_tiers_at_create = 0;
	if ($ticket->create($user) <= 0 || $ticket->add_object_linked('commande', $pedido->rowid, $user) <= 0) {
		throw new RuntimeException('No se pudo vincular la incidencia al pedido. '.$ticket->error);
	}
	return $ticket->ref;
}

$user = new User($db);
if ($user->fetch(0, $cuenta) <= 0 || !$user->statut || $user->socid || !isModEnabled('order')) {
	fwrite(STDERR, "La cuenta de integración o el módulo de pedidos de Dolibarr no están disponibles.\n");
	exit(1);
}
$user->getrights();
// Las lecturas internas de Dolibarr deben ver el saldo actualizado tras esperar un bloqueo.
if (($argv[1] ?? 'comprar') === 'comprar' && !$db->query('SET TRANSACTION ISOLATION LEVEL READ COMMITTED')) {
	fwrite(STDERR, "No se pudo preparar la transacción del pedido.\n");
	exit(1);
}
if (!isModEnabled('invoice') || !$user->hasRight('facture', 'creer') || !$user->hasRight('commande', 'creer') || !$user->hasRight('societe', 'creer') || !$db->begin()) {
	fwrite(STDERR, "La integración requiere pedidos, terceros y facturas con permisos de escritura.\n");
	exit(1);
}

try {
	$datos = json_decode(stream_get_contents(STDIN), true, flags: JSON_THROW_ON_ERROR);
	$accion = $argv[1] ?? 'comprar';
	if ($accion === 'incidencia') {
		$referencia = registrarIncidencia($db, $user, $datos);
		if ($db->transaction_opened !== 1 || !$db->commit()) {
			throw new RuntimeException('No se pudo confirmar la incidencia.');
		}
		echo json_encode(['referencia' => $referencia], JSON_THROW_ON_ERROR);
		exit;
	}
	if ($accion === 'reintentar') {
		$consulta = $db->query("SELECT id FROM corebyte_pedidos WHERE factura_proximo_intento <= UTC_TIMESTAMP()
			ORDER BY factura_proximo_intento LIMIT 1");
		if (!$consulta) {
			throw new RuntimeException('No se pudo consultar la cola de facturas.');
		}
		$pendiente = $db->fetch_object($consulta);
		procesarEnvio($db, $user, (int) ($pendiente->id ?? 0));
		exit;
	}
	if (in_array($accion, ['descargar', 'completar'], true)) {
		$id = (int) $datos['id'];
		$filtro = $accion === 'descargar' ? ' AND usuario_id='.(int) $datos['usuarioId'] : ' FOR UPDATE';
		$consulta = $db->query('SELECT * FROM corebyte_pedidos WHERE id='.$id.$filtro);
		if (!$consulta || !($fila = $db->fetch_object($consulta))) {
			throw new RuntimeException('Pedido no encontrado.');
		}
		$factura = facturarPedido($db, $user, $id, [
			'usuarioId' => $fila->usuario_id, 'correo' => $fila->correo,
			'direccionEnvio' => json_decode($fila->direccion_envio, true),
			'direccionFacturacion' => json_decode($fila->direccion_facturacion, true),
			'lineas' => json_decode($fila->articulos, true), 'entrega' => $fila->entrega,
			'pago' => $fila->pago, 'totalCentavos' => $fila->total_centavos,
			'envioCentavos' => $fila->entrega === 'express' ? 599 : 0,
		], $accion === 'descargar');
		$archivo = archivoFactura($factura);
		if ($db->transaction_opened !== 1 || !$db->commit()) {
			throw new RuntimeException('Error al confirmar la factura.');
		}
		if ($accion === 'descargar') {
			readfile($archivo);
		} else {
			echo $factura->ref."\n";
		}
		exit;
	}
	if (!filter_var($datos['correo'], FILTER_VALIDATE_EMAIL)) {
		throw new RuntimeException('Correo de facturación inválido.');
	}
	$pedidoNuevo = guardarPedidoBitUno($db, $user, $datos);
	if ($db->transaction_opened !== 1 || !$db->commit()) {
		throw new RuntimeException('No se pudo confirmar la transacción del pedido.');
	}
} catch (Throwable $error) {
	while ($db->transaction_opened > 0) {
		$db->rollback();
	}
	if ($error instanceof ExistenciasInsuficientes) {
		fwrite(STDERR, $error->getMessage()."\n");
		exit(42);
	}
	$mensaje = get_class($error) === RuntimeException::class ? $error->getMessage() : 'Error interno al registrar el pedido.';
	fwrite(STDERR, $mensaje."\n");
	exit(1);
}

if ($pedidoNuevo) {
	try {
		if (!$db->begin()) {
			throw new RuntimeException('No se pudo iniciar el envío.');
		}
		procesarEnvio($db, $user, $pedidoNuevo);
	} catch (Throwable $error) {
		fwrite(STDERR, 'Factura del pedido '.$pedidoNuevo.' pendiente de envío. '.$error->getMessage()."\n");
	}
}
