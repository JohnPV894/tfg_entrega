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
require_once DOL_DOCUMENT_ROOT.'/categories/class/categorie.class.php';
require_once DOL_DOCUMENT_ROOT.'/core/class/extrafields.class.php';
require_once DOL_DOCUMENT_ROOT.'/product/class/product.class.php';

if ($user->fetch($administradorId) <= 0 || !$user->admin || !$user->statut || $user->socid) {
	fwrite(STDERR, "La cuenta indicada debe ser un administrador interno activo.\n");
	exit(1);
}
$user->getrights();

$campos = array(
	'ficha_equipo_resumen' => array('Resumen del equipo para la web', 'text', '', 'Resumen para el catálogo y WhatsApp.'),
	'ficha_equipo_detalle' => array('Especificaciones del equipo para la web', 'text', '', 'Escribe [Título del grupo] y una línea por dato con formato Etiqueta: Valor. Agrega * antes de la etiqueta para destacarla.'),
	'ficha_equipo_nota' => array('Nota sobre la configuración del equipo', 'text', '', 'Aclara variantes, accesorios o condiciones confirmadas.'),
	'ficha_equipo_fuente' => array('Enlace a las especificaciones del fabricante', 'url', '255', 'Enlace HTTPS a la ficha técnica de la familia o del modelo.'),
);
$transaccion = false;

try {
	$datos = json_decode(file_get_contents(__DIR__.'/computadoras-catalogo.json'), true, 512, JSON_THROW_ON_ERROR);
	$extras = new ExtraFields($db);
	$extras->fetch_name_optionals_label('product');
	$posicion = 200;
	foreach ($campos as $clave => [$etiqueta, $tipo, $tamano, $ayuda]) {
		$existente = isset($extras->attributes['product']['label'][$clave]);
		$resultado = 1;
		if (!$existente) {
			$resultado = $extras->addExtraField($clave, $etiqueta, $tipo, $posicion, $tamano, 'product', 0, 0, '', '', 0, '', '3', $ayuda, '', (string) $conf->entity);
		} elseif ($tipo === 'text' && !empty($extras->attributes['product']['size'][$clave])) {
			$resultado = $extras->update($clave, $etiqueta, $tipo, $tamano, 'product', 0, 0, $posicion, '', 0, '', '3', $ayuda, '', '', (string) $conf->entity);
		}
		if ($resultado <= 0) {
			throw new RuntimeException('No se pudo crear el campo '.$clave.': '.$extras->error);
		}
		$posicion += 10;
	}

	$db->begin();
	$transaccion = true;
	$categoria = new Categorie($db);
	$referenciaCategoria = 'bituno-ordenadores-completos';
	$existe = $categoria->fetch(0, '', 'product', $referenciaCategoria);
	if ($existe < 0 || ($existe && ($categoria->entity != $conf->entity || (int) $categoria->type !== $categoria->MAP_ID[Categorie::TYPE_PRODUCT]))) {
		throw new RuntimeException('No se pudo identificar la categoría de equipos de esta entidad.');
	}
	if (!$existe) {
		$categoria->type = Categorie::TYPE_PRODUCT;
		$categoria->label = 'Ordenadores completos';
		$categoria->ref_ext = $referenciaCategoria;
		$categoria->description = 'Equipos completos. Activa la ficha ampliada de BitUno junto a la categoría comercial del producto.';
		$categoria->color = '006f63';
		$categoria->visible = 1;
		if ($categoria->create($user, 1) <= 0) {
			throw new RuntimeException('No se pudo crear la categoría: '.$categoria->error);
		}
	}

	$actualizados = 0;
	foreach ($datos as $referencia => $ficha) {
		$producto = new Product($db);
		if ($producto->fetch(0, $referencia) <= 0 || $producto->entity != $conf->entity || (int) $producto->type !== 0) {
			throw new RuntimeException('No se encontró el producto '.$referencia.' en esta entidad.');
		}
		if (!$producto->getExtraField('ficha_equipo_detalle')) {
			$grupos = array();
			foreach ($ficha['grupos'] as $titulo => $filas) {
				$grupos[] = '['.$titulo."]\n".implode("\n", $filas);
			}
			$nota = isset($ficha['fuente'])
				? 'Referencia de demostración. Las especificaciones corresponden a la familia. Confirma la variante, el equipamiento y el sistema operativo con la tienda. La imagen es orientativa.'
				: 'Precio de demostración. La imagen es un render del montaje. Los modelos exactos de la caja, la placa y la fuente, y el detalle de puertos están pendientes de confirmación.';
			$valores = array(
				'ficha_equipo_resumen' => $ficha['resumen'],
				'ficha_equipo_detalle' => implode("\n\n", $grupos),
				'ficha_equipo_nota' => $nota,
				'ficha_equipo_fuente' => $ficha['fuente'] ?? '',
			);
			foreach ($valores as $clave => $valor) {
				$producto->array_options['options_'.$clave] = $valor;
				if ($producto->updateExtraField($clave, null, $user) <= 0) {
					throw new RuntimeException('No se pudo guardar '.$clave.' para '.$referencia.': '.$producto->error);
				}
			}
			if ($producto->setValueFrom('description', $ficha['descripcion'], '', null, 'text', '', $user) <= 0) {
				throw new RuntimeException('No se pudo actualizar la descripción de '.$referencia.': '.$producto->error);
			}
			$actualizados++;
		}

		$asignado = $categoria->containsObject('product', $producto->id);
		if ($asignado < 0 || (!$asignado && $categoria->add_type($producto, 'product') < 0)) {
			throw new RuntimeException('No se pudo asignar la categoría a '.$referencia.': '.$categoria->error);
		}
	}
	$db->commit();
	$transaccion = false;
	fwrite(STDOUT, "Categoría $categoria->id. Equipos verificados: ".count($datos).". Fichas inicializadas: $actualizados.\n");
} catch (Throwable $error) {
	if ($transaccion) {
		$db->rollback();
	}
	fwrite(STDERR, $error->getMessage()."\n");
	exit(1);
}
