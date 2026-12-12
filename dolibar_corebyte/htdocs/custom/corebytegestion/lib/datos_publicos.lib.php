<?php

function camposDatosPublicosCorebyte()
{
	return array(
		'CorebyteLegalDetails' => array(
			'titular' => array('CorebyteLegalOperator', 'text', 160),
			'domicilio' => array('CorebyteLegalAddress', 'text', 255),
			'nif' => array('CorebyteLegalTaxId', 'text', 32),
		),
		'CorebyteContactDetails' => array(
			'correo' => array('CorebyteLegalEmail', 'email', 254),
			'telefono' => array('CorebyteContactPhone', 'tel', 32),
			'whatsapp' => array('CorebyteContactWhatsApp', 'tel', 32),
			'ubicacion' => array('CorebyteContactLocation', 'text', 255),
			'horario' => array('CorebyteContactHours', 'text', 160),
		),
	);
}

function datoPublicoValidoCorebyte($valor, $tipo, $limite)
{
	if (dol_strlen($valor) > $limite || preg_match('/[\x00-\x1F\x7F]/', $valor)) {
		return false;
	}
	if ($tipo === 'email') {
		return filter_var($valor, FILTER_VALIDATE_EMAIL) && !preg_match('/[?#%]/', $valor);
	}
	if ($tipo === 'tel') {
		$numero = preg_replace('/[ ()-]/', '', $valor);
		return preg_match('/^\+[1-9][0-9]{6,14}$/D', $numero);
	}
	return true;
}

function leerDatosPublicosCorebyte()
{
	$guardados = (array) json_decode(getDolGlobalString('COREBYTEGESTION_DATOS_LEGALES'), true);
	$datos = array();
	foreach (camposDatosPublicosCorebyte() as $campos) {
		foreach ($campos as $clave => list(, $tipo, $limite)) {
			$valor = isset($guardados[$clave]) && is_string($guardados[$clave]) ? trim($guardados[$clave]) : '';
			$datos[$clave] = datoPublicoValidoCorebyte($valor, $tipo, $limite) ? $valor : '';
		}
	}
	return $datos;
}
