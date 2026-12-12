<?php

if (PHP_SAPI !== 'cli') {
	http_response_code(404);
	exit(1);
}

$raiz = getenv('DOLIBARR_ROOT');
if (!$raiz || !is_file($raiz.'/master.inc.php')) {
	exit(2);
}

$entrada = json_decode(stream_get_contents(STDIN, 1048576), true);
if (!is_array($entrada) || !isset($entrada['to'], $entrada['subject'], $entrada['body']) ||
	!is_string($entrada['to']) || !filter_var($entrada['to'], FILTER_VALIDATE_EMAIL) ||
	!is_string($entrada['subject']) || preg_match('/[\r\n]/', $entrada['subject']) ||
	!is_string($entrada['body'])) {
	exit(3);
}

require $raiz.'/master.inc.php';
require_once DOL_DOCUMENT_ROOT.'/core/class/CMailFile.class.php';

$from = getDolGlobalString('MAIN_MAIL_EMAIL_FROM');
if (!filter_var($from, FILTER_VALIDATE_EMAIL) || getDolGlobalInt('MAIN_DISABLE_ALL_MAILS')) {
	exit(4);
}

// Account messages must reach only the account address, including in a test installation.
$conf->global->MAIN_MAIL_FORCE_SENDTO = '';
$conf->global->MAIN_MAIL_AUTOCOPY_TO = '';
$conf->global->MAIN_MAIL_DEBUG = '0';
$conf->global->MAIN_MAIL_SENDMODE_COREBYTE = 'default';
$conf->global->MAIN_MAIL_ADD_INLINE_IMAGES_IF_DATA = '1';

$isHtml = (isset($entrada['isHtml']) ? !empty($entrada['isHtml']) : dol_textishtml($entrada['body'])) ? 1 : 0;
$mail = new CMailFile($entrada['subject'], $entrada['to'], $from, $entrada['body'], array(), array(), array(), '', '', 0, $isHtml, '', '', '', '', 'corebyte');
if ($mail->sendfile()) {
	exit(0);
}
if (!empty($mail->error)) {
	fwrite(STDERR, $mail->error);
}
exit(5);
