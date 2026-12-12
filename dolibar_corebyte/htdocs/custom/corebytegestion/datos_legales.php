<?php

if (($_SERVER['REQUEST_METHOD'] ?? '') !== 'GET') {
	header('Allow: GET');
	http_response_code(405);
	exit;
}

define('NOLOGIN', 1);
define('NOREQUIREMENU', 1);
define('NOREQUIREHTML', 1);
require __DIR__.'/../../main.inc.php';
require_once __DIR__.'/lib/datos_publicos.lib.php';

if (!isModEnabled('corebytegestion')) {
	http_response_code(404);
	exit;
}

header('Content-Type: application/json; charset=utf-8');
header('Cache-Control: no-store');
print json_encode(leerDatosPublicosCorebyte(), JSON_UNESCAPED_UNICODE | JSON_INVALID_UTF8_SUBSTITUTE);
$db->close();
