<?php

if (PHP_SAPI !== 'cli') {
	http_response_code(404);
	exit(1);
}

$raiz = getenv('DOLIBARR_ROOT');
$administradorId = (int) ($argv[1] ?? 0);
if (!$raiz || !is_file($raiz.'/master.inc.php') || !$administradorId) {
	fwrite(STDERR, "Configura DOLIBARR_ROOT y pasa el ID de un administrador de Dolibarr.\n");
	exit(1);
}

require $raiz.'/master.inc.php';
require_once DOL_DOCUMENT_ROOT.'/core/class/extrafields.class.php';
require_once DOL_DOCUMENT_ROOT.'/product/class/product.class.php';

if ($user->fetch($administradorId) <= 0 || !$user->admin || !$user->statut || $user->socid) {
	fwrite(STDERR, "La cuenta indicada debe ser un administrador interno activo.\n");
	exit(1);
}
$user->getrights();

$campo = 'ficha_producto_tecnica';
$transaccion = false;
try {
	$datos = json_decode(file_get_contents(__DIR__.'/productos-catalogo.json'), true, 512, JSON_THROW_ON_ERROR);
	$extras = new ExtraFields($db);
	$extras->fetch_name_optionals_label('product');
	if (!isset($extras->attributes['product']['label'][$campo]) && $extras->addExtraField(
		$campo, 'Características técnicas para la web', 'text', 190, '', 'product',
		0, 0, '', '', 0, '', '3', 'Escribe una característica por línea con formato Etiqueta: Valor.', '', (string) $conf->entity
	) <= 0) {
		throw new RuntimeException('No se pudo crear el campo técnico: '.$extras->error);
	}

	$db->begin();
	$transaccion = true;
	$actualizados = 0;
	foreach ($datos as $referencia => $ficha) {
		$producto = new Product($db);
		if ($producto->fetch(0, $referencia) <= 0 || $producto->entity != $conf->entity || (int) $producto->type !== 0) {
			throw new RuntimeException('No se encontró el producto '.$referencia.' en esta entidad.');
		}
		if (trim((string) $producto->getExtraField($campo)) !== '') {
			continue;
		}

		$aviso = str_starts_with($referencia, 'DEMO-')
			? 'Producto del catálogo de demostración. La imagen es orientativa.'
			: 'Precio de demostración.';
		$descripcion = $ficha['descripcion']."\n\n".$aviso;
		$producto->array_options['options_'.$campo] = implode("\n", $ficha['especificaciones']);
		if ($producto->updateExtraField($campo, null, $user) <= 0
			|| $producto->setValueFrom('description', $descripcion, '', null, 'text', '', $user) <= 0) {
			throw new RuntimeException('No se pudo guardar la ficha de '.$referencia.': '.$producto->error);
		}
		$actualizados++;
	}
	$db->commit();
	$transaccion = false;
	fwrite(STDOUT, "Referencias verificadas: ".count($datos).". Fichas inicializadas: $actualizados.\n");
} catch (Throwable $error) {
	if ($transaccion) {
		$db->rollback();
	}
	fwrite(STDERR, $error->getMessage()."\n");
	exit(1);
}
