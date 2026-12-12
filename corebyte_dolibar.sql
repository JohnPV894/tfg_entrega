
/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `corebyte_dolibar` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci */ /*!80016 DEFAULT ENCRYPTION='N' */;

USE `corebyte_dolibar`;
DROP TABLE IF EXISTS `corebyte_direcciones_facturacion`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `corebyte_direcciones_facturacion` (
  `user_id` int unsigned NOT NULL,
  `recipient` varchar(120) COLLATE utf8mb4_unicode_ci NOT NULL,
  `phone` varchar(32) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `address_line1` varchar(160) COLLATE utf8mb4_unicode_ci NOT NULL,
  `address_line2` varchar(160) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `postal_code` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `city` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `region` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `country` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `datos_fiscales` json DEFAULT NULL,
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `predeterminada` tinyint unsigned NOT NULL DEFAULT '0',
  `usuario_predeterminado` int unsigned GENERATED ALWAYS AS ((case when (`predeterminada` = 1) then `user_id` end)) VIRTUAL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `facturacion_predeterminada_usuario` (`usuario_predeterminado`),
  KEY `facturacion_usuario` (`user_id`),
  CONSTRAINT `corebyte_facturacion_usuario_fk` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `corebyte_metodos_pago`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `corebyte_metodos_pago` (
  `usuario_id` int unsigned NOT NULL,
  `contenido` varbinary(1024) NOT NULL,
  PRIMARY KEY (`usuario_id`),
  CONSTRAINT `corebyte_metodos_pago_ibfk_1` FOREIGN KEY (`usuario_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `corebyte_pedidos`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `corebyte_pedidos` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `usuario_id` int unsigned NOT NULL,
  `clave_confirmacion` char(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `correo` varchar(254) COLLATE utf8mb4_unicode_ci NOT NULL,
  `direccion_envio` json NOT NULL,
  `direccion_facturacion` json NOT NULL,
  `articulos` json NOT NULL,
  `entrega` varchar(16) COLLATE utf8mb4_unicode_ci NOT NULL,
  `pago` varchar(16) COLLATE utf8mb4_unicode_ci NOT NULL,
  `total_centavos` bigint unsigned NOT NULL,
  `creado_en` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `devolucion_solicitada_en` datetime DEFAULT NULL,
  `factura_proximo_intento` datetime DEFAULT NULL,
  `factura_intentos` int unsigned NOT NULL DEFAULT '0',
  `factura_enviada_en` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `corebyte_pedidos_confirmacion` (`usuario_id`,`clave_confirmacion`),
  KEY `corebyte_pedidos_historial` (`usuario_id`,`id`),
  KEY `idx_factura_pendiente` (`factura_proximo_intento`),
  CONSTRAINT `corebyte_pedidos_usuario_fk` FOREIGN KEY (`usuario_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=16 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `corebyte_product_reviews`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `corebyte_product_reviews` (
  `product_id` int NOT NULL,
  `user_id` int unsigned NOT NULL,
  `rating` tinyint unsigned NOT NULL,
  `title` varchar(120) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `comment` varchar(1000) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`product_id`,`user_id`),
  KEY `reviews_public_order` (`product_id`,`updated_at`,`user_id`),
  KEY `reviews_user` (`user_id`),
  CONSTRAINT `reviews_product_fk` FOREIGN KEY (`product_id`) REFERENCES `llx_product` (`rowid`) ON DELETE CASCADE,
  CONSTRAINT `reviews_user_fk` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `reviews_rating_check` CHECK ((`rating` between 1 and 5))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `corebyte_productos_guardados`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `corebyte_productos_guardados` (
  `usuario_id` int unsigned NOT NULL,
  `contenido` json NOT NULL,
  PRIMARY KEY (`usuario_id`),
  CONSTRAINT `corebyte_productos_guardados_usuario_fk` FOREIGN KEY (`usuario_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `customer_shipping`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `customer_shipping` (
  `user_id` int unsigned NOT NULL,
  `recipient` varchar(120) COLLATE utf8mb4_unicode_ci NOT NULL,
  `phone` varchar(32) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `address_line1` varchar(160) COLLATE utf8mb4_unicode_ci NOT NULL,
  `address_line2` varchar(160) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `postal_code` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `city` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `region` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `country` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `predeterminada` tinyint unsigned NOT NULL DEFAULT '0',
  `usuario_predeterminado` int unsigned GENERATED ALWAYS AS ((case when (`predeterminada` = 1) then `user_id` end)) VIRTUAL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `envio_predeterminado_usuario` (`usuario_predeterminado`),
  KEY `envios_usuario` (`user_id`),
  CONSTRAINT `customer_shipping_user_fk` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_accounting_account`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_accounting_account` (
  `rowid` bigint NOT NULL AUTO_INCREMENT,
  `entity` int NOT NULL DEFAULT '1',
  `datec` datetime DEFAULT NULL,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_pcg_version` varchar(32) NOT NULL,
  `pcg_type` varchar(60) NOT NULL,
  `account_number` varchar(32) NOT NULL,
  `account_parent` int DEFAULT '0',
  `label` varchar(255) NOT NULL,
  `labelshort` varchar(255) DEFAULT NULL,
  `fk_accounting_category` int DEFAULT '0',
  `fk_user_author` int DEFAULT NULL,
  `fk_user_modif` int DEFAULT NULL,
  `active` tinyint NOT NULL DEFAULT '1',
  `centralized` tinyint NOT NULL DEFAULT '0',
  `reconcilable` tinyint NOT NULL DEFAULT '0',
  `import_key` varchar(14) DEFAULT NULL,
  `extraparams` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_accounting_account` (`account_number`,`entity`,`fk_pcg_version`),
  KEY `idx_accounting_account_fk_pcg_version` (`fk_pcg_version`),
  KEY `idx_accounting_account_account_parent` (`account_parent`),
  CONSTRAINT `fk_accounting_account_fk_pcg_version` FOREIGN KEY (`fk_pcg_version`) REFERENCES `llx_accounting_system` (`pcg_version`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_accounting_bookkeeping`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_accounting_bookkeeping` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `entity` int NOT NULL DEFAULT '1',
  `ref` varchar(30) DEFAULT NULL,
  `piece_num` int NOT NULL,
  `doc_date` date NOT NULL,
  `doc_type` varchar(30) NOT NULL,
  `doc_ref` varchar(300) NOT NULL,
  `fk_doc` int NOT NULL,
  `fk_docdet` int NOT NULL,
  `thirdparty_code` varchar(32) DEFAULT NULL,
  `subledger_account` varchar(32) DEFAULT NULL,
  `subledger_label` varchar(255) DEFAULT NULL,
  `numero_compte` varchar(32) NOT NULL,
  `label_compte` varchar(255) NOT NULL,
  `label_operation` varchar(255) DEFAULT NULL,
  `debit` double(24,8) NOT NULL,
  `credit` double(24,8) NOT NULL,
  `montant` double(24,8) DEFAULT NULL,
  `sens` varchar(1) DEFAULT NULL,
  `multicurrency_amount` double(24,8) DEFAULT NULL,
  `multicurrency_code` varchar(255) DEFAULT NULL,
  `lettering_code` varchar(255) DEFAULT NULL,
  `date_lettering` datetime DEFAULT NULL,
  `date_lim_reglement` datetime DEFAULT NULL,
  `fk_user_author` int NOT NULL,
  `fk_user_modif` int DEFAULT NULL,
  `date_creation` datetime DEFAULT NULL,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_user` int DEFAULT NULL,
  `code_journal` varchar(32) NOT NULL,
  `journal_label` varchar(255) DEFAULT NULL,
  `date_validated` datetime DEFAULT NULL,
  `date_export` datetime DEFAULT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  `extraparams` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  KEY `idx_accounting_bookkeeping_ref` (`ref`),
  KEY `idx_accounting_bookkeeping_piece_num` (`piece_num`,`entity`),
  KEY `idx_accounting_bookkeeping_fk_doc` (`fk_doc`),
  KEY `idx_accounting_bookkeeping_fk_docdet` (`fk_docdet`),
  KEY `idx_accounting_bookkeeping_doc_date` (`doc_date`),
  KEY `idx_accounting_bookkeeping_numero_compte` (`numero_compte`,`entity`),
  KEY `idx_accounting_bookkeeping_code_journal` (`code_journal`,`entity`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_accounting_bookkeeping_tmp`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_accounting_bookkeeping_tmp` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `ref` varchar(30) DEFAULT NULL,
  `entity` int NOT NULL DEFAULT '1',
  `doc_date` date NOT NULL,
  `doc_type` varchar(30) NOT NULL,
  `doc_ref` varchar(300) NOT NULL,
  `fk_doc` int NOT NULL,
  `fk_docdet` int NOT NULL,
  `thirdparty_code` varchar(32) DEFAULT NULL,
  `subledger_account` varchar(32) DEFAULT NULL,
  `subledger_label` varchar(255) DEFAULT NULL,
  `numero_compte` varchar(32) DEFAULT NULL,
  `label_compte` varchar(255) NOT NULL,
  `label_operation` varchar(255) DEFAULT NULL,
  `debit` double(24,8) NOT NULL,
  `credit` double(24,8) NOT NULL,
  `montant` double(24,8) NOT NULL,
  `sens` varchar(1) DEFAULT NULL,
  `multicurrency_amount` double(24,8) DEFAULT NULL,
  `multicurrency_code` varchar(255) DEFAULT NULL,
  `lettering_code` varchar(255) DEFAULT NULL,
  `date_lettering` datetime DEFAULT NULL,
  `date_lim_reglement` datetime DEFAULT NULL,
  `fk_user_author` int NOT NULL,
  `fk_user_modif` int DEFAULT NULL,
  `date_creation` datetime DEFAULT NULL,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_user` int DEFAULT NULL,
  `code_journal` varchar(32) NOT NULL,
  `journal_label` varchar(255) DEFAULT NULL,
  `piece_num` int NOT NULL,
  `date_validated` datetime DEFAULT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  `extraparams` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  KEY `idx_accounting_bookkeeping_tmp_ref` (`ref`),
  KEY `idx_accounting_bookkeeping_tmp_doc_date` (`doc_date`),
  KEY `idx_accounting_bookkeeping_tmp_fk_docdet` (`fk_docdet`),
  KEY `idx_accounting_bookkeeping_tmp_numero_compte` (`numero_compte`),
  KEY `idx_accounting_bookkeeping_tmp_code_journal` (`code_journal`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_accounting_fiscalyear`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_accounting_fiscalyear` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `label` varchar(128) NOT NULL,
  `date_start` date DEFAULT NULL,
  `date_end` date DEFAULT NULL,
  `statut` tinyint NOT NULL DEFAULT '0',
  `entity` int NOT NULL DEFAULT '1',
  `datec` datetime NOT NULL,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_user_author` int DEFAULT NULL,
  `fk_user_modif` int DEFAULT NULL,
  PRIMARY KEY (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_accounting_groups_account`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_accounting_groups_account` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `fk_accounting_account` int NOT NULL,
  `fk_c_accounting_category` int NOT NULL,
  PRIMARY KEY (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_accounting_journal`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_accounting_journal` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `entity` int NOT NULL DEFAULT '1',
  `code` varchar(32) NOT NULL,
  `label` varchar(128) NOT NULL,
  `nature` smallint NOT NULL DEFAULT '1',
  `active` smallint DEFAULT '0',
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_accounting_journal_code` (`code`,`entity`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_accounting_system`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_accounting_system` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `fk_country` int DEFAULT NULL,
  `pcg_version` varchar(32) NOT NULL,
  `label` varchar(128) NOT NULL,
  `active` smallint DEFAULT '0',
  `date_creation` datetime DEFAULT NULL,
  `fk_user_author` int DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_accounting_system_pcg_version` (`pcg_version`)
) ENGINE=InnoDB AUTO_INCREMENT=45 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_actioncomm`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_actioncomm` (
  `id` int NOT NULL AUTO_INCREMENT,
  `ref` varchar(30) NOT NULL,
  `ref_ext` varchar(255) DEFAULT NULL,
  `entity` int NOT NULL DEFAULT '1',
  `datep` datetime DEFAULT NULL,
  `datep2` datetime DEFAULT NULL,
  `fk_action` int DEFAULT NULL,
  `code` varchar(50) DEFAULT NULL,
  `datec` datetime DEFAULT NULL,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_user_author` int DEFAULT NULL,
  `fk_user_mod` int DEFAULT NULL,
  `fk_project` int DEFAULT NULL,
  `fk_task` int DEFAULT NULL,
  `fk_soc` int DEFAULT NULL,
  `fk_contact` int DEFAULT NULL,
  `fk_parent` int NOT NULL DEFAULT '0',
  `fk_user_action` int DEFAULT NULL,
  `transparency` int DEFAULT NULL,
  `priority` smallint DEFAULT NULL,
  `visibility` varchar(12) DEFAULT 'default',
  `fulldayevent` smallint NOT NULL DEFAULT '0',
  `percent` smallint NOT NULL DEFAULT '0',
  `location` varchar(128) DEFAULT NULL,
  `durationp` double DEFAULT NULL,
  `label` varchar(255) NOT NULL,
  `note` mediumtext,
  `calling_duration` int DEFAULT NULL,
  `email_subject` varchar(255) DEFAULT NULL,
  `email_msgid` varchar(255) DEFAULT NULL,
  `email_from` varchar(255) DEFAULT NULL,
  `email_sender` varchar(255) DEFAULT NULL,
  `email_to` varchar(255) DEFAULT NULL,
  `email_tocc` varchar(255) DEFAULT NULL,
  `email_tobcc` varchar(255) DEFAULT NULL,
  `errors_to` varchar(255) DEFAULT NULL,
  `reply_to` varchar(255) DEFAULT NULL,
  `recurid` varchar(128) DEFAULT NULL,
  `recurrule` varchar(128) DEFAULT NULL,
  `recurdateend` datetime DEFAULT NULL,
  `num_vote` int DEFAULT NULL,
  `event_paid` smallint NOT NULL DEFAULT '0',
  `status` smallint NOT NULL DEFAULT '0',
  `fk_element` int DEFAULT NULL,
  `elementtype` varchar(255) DEFAULT NULL,
  `ip` varchar(250) DEFAULT NULL,
  `fk_bookcal_calendar` int DEFAULT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  `extraparams` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_actioncomm_fk_soc` (`fk_soc`),
  KEY `idx_actioncomm_fk_contact` (`fk_contact`),
  KEY `idx_actioncomm_code` (`code`),
  KEY `idx_actioncomm_fk_element` (`fk_element`),
  KEY `idx_actioncomm_fk_user_action` (`fk_user_action`),
  KEY `idx_actioncomm_fk_project` (`fk_project`),
  KEY `idx_actioncomm_datep` (`datep`),
  KEY `idx_actioncomm_datep2` (`datep2`),
  KEY `idx_actioncomm_recurid` (`recurid`),
  KEY `idx_actioncomm_ref_ext` (`ref_ext`),
  KEY `idx_actioncomm_percent` (`percent`),
  KEY `idx_actioncomm_ref` (`ref`,`entity`)
) ENGINE=InnoDB AUTO_INCREMENT=38 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_actioncomm_extrafields`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_actioncomm_extrafields` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_object` int NOT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_actioncomm_extrafields` (`fk_object`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_actioncomm_reminder`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_actioncomm_reminder` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `dateremind` datetime NOT NULL,
  `typeremind` varchar(32) NOT NULL,
  `fk_user` int NOT NULL,
  `offsetvalue` int NOT NULL,
  `offsetunit` varchar(1) NOT NULL,
  `status` int NOT NULL DEFAULT '0',
  `datedone` datetime DEFAULT NULL,
  `lasterror` varchar(128) DEFAULT NULL,
  `entity` int NOT NULL DEFAULT '1',
  `fk_actioncomm` int NOT NULL,
  `fk_email_template` int DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_actioncomm_reminder_unique` (`fk_actioncomm`,`fk_user`,`typeremind`,`offsetvalue`,`offsetunit`),
  KEY `idx_actioncomm_reminder_dateremind` (`dateremind`),
  KEY `idx_actioncomm_reminder_fk_user` (`fk_user`),
  KEY `idx_actioncomm_reminder_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_actioncomm_resources`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_actioncomm_resources` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `fk_actioncomm` int NOT NULL,
  `element_type` varchar(50) NOT NULL,
  `fk_element` int NOT NULL,
  `answer_status` varchar(50) DEFAULT NULL,
  `mandatory` smallint DEFAULT NULL,
  `transparency` smallint DEFAULT '1',
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_actioncomm_resources` (`fk_actioncomm`,`element_type`,`fk_element`),
  KEY `idx_actioncomm_resources_fk_element` (`fk_element`)
) ENGINE=InnoDB AUTO_INCREMENT=38 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_adherent`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_adherent` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `ref` varchar(30) NOT NULL,
  `entity` int NOT NULL DEFAULT '1',
  `ref_ext` varchar(128) DEFAULT NULL,
  `gender` varchar(10) DEFAULT NULL,
  `civility` varchar(6) DEFAULT NULL,
  `lastname` varchar(50) DEFAULT NULL,
  `firstname` varchar(50) DEFAULT NULL,
  `login` varchar(50) DEFAULT NULL,
  `pass` varchar(50) DEFAULT NULL,
  `pass_crypted` varchar(128) DEFAULT NULL,
  `fk_adherent_type` int NOT NULL,
  `morphy` varchar(3) NOT NULL,
  `societe` varchar(128) DEFAULT NULL,
  `fk_soc` int DEFAULT NULL,
  `address` text,
  `zip` varchar(30) DEFAULT NULL,
  `town` varchar(50) DEFAULT NULL,
  `state_id` int DEFAULT NULL,
  `country` int DEFAULT NULL,
  `email` varchar(255) DEFAULT NULL,
  `url` varchar(255) DEFAULT NULL,
  `socialnetworks` text,
  `phone` varchar(30) DEFAULT NULL,
  `phone_perso` varchar(30) DEFAULT NULL,
  `phone_mobile` varchar(30) DEFAULT NULL,
  `birth` date DEFAULT NULL,
  `photo` varchar(255) DEFAULT NULL,
  `statut` smallint NOT NULL DEFAULT '0',
  `public` smallint NOT NULL DEFAULT '0',
  `datefin` datetime DEFAULT NULL,
  `default_lang` varchar(6) DEFAULT NULL,
  `note_private` text,
  `note_public` text,
  `model_pdf` varchar(255) DEFAULT NULL,
  `datevalid` datetime DEFAULT NULL,
  `datec` datetime DEFAULT NULL,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_user_author` int DEFAULT NULL,
  `fk_user_mod` int DEFAULT NULL,
  `fk_user_valid` int DEFAULT NULL,
  `canvas` varchar(32) DEFAULT NULL,
  `ip` varchar(250) DEFAULT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_adherent_ref` (`ref`,`entity`),
  UNIQUE KEY `uk_adherent_login` (`login`,`entity`),
  UNIQUE KEY `uk_adherent_fk_soc` (`fk_soc`),
  KEY `idx_adherent_fk_adherent_type` (`fk_adherent_type`),
  CONSTRAINT `adherent_fk_soc` FOREIGN KEY (`fk_soc`) REFERENCES `llx_societe` (`rowid`),
  CONSTRAINT `fk_adherent_adherent_type` FOREIGN KEY (`fk_adherent_type`) REFERENCES `llx_adherent_type` (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_adherent_extrafields`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_adherent_extrafields` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_object` int NOT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_adherent_extrafields` (`fk_object`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_adherent_type`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_adherent_type` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `entity` int NOT NULL DEFAULT '1',
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `statut` smallint NOT NULL DEFAULT '0',
  `libelle` varchar(50) NOT NULL,
  `morphy` varchar(3) NOT NULL,
  `duration` varchar(6) DEFAULT NULL,
  `subscription` varchar(3) NOT NULL DEFAULT '1',
  `amount` double(24,8) DEFAULT NULL,
  `caneditamount` int DEFAULT '0',
  `vote` varchar(3) NOT NULL DEFAULT '1',
  `note` text,
  `mail_valid` text,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_adherent_type_libelle` (`libelle`,`entity`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_adherent_type_extrafields`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_adherent_type_extrafields` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_object` int NOT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_adherent_type_extrafields` (`fk_object`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_adherent_type_lang`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_adherent_type_lang` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `fk_type` int NOT NULL DEFAULT '0',
  `lang` varchar(5) NOT NULL DEFAULT '0',
  `label` varchar(255) NOT NULL,
  `description` text,
  `email` text,
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_bank`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_bank` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `datec` datetime DEFAULT NULL,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `datev` date DEFAULT NULL,
  `dateo` date DEFAULT NULL,
  `amount` double(24,8) NOT NULL DEFAULT '0.00000000',
  `amount_main_currency` double(24,8) DEFAULT NULL,
  `label` varchar(255) DEFAULT NULL,
  `fk_account` int DEFAULT NULL,
  `fk_user_author` int DEFAULT NULL,
  `fk_user_rappro` int DEFAULT NULL,
  `fk_type` varchar(6) DEFAULT NULL,
  `num_releve` varchar(50) DEFAULT NULL,
  `num_chq` varchar(50) DEFAULT NULL,
  `numero_compte` varchar(32) DEFAULT NULL,
  `rappro` tinyint DEFAULT '0',
  `note` text,
  `fk_bordereau` int DEFAULT '0',
  `position` int DEFAULT '0',
  `banque` varchar(255) DEFAULT NULL,
  `emetteur` varchar(255) DEFAULT NULL,
  `author` varchar(40) DEFAULT NULL,
  `origin_id` int DEFAULT NULL,
  `origin_type` varchar(64) DEFAULT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  KEY `idx_bank_datev` (`datev`),
  KEY `idx_bank_dateo` (`dateo`),
  KEY `idx_bank_fk_account` (`fk_account`),
  KEY `idx_bank_rappro` (`rappro`),
  KEY `idx_bank_num_releve` (`num_releve`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_bank_account`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_bank_account` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `datec` datetime DEFAULT NULL,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `ref` varchar(12) NOT NULL,
  `label` varchar(50) NOT NULL,
  `entity` int NOT NULL DEFAULT '1',
  `fk_user_author` int DEFAULT NULL,
  `fk_user_modif` int DEFAULT NULL,
  `bank` varchar(60) DEFAULT NULL,
  `code_banque` varchar(128) DEFAULT NULL,
  `code_guichet` varchar(6) DEFAULT NULL,
  `number` varchar(255) DEFAULT NULL,
  `cle_rib` varchar(5) DEFAULT NULL,
  `bic` varchar(11) DEFAULT NULL,
  `bic_intermediate` varchar(11) DEFAULT NULL,
  `iban_prefix` varchar(100) DEFAULT NULL,
  `country_iban` varchar(2) DEFAULT NULL,
  `cle_iban` varchar(2) DEFAULT NULL,
  `domiciliation` varchar(255) DEFAULT NULL,
  `pti_in_ctti` smallint DEFAULT '0',
  `state_id` int DEFAULT NULL,
  `fk_pays` int NOT NULL,
  `proprio` varchar(60) DEFAULT NULL,
  `owner_address` varchar(255) DEFAULT NULL,
  `owner_zip` varchar(25) DEFAULT NULL,
  `owner_town` varchar(50) DEFAULT NULL,
  `owner_country_id` int DEFAULT NULL,
  `courant` smallint NOT NULL DEFAULT '0',
  `clos` smallint NOT NULL DEFAULT '0',
  `rappro` smallint DEFAULT '1',
  `url` varchar(128) DEFAULT NULL,
  `account_number` varchar(32) DEFAULT NULL,
  `fk_accountancy_journal` int DEFAULT NULL,
  `currency_code` varchar(3) NOT NULL,
  `min_allowed` int DEFAULT '0',
  `min_desired` int DEFAULT '0',
  `comment` text,
  `note_public` text,
  `model_pdf` varchar(255) DEFAULT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  `extraparams` varchar(255) DEFAULT NULL,
  `ics` varchar(32) DEFAULT NULL,
  `ics_transfer` varchar(32) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_bank_account_label` (`label`,`entity`),
  KEY `idx_fk_accountancy_journal` (`fk_accountancy_journal`),
  CONSTRAINT `fk_bank_account_accountancy_journal` FOREIGN KEY (`fk_accountancy_journal`) REFERENCES `llx_accounting_journal` (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_bank_account_extrafields`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_bank_account_extrafields` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_object` int NOT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_bank_account_extrafields` (`fk_object`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_bank_extrafields`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_bank_extrafields` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_object` int NOT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_bank_extrafields` (`fk_object`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_bank_url`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_bank_url` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `fk_bank` int DEFAULT NULL,
  `url_id` int DEFAULT NULL,
  `url` varchar(255) DEFAULT NULL,
  `label` varchar(255) DEFAULT NULL,
  `type` varchar(24) NOT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_bank_url` (`fk_bank`,`url_id`,`type`),
  KEY `idx_bank_url_url_id` (`url_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_blockedlog`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_blockedlog` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `entity` int NOT NULL DEFAULT '1',
  `date_creation` datetime DEFAULT NULL,
  `action` varchar(50) DEFAULT NULL,
  `amounts` double(24,8) NOT NULL,
  `ref_object` varchar(255) DEFAULT NULL,
  `date_object` datetime DEFAULT NULL,
  `user_fullname` varchar(255) DEFAULT NULL,
  `object_data` mediumtext,
  `signature` varchar(100) NOT NULL,
  `element` varchar(50) DEFAULT NULL,
  `fk_user` int DEFAULT NULL,
  `fk_object` int DEFAULT NULL,
  `signature_line` varchar(100) NOT NULL,
  `object_version` varchar(32) DEFAULT '',
  `certified` int DEFAULT NULL,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `debuginfo` mediumtext,
  PRIMARY KEY (`rowid`),
  KEY `signature` (`signature`),
  KEY `fk_object_element` (`fk_object`,`element`),
  KEY `entity` (`entity`),
  KEY `fk_user` (`fk_user`),
  KEY `entity_action_certified` (`entity`,`action`,`certified`),
  KEY `entity_rowid` (`entity`,`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_blockedlog_authority`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_blockedlog_authority` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `blockchain` longtext NOT NULL,
  `signature` varchar(100) NOT NULL,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`rowid`),
  KEY `signature` (`signature`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_bookmark`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_bookmark` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `fk_user` int NOT NULL,
  `dateb` datetime DEFAULT NULL,
  `url` text,
  `target` varchar(16) DEFAULT NULL,
  `title` varchar(64) DEFAULT NULL,
  `favicon` varchar(24) DEFAULT NULL,
  `position` int DEFAULT '0',
  `entity` int NOT NULL DEFAULT '1',
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_bookmark_title` (`fk_user`,`entity`,`title`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_bordereau_cheque`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_bordereau_cheque` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `ref` varchar(30) NOT NULL,
  `label` varchar(255) DEFAULT NULL,
  `ref_ext` varchar(255) DEFAULT NULL,
  `type` varchar(6) DEFAULT 'CHQ',
  `datec` datetime NOT NULL,
  `date_bordereau` date DEFAULT NULL,
  `amount` double(24,8) NOT NULL,
  `nbcheque` smallint NOT NULL,
  `fk_bank_account` int DEFAULT NULL,
  `fk_user_author` int DEFAULT NULL,
  `statut` smallint NOT NULL DEFAULT '0',
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `note` text,
  `entity` int NOT NULL DEFAULT '1',
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_bordereau_cheque` (`ref`,`entity`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_boxes`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_boxes` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `entity` int NOT NULL DEFAULT '1',
  `box_id` int NOT NULL,
  `position` smallint NOT NULL,
  `box_order` varchar(3) NOT NULL,
  `fk_user` int NOT NULL DEFAULT '0',
  `maxline` int DEFAULT NULL,
  `params` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_boxes` (`entity`,`box_id`,`position`,`fk_user`),
  KEY `idx_boxes_boxid` (`box_id`),
  KEY `idx_boxes_fk_user` (`fk_user`),
  CONSTRAINT `fk_boxes_box_id` FOREIGN KEY (`box_id`) REFERENCES `llx_boxes_def` (`rowid`)
) ENGINE=InnoDB AUTO_INCREMENT=22 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_boxes_def`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_boxes_def` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `file` varchar(200) NOT NULL,
  `entity` int NOT NULL DEFAULT '1',
  `fk_user` int NOT NULL DEFAULT '0',
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `note` varchar(130) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_boxes_def` (`file`,`entity`,`note`)
) ENGINE=InnoDB AUTO_INCREMENT=26 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_c_action_trigger`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_c_action_trigger` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `elementtype` varchar(64) NOT NULL,
  `code` varchar(128) NOT NULL,
  `contexts` varchar(255) DEFAULT NULL,
  `label` varchar(128) NOT NULL,
  `description` varchar(255) DEFAULT NULL,
  `rang` int DEFAULT '0',
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_action_trigger_code` (`code`),
  KEY `idx_action_trigger_rang` (`rang`)
) ENGINE=InnoDB AUTO_INCREMENT=157 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_c_actioncomm`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_c_actioncomm` (
  `id` int NOT NULL,
  `code` varchar(50) NOT NULL,
  `type` varchar(50) NOT NULL DEFAULT 'system',
  `libelle` varchar(128) NOT NULL,
  `module` varchar(50) DEFAULT NULL,
  `active` tinyint NOT NULL DEFAULT '1',
  `todo` tinyint DEFAULT NULL,
  `color` varchar(9) DEFAULT NULL,
  `picto` varchar(48) DEFAULT NULL,
  `position` int NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_c_actioncomm` (`code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_c_availability`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_c_availability` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `code` varchar(30) NOT NULL,
  `label` varchar(128) NOT NULL,
  `type_duration` varchar(1) DEFAULT NULL,
  `qty` double DEFAULT NULL,
  `active` tinyint NOT NULL DEFAULT '1',
  `position` int NOT NULL DEFAULT '0',
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_c_availability` (`code`)
) ENGINE=InnoDB AUTO_INCREMENT=18 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_c_barcode_type`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_c_barcode_type` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `code` varchar(16) NOT NULL,
  `entity` int NOT NULL DEFAULT '1',
  `libelle` varchar(128) NOT NULL,
  `coder` varchar(16) NOT NULL,
  `example` varchar(16) NOT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_c_barcode_type` (`code`,`entity`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_c_chargesociales`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_c_chargesociales` (
  `id` int NOT NULL AUTO_INCREMENT,
  `libelle` varchar(128) DEFAULT NULL,
  `deductible` smallint NOT NULL DEFAULT '0',
  `active` tinyint NOT NULL DEFAULT '1',
  `code` varchar(24) NOT NULL,
  `accountancy_code` varchar(32) DEFAULT NULL,
  `fk_pays` int NOT NULL DEFAULT '1',
  `module` varchar(32) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=10214 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_c_civility`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_c_civility` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `code` varchar(6) NOT NULL,
  `label` varchar(128) DEFAULT NULL,
  `active` tinyint NOT NULL DEFAULT '1',
  `module` varchar(32) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_c_civility` (`code`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_c_country`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_c_country` (
  `rowid` int NOT NULL,
  `code` varchar(2) NOT NULL,
  `code_iso` varchar(3) DEFAULT NULL,
  `numeric_code` varchar(3) DEFAULT NULL,
  `label` varchar(128) NOT NULL,
  `eec` tinyint NOT NULL DEFAULT '0',
  `sepa` tinyint NOT NULL DEFAULT '0',
  `active` tinyint NOT NULL DEFAULT '1',
  `favorite` tinyint NOT NULL DEFAULT '0',
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `idx_c_country_code` (`code`),
  UNIQUE KEY `idx_c_country_label` (`label`),
  UNIQUE KEY `idx_c_country_code_iso` (`code_iso`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_c_currencies`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_c_currencies` (
  `code_iso` varchar(3) NOT NULL,
  `label` varchar(128) NOT NULL,
  `unicode` varchar(32) DEFAULT NULL,
  `active` tinyint NOT NULL DEFAULT '1',
  PRIMARY KEY (`code_iso`),
  UNIQUE KEY `uk_c_currencies_code_iso` (`code_iso`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_c_departements`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_c_departements` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `code_departement` varchar(6) NOT NULL,
  `fk_region` int DEFAULT NULL,
  `cheflieu` varchar(50) DEFAULT NULL,
  `tncc` int DEFAULT NULL,
  `ncc` varchar(50) DEFAULT NULL,
  `nom` varchar(50) DEFAULT NULL,
  `active` tinyint NOT NULL DEFAULT '1',
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_departements` (`code_departement`,`fk_region`),
  KEY `idx_departements_fk_region` (`fk_region`),
  CONSTRAINT `fk_departements_fk_region` FOREIGN KEY (`fk_region`) REFERENCES `llx_c_regions` (`code_region`)
) ENGINE=InnoDB AUTO_INCREMENT=1838 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_c_ecotaxe`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_c_ecotaxe` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `code` varchar(64) NOT NULL,
  `label` varchar(255) DEFAULT NULL,
  `price` double(24,8) DEFAULT NULL,
  `organization` varchar(255) DEFAULT NULL,
  `fk_pays` int NOT NULL,
  `active` tinyint NOT NULL DEFAULT '1',
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_c_ecotaxe` (`code`)
) ENGINE=InnoDB AUTO_INCREMENT=20 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_c_effectif`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_c_effectif` (
  `id` int NOT NULL,
  `code` varchar(12) NOT NULL,
  `libelle` varchar(128) DEFAULT NULL,
  `active` tinyint NOT NULL DEFAULT '1',
  `module` varchar(32) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_c_effectif` (`code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_c_email_senderprofile`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_c_email_senderprofile` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `entity` int NOT NULL DEFAULT '1',
  `private` smallint NOT NULL DEFAULT '0',
  `date_creation` datetime DEFAULT NULL,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `label` varchar(255) DEFAULT NULL,
  `email` varchar(255) NOT NULL,
  `signature` text,
  `position` smallint DEFAULT '0',
  `active` tinyint NOT NULL DEFAULT '1',
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_c_email_senderprofile` (`entity`,`label`,`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_c_email_templates`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_c_email_templates` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `entity` int NOT NULL DEFAULT '1',
  `module` varchar(32) DEFAULT NULL,
  `type_template` varchar(32) DEFAULT NULL,
  `lang` varchar(6) DEFAULT '',
  `private` smallint NOT NULL DEFAULT '0',
  `fk_user` int DEFAULT NULL,
  `datec` datetime DEFAULT NULL,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `label` varchar(180) DEFAULT NULL,
  `position` smallint DEFAULT NULL,
  `defaultfortype` smallint DEFAULT '0',
  `enabled` varchar(255) DEFAULT '1',
  `active` tinyint NOT NULL DEFAULT '1',
  `email_from` varchar(255) DEFAULT NULL,
  `email_to` varchar(255) DEFAULT NULL,
  `email_tocc` varchar(255) DEFAULT NULL,
  `email_tobcc` varchar(255) DEFAULT NULL,
  `topic` text,
  `joinfiles` text,
  `content` mediumtext,
  `content_lines` text,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_c_email_templates` (`entity`,`label`,`lang`),
  KEY `idx_type` (`type_template`)
) ENGINE=InnoDB AUTO_INCREMENT=20 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_c_field_list`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_c_field_list` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `element` varchar(64) NOT NULL,
  `entity` int NOT NULL DEFAULT '1',
  `name` varchar(32) NOT NULL,
  `alias` varchar(32) NOT NULL,
  `title` varchar(32) NOT NULL,
  `align` varchar(6) DEFAULT 'left',
  `sort` tinyint NOT NULL DEFAULT '1',
  `search` tinyint NOT NULL DEFAULT '0',
  `visible` tinyint NOT NULL DEFAULT '1',
  `enabled` varchar(255) DEFAULT '1',
  `rang` int DEFAULT '0',
  PRIMARY KEY (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_c_format_cards`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_c_format_cards` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `code` varchar(50) NOT NULL,
  `name` varchar(50) NOT NULL,
  `paper_size` varchar(20) NOT NULL,
  `orientation` varchar(1) NOT NULL,
  `metric` varchar(5) NOT NULL,
  `leftmargin` double(24,8) NOT NULL,
  `topmargin` double(24,8) NOT NULL,
  `nx` int NOT NULL,
  `ny` int NOT NULL,
  `spacex` double(24,8) NOT NULL,
  `spacey` double(24,8) NOT NULL,
  `width` double(24,8) NOT NULL,
  `height` double(24,8) NOT NULL,
  `font_size` int NOT NULL,
  `custom_x` double(24,8) NOT NULL,
  `custom_y` double(24,8) NOT NULL,
  `active` int NOT NULL,
  PRIMARY KEY (`rowid`)
) ENGINE=InnoDB AUTO_INCREMENT=12 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_c_forme_juridique`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_c_forme_juridique` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `code` int NOT NULL,
  `fk_pays` int NOT NULL,
  `libelle` varchar(255) DEFAULT NULL,
  `isvatexempted` tinyint NOT NULL DEFAULT '0',
  `active` tinyint NOT NULL DEFAULT '1',
  `module` varchar(32) DEFAULT NULL,
  `position` int NOT NULL DEFAULT '0',
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_c_forme_juridique` (`code`)
) ENGINE=InnoDB AUTO_INCREMENT=330 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_c_holiday_types`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_c_holiday_types` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `entity` int NOT NULL DEFAULT '1',
  `code` varchar(16) NOT NULL,
  `label` varchar(255) NOT NULL,
  `affect` int NOT NULL,
  `delay` int NOT NULL,
  `newbymonth` double(8,5) NOT NULL DEFAULT '0.00000',
  `fk_country` int DEFAULT NULL,
  `block_if_negative` int NOT NULL DEFAULT '0',
  `sortorder` smallint DEFAULT NULL,
  `active` int DEFAULT '1',
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_c_holiday_types` (`entity`,`code`)
) ENGINE=InnoDB AUTO_INCREMENT=41 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_c_hrm_department`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_c_hrm_department` (
  `rowid` int NOT NULL,
  `pos` tinyint NOT NULL DEFAULT '0',
  `code` varchar(16) NOT NULL,
  `label` varchar(128) DEFAULT NULL,
  `active` tinyint NOT NULL DEFAULT '1',
  PRIMARY KEY (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_c_hrm_function`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_c_hrm_function` (
  `rowid` int NOT NULL,
  `pos` tinyint NOT NULL DEFAULT '0',
  `code` varchar(16) NOT NULL,
  `label` varchar(128) DEFAULT NULL,
  `c_level` tinyint NOT NULL DEFAULT '0',
  `active` tinyint NOT NULL DEFAULT '1',
  PRIMARY KEY (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_c_hrm_public_holiday`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_c_hrm_public_holiday` (
  `id` int NOT NULL AUTO_INCREMENT,
  `entity` int NOT NULL DEFAULT '1',
  `fk_country` int DEFAULT NULL,
  `fk_departement` int DEFAULT NULL,
  `code` varchar(62) DEFAULT NULL,
  `dayrule` varchar(64) DEFAULT '',
  `day` int DEFAULT NULL,
  `month` int DEFAULT NULL,
  `year` int DEFAULT NULL,
  `active` int DEFAULT '1',
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_c_hrm_public_holiday` (`entity`,`code`),
  UNIQUE KEY `uk_c_hrm_public_holiday2` (`entity`,`fk_country`,`dayrule`,`day`,`month`,`year`)
) ENGINE=InnoDB AUTO_INCREMENT=74 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_c_incoterms`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_c_incoterms` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `code` varchar(3) NOT NULL,
  `label` varchar(100) DEFAULT NULL,
  `libelle` varchar(255) NOT NULL,
  `active` tinyint NOT NULL DEFAULT '1',
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_c_incoterms` (`code`)
) ENGINE=InnoDB AUTO_INCREMENT=13 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_c_input_method`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_c_input_method` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `code` varchar(30) DEFAULT NULL,
  `libelle` varchar(128) DEFAULT NULL,
  `active` tinyint NOT NULL DEFAULT '1',
  `module` varchar(32) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_c_input_method` (`code`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_c_input_reason`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_c_input_reason` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `code` varchar(30) DEFAULT NULL,
  `label` varchar(128) DEFAULT NULL,
  `active` tinyint NOT NULL DEFAULT '1',
  `module` varchar(32) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_c_input_reason` (`code`)
) ENGINE=InnoDB AUTO_INCREMENT=13 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_c_invoice_subtype`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_c_invoice_subtype` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `entity` int NOT NULL DEFAULT '1',
  `fk_country` int NOT NULL,
  `code` varchar(5) NOT NULL,
  `label` varchar(200) DEFAULT NULL,
  `active` tinyint NOT NULL DEFAULT '1',
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_c_invoice_subtype` (`entity`,`code`,`fk_country`)
) ENGINE=InnoDB AUTO_INCREMENT=25 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_c_lead_status`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_c_lead_status` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `code` varchar(10) DEFAULT NULL,
  `label` varchar(128) DEFAULT NULL,
  `position` int DEFAULT NULL,
  `percent` double(5,2) DEFAULT NULL,
  `active` tinyint NOT NULL DEFAULT '1',
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_c_lead_status_code` (`code`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_c_paiement`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_c_paiement` (
  `id` int NOT NULL AUTO_INCREMENT,
  `entity` int NOT NULL DEFAULT '1',
  `code` varchar(6) NOT NULL,
  `libelle` varchar(128) DEFAULT NULL,
  `type` smallint DEFAULT NULL,
  `active` tinyint NOT NULL DEFAULT '1',
  `accountancy_code` varchar(32) DEFAULT NULL,
  `module` varchar(32) DEFAULT NULL,
  `position` int NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_c_paiement_code` (`entity`,`code`)
) ENGINE=InnoDB AUTO_INCREMENT=106 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_c_paper_format`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_c_paper_format` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `code` varchar(16) NOT NULL,
  `label` varchar(128) NOT NULL,
  `width` float(6,2) DEFAULT '0.00',
  `height` float(6,2) DEFAULT '0.00',
  `unit` varchar(5) NOT NULL,
  `active` tinyint NOT NULL DEFAULT '1',
  `module` varchar(32) DEFAULT NULL,
  PRIMARY KEY (`rowid`)
) ENGINE=InnoDB AUTO_INCREMENT=226 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_c_payment_term`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_c_payment_term` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `entity` int NOT NULL DEFAULT '1',
  `code` varchar(16) DEFAULT NULL,
  `sortorder` smallint DEFAULT NULL,
  `active` tinyint DEFAULT '1',
  `libelle` varchar(255) DEFAULT NULL,
  `libelle_facture` text,
  `type_cdr` tinyint DEFAULT NULL,
  `nbjour` smallint DEFAULT NULL,
  `decalage` smallint DEFAULT NULL,
  `deposit_percent` varchar(63) DEFAULT NULL,
  `module` varchar(32) DEFAULT NULL,
  `position` int NOT NULL DEFAULT '0',
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_c_payment_term_code` (`entity`,`code`)
) ENGINE=InnoDB AUTO_INCREMENT=14 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_c_product_nature`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_c_product_nature` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `code` tinyint NOT NULL,
  `label` varchar(128) DEFAULT NULL,
  `active` tinyint NOT NULL DEFAULT '1',
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_c_product_nature` (`code`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_c_product_thirdparty_relation_type`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_c_product_thirdparty_relation_type` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `code` varchar(24) NOT NULL,
  `label` varchar(128) DEFAULT NULL,
  `active` tinyint NOT NULL DEFAULT '1',
  PRIMARY KEY (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_c_propalst`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_c_propalst` (
  `id` smallint NOT NULL,
  `code` varchar(12) NOT NULL,
  `label` varchar(128) DEFAULT NULL,
  `sortorder` smallint DEFAULT '0',
  `active` tinyint NOT NULL DEFAULT '1',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_c_propalst` (`code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_c_prospectcontactlevel`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_c_prospectcontactlevel` (
  `code` varchar(12) NOT NULL,
  `label` varchar(128) DEFAULT NULL,
  `sortorder` smallint DEFAULT NULL,
  `active` smallint NOT NULL DEFAULT '1',
  `module` varchar(32) DEFAULT NULL,
  PRIMARY KEY (`code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_c_prospectlevel`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_c_prospectlevel` (
  `code` varchar(12) NOT NULL,
  `label` varchar(128) DEFAULT NULL,
  `sortorder` smallint DEFAULT NULL,
  `active` smallint NOT NULL DEFAULT '1',
  `module` varchar(32) DEFAULT NULL,
  PRIMARY KEY (`code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_c_regions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_c_regions` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `code_region` int NOT NULL,
  `fk_pays` int NOT NULL,
  `cheflieu` varchar(50) DEFAULT NULL,
  `tncc` int DEFAULT NULL,
  `nom` varchar(100) DEFAULT NULL,
  `active` tinyint NOT NULL DEFAULT '1',
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_code_region` (`code_region`),
  KEY `idx_c_regions_fk_pays` (`fk_pays`),
  CONSTRAINT `fk_c_regions_fk_pays` FOREIGN KEY (`fk_pays`) REFERENCES `llx_c_country` (`rowid`)
) ENGINE=InnoDB AUTO_INCREMENT=311 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_c_revenuestamp`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_c_revenuestamp` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `fk_pays` int NOT NULL,
  `taux` double NOT NULL,
  `revenuestamp_type` varchar(16) NOT NULL DEFAULT 'fixed',
  `note` varchar(128) DEFAULT NULL,
  `active` tinyint NOT NULL DEFAULT '1',
  `accountancy_code_sell` varchar(32) DEFAULT NULL,
  `accountancy_code_buy` varchar(32) DEFAULT NULL,
  PRIMARY KEY (`rowid`)
) ENGINE=InnoDB AUTO_INCREMENT=22103 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_c_shipment_mode`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_c_shipment_mode` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `entity` int NOT NULL DEFAULT '1',
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `code` varchar(30) NOT NULL,
  `libelle` varchar(128) NOT NULL,
  `description` text,
  `tracking` varchar(255) DEFAULT NULL,
  `active` tinyint DEFAULT '0',
  `module` varchar(32) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_c_shipment_mode` (`code`,`entity`)
) ENGINE=InnoDB AUTO_INCREMENT=15 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_c_shipment_package_type`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_c_shipment_package_type` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `label` varchar(128) NOT NULL,
  `description` varchar(255) DEFAULT NULL,
  `active` int NOT NULL DEFAULT '1',
  `entity` int NOT NULL DEFAULT '1',
  PRIMARY KEY (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_c_socialnetworks`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_c_socialnetworks` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `entity` int NOT NULL DEFAULT '1',
  `code` varchar(100) DEFAULT NULL,
  `label` varchar(150) DEFAULT NULL,
  `url` text,
  `icon` varchar(20) DEFAULT NULL,
  `active` tinyint NOT NULL DEFAULT '1',
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `idx_c_socialnetworks_code_entity` (`entity`,`code`)
) ENGINE=InnoDB AUTO_INCREMENT=34 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_c_stcomm`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_c_stcomm` (
  `id` int NOT NULL,
  `code` varchar(24) NOT NULL,
  `libelle` varchar(128) DEFAULT NULL,
  `picto` varchar(128) DEFAULT NULL,
  `sortorder` smallint DEFAULT '0',
  `active` tinyint NOT NULL DEFAULT '1',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_c_stcomm` (`code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_c_stcommcontact`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_c_stcommcontact` (
  `id` int NOT NULL,
  `code` varchar(12) NOT NULL,
  `libelle` varchar(128) DEFAULT NULL,
  `picto` varchar(128) DEFAULT NULL,
  `active` tinyint NOT NULL DEFAULT '1',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_c_stcommcontact` (`code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_c_ticket_category`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_c_ticket_category` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `entity` int DEFAULT '1',
  `code` varchar(32) NOT NULL,
  `label` varchar(128) NOT NULL,
  `public` int DEFAULT '0',
  `use_default` int DEFAULT '1',
  `fk_parent` int NOT NULL DEFAULT '0',
  `force_severity` varchar(32) DEFAULT NULL,
  `description` varchar(255) DEFAULT NULL,
  `pos` int NOT NULL DEFAULT '0',
  `active` int DEFAULT '1',
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_code` (`code`,`entity`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_c_ticket_resolution`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_c_ticket_resolution` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `entity` int DEFAULT '1',
  `code` varchar(32) NOT NULL,
  `pos` varchar(32) NOT NULL,
  `label` varchar(128) NOT NULL,
  `active` int DEFAULT '1',
  `use_default` int DEFAULT '1',
  `description` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_code` (`code`,`entity`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_c_ticket_severity`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_c_ticket_severity` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `entity` int DEFAULT '1',
  `code` varchar(32) NOT NULL,
  `pos` varchar(32) NOT NULL,
  `label` varchar(128) NOT NULL,
  `color` varchar(10) DEFAULT NULL,
  `active` int DEFAULT '1',
  `use_default` int DEFAULT '1',
  `description` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_code` (`code`,`entity`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_c_ticket_type`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_c_ticket_type` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `entity` int DEFAULT '1',
  `code` varchar(32) NOT NULL,
  `pos` varchar(32) NOT NULL,
  `label` varchar(128) NOT NULL,
  `active` int DEFAULT '1',
  `use_default` int DEFAULT '1',
  `description` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_code` (`code`,`entity`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_c_transport_mode`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_c_transport_mode` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `entity` int NOT NULL DEFAULT '1',
  `code` varchar(3) NOT NULL,
  `label` varchar(255) NOT NULL,
  `active` tinyint NOT NULL DEFAULT '1',
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_c_transport_mode` (`code`,`entity`)
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_c_tva`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_c_tva` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `entity` int NOT NULL DEFAULT '1',
  `fk_pays` int NOT NULL,
  `fk_department_buyer` int DEFAULT NULL,
  `code` varchar(10) DEFAULT '',
  `type_vat` smallint NOT NULL DEFAULT '0',
  `taux` double NOT NULL,
  `localtax1` varchar(20) NOT NULL DEFAULT '0',
  `localtax1_type` varchar(10) NOT NULL DEFAULT '0',
  `localtax2` varchar(20) NOT NULL DEFAULT '0',
  `localtax2_type` varchar(10) NOT NULL DEFAULT '0',
  `use_default` tinyint DEFAULT '0',
  `recuperableonly` int NOT NULL DEFAULT '0',
  `note` varchar(128) DEFAULT NULL,
  `active` tinyint NOT NULL DEFAULT '1',
  `accountancy_code_sell` varchar(32) DEFAULT NULL,
  `accountancy_code_buy` varchar(32) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_c_tva_id` (`entity`,`fk_pays`,`code`,`taux`,`recuperableonly`),
  KEY `idx_tva_fk_department_buyer` (`fk_department_buyer`),
  CONSTRAINT `fk_tva_fk_department_buyer` FOREIGN KEY (`fk_department_buyer`) REFERENCES `llx_c_departements` (`rowid`)
) ENGINE=InnoDB AUTO_INCREMENT=232 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_c_type_contact`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_c_type_contact` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `element` varchar(64) NOT NULL,
  `source` varchar(8) NOT NULL DEFAULT 'external',
  `code` varchar(32) NOT NULL,
  `libelle` varchar(128) NOT NULL,
  `active` tinyint NOT NULL DEFAULT '1',
  `module` varchar(32) DEFAULT NULL,
  `position` int NOT NULL DEFAULT '0',
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_c_type_contact_id` (`element`,`source`,`code`),
  KEY `idx_c_type_contact_code` (`code`)
) ENGINE=InnoDB AUTO_INCREMENT=110124 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_c_type_fees`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_c_type_fees` (
  `id` int NOT NULL AUTO_INCREMENT,
  `code` varchar(12) NOT NULL,
  `label` varchar(128) DEFAULT NULL,
  `type` int DEFAULT '0',
  `accountancy_code` varchar(32) DEFAULT NULL,
  `active` tinyint NOT NULL DEFAULT '1',
  `module` varchar(32) DEFAULT NULL,
  `position` int NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_c_type_fees` (`code`)
) ENGINE=InnoDB AUTO_INCREMENT=26 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_c_type_resource`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_c_type_resource` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `code` varchar(32) NOT NULL,
  `label` varchar(128) NOT NULL,
  `active` tinyint NOT NULL DEFAULT '1',
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_c_type_resource_id` (`label`,`code`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_c_typent`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_c_typent` (
  `id` int NOT NULL,
  `code` varchar(12) NOT NULL,
  `libelle` varchar(128) DEFAULT NULL,
  `fk_country` int DEFAULT NULL,
  `active` tinyint NOT NULL DEFAULT '1',
  `module` varchar(32) DEFAULT NULL,
  `position` int NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_c_typent` (`code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_c_units`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_c_units` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `code` varchar(3) DEFAULT NULL,
  `sortorder` smallint DEFAULT NULL,
  `scale` int DEFAULT NULL,
  `label` varchar(128) DEFAULT NULL,
  `short_label` varchar(5) DEFAULT NULL,
  `unit_type` varchar(10) DEFAULT NULL,
  `active` tinyint NOT NULL DEFAULT '1',
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_c_units_code` (`code`)
) ENGINE=InnoDB AUTO_INCREMENT=37 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_c_ziptown`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_c_ziptown` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `code` varchar(5) DEFAULT NULL,
  `fk_county` int DEFAULT NULL,
  `fk_pays` int NOT NULL DEFAULT '0',
  `zip` varchar(10) NOT NULL,
  `town` varchar(180) NOT NULL,
  `town_up` varchar(180) DEFAULT NULL,
  `active` tinyint NOT NULL DEFAULT '1',
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_ziptown_fk_pays` (`zip`,`town`,`fk_pays`),
  KEY `idx_c_ziptown_fk_county` (`fk_county`),
  KEY `idx_c_ziptown_fk_pays` (`fk_pays`),
  KEY `idx_c_ziptown_zip` (`zip`),
  CONSTRAINT `fk_c_ziptown_fk_county` FOREIGN KEY (`fk_county`) REFERENCES `llx_c_departements` (`rowid`),
  CONSTRAINT `fk_c_ziptown_fk_pays` FOREIGN KEY (`fk_pays`) REFERENCES `llx_c_country` (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_categorie`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_categorie` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `entity` int NOT NULL DEFAULT '1',
  `fk_parent` int NOT NULL DEFAULT '0',
  `label` varchar(180) CHARACTER SET utf8mb3 COLLATE utf8mb3_unicode_ci NOT NULL,
  `ref_ext` varchar(255) CHARACTER SET utf8mb3 COLLATE utf8mb3_unicode_ci DEFAULT NULL,
  `type` int NOT NULL DEFAULT '1',
  `description` text CHARACTER SET utf8mb3 COLLATE utf8mb3_unicode_ci,
  `color` varchar(8) CHARACTER SET utf8mb3 COLLATE utf8mb3_unicode_ci DEFAULT NULL,
  `position` int DEFAULT '0',
  `fk_soc` int DEFAULT NULL,
  `visible` tinyint NOT NULL DEFAULT '1',
  `date_creation` datetime DEFAULT NULL,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_user_creat` int DEFAULT NULL,
  `fk_user_modif` int DEFAULT NULL,
  `import_key` varchar(14) CHARACTER SET utf8mb3 COLLATE utf8mb3_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_categorie_ref` (`entity`,`fk_parent`,`label`,`type`)
) ENGINE=InnoDB AUTO_INCREMENT=40 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_categorie_account`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_categorie_account` (
  `fk_categorie` int NOT NULL,
  `fk_account` int NOT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`fk_categorie`,`fk_account`),
  KEY `idx_categorie_account_fk_categorie` (`fk_categorie`),
  KEY `idx_categorie_account_fk_account` (`fk_account`),
  CONSTRAINT `fk_categorie_account_categorie_rowid` FOREIGN KEY (`fk_categorie`) REFERENCES `llx_categorie` (`rowid`),
  CONSTRAINT `fk_categorie_account_fk_account` FOREIGN KEY (`fk_account`) REFERENCES `llx_bank_account` (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_categorie_actioncomm`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_categorie_actioncomm` (
  `fk_categorie` int NOT NULL,
  `fk_actioncomm` int NOT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`fk_categorie`,`fk_actioncomm`),
  KEY `idx_categorie_actioncomm_fk_categorie` (`fk_categorie`),
  KEY `idx_categorie_actioncomm_fk_actioncomm` (`fk_actioncomm`),
  CONSTRAINT `fk_categorie_actioncomm_categorie_rowid` FOREIGN KEY (`fk_categorie`) REFERENCES `llx_categorie` (`rowid`),
  CONSTRAINT `fk_categorie_actioncomm_fk_actioncomm` FOREIGN KEY (`fk_actioncomm`) REFERENCES `llx_actioncomm` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_categorie_contact`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_categorie_contact` (
  `fk_categorie` int NOT NULL,
  `fk_socpeople` int NOT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`fk_categorie`,`fk_socpeople`),
  KEY `idx_categorie_contact_fk_categorie` (`fk_categorie`),
  KEY `idx_categorie_contact_fk_socpeople` (`fk_socpeople`),
  CONSTRAINT `fk_categorie_contact_categorie_rowid` FOREIGN KEY (`fk_categorie`) REFERENCES `llx_categorie` (`rowid`),
  CONSTRAINT `fk_categorie_contact_fk_socpeople` FOREIGN KEY (`fk_socpeople`) REFERENCES `llx_socpeople` (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_categorie_fournisseur`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_categorie_fournisseur` (
  `fk_categorie` int NOT NULL,
  `fk_soc` int NOT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`fk_categorie`,`fk_soc`),
  KEY `idx_categorie_fournisseur_fk_categorie` (`fk_categorie`),
  KEY `idx_categorie_fournisseur_fk_societe` (`fk_soc`),
  CONSTRAINT `fk_categorie_fournisseur_categorie_rowid` FOREIGN KEY (`fk_categorie`) REFERENCES `llx_categorie` (`rowid`),
  CONSTRAINT `fk_categorie_fournisseur_fk_soc` FOREIGN KEY (`fk_soc`) REFERENCES `llx_societe` (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_categorie_invoice`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_categorie_invoice` (
  `fk_categorie` int NOT NULL,
  `fk_invoice` int NOT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`fk_categorie`,`fk_invoice`),
  KEY `idx_categorie_invoice_fk_categorie` (`fk_categorie`),
  KEY `idx_categorie_invoice_fk_invoice` (`fk_invoice`),
  CONSTRAINT `fk_categorie_invoice_categorie_rowid` FOREIGN KEY (`fk_categorie`) REFERENCES `llx_categorie` (`rowid`),
  CONSTRAINT `fk_categorie_invoice_fk_invoice_rowid` FOREIGN KEY (`fk_invoice`) REFERENCES `llx_facture` (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_categorie_lang`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_categorie_lang` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `fk_category` int NOT NULL DEFAULT '0',
  `lang` varchar(5) NOT NULL DEFAULT '0',
  `label` varchar(255) NOT NULL,
  `description` text,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_category_lang` (`fk_category`,`lang`),
  CONSTRAINT `fk_category_lang_fk_category` FOREIGN KEY (`fk_category`) REFERENCES `llx_categorie` (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_categorie_member`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_categorie_member` (
  `fk_categorie` int NOT NULL,
  `fk_member` int NOT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`fk_categorie`,`fk_member`),
  KEY `idx_categorie_member_fk_categorie` (`fk_categorie`),
  KEY `idx_categorie_member_fk_member` (`fk_member`),
  CONSTRAINT `fk_categorie_member_categorie_rowid` FOREIGN KEY (`fk_categorie`) REFERENCES `llx_categorie` (`rowid`),
  CONSTRAINT `fk_categorie_member_member_rowid` FOREIGN KEY (`fk_member`) REFERENCES `llx_adherent` (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_categorie_order`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_categorie_order` (
  `fk_categorie` int NOT NULL,
  `fk_order` int NOT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`fk_categorie`,`fk_order`),
  KEY `idx_categorie_order_fk_categorie` (`fk_categorie`),
  KEY `idx_categorie_order_fk_order` (`fk_order`),
  CONSTRAINT `fk_categorie_order_categorie_rowid` FOREIGN KEY (`fk_categorie`) REFERENCES `llx_categorie` (`rowid`),
  CONSTRAINT `fk_categorie_order_fk_order_rowid` FOREIGN KEY (`fk_order`) REFERENCES `llx_commande` (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_categorie_product`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_categorie_product` (
  `fk_categorie` int NOT NULL,
  `fk_product` int NOT NULL,
  `import_key` varchar(14) CHARACTER SET utf8mb3 COLLATE utf8mb3_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`fk_categorie`,`fk_product`),
  KEY `idx_categorie_product_fk_categorie` (`fk_categorie`),
  KEY `idx_categorie_product_fk_product` (`fk_product`),
  CONSTRAINT `fk_categorie_product_categorie_rowid` FOREIGN KEY (`fk_categorie`) REFERENCES `llx_categorie` (`rowid`),
  CONSTRAINT `fk_categorie_product_product_rowid` FOREIGN KEY (`fk_product`) REFERENCES `llx_product` (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_categorie_project`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_categorie_project` (
  `fk_categorie` int NOT NULL,
  `fk_project` int NOT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`fk_categorie`,`fk_project`),
  KEY `idx_categorie_project_fk_categorie` (`fk_categorie`),
  KEY `idx_categorie_project_fk_project` (`fk_project`),
  CONSTRAINT `fk_categorie_project_categorie_rowid` FOREIGN KEY (`fk_categorie`) REFERENCES `llx_categorie` (`rowid`),
  CONSTRAINT `fk_categorie_project_fk_project_rowid` FOREIGN KEY (`fk_project`) REFERENCES `llx_projet` (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_categorie_societe`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_categorie_societe` (
  `fk_categorie` int NOT NULL,
  `fk_soc` int NOT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`fk_categorie`,`fk_soc`),
  KEY `idx_categorie_societe_fk_categorie` (`fk_categorie`),
  KEY `idx_categorie_societe_fk_societe` (`fk_soc`),
  CONSTRAINT `fk_categorie_societe_categorie_rowid` FOREIGN KEY (`fk_categorie`) REFERENCES `llx_categorie` (`rowid`),
  CONSTRAINT `fk_categorie_societe_fk_soc` FOREIGN KEY (`fk_soc`) REFERENCES `llx_societe` (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_categorie_supplier_invoice`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_categorie_supplier_invoice` (
  `fk_categorie` int NOT NULL,
  `fk_supplier_invoice` int NOT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`fk_categorie`,`fk_supplier_invoice`),
  KEY `idx_categorie_supplier_invoice_fk_categorie` (`fk_categorie`),
  KEY `idx_categorie_supplier_invoice_fk_supplier_invoice` (`fk_supplier_invoice`),
  CONSTRAINT `fk_categorie_supplier_invoice_categorie_rowid` FOREIGN KEY (`fk_categorie`) REFERENCES `llx_categorie` (`rowid`),
  CONSTRAINT `fk_categorie_supplier_invoice_fk_supplier_invoice_rowid` FOREIGN KEY (`fk_supplier_invoice`) REFERENCES `llx_facture_fourn` (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_categorie_supplier_order`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_categorie_supplier_order` (
  `fk_categorie` int NOT NULL,
  `fk_supplier_order` int NOT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`fk_categorie`,`fk_supplier_order`),
  KEY `idx_categorie_supplier_order_fk_categorie` (`fk_categorie`),
  KEY `idx_categorie_supplier_order_fk_supplier_order` (`fk_supplier_order`),
  CONSTRAINT `fk_categorie_supplier_order_categorie_rowid` FOREIGN KEY (`fk_categorie`) REFERENCES `llx_categorie` (`rowid`),
  CONSTRAINT `fk_categorie_supplier_order_fk_supplier_order_rowid` FOREIGN KEY (`fk_supplier_order`) REFERENCES `llx_commande_fournisseur` (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_categorie_ticket`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_categorie_ticket` (
  `fk_categorie` int NOT NULL,
  `fk_ticket` int NOT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`fk_categorie`,`fk_ticket`),
  KEY `idx_categorie_ticket_fk_categorie` (`fk_categorie`),
  KEY `idx_categorie_ticket_fk_ticket` (`fk_ticket`),
  CONSTRAINT `fk_categorie_ticket_categorie_rowid` FOREIGN KEY (`fk_categorie`) REFERENCES `llx_categorie` (`rowid`),
  CONSTRAINT `fk_categorie_ticket_ticket_rowid` FOREIGN KEY (`fk_ticket`) REFERENCES `llx_ticket` (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_categorie_user`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_categorie_user` (
  `fk_categorie` int NOT NULL,
  `fk_user` int NOT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`fk_categorie`,`fk_user`),
  KEY `idx_categorie_user_fk_categorie` (`fk_categorie`),
  KEY `idx_categorie_user_fk_user` (`fk_user`),
  CONSTRAINT `fk_categorie_user_categorie_rowid` FOREIGN KEY (`fk_categorie`) REFERENCES `llx_categorie` (`rowid`),
  CONSTRAINT `fk_categorie_user_fk_user` FOREIGN KEY (`fk_user`) REFERENCES `llx_user` (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_categorie_warehouse`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_categorie_warehouse` (
  `fk_categorie` int NOT NULL,
  `fk_warehouse` int NOT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`fk_categorie`,`fk_warehouse`),
  KEY `idx_categorie_warehouse_fk_categorie` (`fk_categorie`),
  KEY `idx_categorie_warehouse_fk_warehouse` (`fk_warehouse`),
  CONSTRAINT `fk_categorie_warehouse_categorie_rowid` FOREIGN KEY (`fk_categorie`) REFERENCES `llx_categorie` (`rowid`),
  CONSTRAINT `fk_categorie_warehouse_fk_warehouse_rowid` FOREIGN KEY (`fk_warehouse`) REFERENCES `llx_entrepot` (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_categories_extrafields`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_categories_extrafields` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_object` int NOT NULL,
  `import_key` varchar(14) CHARACTER SET utf8mb3 COLLATE utf8mb3_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_categories_extrafields` (`fk_object`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_category_bankline`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_category_bankline` (
  `lineid` int NOT NULL,
  `fk_categ` int NOT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  UNIQUE KEY `uk_category_bankline_lineid` (`lineid`,`fk_categ`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_chargesociales`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_chargesociales` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `ref` varchar(16) DEFAULT NULL,
  `date_ech` datetime NOT NULL,
  `libelle` varchar(80) NOT NULL,
  `entity` int NOT NULL DEFAULT '1',
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `date_creation` datetime DEFAULT NULL,
  `date_valid` datetime DEFAULT NULL,
  `fk_user` int DEFAULT NULL,
  `fk_user_author` int DEFAULT NULL,
  `fk_user_modif` int DEFAULT NULL,
  `fk_user_valid` int DEFAULT NULL,
  `fk_type` int NOT NULL,
  `fk_account` int DEFAULT NULL,
  `fk_mode_reglement` int DEFAULT NULL,
  `amount` double(24,8) NOT NULL DEFAULT '0.00000000',
  `paye` smallint NOT NULL DEFAULT '0',
  `periode` date DEFAULT NULL,
  `fk_projet` int DEFAULT NULL,
  `note_private` text,
  `note_public` text,
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  KEY `idx_chargesociales_fk_type` (`fk_type`),
  KEY `idx_chargesociales_fk_account` (`fk_account`),
  KEY `idx_chargesociales_fk_mode_reglement` (`fk_mode_reglement`),
  KEY `idx_chargesociales_fk_user_author` (`fk_user_author`),
  KEY `idx_chargesociales_fk_user_modif` (`fk_user_modif`),
  KEY `idx_chargesociales_fk_user_valid` (`fk_user_valid`),
  KEY `idx_chargesociales_fk_projet` (`fk_projet`),
  KEY `idx_chargesociales_fk_user` (`fk_user`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_commande`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_commande` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `ref` varchar(30) NOT NULL,
  `entity` int NOT NULL DEFAULT '1',
  `ref_ext` varchar(255) DEFAULT NULL,
  `ref_client` varchar(255) DEFAULT NULL,
  `fk_soc` int NOT NULL,
  `fk_projet` int DEFAULT NULL,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `date_creation` datetime DEFAULT NULL,
  `date_valid` datetime DEFAULT NULL,
  `date_cloture` datetime DEFAULT NULL,
  `date_commande` date DEFAULT NULL,
  `fk_user_author` int DEFAULT NULL,
  `fk_user_modif` int DEFAULT NULL,
  `fk_user_valid` int DEFAULT NULL,
  `fk_user_cloture` int DEFAULT NULL,
  `source` smallint DEFAULT NULL,
  `fk_statut` smallint DEFAULT '0',
  `amount_ht` double(24,8) DEFAULT '0.00000000',
  `remise_percent` double DEFAULT '0',
  `remise_absolue` double DEFAULT '0',
  `remise` double DEFAULT '0',
  `total_tva` double(24,8) DEFAULT '0.00000000',
  `localtax1` double(24,8) DEFAULT '0.00000000',
  `localtax2` double(24,8) DEFAULT '0.00000000',
  `revenuestamp` double(24,8) DEFAULT '0.00000000',
  `total_ht` double(24,8) DEFAULT '0.00000000',
  `total_ttc` double(24,8) DEFAULT '0.00000000',
  `signed_status` smallint DEFAULT NULL,
  `note_private` text,
  `note_public` text,
  `model_pdf` varchar(255) DEFAULT NULL,
  `last_main_doc` varchar(255) DEFAULT NULL,
  `module_source` varchar(32) DEFAULT NULL,
  `pos_source` varchar(32) DEFAULT NULL,
  `facture` tinyint DEFAULT '0',
  `fk_account` int DEFAULT NULL,
  `fk_currency` varchar(3) DEFAULT NULL,
  `fk_cond_reglement` int DEFAULT NULL,
  `deposit_percent` varchar(63) DEFAULT NULL,
  `fk_mode_reglement` int DEFAULT NULL,
  `date_livraison` datetime DEFAULT NULL,
  `fk_shipping_method` int DEFAULT NULL,
  `fk_warehouse` int DEFAULT NULL,
  `fk_availability` int DEFAULT NULL,
  `fk_input_reason` int DEFAULT NULL,
  `fk_delivery_address` int DEFAULT NULL,
  `fk_incoterms` int DEFAULT NULL,
  `location_incoterms` varchar(255) DEFAULT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  `extraparams` varchar(255) DEFAULT NULL,
  `fk_multicurrency` int DEFAULT NULL,
  `multicurrency_code` varchar(3) DEFAULT NULL,
  `multicurrency_tx` double(24,8) DEFAULT '1.00000000',
  `multicurrency_total_ht` double(24,8) DEFAULT '0.00000000',
  `multicurrency_total_tva` double(24,8) DEFAULT '0.00000000',
  `multicurrency_total_ttc` double(24,8) DEFAULT '0.00000000',
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_commande_ref` (`ref`,`entity`),
  KEY `idx_commande_fk_soc` (`fk_soc`),
  KEY `idx_commande_fk_user_author` (`fk_user_author`),
  KEY `idx_commande_fk_user_valid` (`fk_user_valid`),
  KEY `idx_commande_fk_user_cloture` (`fk_user_cloture`),
  KEY `idx_commande_fk_projet` (`fk_projet`),
  KEY `idx_commande_fk_account` (`fk_account`),
  KEY `idx_commande_fk_currency` (`fk_currency`),
  CONSTRAINT `fk_commande_fk_projet` FOREIGN KEY (`fk_projet`) REFERENCES `llx_projet` (`rowid`),
  CONSTRAINT `fk_commande_fk_soc` FOREIGN KEY (`fk_soc`) REFERENCES `llx_societe` (`rowid`),
  CONSTRAINT `fk_commande_fk_user_author` FOREIGN KEY (`fk_user_author`) REFERENCES `llx_user` (`rowid`),
  CONSTRAINT `fk_commande_fk_user_cloture` FOREIGN KEY (`fk_user_cloture`) REFERENCES `llx_user` (`rowid`),
  CONSTRAINT `fk_commande_fk_user_valid` FOREIGN KEY (`fk_user_valid`) REFERENCES `llx_user` (`rowid`)
) ENGINE=InnoDB AUTO_INCREMENT=18 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_commande_extrafields`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_commande_extrafields` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_object` int NOT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_commande_extrafields` (`fk_object`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_commande_fournisseur`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_commande_fournisseur` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `ref` varchar(180) NOT NULL,
  `entity` int NOT NULL DEFAULT '1',
  `ref_ext` varchar(255) DEFAULT NULL,
  `ref_supplier` varchar(255) DEFAULT NULL,
  `fk_soc` int NOT NULL,
  `fk_projet` int DEFAULT '0',
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `date_creation` datetime DEFAULT NULL,
  `date_valid` datetime DEFAULT NULL,
  `date_approve` datetime DEFAULT NULL,
  `date_approve2` datetime DEFAULT NULL,
  `date_commande` date DEFAULT NULL,
  `fk_user_author` int DEFAULT NULL,
  `fk_user_modif` int DEFAULT NULL,
  `fk_user_valid` int DEFAULT NULL,
  `fk_user_approve` int DEFAULT NULL,
  `fk_user_approve2` int DEFAULT NULL,
  `source` smallint NOT NULL,
  `fk_statut` smallint DEFAULT '0',
  `billed` smallint DEFAULT '0',
  `amount_ht` double(24,8) DEFAULT '0.00000000',
  `remise_percent` double DEFAULT '0',
  `remise` double DEFAULT '0',
  `total_tva` double(24,8) DEFAULT '0.00000000',
  `localtax1` double(24,8) DEFAULT '0.00000000',
  `localtax2` double(24,8) DEFAULT '0.00000000',
  `total_ht` double(24,8) DEFAULT '0.00000000',
  `total_ttc` double(24,8) DEFAULT '0.00000000',
  `note_private` text,
  `note_public` text,
  `model_pdf` varchar(255) DEFAULT NULL,
  `last_main_doc` varchar(255) DEFAULT NULL,
  `date_livraison` datetime DEFAULT NULL,
  `fk_account` int DEFAULT NULL,
  `fk_cond_reglement` int DEFAULT NULL,
  `fk_mode_reglement` int DEFAULT NULL,
  `fk_input_method` int DEFAULT '0',
  `fk_incoterms` int DEFAULT NULL,
  `location_incoterms` varchar(255) DEFAULT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  `extraparams` varchar(255) DEFAULT NULL,
  `fk_multicurrency` int DEFAULT NULL,
  `multicurrency_code` varchar(3) DEFAULT NULL,
  `multicurrency_tx` double(24,8) DEFAULT '1.00000000',
  `multicurrency_total_ht` double(24,8) DEFAULT '0.00000000',
  `multicurrency_total_tva` double(24,8) DEFAULT '0.00000000',
  `multicurrency_total_ttc` double(24,8) DEFAULT '0.00000000',
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_commande_fournisseur_ref` (`ref`,`entity`),
  KEY `idx_commande_fournisseur_fk_soc` (`fk_soc`),
  KEY `billed` (`billed`),
  CONSTRAINT `fk_commande_fournisseur_fk_soc` FOREIGN KEY (`fk_soc`) REFERENCES `llx_societe` (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_commande_fournisseur_extrafields`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_commande_fournisseur_extrafields` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_object` int NOT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_commande_fournisseur_extrafields` (`fk_object`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_commande_fournisseur_log`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_commande_fournisseur_log` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `datelog` datetime NOT NULL,
  `fk_commande` int NOT NULL,
  `fk_statut` smallint NOT NULL,
  `fk_user` int NOT NULL,
  `comment` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_commande_fournisseurdet`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_commande_fournisseurdet` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `fk_commande` int NOT NULL,
  `fk_parent_line` int DEFAULT NULL,
  `fk_product` int DEFAULT NULL,
  `ref` varchar(128) DEFAULT NULL,
  `label` varchar(255) DEFAULT NULL,
  `description` text,
  `vat_src_code` varchar(10) DEFAULT '',
  `tva_tx` double(7,4) DEFAULT '0.0000',
  `localtax1_tx` double(7,4) DEFAULT '0.0000',
  `localtax1_type` varchar(10) DEFAULT NULL,
  `localtax2_tx` double(7,4) DEFAULT '0.0000',
  `localtax2_type` varchar(10) DEFAULT NULL,
  `qty` double DEFAULT NULL,
  `remise_percent` double DEFAULT '0',
  `remise` double DEFAULT '0',
  `subprice` double(24,8) DEFAULT '0.00000000',
  `subprice_ttc` double(24,8) DEFAULT '0.00000000',
  `total_ht` double(24,8) DEFAULT '0.00000000',
  `total_tva` double(24,8) DEFAULT '0.00000000',
  `total_localtax1` double(24,8) DEFAULT '0.00000000',
  `total_localtax2` double(24,8) DEFAULT '0.00000000',
  `total_ttc` double(24,8) DEFAULT '0.00000000',
  `product_type` int DEFAULT '0',
  `date_start` datetime DEFAULT NULL,
  `date_end` datetime DEFAULT NULL,
  `info_bits` int DEFAULT '0',
  `special_code` int DEFAULT '0',
  `rang` int DEFAULT '0',
  `import_key` varchar(14) DEFAULT NULL,
  `fk_unit` int DEFAULT NULL,
  `fk_multicurrency` int DEFAULT NULL,
  `multicurrency_code` varchar(3) DEFAULT NULL,
  `multicurrency_subprice` double(24,8) DEFAULT '0.00000000',
  `multicurrency_subprice_ttc` double(24,8) DEFAULT '0.00000000',
  `multicurrency_total_ht` double(24,8) DEFAULT '0.00000000',
  `multicurrency_total_tva` double(24,8) DEFAULT '0.00000000',
  `multicurrency_total_ttc` double(24,8) DEFAULT '0.00000000',
  `extraparams` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  KEY `fk_commande_fournisseurdet_fk_unit` (`fk_unit`),
  KEY `idx_commande_fournisseurdet_fk_commande` (`fk_commande`),
  KEY `idx_commande_fournisseurdet_fk_product` (`fk_product`),
  CONSTRAINT `fk_commande_fournisseurdet_fk_unit` FOREIGN KEY (`fk_unit`) REFERENCES `llx_c_units` (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_commande_fournisseurdet_extrafields`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_commande_fournisseurdet_extrafields` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_object` int NOT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_commande_fournisseurdet_extrafields` (`fk_object`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_commandedet`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_commandedet` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `fk_commande` int NOT NULL,
  `fk_parent_line` int DEFAULT NULL,
  `fk_product` int DEFAULT NULL,
  `label` varchar(255) DEFAULT NULL,
  `description` text,
  `vat_src_code` varchar(10) DEFAULT '',
  `tva_tx` double(7,4) DEFAULT NULL,
  `localtax1_tx` double(7,4) DEFAULT '0.0000',
  `localtax1_type` varchar(10) DEFAULT NULL,
  `localtax2_tx` double(7,4) DEFAULT '0.0000',
  `localtax2_type` varchar(10) DEFAULT NULL,
  `qty` double DEFAULT NULL,
  `remise_percent` double DEFAULT '0',
  `remise` double DEFAULT '0',
  `fk_remise_except` int DEFAULT NULL,
  `price` double DEFAULT NULL,
  `subprice` double(24,8) DEFAULT '0.00000000',
  `subprice_ttc` double(24,8) DEFAULT '0.00000000',
  `total_ht` double(24,8) DEFAULT '0.00000000',
  `total_tva` double(24,8) DEFAULT '0.00000000',
  `total_localtax1` double(24,8) DEFAULT '0.00000000',
  `total_localtax2` double(24,8) DEFAULT '0.00000000',
  `total_ttc` double(24,8) DEFAULT '0.00000000',
  `product_type` int DEFAULT '0',
  `date_start` datetime DEFAULT NULL,
  `date_end` datetime DEFAULT NULL,
  `info_bits` int DEFAULT '0',
  `buy_price_ht` double(24,8) DEFAULT '0.00000000',
  `fk_product_fournisseur_price` int DEFAULT NULL,
  `special_code` int DEFAULT '0',
  `rang` int DEFAULT '0',
  `fk_unit` int DEFAULT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  `ref_ext` varchar(255) DEFAULT NULL,
  `fk_commandefourndet` int DEFAULT NULL,
  `fk_multicurrency` int DEFAULT NULL,
  `multicurrency_code` varchar(3) DEFAULT NULL,
  `multicurrency_subprice` double(24,8) DEFAULT '0.00000000',
  `multicurrency_subprice_ttc` double(24,8) DEFAULT '0.00000000',
  `multicurrency_total_ht` double(24,8) DEFAULT '0.00000000',
  `multicurrency_total_tva` double(24,8) DEFAULT '0.00000000',
  `multicurrency_total_ttc` double(24,8) DEFAULT '0.00000000',
  `extraparams` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  KEY `idx_commandedet_fk_commande` (`fk_commande`),
  KEY `idx_commandedet_fk_product` (`fk_product`),
  KEY `fk_commandedet_fk_unit` (`fk_unit`),
  KEY `fk_commandedet_fk_commandefourndet` (`fk_commandefourndet`),
  CONSTRAINT `fk_commandedet_fk_commande` FOREIGN KEY (`fk_commande`) REFERENCES `llx_commande` (`rowid`),
  CONSTRAINT `fk_commandedet_fk_commandefourndet` FOREIGN KEY (`fk_commandefourndet`) REFERENCES `llx_commande_fournisseurdet` (`rowid`),
  CONSTRAINT `fk_commandedet_fk_unit` FOREIGN KEY (`fk_unit`) REFERENCES `llx_c_units` (`rowid`)
) ENGINE=InnoDB AUTO_INCREMENT=23 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_commandedet_extrafields`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_commandedet_extrafields` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_object` int NOT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_commandedet_extrafields` (`fk_object`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_comment`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_comment` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `datec` datetime DEFAULT NULL,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `description` text NOT NULL,
  `fk_user_author` int DEFAULT NULL,
  `fk_user_modif` int DEFAULT NULL,
  `fk_element` int DEFAULT NULL,
  `element_type` varchar(50) DEFAULT NULL,
  `entity` int DEFAULT '1',
  `import_key` varchar(125) DEFAULT NULL,
  PRIMARY KEY (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_const`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_const` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `name` varchar(180) NOT NULL,
  `entity` int NOT NULL DEFAULT '1',
  `value` text NOT NULL,
  `type` varchar(64) DEFAULT 'string',
  `visible` tinyint NOT NULL DEFAULT '1',
  `note` text,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_const` (`name`,`entity`)
) ENGINE=InnoDB AUTO_INCREMENT=316 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_contrat`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_contrat` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `ref` varchar(255) DEFAULT NULL,
  `ref_customer` varchar(255) DEFAULT NULL,
  `ref_supplier` varchar(255) DEFAULT NULL,
  `ref_ext` varchar(255) DEFAULT NULL,
  `entity` int NOT NULL DEFAULT '1',
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `datec` datetime DEFAULT NULL,
  `date_contrat` datetime DEFAULT NULL,
  `statut` smallint DEFAULT '0',
  `fin_validite` datetime DEFAULT NULL,
  `date_cloture` datetime DEFAULT NULL,
  `fk_soc` int NOT NULL,
  `fk_projet` int DEFAULT NULL,
  `fk_commercial_signature` int DEFAULT NULL,
  `fk_commercial_suivi` int DEFAULT NULL,
  `fk_user_author` int NOT NULL DEFAULT '0',
  `fk_user_modif` int DEFAULT NULL,
  `fk_user_cloture` int DEFAULT NULL,
  `total_tva` double(24,8) DEFAULT '0.00000000',
  `localtax1` double(24,8) DEFAULT '0.00000000',
  `localtax2` double(24,8) DEFAULT '0.00000000',
  `revenuestamp` double(24,8) DEFAULT '0.00000000',
  `total_ht` double(24,8) DEFAULT '0.00000000',
  `total_ttc` double(24,8) DEFAULT '0.00000000',
  `denormalized_lower_planned_end_date` datetime DEFAULT NULL,
  `signed_status` smallint DEFAULT NULL,
  `online_sign_ip` varchar(48) DEFAULT NULL,
  `online_sign_name` varchar(64) DEFAULT NULL,
  `note_private` text,
  `note_public` text,
  `model_pdf` varchar(255) DEFAULT NULL,
  `last_main_doc` varchar(255) DEFAULT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  `extraparams` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_contrat_ref` (`ref`,`entity`),
  KEY `idx_contrat_fk_soc` (`fk_soc`),
  KEY `idx_contrat_fk_user_author` (`fk_user_author`),
  CONSTRAINT `fk_contrat_fk_soc` FOREIGN KEY (`fk_soc`) REFERENCES `llx_societe` (`rowid`),
  CONSTRAINT `fk_contrat_user_author` FOREIGN KEY (`fk_user_author`) REFERENCES `llx_user` (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_contrat_extrafields`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_contrat_extrafields` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_object` int NOT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_contrat_extrafields` (`fk_object`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_contratdet`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_contratdet` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_contrat` int NOT NULL,
  `fk_product` int DEFAULT NULL,
  `statut` smallint DEFAULT '0',
  `label` text,
  `description` text,
  `fk_remise_except` int DEFAULT NULL,
  `date_commande` datetime DEFAULT NULL,
  `date_ouverture_prevue` datetime DEFAULT NULL,
  `date_ouverture` datetime DEFAULT NULL,
  `date_fin_validite` datetime DEFAULT NULL,
  `date_cloture` datetime DEFAULT NULL,
  `vat_src_code` varchar(10) DEFAULT '',
  `tva_tx` double(7,4) DEFAULT '0.0000',
  `localtax1_tx` double(7,4) DEFAULT '0.0000',
  `localtax1_type` varchar(10) DEFAULT NULL,
  `localtax2_tx` double(7,4) DEFAULT '0.0000',
  `localtax2_type` varchar(10) DEFAULT NULL,
  `qty` double NOT NULL,
  `remise_percent` double DEFAULT '0',
  `subprice` double(24,8) DEFAULT '0.00000000',
  `subprice_ttc` double(24,8) DEFAULT '0.00000000',
  `total_ht` double(24,8) DEFAULT '0.00000000',
  `total_tva` double(24,8) DEFAULT '0.00000000',
  `total_localtax1` double(24,8) DEFAULT '0.00000000',
  `total_localtax2` double(24,8) DEFAULT '0.00000000',
  `total_ttc` double(24,8) DEFAULT '0.00000000',
  `product_type` int DEFAULT '1',
  `info_bits` int DEFAULT '0',
  `rang` int DEFAULT '0',
  `buy_price_ht` double(24,8) DEFAULT NULL,
  `fk_product_fournisseur_price` int DEFAULT NULL,
  `fk_user_author` int NOT NULL DEFAULT '0',
  `fk_user_ouverture` int DEFAULT NULL,
  `fk_user_cloture` int DEFAULT NULL,
  `commentaire` text,
  `fk_unit` int DEFAULT NULL,
  `fk_multicurrency` int DEFAULT NULL,
  `multicurrency_code` varchar(3) DEFAULT NULL,
  `multicurrency_subprice` double(24,8) DEFAULT '0.00000000',
  `multicurrency_subprice_ttc` double(24,8) DEFAULT '0.00000000',
  `multicurrency_total_ht` double(24,8) DEFAULT '0.00000000',
  `multicurrency_total_tva` double(24,8) DEFAULT '0.00000000',
  `multicurrency_total_ttc` double(24,8) DEFAULT '0.00000000',
  `extraparams` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  KEY `idx_contratdet_fk_contrat` (`fk_contrat`),
  KEY `idx_contratdet_fk_product` (`fk_product`),
  KEY `idx_contratdet_date_ouverture_prevue` (`date_ouverture_prevue`),
  KEY `idx_contratdet_date_ouverture` (`date_ouverture`),
  KEY `idx_contratdet_date_fin_validite` (`date_fin_validite`),
  KEY `idx_contratdet_statut` (`statut`),
  KEY `fk_contratdet_fk_unit` (`fk_unit`),
  CONSTRAINT `fk_contratdet_fk_contrat` FOREIGN KEY (`fk_contrat`) REFERENCES `llx_contrat` (`rowid`),
  CONSTRAINT `fk_contratdet_fk_product` FOREIGN KEY (`fk_product`) REFERENCES `llx_product` (`rowid`),
  CONSTRAINT `fk_contratdet_fk_unit` FOREIGN KEY (`fk_unit`) REFERENCES `llx_c_units` (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_contratdet_extrafields`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_contratdet_extrafields` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_object` int NOT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_contratdet_extrafields` (`fk_object`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_cronjob`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_cronjob` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `datec` datetime DEFAULT NULL,
  `jobtype` varchar(10) NOT NULL,
  `label` varchar(255) NOT NULL,
  `command` varchar(255) DEFAULT NULL,
  `classesname` varchar(255) DEFAULT NULL,
  `objectname` varchar(255) DEFAULT NULL,
  `methodename` varchar(255) DEFAULT NULL,
  `params` text,
  `md5params` varchar(32) DEFAULT NULL,
  `module_name` varchar(255) DEFAULT NULL,
  `priority` int DEFAULT '0',
  `datelastrun` datetime DEFAULT NULL,
  `datenextrun` datetime DEFAULT NULL,
  `datestart` datetime DEFAULT NULL,
  `dateend` datetime DEFAULT NULL,
  `datelastresult` datetime DEFAULT NULL,
  `lastresult` text,
  `lastoutput` text,
  `unitfrequency` varchar(255) NOT NULL DEFAULT '3600',
  `frequency` int NOT NULL DEFAULT '0',
  `maxrun` int NOT NULL DEFAULT '0',
  `nbrun` int DEFAULT NULL,
  `autodelete` int DEFAULT '0',
  `status` int NOT NULL DEFAULT '1',
  `processing` int NOT NULL DEFAULT '0',
  `pid` int DEFAULT NULL,
  `test` varchar(255) DEFAULT '1',
  `fk_user_author` int DEFAULT NULL,
  `fk_user_mod` int DEFAULT NULL,
  `fk_mailing` int DEFAULT NULL,
  `note` text,
  `libname` varchar(255) DEFAULT NULL,
  `email_alert` varchar(128) DEFAULT NULL,
  `entity` int DEFAULT '0',
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_cronjob` (`label`,`entity`),
  KEY `idx_cronjob_status` (`status`),
  KEY `idx_cronjob_datelastrun` (`datelastrun`),
  KEY `idx_cronjob_datenextrun` (`datenextrun`),
  KEY `idx_cronjob_datestart` (`datestart`),
  KEY `idx_cronjob_dateend` (`dateend`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_default_values`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_default_values` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `entity` int NOT NULL DEFAULT '1',
  `type` varchar(10) DEFAULT NULL,
  `user_id` int NOT NULL DEFAULT '0',
  `page` varchar(255) DEFAULT NULL,
  `param` varchar(255) DEFAULT NULL,
  `value` varchar(128) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_default_values` (`type`,`entity`,`user_id`,`page`,`param`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_delivery`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_delivery` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `ref` varchar(30) NOT NULL,
  `entity` int NOT NULL DEFAULT '1',
  `fk_soc` int NOT NULL,
  `ref_ext` varchar(255) DEFAULT NULL,
  `ref_customer` varchar(255) DEFAULT NULL,
  `date_creation` datetime DEFAULT NULL,
  `fk_user_author` int DEFAULT NULL,
  `date_valid` datetime DEFAULT NULL,
  `fk_user_valid` int DEFAULT NULL,
  `date_delivery` datetime DEFAULT NULL,
  `fk_address` int DEFAULT NULL,
  `fk_statut` smallint DEFAULT '0',
  `total_ht` double(24,8) DEFAULT '0.00000000',
  `note_private` text,
  `note_public` text,
  `model_pdf` varchar(255) DEFAULT NULL,
  `last_main_doc` varchar(255) DEFAULT NULL,
  `fk_incoterms` int DEFAULT NULL,
  `location_incoterms` varchar(255) DEFAULT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  `extraparams` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `idx_delivery_uk_ref` (`ref`,`entity`),
  KEY `idx_delivery_fk_soc` (`fk_soc`),
  KEY `idx_delivery_fk_user_author` (`fk_user_author`),
  KEY `idx_delivery_fk_user_valid` (`fk_user_valid`),
  CONSTRAINT `fk_delivery_fk_soc` FOREIGN KEY (`fk_soc`) REFERENCES `llx_societe` (`rowid`),
  CONSTRAINT `fk_delivery_fk_user_author` FOREIGN KEY (`fk_user_author`) REFERENCES `llx_user` (`rowid`),
  CONSTRAINT `fk_delivery_fk_user_valid` FOREIGN KEY (`fk_user_valid`) REFERENCES `llx_user` (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_delivery_extrafields`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_delivery_extrafields` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_object` int NOT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_delivery_extrafields` (`fk_object`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_deliverydet`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_deliverydet` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `fk_delivery` int DEFAULT NULL,
  `fk_origin_line` int DEFAULT NULL,
  `fk_product` int DEFAULT NULL,
  `description` text,
  `qty` double DEFAULT NULL,
  `subprice` double(24,8) DEFAULT '0.00000000',
  `subprice_ttc` double(24,8) DEFAULT '0.00000000',
  `total_ht` double(24,8) DEFAULT '0.00000000',
  `rang` int DEFAULT '0',
  `extraparams` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  KEY `idx_deliverydet_fk_delivery` (`fk_delivery`),
  CONSTRAINT `fk_deliverydet_fk_delivery` FOREIGN KEY (`fk_delivery`) REFERENCES `llx_delivery` (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_deliverydet_extrafields`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_deliverydet_extrafields` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_object` int NOT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_deliverydet_extrafields` (`fk_object`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_document_model`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_document_model` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `nom` varchar(50) DEFAULT NULL,
  `entity` int NOT NULL DEFAULT '1',
  `type` varchar(64) NOT NULL,
  `libelle` varchar(255) DEFAULT NULL,
  `description` text,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_document_model` (`nom`,`type`,`entity`)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_ecm_directories`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_ecm_directories` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `label` varchar(64) NOT NULL,
  `entity` int NOT NULL DEFAULT '1',
  `fk_parent` int DEFAULT NULL,
  `description` varchar(255) NOT NULL,
  `cachenbofdoc` int NOT NULL DEFAULT '0',
  `fullpath` varchar(750) DEFAULT NULL,
  `extraparams` varchar(255) DEFAULT NULL,
  `date_c` datetime DEFAULT NULL,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_user_c` int DEFAULT NULL,
  `fk_user_m` int DEFAULT NULL,
  `note_private` text,
  `note_public` text,
  `acl` text,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_ecm_directories` (`label`,`fk_parent`,`entity`),
  KEY `idx_ecm_directories_fk_user_c` (`fk_user_c`),
  KEY `idx_ecm_directories_fk_user_m` (`fk_user_m`),
  CONSTRAINT `fk_ecm_directories_fk_user_c` FOREIGN KEY (`fk_user_c`) REFERENCES `llx_user` (`rowid`),
  CONSTRAINT `fk_ecm_directories_fk_user_m` FOREIGN KEY (`fk_user_m`) REFERENCES `llx_user` (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_ecm_directories_extrafields`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_ecm_directories_extrafields` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_object` int NOT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_ecm_directories_extrafields` (`fk_object`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_ecm_files`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_ecm_files` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `ref` varchar(128) DEFAULT NULL,
  `label` varchar(128) NOT NULL,
  `share` varchar(128) DEFAULT NULL,
  `share_pass` varchar(32) DEFAULT NULL,
  `entity` int NOT NULL DEFAULT '1',
  `filepath` varchar(255) NOT NULL,
  `filename` varchar(255) NOT NULL,
  `src_object_type` varchar(64) DEFAULT NULL,
  `src_object_id` int DEFAULT NULL,
  `agenda_id` int DEFAULT NULL,
  `fullpath_orig` varchar(750) DEFAULT NULL,
  `description` varchar(255) DEFAULT NULL,
  `keywords` varchar(750) DEFAULT NULL,
  `content` text,
  `cover` varchar(32) DEFAULT NULL,
  `position` int DEFAULT NULL,
  `gen_or_uploaded` varchar(12) DEFAULT NULL,
  `extraparams` varchar(255) DEFAULT NULL,
  `date_c` datetime DEFAULT NULL,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_user_c` int DEFAULT NULL,
  `fk_user_m` int DEFAULT NULL,
  `note_private` text,
  `note_public` text,
  `acl` text,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_ecm_files` (`filepath`,`filename`,`entity`),
  KEY `idx_ecm_files_label` (`label`)
) ENGINE=InnoDB AUTO_INCREMENT=32 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_ecm_files_extrafields`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_ecm_files_extrafields` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_object` int NOT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_ecm_files_extrafields` (`fk_object`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_element_categorie`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_element_categorie` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `fk_categorie` int NOT NULL,
  `fk_element` int NOT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `idx_element_categorie_idx` (`fk_element`,`fk_categorie`),
  KEY `idx_element_categorie_fk_categorie` (`fk_categorie`),
  CONSTRAINT `fk_element_categorie_fk_categorie` FOREIGN KEY (`fk_categorie`) REFERENCES `llx_categorie` (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_element_contact`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_element_contact` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `datecreate` datetime DEFAULT NULL,
  `statut` smallint DEFAULT '5',
  `element_id` int NOT NULL,
  `fk_c_type_contact` int NOT NULL,
  `fk_socpeople` int NOT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `idx_element_contact_idx1` (`element_id`,`fk_c_type_contact`,`fk_socpeople`),
  KEY `fk_element_contact_fk_c_type_contact` (`fk_c_type_contact`),
  KEY `idx_element_contact_fk_socpeople` (`fk_socpeople`),
  CONSTRAINT `fk_element_contact_fk_c_type_contact` FOREIGN KEY (`fk_c_type_contact`) REFERENCES `llx_c_type_contact` (`rowid`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_element_element`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_element_element` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `fk_source` int NOT NULL,
  `sourcetype` varchar(64) NOT NULL,
  `fk_target` int NOT NULL,
  `targettype` varchar(64) NOT NULL,
  `relationtype` varchar(64) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `idx_element_element_idx1` (`fk_source`,`sourcetype`,`fk_target`,`targettype`),
  KEY `idx_element_element_fk_target` (`fk_target`)
) ENGINE=InnoDB AUTO_INCREMENT=17 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_element_resources`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_element_resources` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `element_id` int DEFAULT NULL,
  `element_type` varchar(64) DEFAULT NULL,
  `resource_id` int DEFAULT NULL,
  `resource_type` varchar(64) DEFAULT NULL,
  `busy` int DEFAULT NULL,
  `mandatory` int DEFAULT NULL,
  `duree` double DEFAULT NULL,
  `fk_user_create` int DEFAULT NULL,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `idx_element_resources_idx1` (`resource_id`,`resource_type`,`element_id`,`element_type`),
  KEY `idx_element_element_element_id` (`element_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_element_time`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_element_time` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `ref_ext` varchar(32) DEFAULT NULL,
  `fk_element` int NOT NULL,
  `elementtype` varchar(32) NOT NULL,
  `element_date` date DEFAULT NULL,
  `element_datehour` datetime DEFAULT NULL,
  `element_date_withhour` int DEFAULT NULL,
  `element_duration` double DEFAULT NULL,
  `fk_product` int DEFAULT NULL,
  `fk_user` int DEFAULT NULL,
  `thm` double(24,8) DEFAULT NULL,
  `invoice_id` int DEFAULT NULL,
  `invoice_line_id` int DEFAULT NULL,
  `intervention_id` int DEFAULT NULL,
  `intervention_line_id` int DEFAULT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  `datec` datetime DEFAULT NULL,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `note` text,
  PRIMARY KEY (`rowid`),
  KEY `idx_element_time_task` (`fk_element`),
  KEY `idx_element_time_date` (`element_date`),
  KEY `idx_element_time_datehour` (`element_datehour`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_emailcollector_emailcollector`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_emailcollector_emailcollector` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `entity` int NOT NULL DEFAULT '1',
  `ref` varchar(128) NOT NULL,
  `label` varchar(255) DEFAULT NULL,
  `description` text,
  `host` varchar(255) DEFAULT NULL,
  `port` varchar(10) DEFAULT '993',
  `hostcharset` varchar(16) DEFAULT 'UTF-8',
  `imap_encryption` varchar(16) DEFAULT 'ssl',
  `norsh` int DEFAULT '0',
  `login` varchar(128) DEFAULT NULL,
  `acces_type` int DEFAULT '0',
  `oauth_service` varchar(128) DEFAULT NULL,
  `password` varchar(128) DEFAULT NULL,
  `source_directory` varchar(255) NOT NULL DEFAULT 'Inbox',
  `target_directory` varchar(255) DEFAULT NULL,
  `maxemailpercollect` int DEFAULT '100',
  `datelastresult` datetime DEFAULT NULL,
  `codelastresult` varchar(16) DEFAULT NULL,
  `lastresult` text,
  `datelastok` datetime DEFAULT NULL,
  `note_public` text,
  `note_private` text,
  `date_creation` datetime NOT NULL,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_user_creat` int NOT NULL,
  `fk_user_modif` int DEFAULT NULL,
  `position` int NOT NULL DEFAULT '0',
  `import_key` varchar(14) DEFAULT NULL,
  `status` int NOT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_emailcollector_emailcollector_ref` (`ref`,`entity`),
  KEY `idx_emailcollector_entity` (`entity`),
  KEY `idx_emailcollector_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_emailcollector_emailcollectoraction`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_emailcollector_emailcollectoraction` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `fk_emailcollector` int NOT NULL,
  `type` varchar(128) NOT NULL,
  `actionparam` text,
  `date_creation` datetime NOT NULL,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_user_creat` int NOT NULL,
  `fk_user_modif` int DEFAULT NULL,
  `position` int DEFAULT '0',
  `import_key` varchar(14) DEFAULT NULL,
  `status` int NOT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_emailcollector_emailcollectoraction` (`fk_emailcollector`,`type`),
  KEY `idx_emailcollector_fk_emailcollector` (`fk_emailcollector`),
  CONSTRAINT `fk_emailcollectoraction_fk_emailcollector` FOREIGN KEY (`fk_emailcollector`) REFERENCES `llx_emailcollector_emailcollector` (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_emailcollector_emailcollectorfilter`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_emailcollector_emailcollectorfilter` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `fk_emailcollector` int NOT NULL,
  `type` varchar(128) NOT NULL,
  `rulevalue` varchar(128) DEFAULT NULL,
  `date_creation` datetime NOT NULL,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_user_creat` int NOT NULL,
  `fk_user_modif` int DEFAULT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  `status` int NOT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_emailcollector_emailcollectorfilter` (`fk_emailcollector`,`type`,`rulevalue`),
  KEY `idx_emailcollector_fk_emailcollector` (`fk_emailcollector`),
  CONSTRAINT `fk_emailcollectorfilter_fk_emailcollector` FOREIGN KEY (`fk_emailcollector`) REFERENCES `llx_emailcollector_emailcollector` (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_entrepot`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_entrepot` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `ref` varchar(255) CHARACTER SET utf8mb3 COLLATE utf8mb3_unicode_ci NOT NULL,
  `datec` datetime DEFAULT NULL,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `entity` int NOT NULL DEFAULT '1',
  `fk_project` int DEFAULT NULL,
  `description` text CHARACTER SET utf8mb3 COLLATE utf8mb3_unicode_ci,
  `lieu` varchar(64) CHARACTER SET utf8mb3 COLLATE utf8mb3_unicode_ci DEFAULT NULL,
  `address` varchar(255) CHARACTER SET utf8mb3 COLLATE utf8mb3_unicode_ci DEFAULT NULL,
  `zip` varchar(10) CHARACTER SET utf8mb3 COLLATE utf8mb3_unicode_ci DEFAULT NULL,
  `town` varchar(50) CHARACTER SET utf8mb3 COLLATE utf8mb3_unicode_ci DEFAULT NULL,
  `fk_departement` int DEFAULT NULL,
  `fk_pays` int DEFAULT '0',
  `phone` varchar(30) CHARACTER SET utf8mb3 COLLATE utf8mb3_unicode_ci DEFAULT NULL,
  `fax` varchar(30) CHARACTER SET utf8mb3 COLLATE utf8mb3_unicode_ci DEFAULT NULL,
  `barcode` varchar(180) CHARACTER SET utf8mb3 COLLATE utf8mb3_unicode_ci DEFAULT NULL,
  `fk_barcode_type` int DEFAULT NULL,
  `warehouse_usage` int DEFAULT '1',
  `statut` tinyint DEFAULT '1',
  `fk_user_author` int DEFAULT NULL,
  `model_pdf` varchar(255) CHARACTER SET utf8mb3 COLLATE utf8mb3_unicode_ci DEFAULT NULL,
  `import_key` varchar(14) CHARACTER SET utf8mb3 COLLATE utf8mb3_unicode_ci DEFAULT NULL,
  `fk_parent` int DEFAULT '0',
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_entrepot_label` (`ref`,`entity`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_entrepot_extrafields`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_entrepot_extrafields` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_object` int NOT NULL,
  `import_key` varchar(14) CHARACTER SET utf8mb3 COLLATE utf8mb3_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_entrepot_extrafields` (`fk_object`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_establishment`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_establishment` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `entity` int NOT NULL DEFAULT '1',
  `ref` varchar(30) DEFAULT NULL,
  `label` varchar(255) NOT NULL,
  `name` varchar(128) DEFAULT NULL,
  `address` varchar(255) DEFAULT NULL,
  `zip` varchar(25) DEFAULT NULL,
  `town` varchar(50) DEFAULT NULL,
  `fk_state` int DEFAULT '0',
  `fk_country` int DEFAULT '0',
  `profid1` varchar(20) DEFAULT NULL,
  `profid2` varchar(20) DEFAULT NULL,
  `profid3` varchar(20) DEFAULT NULL,
  `phone` varchar(30) DEFAULT NULL,
  `fk_user_author` int NOT NULL,
  `fk_user_mod` int DEFAULT NULL,
  `datec` datetime NOT NULL,
  `tms` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `status` tinyint DEFAULT '1',
  PRIMARY KEY (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_event_element`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_event_element` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `fk_source` int NOT NULL,
  `fk_target` int NOT NULL,
  `targettype` varchar(32) NOT NULL,
  PRIMARY KEY (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_eventorganization_conferenceorboothattendee`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_eventorganization_conferenceorboothattendee` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `ref` varchar(128) NOT NULL,
  `fk_soc` int DEFAULT NULL,
  `fk_actioncomm` int DEFAULT NULL,
  `fk_project` int NOT NULL,
  `fk_invoice` int DEFAULT NULL,
  `email` varchar(128) DEFAULT NULL,
  `email_company` varchar(128) DEFAULT NULL,
  `firstname` varchar(100) DEFAULT NULL,
  `lastname` varchar(100) DEFAULT NULL,
  `date_subscription` datetime DEFAULT NULL,
  `amount` double DEFAULT NULL,
  `note_public` text,
  `note_private` text,
  `date_creation` datetime NOT NULL,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_user_creat` int DEFAULT NULL,
  `fk_user_modif` int DEFAULT NULL,
  `last_main_doc` varchar(255) DEFAULT NULL,
  `ip` varchar(250) DEFAULT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  `model_pdf` varchar(255) DEFAULT NULL,
  `status` smallint NOT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_eventorganization_confboothattendee` (`ref`),
  UNIQUE KEY `uk_eventorganization_conferenceorboothattendee` (`fk_project`,`email`,`fk_actioncomm`),
  KEY `idx_eventorganization_conferenceorboothattendee_rowid` (`rowid`),
  KEY `idx_eventorganization_conferenceorboothattendee_fk_soc` (`fk_soc`),
  KEY `idx_eventorganization_conferenceorboothattendee_fk_actioncomm` (`fk_actioncomm`),
  KEY `idx_eventorganization_conferenceorboothattendee_fk_project` (`fk_project`),
  KEY `idx_eventorganization_conferenceorboothattendee_email` (`email`),
  KEY `idx_eventorganization_conferenceorboothattendee_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_eventorganization_conferenceorboothattendee_extrafields`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_eventorganization_conferenceorboothattendee_extrafields` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_object` int NOT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_conferenceorboothattendee_fk_object` (`fk_object`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_events`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_events` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `type` varchar(32) NOT NULL,
  `entity` int NOT NULL DEFAULT '1',
  `prefix_session` varchar(255) DEFAULT NULL,
  `dateevent` datetime DEFAULT NULL,
  `fk_user` int DEFAULT NULL,
  `description` varchar(250) NOT NULL,
  `ip` varchar(250) NOT NULL,
  `user_agent` varchar(255) DEFAULT NULL,
  `fk_object` int DEFAULT NULL,
  `authentication_method` varchar(64) DEFAULT NULL,
  `fk_oauth_token` int DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  KEY `idx_events_dateevent` (`dateevent`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_expedition`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_expedition` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `ref` varchar(30) NOT NULL,
  `entity` int NOT NULL DEFAULT '1',
  `fk_soc` int NOT NULL,
  `fk_projet` int DEFAULT NULL,
  `ref_ext` varchar(255) DEFAULT NULL,
  `ref_customer` varchar(255) DEFAULT NULL,
  `date_creation` datetime DEFAULT NULL,
  `fk_user_author` int DEFAULT NULL,
  `fk_user_modif` int DEFAULT NULL,
  `date_valid` datetime DEFAULT NULL,
  `fk_user_valid` int DEFAULT NULL,
  `date_delivery` datetime DEFAULT NULL,
  `date_expedition` datetime DEFAULT NULL,
  `fk_address` int DEFAULT NULL,
  `fk_shipping_method` int DEFAULT NULL,
  `tracking_number` varchar(50) DEFAULT NULL,
  `fk_statut` smallint DEFAULT '0',
  `billed` smallint DEFAULT '0',
  `height` float DEFAULT NULL,
  `width` float DEFAULT NULL,
  `size_units` int DEFAULT NULL,
  `size` float DEFAULT NULL,
  `weight_units` int DEFAULT NULL,
  `weight` float DEFAULT NULL,
  `signed_status` smallint DEFAULT NULL,
  `online_sign_ip` varchar(48) DEFAULT NULL,
  `online_sign_name` varchar(64) DEFAULT NULL,
  `note_private` text,
  `note_public` text,
  `model_pdf` varchar(255) DEFAULT NULL,
  `last_main_doc` varchar(255) DEFAULT NULL,
  `fk_incoterms` int DEFAULT NULL,
  `location_incoterms` varchar(255) DEFAULT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  `extraparams` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `idx_expedition_uk_ref` (`ref`,`entity`),
  KEY `idx_expedition_fk_soc` (`fk_soc`),
  KEY `idx_expedition_fk_user_author` (`fk_user_author`),
  KEY `idx_expedition_fk_user_valid` (`fk_user_valid`),
  KEY `idx_expedition_fk_shipping_method` (`fk_shipping_method`),
  CONSTRAINT `fk_expedition_fk_shipping_method` FOREIGN KEY (`fk_shipping_method`) REFERENCES `llx_c_shipment_mode` (`rowid`),
  CONSTRAINT `fk_expedition_fk_soc` FOREIGN KEY (`fk_soc`) REFERENCES `llx_societe` (`rowid`),
  CONSTRAINT `fk_expedition_fk_user_author` FOREIGN KEY (`fk_user_author`) REFERENCES `llx_user` (`rowid`),
  CONSTRAINT `fk_expedition_fk_user_valid` FOREIGN KEY (`fk_user_valid`) REFERENCES `llx_user` (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_expedition_extrafields`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_expedition_extrafields` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_object` int NOT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_expedition_extrafields` (`fk_object`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_expedition_package`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_expedition_package` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `fk_expedition` int NOT NULL,
  `description` varchar(255) DEFAULT NULL,
  `value` double(24,8) DEFAULT '0.00000000',
  `fk_package_type` int DEFAULT NULL,
  `height` float DEFAULT NULL,
  `width` float DEFAULT NULL,
  `size` float DEFAULT NULL,
  `size_units` int DEFAULT NULL,
  `weight` float DEFAULT NULL,
  `weight_units` int DEFAULT NULL,
  `dangerous_goods` varchar(20) DEFAULT '0',
  `tail_lift` smallint DEFAULT '0',
  `rang` int DEFAULT '0',
  PRIMARY KEY (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_expeditiondet`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_expeditiondet` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `fk_expedition` int NOT NULL,
  `fk_element` int DEFAULT NULL,
  `fk_elementdet` int DEFAULT NULL,
  `element_type` varchar(50) NOT NULL DEFAULT 'commande',
  `fk_product` int DEFAULT NULL,
  `fk_parent` int DEFAULT NULL,
  `qty` double DEFAULT NULL,
  `fk_unit` int DEFAULT NULL,
  `fk_entrepot` int DEFAULT NULL,
  `description` text,
  `rang` int DEFAULT '0',
  `extraparams` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  KEY `idx_expeditiondet_fk_expedition` (`fk_expedition`),
  KEY `idx_expeditiondet_fk_elementdet` (`fk_elementdet`),
  KEY `idx_expeditiondet_fk_product` (`fk_product`),
  KEY `idx_expeditiondet_fk_parent` (`fk_parent`),
  CONSTRAINT `fk_expeditiondet_fk_expedition` FOREIGN KEY (`fk_expedition`) REFERENCES `llx_expedition` (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_expeditiondet_batch`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_expeditiondet_batch` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `fk_expeditiondet` int NOT NULL,
  `eatby` date DEFAULT NULL,
  `sellby` date DEFAULT NULL,
  `batch` varchar(128) DEFAULT NULL,
  `qty` double NOT NULL DEFAULT '0',
  `fk_origin_stock` int NOT NULL,
  `fk_warehouse` int DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  KEY `idx_fk_expeditiondet` (`fk_expeditiondet`),
  CONSTRAINT `fk_expeditiondet_batch_fk_expeditiondet` FOREIGN KEY (`fk_expeditiondet`) REFERENCES `llx_expeditiondet` (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_expeditiondet_extrafields`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_expeditiondet_extrafields` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_object` int NOT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_expeditiondet_extrafields` (`fk_object`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_expensereport`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_expensereport` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `ref` varchar(50) NOT NULL,
  `entity` int NOT NULL DEFAULT '1',
  `ref_number_int` int DEFAULT NULL,
  `ref_ext` int DEFAULT NULL,
  `total_ht` double(24,8) DEFAULT '0.00000000',
  `total_tva` double(24,8) DEFAULT '0.00000000',
  `localtax1` double(24,8) DEFAULT '0.00000000',
  `localtax2` double(24,8) DEFAULT '0.00000000',
  `total_ttc` double(24,8) DEFAULT '0.00000000',
  `date_debut` date NOT NULL,
  `date_fin` date NOT NULL,
  `date_create` datetime NOT NULL,
  `date_valid` datetime DEFAULT NULL,
  `date_approve` datetime DEFAULT NULL,
  `date_refuse` datetime DEFAULT NULL,
  `date_cancel` datetime DEFAULT NULL,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_user_author` int NOT NULL,
  `fk_user_creat` int DEFAULT NULL,
  `fk_user_modif` int DEFAULT NULL,
  `fk_user_valid` int DEFAULT NULL,
  `fk_user_validator` int DEFAULT NULL,
  `fk_user_approve` int DEFAULT NULL,
  `fk_user_refuse` int DEFAULT NULL,
  `fk_user_cancel` int DEFAULT NULL,
  `fk_statut` int NOT NULL,
  `fk_c_paiement` int DEFAULT NULL,
  `paid` smallint NOT NULL DEFAULT '0',
  `note_public` text,
  `note_private` text,
  `detail_refuse` varchar(255) DEFAULT NULL,
  `detail_cancel` varchar(255) DEFAULT NULL,
  `integration_compta` int DEFAULT NULL,
  `fk_bank_account` int DEFAULT NULL,
  `model_pdf` varchar(255) DEFAULT NULL,
  `last_main_doc` varchar(255) DEFAULT NULL,
  `fk_multicurrency` int DEFAULT NULL,
  `multicurrency_code` varchar(3) DEFAULT NULL,
  `multicurrency_tx` double(24,8) DEFAULT '1.00000000',
  `multicurrency_total_ht` double(24,8) DEFAULT '0.00000000',
  `multicurrency_total_tva` double(24,8) DEFAULT '0.00000000',
  `multicurrency_total_ttc` double(24,8) DEFAULT '0.00000000',
  `import_key` varchar(14) DEFAULT NULL,
  `extraparams` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `idx_expensereport_uk_ref` (`ref`,`entity`),
  KEY `idx_expensereport_date_debut` (`date_debut`),
  KEY `idx_expensereport_date_fin` (`date_fin`),
  KEY `idx_expensereport_fk_statut` (`fk_statut`),
  KEY `idx_expensereport_fk_user_author` (`fk_user_author`),
  KEY `idx_expensereport_fk_user_valid` (`fk_user_valid`),
  KEY `idx_expensereport_fk_user_approve` (`fk_user_approve`),
  KEY `idx_expensereport_fk_refuse` (`fk_user_refuse`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_expensereport_det`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_expensereport_det` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `fk_expensereport` int NOT NULL,
  `docnumber` varchar(128) DEFAULT NULL,
  `fk_c_type_fees` int NOT NULL,
  `fk_c_exp_tax_cat` int DEFAULT NULL,
  `fk_projet` int DEFAULT NULL,
  `comments` text NOT NULL,
  `product_type` int DEFAULT '-1',
  `qty` double NOT NULL,
  `subprice` double(24,8) NOT NULL DEFAULT '0.00000000',
  `subprice_ttc` double(24,8) DEFAULT '0.00000000',
  `value_unit` double(24,8) NOT NULL,
  `remise_percent` double DEFAULT NULL,
  `vat_src_code` varchar(10) DEFAULT '',
  `tva_tx` double(7,4) DEFAULT NULL,
  `localtax1_tx` double(7,4) DEFAULT '0.0000',
  `localtax1_type` varchar(10) DEFAULT NULL,
  `localtax2_tx` double(7,4) DEFAULT '0.0000',
  `localtax2_type` varchar(10) DEFAULT NULL,
  `total_ht` double(24,8) NOT NULL DEFAULT '0.00000000',
  `total_tva` double(24,8) NOT NULL DEFAULT '0.00000000',
  `total_localtax1` double(24,8) DEFAULT '0.00000000',
  `total_localtax2` double(24,8) DEFAULT '0.00000000',
  `total_ttc` double(24,8) NOT NULL DEFAULT '0.00000000',
  `date` date NOT NULL,
  `info_bits` int DEFAULT '0',
  `special_code` int DEFAULT '0',
  `fk_multicurrency` int DEFAULT NULL,
  `multicurrency_code` varchar(3) DEFAULT NULL,
  `multicurrency_subprice` double(24,8) DEFAULT '0.00000000',
  `multicurrency_subprice_ttc` double(24,8) DEFAULT '0.00000000',
  `multicurrency_total_ht` double(24,8) DEFAULT '0.00000000',
  `multicurrency_total_tva` double(24,8) DEFAULT '0.00000000',
  `multicurrency_total_ttc` double(24,8) DEFAULT '0.00000000',
  `fk_facture` int DEFAULT '0',
  `fk_ecm_files` int DEFAULT NULL,
  `fk_code_ventilation` int DEFAULT '0',
  `rang` int DEFAULT '0',
  `import_key` varchar(14) DEFAULT NULL,
  `rule_warning_message` text,
  PRIMARY KEY (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_expensereport_extrafields`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_expensereport_extrafields` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_object` int NOT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_expensereport_extrafields` (`fk_object`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_export_model`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_export_model` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `entity` int DEFAULT '0',
  `fk_user` int NOT NULL DEFAULT '0',
  `label` varchar(50) NOT NULL,
  `type` varchar(64) NOT NULL,
  `field` text NOT NULL,
  `filter` text,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_export_model` (`label`,`type`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_extrafields`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_extrafields` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `name` varchar(64) NOT NULL,
  `entity` int NOT NULL DEFAULT '1',
  `elementtype` varchar(64) NOT NULL DEFAULT 'member',
  `label` varchar(255) NOT NULL,
  `type` varchar(8) DEFAULT NULL,
  `size` varchar(8) DEFAULT NULL,
  `fieldcomputed` text,
  `fielddefault` text,
  `fieldunique` int DEFAULT '0',
  `fieldrequired` int DEFAULT '0',
  `perms` varchar(255) DEFAULT NULL,
  `enabled` varchar(255) DEFAULT NULL,
  `module` varchar(64) DEFAULT NULL,
  `pos` int DEFAULT '0',
  `alwayseditable` int DEFAULT '0',
  `param` text,
  `list` varchar(255) DEFAULT '1',
  `printable` int DEFAULT '0',
  `totalizable` tinyint(1) DEFAULT '0',
  `langs` varchar(64) DEFAULT NULL,
  `help` text,
  `aiprompt` text,
  `css` varchar(128) DEFAULT NULL,
  `cssview` varchar(128) DEFAULT NULL,
  `csslist` varchar(128) DEFAULT NULL,
  `fk_user_author` int DEFAULT NULL,
  `fk_user_modif` int DEFAULT NULL,
  `datec` datetime DEFAULT NULL,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_extrafields_name` (`name`,`entity`,`elementtype`)
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_facture`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_facture` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `ref` varchar(30) NOT NULL,
  `entity` int NOT NULL DEFAULT '1',
  `ref_ext` varchar(255) DEFAULT NULL,
  `ref_client` varchar(255) DEFAULT NULL,
  `type` smallint NOT NULL DEFAULT '0',
  `subtype` smallint DEFAULT NULL,
  `fk_soc` int NOT NULL,
  `datec` datetime DEFAULT NULL,
  `datef` date DEFAULT NULL,
  `date_pointoftax` date DEFAULT NULL,
  `date_valid` date DEFAULT NULL,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `date_closing` datetime DEFAULT NULL,
  `paye` smallint NOT NULL DEFAULT '0',
  `remise_percent` double DEFAULT '0',
  `remise_absolue` double DEFAULT '0',
  `remise` double DEFAULT '0',
  `close_code` varchar(16) DEFAULT NULL,
  `close_missing_amount` double(24,8) DEFAULT NULL,
  `close_note` varchar(128) DEFAULT NULL,
  `total_tva` double(24,8) DEFAULT '0.00000000',
  `localtax1` double(24,8) DEFAULT '0.00000000',
  `localtax2` double(24,8) DEFAULT '0.00000000',
  `revenuestamp` double(24,8) DEFAULT '0.00000000',
  `total_ht` double(24,8) DEFAULT '0.00000000',
  `total_ttc` double(24,8) DEFAULT '0.00000000',
  `fk_statut` smallint NOT NULL DEFAULT '0',
  `fk_user_author` int DEFAULT NULL,
  `fk_user_modif` int DEFAULT NULL,
  `fk_user_valid` int DEFAULT NULL,
  `fk_user_closing` int DEFAULT NULL,
  `module_source` varchar(32) DEFAULT NULL,
  `pos_source` varchar(32) DEFAULT NULL,
  `fk_fac_rec_source` int DEFAULT NULL,
  `fk_facture_source` int DEFAULT NULL,
  `fk_projet` int DEFAULT NULL,
  `increment` varchar(10) DEFAULT NULL,
  `fk_account` int DEFAULT NULL,
  `fk_currency` varchar(3) DEFAULT NULL,
  `fk_cond_reglement` int NOT NULL DEFAULT '1',
  `fk_mode_reglement` int DEFAULT NULL,
  `date_lim_reglement` date DEFAULT NULL,
  `payment_reference` varchar(25) DEFAULT NULL,
  `note_private` text,
  `note_public` text,
  `model_pdf` varchar(255) DEFAULT NULL,
  `last_main_doc` varchar(255) DEFAULT NULL,
  `fk_input_reason` int DEFAULT NULL,
  `fk_incoterms` int DEFAULT NULL,
  `location_incoterms` varchar(255) DEFAULT NULL,
  `fk_transport_mode` int DEFAULT NULL,
  `prorata_discount` double DEFAULT NULL,
  `situation_cycle_ref` int DEFAULT NULL,
  `situation_counter` smallint DEFAULT NULL,
  `situation_final` smallint DEFAULT NULL,
  `retained_warranty` double DEFAULT NULL,
  `retained_warranty_date_limit` date DEFAULT NULL,
  `retained_warranty_fk_cond_reglement` int DEFAULT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  `extraparams` varchar(255) DEFAULT NULL,
  `is_also_delivery_note` tinyint NOT NULL DEFAULT '0',
  `fk_multicurrency` int DEFAULT NULL,
  `multicurrency_code` varchar(3) DEFAULT NULL,
  `multicurrency_tx` double(24,8) DEFAULT '1.00000000',
  `multicurrency_total_ht` double(24,8) DEFAULT '0.00000000',
  `multicurrency_total_tva` double(24,8) DEFAULT '0.00000000',
  `multicurrency_total_ttc` double(24,8) DEFAULT '0.00000000',
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_facture_ref` (`ref`,`entity`),
  KEY `idx_facture_fk_soc` (`fk_soc`),
  KEY `idx_facture_fk_user_author` (`fk_user_author`),
  KEY `idx_facture_fk_user_valid` (`fk_user_valid`),
  KEY `idx_facture_fk_facture_source` (`fk_facture_source`),
  KEY `idx_facture_fk_projet` (`fk_projet`),
  KEY `idx_facture_fk_account` (`fk_account`),
  KEY `idx_facture_fk_currency` (`fk_currency`),
  KEY `idx_facture_fk_statut` (`fk_statut`),
  KEY `idx_facture_datef` (`datef`),
  KEY `idx_facture_tms` (`tms`),
  KEY `idx_facture_fk_input_reason` (`fk_input_reason`),
  CONSTRAINT `fk_facture_fk_facture_source` FOREIGN KEY (`fk_facture_source`) REFERENCES `llx_facture` (`rowid`),
  CONSTRAINT `fk_facture_fk_input_reason` FOREIGN KEY (`fk_input_reason`) REFERENCES `llx_c_input_reason` (`rowid`),
  CONSTRAINT `fk_facture_fk_projet` FOREIGN KEY (`fk_projet`) REFERENCES `llx_projet` (`rowid`),
  CONSTRAINT `fk_facture_fk_soc` FOREIGN KEY (`fk_soc`) REFERENCES `llx_societe` (`rowid`),
  CONSTRAINT `fk_facture_fk_user_author` FOREIGN KEY (`fk_user_author`) REFERENCES `llx_user` (`rowid`),
  CONSTRAINT `fk_facture_fk_user_valid` FOREIGN KEY (`fk_user_valid`) REFERENCES `llx_user` (`rowid`)
) ENGINE=InnoDB AUTO_INCREMENT=15 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_facture_extrafields`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_facture_extrafields` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_object` int NOT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_facture_extrafields` (`fk_object`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_facture_fourn`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_facture_fourn` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `ref` varchar(180) NOT NULL,
  `ref_supplier` varchar(180) NOT NULL,
  `entity` int NOT NULL DEFAULT '1',
  `ref_ext` varchar(255) DEFAULT NULL,
  `type` smallint NOT NULL DEFAULT '0',
  `subtype` smallint DEFAULT NULL,
  `fk_soc` int NOT NULL,
  `datec` datetime DEFAULT NULL,
  `datef` date DEFAULT NULL,
  `date_pointoftax` date DEFAULT NULL,
  `date_valid` date DEFAULT NULL,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `date_closing` datetime DEFAULT NULL,
  `libelle` varchar(255) DEFAULT NULL,
  `paye` smallint NOT NULL DEFAULT '0',
  `amount` double(24,8) NOT NULL DEFAULT '0.00000000',
  `remise` double(24,8) DEFAULT '0.00000000',
  `close_code` varchar(16) DEFAULT NULL,
  `close_missing_amount` double(24,8) DEFAULT NULL,
  `close_note` varchar(128) DEFAULT NULL,
  `vat_reverse_charge` tinyint DEFAULT '0',
  `tva` double(24,8) DEFAULT '0.00000000',
  `total_tva` double(24,8) DEFAULT '0.00000000',
  `localtax1` double(24,8) DEFAULT '0.00000000',
  `localtax2` double(24,8) DEFAULT '0.00000000',
  `revenuestamp` double(24,8) DEFAULT '0.00000000',
  `total_ht` double(24,8) DEFAULT '0.00000000',
  `total_ttc` double(24,8) DEFAULT '0.00000000',
  `fk_statut` smallint NOT NULL DEFAULT '0',
  `fk_user_author` int DEFAULT NULL,
  `fk_user_modif` int DEFAULT NULL,
  `fk_user_valid` int DEFAULT NULL,
  `fk_user_closing` int DEFAULT NULL,
  `fk_fac_rec_source` int DEFAULT NULL,
  `fk_facture_source` int DEFAULT NULL,
  `fk_projet` int DEFAULT NULL,
  `fk_account` int DEFAULT NULL,
  `fk_cond_reglement` int DEFAULT NULL,
  `fk_mode_reglement` int DEFAULT NULL,
  `date_lim_reglement` date DEFAULT NULL,
  `note_private` text,
  `note_public` text,
  `fk_incoterms` int DEFAULT NULL,
  `location_incoterms` varchar(255) DEFAULT NULL,
  `fk_transport_mode` int DEFAULT NULL,
  `model_pdf` varchar(255) DEFAULT NULL,
  `last_main_doc` varchar(255) DEFAULT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  `extraparams` varchar(255) DEFAULT NULL,
  `fk_multicurrency` int DEFAULT NULL,
  `multicurrency_code` varchar(3) DEFAULT NULL,
  `multicurrency_tx` double(24,8) DEFAULT '1.00000000',
  `multicurrency_total_ht` double(24,8) DEFAULT '0.00000000',
  `multicurrency_total_tva` double(24,8) DEFAULT '0.00000000',
  `multicurrency_total_ttc` double(24,8) DEFAULT '0.00000000',
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_facture_fourn_ref` (`ref`,`entity`),
  UNIQUE KEY `uk_facture_fourn_ref_supplier` (`ref_supplier`,`fk_soc`,`entity`),
  KEY `idx_facture_fourn_date_lim_reglement` (`date_lim_reglement`),
  KEY `idx_facture_fourn_fk_soc` (`fk_soc`),
  KEY `idx_facture_fourn_fk_user_author` (`fk_user_author`),
  KEY `idx_facture_fourn_fk_user_valid` (`fk_user_valid`),
  KEY `idx_facture_fourn_fk_projet` (`fk_projet`),
  KEY `idx_facture_fourn_tms` (`tms`),
  CONSTRAINT `fk_facture_fourn_fk_projet` FOREIGN KEY (`fk_projet`) REFERENCES `llx_projet` (`rowid`),
  CONSTRAINT `fk_facture_fourn_fk_soc` FOREIGN KEY (`fk_soc`) REFERENCES `llx_societe` (`rowid`),
  CONSTRAINT `fk_facture_fourn_fk_user_author` FOREIGN KEY (`fk_user_author`) REFERENCES `llx_user` (`rowid`),
  CONSTRAINT `fk_facture_fourn_fk_user_valid` FOREIGN KEY (`fk_user_valid`) REFERENCES `llx_user` (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_facture_fourn_det`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_facture_fourn_det` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `fk_facture_fourn` int NOT NULL,
  `fk_parent_line` int DEFAULT NULL,
  `fk_product` int DEFAULT NULL,
  `ref` varchar(128) DEFAULT NULL,
  `label` varchar(255) DEFAULT NULL,
  `description` text,
  `pu_ht` double(24,8) DEFAULT NULL,
  `pu_ttc` double(24,8) DEFAULT NULL,
  `qty` double DEFAULT NULL,
  `remise_percent` double DEFAULT '0',
  `fk_remise_except` int DEFAULT NULL,
  `vat_src_code` varchar(10) DEFAULT '',
  `tva_tx` double(7,4) DEFAULT NULL,
  `localtax1_tx` double(7,4) DEFAULT '0.0000',
  `localtax1_type` varchar(10) DEFAULT NULL,
  `localtax2_tx` double(7,4) DEFAULT '0.0000',
  `localtax2_type` varchar(10) DEFAULT NULL,
  `total_ht` double(24,8) DEFAULT NULL,
  `tva` double(24,8) DEFAULT NULL,
  `total_localtax1` double(24,8) DEFAULT '0.00000000',
  `total_localtax2` double(24,8) DEFAULT '0.00000000',
  `total_ttc` double(24,8) DEFAULT NULL,
  `product_type` int DEFAULT '0',
  `date_start` datetime DEFAULT NULL,
  `date_end` datetime DEFAULT NULL,
  `info_bits` int DEFAULT '0',
  `fk_code_ventilation` int NOT NULL DEFAULT '0',
  `special_code` int DEFAULT '0',
  `rang` int DEFAULT '0',
  `import_key` varchar(14) DEFAULT NULL,
  `fk_unit` int DEFAULT NULL,
  `fk_multicurrency` int DEFAULT NULL,
  `multicurrency_code` varchar(3) DEFAULT NULL,
  `multicurrency_subprice` double(24,8) DEFAULT '0.00000000',
  `multicurrency_subprice_ttc` double(24,8) DEFAULT '0.00000000',
  `multicurrency_total_ht` double(24,8) DEFAULT '0.00000000',
  `multicurrency_total_tva` double(24,8) DEFAULT '0.00000000',
  `multicurrency_total_ttc` double(24,8) DEFAULT '0.00000000',
  `extraparams` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_fk_remise_except` (`fk_remise_except`,`fk_facture_fourn`),
  KEY `idx_facture_fourn_det_fk_facture` (`fk_facture_fourn`),
  KEY `idx_facture_fourn_det_fk_product` (`fk_product`),
  KEY `idx_facture_fourn_det_fk_code_ventilation` (`fk_code_ventilation`),
  KEY `fk_facture_fourn_det_fk_unit` (`fk_unit`),
  CONSTRAINT `fk_facture_fourn_det_fk_facture` FOREIGN KEY (`fk_facture_fourn`) REFERENCES `llx_facture_fourn` (`rowid`),
  CONSTRAINT `fk_facture_fourn_det_fk_unit` FOREIGN KEY (`fk_unit`) REFERENCES `llx_c_units` (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_facture_fourn_det_extrafields`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_facture_fourn_det_extrafields` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_object` int NOT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_facture_fourn_det_extrafields` (`fk_object`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_facture_fourn_det_rec`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_facture_fourn_det_rec` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `fk_facture_fourn` int NOT NULL,
  `fk_parent_line` int DEFAULT NULL,
  `fk_product` int DEFAULT NULL,
  `ref` varchar(50) DEFAULT NULL,
  `label` varchar(255) DEFAULT NULL,
  `description` text,
  `pu_ht` double(24,8) DEFAULT NULL,
  `pu_ttc` double(24,8) DEFAULT NULL,
  `qty` double DEFAULT NULL,
  `remise_percent` double DEFAULT '0',
  `fk_remise_except` int DEFAULT NULL,
  `vat_src_code` varchar(10) DEFAULT '',
  `tva_tx` double(7,4) DEFAULT NULL,
  `localtax1_tx` double(7,4) DEFAULT '0.0000',
  `localtax1_type` varchar(10) DEFAULT NULL,
  `localtax2_tx` double(7,4) DEFAULT '0.0000',
  `localtax2_type` varchar(10) DEFAULT NULL,
  `total_ht` double(24,8) DEFAULT NULL,
  `total_tva` double(24,8) DEFAULT NULL,
  `total_localtax1` double(24,8) DEFAULT '0.00000000',
  `total_localtax2` double(24,8) DEFAULT '0.00000000',
  `total_ttc` double(24,8) DEFAULT NULL,
  `product_type` int DEFAULT '0',
  `date_start` int DEFAULT NULL,
  `date_end` int DEFAULT NULL,
  `info_bits` int DEFAULT '0',
  `special_code` int unsigned DEFAULT '0',
  `rang` int DEFAULT '0',
  `fk_unit` int DEFAULT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  `fk_user_author` int DEFAULT NULL,
  `fk_user_modif` int DEFAULT NULL,
  `fk_multicurrency` int DEFAULT NULL,
  `multicurrency_code` varchar(3) DEFAULT NULL,
  `multicurrency_subprice` double(24,8) DEFAULT '0.00000000',
  `multicurrency_subprice_ttc` double(24,8) DEFAULT '0.00000000',
  `multicurrency_total_ht` double(24,8) DEFAULT '0.00000000',
  `multicurrency_total_tva` double(24,8) DEFAULT '0.00000000',
  `multicurrency_total_ttc` double(24,8) DEFAULT '0.00000000',
  `extraparams` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  KEY `fk_facture_fourn_det_rec_fk_unit` (`fk_unit`),
  CONSTRAINT `fk_facture_fourn_det_rec_fk_unit` FOREIGN KEY (`fk_unit`) REFERENCES `llx_c_units` (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_facture_fourn_det_rec_extrafields`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_facture_fourn_det_rec_extrafields` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_object` int NOT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  KEY `llx_facture_fourn_det_rec_extrafields` (`fk_object`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_facture_fourn_extrafields`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_facture_fourn_extrafields` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_object` int NOT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_facture_fourn_extrafields` (`fk_object`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_facture_fourn_rec`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_facture_fourn_rec` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `titre` varchar(200) NOT NULL,
  `ref_supplier` varchar(180) NOT NULL,
  `entity` int NOT NULL DEFAULT '1',
  `subtype` smallint DEFAULT NULL,
  `fk_soc` int NOT NULL,
  `datec` datetime DEFAULT NULL,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `suspended` int DEFAULT '0',
  `libelle` varchar(255) DEFAULT NULL,
  `amount` double(24,8) NOT NULL DEFAULT '0.00000000',
  `remise` double DEFAULT '0',
  `vat_src_code` varchar(10) DEFAULT '',
  `localtax1` double(24,8) DEFAULT '0.00000000',
  `localtax2` double(24,8) DEFAULT '0.00000000',
  `total_ht` double(24,8) DEFAULT '0.00000000',
  `total_tva` double(24,8) DEFAULT '0.00000000',
  `total_ttc` double(24,8) DEFAULT '0.00000000',
  `fk_user_author` int DEFAULT NULL,
  `fk_user_modif` int DEFAULT NULL,
  `fk_projet` int DEFAULT NULL,
  `fk_account` int DEFAULT NULL,
  `fk_cond_reglement` int DEFAULT NULL,
  `fk_mode_reglement` int DEFAULT NULL,
  `date_lim_reglement` date DEFAULT NULL,
  `note_private` text,
  `note_public` text,
  `modelpdf` varchar(255) DEFAULT NULL,
  `fk_multicurrency` int DEFAULT NULL,
  `multicurrency_code` varchar(3) DEFAULT NULL,
  `multicurrency_tx` double(24,8) DEFAULT '1.00000000',
  `multicurrency_total_ht` double(24,8) DEFAULT '0.00000000',
  `multicurrency_total_tva` double(24,8) DEFAULT '0.00000000',
  `multicurrency_total_ttc` double(24,8) DEFAULT '0.00000000',
  `usenewprice` int DEFAULT '0',
  `usenewcurrencyrate` int DEFAULT '0',
  `frequency` int DEFAULT NULL,
  `unit_frequency` varchar(2) DEFAULT 'm',
  `date_when` datetime DEFAULT NULL,
  `date_last_gen` datetime DEFAULT NULL,
  `nb_gen_done` int DEFAULT NULL,
  `nb_gen_max` int DEFAULT NULL,
  `auto_validate` int DEFAULT '0',
  `generate_pdf` int DEFAULT '1',
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_facture_fourn_rec_ref` (`titre`,`entity`),
  KEY `idx_facture_fourn_rec_fk_soc` (`fk_soc`),
  KEY `idx_facture_fourn_rec_fk_user_author` (`fk_user_author`),
  KEY `idx_facture_fourn_rec_fk_projet` (`fk_projet`),
  CONSTRAINT `fk_facture_fourn_rec_fk_projet` FOREIGN KEY (`fk_projet`) REFERENCES `llx_projet` (`rowid`),
  CONSTRAINT `fk_facture_fourn_rec_fk_soc` FOREIGN KEY (`fk_soc`) REFERENCES `llx_societe` (`rowid`),
  CONSTRAINT `fk_facture_fourn_rec_fk_user_author` FOREIGN KEY (`fk_user_author`) REFERENCES `llx_user` (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_facture_fourn_rec_extrafields`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_facture_fourn_rec_extrafields` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_object` int NOT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_facture_fourn_rec_extrafields` (`fk_object`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_facture_rec`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_facture_rec` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `titre` varchar(200) NOT NULL,
  `entity` int NOT NULL DEFAULT '1',
  `subtype` smallint DEFAULT NULL,
  `fk_soc` int NOT NULL,
  `datec` datetime DEFAULT NULL,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `suspended` int DEFAULT '0',
  `amount` double(24,8) NOT NULL DEFAULT '0.00000000',
  `remise` double DEFAULT '0',
  `remise_percent` double DEFAULT '0',
  `remise_absolue` double DEFAULT '0',
  `vat_src_code` varchar(10) DEFAULT '',
  `total_tva` double(24,8) DEFAULT '0.00000000',
  `localtax1` double(24,8) DEFAULT '0.00000000',
  `localtax2` double(24,8) DEFAULT '0.00000000',
  `revenuestamp` double(24,8) DEFAULT '0.00000000',
  `total_ht` double(24,8) DEFAULT '0.00000000',
  `total_ttc` double(24,8) DEFAULT '0.00000000',
  `fk_user_author` int DEFAULT NULL,
  `fk_user_modif` int DEFAULT NULL,
  `fk_projet` int DEFAULT NULL,
  `fk_cond_reglement` int NOT NULL DEFAULT '1',
  `fk_mode_reglement` int DEFAULT '0',
  `date_lim_reglement` date DEFAULT NULL,
  `fk_account` int DEFAULT NULL,
  `fk_societe_rib` int DEFAULT NULL,
  `note_private` text,
  `note_public` text,
  `modelpdf` varchar(255) DEFAULT NULL,
  `fk_multicurrency` int DEFAULT NULL,
  `multicurrency_code` varchar(3) DEFAULT NULL,
  `multicurrency_tx` double(24,8) DEFAULT '1.00000000',
  `multicurrency_total_ht` double(24,8) DEFAULT '0.00000000',
  `multicurrency_total_tva` double(24,8) DEFAULT '0.00000000',
  `multicurrency_total_ttc` double(24,8) DEFAULT '0.00000000',
  `usenewprice` int DEFAULT '0',
  `usenewcurrencyrate` int DEFAULT '0',
  `frequency` int DEFAULT NULL,
  `unit_frequency` varchar(2) DEFAULT 'm',
  `rule_for_lines_dates` varchar(255) DEFAULT 'prepaid',
  `date_when` datetime DEFAULT NULL,
  `date_last_gen` datetime DEFAULT NULL,
  `nb_gen_done` int DEFAULT NULL,
  `nb_gen_max` int DEFAULT NULL,
  `auto_validate` int DEFAULT '0',
  `generate_pdf` int DEFAULT '1',
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `idx_facture_rec_uk_titre` (`titre`,`entity`),
  KEY `idx_facture_rec_fk_soc` (`fk_soc`),
  KEY `idx_facture_rec_fk_user_author` (`fk_user_author`),
  KEY `idx_facture_rec_fk_projet` (`fk_projet`),
  KEY `idx_facture_rec_datec` (`datec`),
  CONSTRAINT `fk_facture_rec_fk_projet` FOREIGN KEY (`fk_projet`) REFERENCES `llx_projet` (`rowid`),
  CONSTRAINT `fk_facture_rec_fk_soc` FOREIGN KEY (`fk_soc`) REFERENCES `llx_societe` (`rowid`),
  CONSTRAINT `fk_facture_rec_fk_user_author` FOREIGN KEY (`fk_user_author`) REFERENCES `llx_user` (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_facture_rec_extrafields`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_facture_rec_extrafields` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_object` int NOT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_facture_rec_extrafields` (`fk_object`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_facturedet`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_facturedet` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `fk_facture` int NOT NULL,
  `fk_parent_line` int DEFAULT NULL,
  `fk_product` int DEFAULT NULL,
  `label` varchar(255) DEFAULT NULL,
  `description` text,
  `vat_src_code` varchar(10) DEFAULT '',
  `tva_tx` double(7,4) DEFAULT NULL,
  `localtax1_tx` double(7,4) DEFAULT '0.0000',
  `localtax1_type` varchar(10) DEFAULT NULL,
  `localtax2_tx` double(7,4) DEFAULT '0.0000',
  `localtax2_type` varchar(10) DEFAULT NULL,
  `qty` double DEFAULT NULL,
  `remise_percent` double DEFAULT '0',
  `remise` double DEFAULT '0',
  `fk_remise_except` int DEFAULT NULL,
  `subprice` double(24,8) DEFAULT NULL,
  `subprice_ttc` double(24,8) DEFAULT '0.00000000',
  `price` double(24,8) DEFAULT NULL,
  `total_ht` double(24,8) DEFAULT NULL,
  `total_tva` double(24,8) DEFAULT NULL,
  `total_localtax1` double(24,8) DEFAULT '0.00000000',
  `total_localtax2` double(24,8) DEFAULT '0.00000000',
  `total_ttc` double(24,8) DEFAULT NULL,
  `product_type` int DEFAULT '0',
  `date_start` datetime DEFAULT NULL,
  `date_end` datetime DEFAULT NULL,
  `info_bits` int DEFAULT '0',
  `buy_price_ht` double(24,8) DEFAULT '0.00000000',
  `fk_product_fournisseur_price` int DEFAULT NULL,
  `batch` varchar(128) DEFAULT NULL,
  `fk_warehouse` int DEFAULT NULL,
  `special_code` int DEFAULT '0',
  `rang` int DEFAULT '0',
  `fk_contract_line` int DEFAULT NULL,
  `fk_unit` int DEFAULT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  `fk_code_ventilation` int NOT NULL DEFAULT '0',
  `situation_percent` double DEFAULT '100',
  `fk_prev_id` int DEFAULT NULL,
  `fk_user_author` int DEFAULT NULL,
  `fk_user_modif` int DEFAULT NULL,
  `fk_multicurrency` int DEFAULT NULL,
  `multicurrency_code` varchar(3) DEFAULT NULL,
  `multicurrency_subprice` double(24,8) DEFAULT '0.00000000',
  `multicurrency_subprice_ttc` double(24,8) DEFAULT '0.00000000',
  `multicurrency_total_ht` double(24,8) DEFAULT '0.00000000',
  `multicurrency_total_tva` double(24,8) DEFAULT '0.00000000',
  `multicurrency_total_ttc` double(24,8) DEFAULT '0.00000000',
  `ref_ext` varchar(255) DEFAULT NULL,
  `extraparams` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_fk_remise_except` (`fk_remise_except`,`fk_facture`),
  KEY `idx_facturedet_fk_facture` (`fk_facture`),
  KEY `idx_facturedet_fk_product` (`fk_product`),
  KEY `idx_facturedet_fk_code_ventilation` (`fk_code_ventilation`),
  KEY `fk_facturedet_fk_unit` (`fk_unit`),
  CONSTRAINT `fk_facturedet_fk_facture` FOREIGN KEY (`fk_facture`) REFERENCES `llx_facture` (`rowid`),
  CONSTRAINT `fk_facturedet_fk_unit` FOREIGN KEY (`fk_unit`) REFERENCES `llx_c_units` (`rowid`)
) ENGINE=InnoDB AUTO_INCREMENT=20 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_facturedet_extrafields`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_facturedet_extrafields` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_object` int NOT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_facturedet_extrafields` (`fk_object`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_facturedet_rec`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_facturedet_rec` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `fk_facture` int NOT NULL,
  `fk_parent_line` int DEFAULT NULL,
  `fk_product` int DEFAULT NULL,
  `product_type` int DEFAULT '0',
  `label` varchar(255) DEFAULT NULL,
  `description` text,
  `vat_src_code` varchar(10) DEFAULT '',
  `tva_tx` double(7,4) DEFAULT NULL,
  `localtax1_tx` double(7,4) DEFAULT '0.0000',
  `localtax1_type` varchar(10) DEFAULT NULL,
  `localtax2_tx` double(7,4) DEFAULT '0.0000',
  `localtax2_type` varchar(10) DEFAULT NULL,
  `qty` double DEFAULT NULL,
  `remise_percent` double DEFAULT '0',
  `remise` double DEFAULT '0',
  `subprice` double(24,8) NOT NULL DEFAULT '0.00000000',
  `subprice_ttc` double(24,8) DEFAULT '0.00000000',
  `price` double(24,8) DEFAULT NULL,
  `total_ht` double(24,8) DEFAULT NULL,
  `total_tva` double(24,8) DEFAULT NULL,
  `total_localtax1` double(24,8) DEFAULT '0.00000000',
  `total_localtax2` double(24,8) DEFAULT '0.00000000',
  `total_ttc` double(24,8) DEFAULT NULL,
  `date_start_fill` int DEFAULT '0',
  `date_end_fill` int DEFAULT '0',
  `info_bits` int DEFAULT '0',
  `buy_price_ht` double(24,8) DEFAULT '0.00000000',
  `fk_product_fournisseur_price` int DEFAULT NULL,
  `special_code` int unsigned DEFAULT '0',
  `rang` int DEFAULT '0',
  `fk_contract_line` int DEFAULT NULL,
  `fk_unit` int DEFAULT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  `fk_user_author` int DEFAULT NULL,
  `fk_user_modif` int DEFAULT NULL,
  `fk_multicurrency` int DEFAULT NULL,
  `multicurrency_code` varchar(3) DEFAULT NULL,
  `multicurrency_subprice` double(24,8) DEFAULT '0.00000000',
  `multicurrency_subprice_ttc` double(24,8) DEFAULT '0.00000000',
  `multicurrency_total_ht` double(24,8) DEFAULT '0.00000000',
  `multicurrency_total_tva` double(24,8) DEFAULT '0.00000000',
  `multicurrency_total_ttc` double(24,8) DEFAULT '0.00000000',
  `extraparams` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  KEY `fk_facturedet_rec_fk_unit` (`fk_unit`),
  CONSTRAINT `fk_facturedet_rec_fk_unit` FOREIGN KEY (`fk_unit`) REFERENCES `llx_c_units` (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_facturedet_rec_extrafields`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_facturedet_rec_extrafields` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_object` int NOT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_facturedet_rec_extrafields` (`fk_object`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_fichinter`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_fichinter` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `fk_soc` int NOT NULL,
  `fk_projet` int DEFAULT '0',
  `fk_contrat` int DEFAULT '0',
  `ref` varchar(30) NOT NULL,
  `ref_ext` varchar(255) DEFAULT NULL,
  `ref_client` varchar(255) DEFAULT NULL,
  `entity` int NOT NULL DEFAULT '1',
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `datec` datetime DEFAULT NULL,
  `date_valid` datetime DEFAULT NULL,
  `datei` date DEFAULT NULL,
  `fk_user_author` int DEFAULT NULL,
  `fk_user_modif` int DEFAULT NULL,
  `fk_user_valid` int DEFAULT NULL,
  `fk_statut` smallint DEFAULT '0',
  `dateo` date DEFAULT NULL,
  `datee` date DEFAULT NULL,
  `datet` date DEFAULT NULL,
  `duree` double DEFAULT NULL,
  `description` text,
  `signed_status` smallint DEFAULT NULL,
  `online_sign_ip` varchar(48) DEFAULT NULL,
  `online_sign_name` varchar(64) DEFAULT NULL,
  `note_private` text,
  `note_public` text,
  `model_pdf` varchar(255) DEFAULT NULL,
  `last_main_doc` varchar(255) DEFAULT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  `extraparams` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_fichinter_ref` (`ref`,`entity`),
  KEY `idx_fichinter_fk_soc` (`fk_soc`),
  CONSTRAINT `fk_fichinter_fk_soc` FOREIGN KEY (`fk_soc`) REFERENCES `llx_societe` (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_fichinter_extrafields`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_fichinter_extrafields` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_object` int NOT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_ficheinter_extrafields` (`fk_object`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_fichinter_rec`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_fichinter_rec` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `title` varchar(50) NOT NULL,
  `entity` int NOT NULL DEFAULT '1',
  `fk_soc` int DEFAULT NULL,
  `datec` datetime DEFAULT NULL,
  `fk_contrat` int DEFAULT '0',
  `fk_user_author` int DEFAULT NULL,
  `fk_projet` int DEFAULT NULL,
  `duree` double DEFAULT NULL,
  `description` text,
  `modelpdf` varchar(255) DEFAULT NULL,
  `note_private` text,
  `note_public` text,
  `frequency` int DEFAULT NULL,
  `unit_frequency` varchar(2) DEFAULT 'm',
  `date_when` datetime DEFAULT NULL,
  `date_last_gen` datetime DEFAULT NULL,
  `nb_gen_done` int DEFAULT NULL,
  `nb_gen_max` int DEFAULT NULL,
  `auto_validate` int DEFAULT NULL,
  `status` smallint DEFAULT '0',
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `idx_fichinter_rec_uk_titre` (`title`,`entity`),
  KEY `idx_fichinter_rec_fk_soc` (`fk_soc`),
  KEY `idx_fichinter_rec_fk_user_author` (`fk_user_author`),
  KEY `idx_fichinter_rec_fk_projet` (`fk_projet`),
  CONSTRAINT `fk_fichinter_rec_fk_projet` FOREIGN KEY (`fk_projet`) REFERENCES `llx_projet` (`rowid`),
  CONSTRAINT `fk_fichinter_rec_fk_user_author` FOREIGN KEY (`fk_user_author`) REFERENCES `llx_user` (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_fichinterdet`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_fichinterdet` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `fk_fichinter` int DEFAULT NULL,
  `fk_parent_line` int DEFAULT NULL,
  `date` datetime DEFAULT NULL,
  `description` text,
  `duree` int DEFAULT NULL,
  `rang` int DEFAULT '0',
  `extraparams` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  KEY `idx_fichinterdet_fk_fichinter` (`fk_fichinter`),
  CONSTRAINT `fk_fichinterdet_fk_fichinter` FOREIGN KEY (`fk_fichinter`) REFERENCES `llx_fichinter` (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_fichinterdet_extrafields`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_fichinterdet_extrafields` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_object` int NOT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_ficheinterdet_extrafields` (`fk_object`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_fichinterdet_rec`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_fichinterdet_rec` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `fk_fichinter` int NOT NULL,
  `date` datetime DEFAULT NULL,
  `description` text,
  `duree` int DEFAULT NULL,
  `rang` int DEFAULT '0',
  `total_ht` double(24,8) DEFAULT NULL,
  `subprice` double(24,8) DEFAULT NULL,
  `subprice_ttc` double(24,8) DEFAULT '0.00000000',
  `fk_parent_line` int DEFAULT NULL,
  `fk_product` int DEFAULT NULL,
  `label` varchar(255) DEFAULT NULL,
  `tva_tx` double(6,3) DEFAULT NULL,
  `localtax1_tx` double(6,3) DEFAULT '0.000',
  `localtax1_type` varchar(1) DEFAULT NULL,
  `localtax2_tx` double(6,3) DEFAULT '0.000',
  `localtax2_type` varchar(1) DEFAULT NULL,
  `qty` double DEFAULT NULL,
  `remise_percent` double DEFAULT '0',
  `fk_remise_except` int DEFAULT NULL,
  `price` double(24,8) DEFAULT NULL,
  `total_tva` double(24,8) DEFAULT NULL,
  `total_localtax1` double(24,8) DEFAULT '0.00000000',
  `total_localtax2` double(24,8) DEFAULT '0.00000000',
  `total_ttc` double(24,8) DEFAULT NULL,
  `product_type` int DEFAULT '0',
  `date_start` datetime DEFAULT NULL,
  `date_end` datetime DEFAULT NULL,
  `info_bits` int DEFAULT '0',
  `buy_price_ht` double(24,8) DEFAULT '0.00000000',
  `fk_product_fournisseur_price` int DEFAULT NULL,
  `fk_code_ventilation` int NOT NULL DEFAULT '0',
  `special_code` int unsigned DEFAULT '0',
  `fk_unit` int DEFAULT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  `extraparams` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_holiday`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_holiday` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `ref` varchar(30) NOT NULL,
  `ref_ext` varchar(255) DEFAULT NULL,
  `entity` int NOT NULL DEFAULT '1',
  `fk_user` int NOT NULL,
  `fk_user_create` int DEFAULT NULL,
  `fk_user_modif` int DEFAULT NULL,
  `fk_type` int NOT NULL,
  `date_create` datetime NOT NULL,
  `description` varchar(255) NOT NULL,
  `date_debut` date NOT NULL,
  `date_fin` date NOT NULL,
  `halfday` int DEFAULT '0',
  `nb_open_day` double(24,8) DEFAULT NULL,
  `statut` int NOT NULL DEFAULT '1',
  `fk_validator` int NOT NULL,
  `date_valid` datetime DEFAULT NULL,
  `fk_user_valid` int DEFAULT NULL,
  `date_approval` datetime DEFAULT NULL,
  `fk_user_approve` int DEFAULT NULL,
  `date_refuse` datetime DEFAULT NULL,
  `fk_user_refuse` int DEFAULT NULL,
  `date_cancel` datetime DEFAULT NULL,
  `fk_user_cancel` int DEFAULT NULL,
  `detail_refuse` varchar(250) DEFAULT NULL,
  `note_private` text,
  `note_public` text,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `import_key` varchar(14) DEFAULT NULL,
  `extraparams` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  KEY `idx_holiday_entity` (`entity`),
  KEY `idx_holiday_fk_user` (`fk_user`),
  KEY `idx_holiday_fk_user_create` (`fk_user_create`),
  KEY `idx_holiday_date_create` (`date_create`),
  KEY `idx_holiday_date_debut` (`date_debut`),
  KEY `idx_holiday_date_fin` (`date_fin`),
  KEY `idx_holiday_fk_validator` (`fk_validator`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_holiday_config`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_holiday_config` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `entity` int NOT NULL DEFAULT '1',
  `name` varchar(128) NOT NULL,
  `value` text,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `idx_holiday_config` (`entity`,`name`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_holiday_extrafields`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_holiday_extrafields` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_object` int NOT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_holiday_extrafields` (`fk_object`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_holiday_logs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_holiday_logs` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `date_action` datetime NOT NULL,
  `fk_user_action` int NOT NULL,
  `fk_user_update` int NOT NULL,
  `fk_type` int NOT NULL,
  `type_action` varchar(255) NOT NULL,
  `prev_solde` varchar(255) NOT NULL,
  `new_solde` varchar(255) NOT NULL,
  PRIMARY KEY (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_holiday_users`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_holiday_users` (
  `fk_user` int NOT NULL,
  `fk_type` int NOT NULL,
  `nb_holiday` double NOT NULL DEFAULT '0',
  UNIQUE KEY `uk_holiday_users` (`fk_user`,`fk_type`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_import_model`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_import_model` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `entity` int NOT NULL DEFAULT '0',
  `fk_user` int NOT NULL DEFAULT '0',
  `label` varchar(50) NOT NULL,
  `type` varchar(64) NOT NULL,
  `field` text NOT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_import_model` (`label`,`type`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_inventory`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_inventory` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `entity` int DEFAULT '0',
  `ref` varchar(48) DEFAULT NULL,
  `date_creation` datetime DEFAULT NULL,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_user_creat` int DEFAULT NULL,
  `fk_user_modif` int DEFAULT NULL,
  `fk_user_valid` int DEFAULT NULL,
  `fk_warehouse` int DEFAULT NULL,
  `fk_product` int DEFAULT NULL,
  `categories_product` varchar(255) DEFAULT NULL,
  `status` int DEFAULT '0',
  `title` varchar(255) NOT NULL,
  `date_inventory` datetime DEFAULT NULL,
  `date_validation` datetime DEFAULT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_inventory_ref` (`ref`,`entity`),
  KEY `idx_inventory_tms` (`tms`),
  KEY `idx_inventory_date_creation` (`date_creation`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_inventory_extrafields`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_inventory_extrafields` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_object` int NOT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  KEY `idx_inventory_extrafields` (`fk_object`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_inventorydet`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_inventorydet` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `datec` datetime DEFAULT NULL,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_inventory` int DEFAULT '0',
  `fk_warehouse` int DEFAULT '0',
  `fk_product` int DEFAULT '0',
  `batch` varchar(128) DEFAULT NULL,
  `qty_stock` double DEFAULT NULL,
  `qty_view` double DEFAULT NULL,
  `qty_regulated` double DEFAULT NULL,
  `pmp_real` double DEFAULT NULL,
  `pmp_expected` double DEFAULT NULL,
  `fk_movement` int DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_inventorydet` (`fk_inventory`,`fk_warehouse`,`fk_product`,`batch`),
  KEY `idx_inventorydet_tms` (`tms`),
  KEY `idx_inventorydet_datec` (`datec`),
  KEY `idx_inventorydet_fk_inventory` (`fk_inventory`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_links`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_links` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `entity` int NOT NULL DEFAULT '1',
  `datea` datetime NOT NULL,
  `url` varchar(255) NOT NULL,
  `label` varchar(255) NOT NULL,
  `objecttype` varchar(255) NOT NULL,
  `objectid` int NOT NULL,
  `share` varchar(128) DEFAULT NULL,
  `share_pass` varchar(32) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_links` (`objectid`,`objecttype`,`label`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_localtax`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_localtax` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `entity` int NOT NULL DEFAULT '1',
  `localtaxtype` tinyint DEFAULT NULL,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `datep` date DEFAULT NULL,
  `datev` date DEFAULT NULL,
  `amount` double DEFAULT NULL,
  `label` varchar(255) DEFAULT NULL,
  `note` text,
  `fk_bank` int DEFAULT NULL,
  `fk_user_creat` int DEFAULT NULL,
  `fk_user_modif` int DEFAULT NULL,
  PRIMARY KEY (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_mailing_unsubscribe`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_mailing_unsubscribe` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `entity` int NOT NULL DEFAULT '1',
  `email` varchar(255) DEFAULT NULL,
  `unsubscribegroup` varchar(128) DEFAULT '',
  `ip` varchar(128) DEFAULT NULL,
  `date_creat` datetime DEFAULT NULL,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_mailing_unsubscribe` (`email`,`entity`,`unsubscribegroup`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_menu`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_menu` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `menu_handler` varchar(16) NOT NULL,
  `entity` int NOT NULL DEFAULT '1',
  `module` varchar(255) DEFAULT NULL,
  `type` varchar(4) NOT NULL,
  `mainmenu` varchar(100) NOT NULL,
  `leftmenu` varchar(100) DEFAULT NULL,
  `fk_menu` int NOT NULL,
  `fk_mainmenu` varchar(100) DEFAULT NULL,
  `fk_leftmenu` varchar(100) DEFAULT NULL,
  `position` int NOT NULL,
  `url` text NOT NULL,
  `showtopmenuinframe` int DEFAULT '0',
  `target` varchar(100) DEFAULT NULL,
  `titre` varchar(255) NOT NULL,
  `prefix` varchar(255) DEFAULT NULL,
  `langs` varchar(100) DEFAULT NULL,
  `level` smallint DEFAULT NULL,
  `perms` text,
  `enabled` text,
  `usertype` int NOT NULL DEFAULT '0',
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`rowid`),
  KEY `idx_menu_menuhandler_type` (`menu_handler`,`type`)
) ENGINE=InnoDB AUTO_INCREMENT=26 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_multicurrency`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_multicurrency` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `date_create` datetime DEFAULT NULL,
  `code` varchar(255) DEFAULT NULL,
  `name` varchar(255) DEFAULT NULL,
  `entity` int DEFAULT '1',
  `fk_user` int DEFAULT NULL,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_multicurrency_rate`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_multicurrency_rate` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `date_sync` datetime DEFAULT NULL,
  `rate` double NOT NULL DEFAULT '0',
  `rate_indirect` double DEFAULT '0',
  `fk_multicurrency` int NOT NULL,
  `entity` int DEFAULT '1',
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_notify`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_notify` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `daten` datetime DEFAULT NULL,
  `fk_action` int NOT NULL,
  `fk_soc` int DEFAULT NULL,
  `fk_contact` int DEFAULT NULL,
  `fk_user` int DEFAULT NULL,
  `type` varchar(16) DEFAULT 'email',
  `type_target` varchar(16) DEFAULT NULL,
  `objet_type` varchar(24) NOT NULL,
  `objet_id` int NOT NULL,
  `email` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_notify_def`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_notify_def` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `entity` int DEFAULT '1',
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `datec` date DEFAULT NULL,
  `fk_action` int NOT NULL,
  `fk_soc` int DEFAULT NULL,
  `fk_contact` int DEFAULT NULL,
  `fk_user` int DEFAULT NULL,
  `email` varchar(255) DEFAULT NULL,
  `threshold` double(24,8) DEFAULT NULL,
  `context` varchar(128) DEFAULT NULL,
  `type` varchar(16) DEFAULT 'email',
  PRIMARY KEY (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_notify_def_object`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_notify_def_object` (
  `id` int NOT NULL AUTO_INCREMENT,
  `entity` int NOT NULL DEFAULT '1',
  `objet_type` varchar(16) DEFAULT NULL,
  `objet_id` int NOT NULL,
  `type_notif` varchar(16) DEFAULT 'browser',
  `date_notif` datetime DEFAULT NULL,
  `user_id` int DEFAULT NULL,
  `moreparam` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_oauth_state`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_oauth_state` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `service` varchar(36) DEFAULT NULL,
  `state` varchar(128) DEFAULT NULL,
  `fk_user` int DEFAULT NULL,
  `fk_adherent` int DEFAULT NULL,
  `entity` int DEFAULT '1',
  PRIMARY KEY (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_oauth_token`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_oauth_token` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `service` varchar(36) DEFAULT NULL,
  `token` text,
  `tokenstring` text,
  `state` text,
  `fk_soc` int DEFAULT NULL,
  `fk_user` int DEFAULT NULL,
  `fk_adherent` int DEFAULT NULL,
  `restricted_ips` varchar(200) DEFAULT NULL,
  `datec` datetime DEFAULT NULL,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `entity` int DEFAULT '1',
  PRIMARY KEY (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_object_lang`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_object_lang` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `fk_object` int NOT NULL DEFAULT '0',
  `type_object` varchar(32) NOT NULL,
  `property` varchar(32) NOT NULL,
  `lang` varchar(5) NOT NULL DEFAULT '',
  `value` text,
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_object_lang` (`fk_object`,`type_object`,`property`,`lang`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_onlinesignature`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_onlinesignature` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `entity` int NOT NULL DEFAULT '1',
  `object_type` varchar(32) NOT NULL,
  `object_id` int NOT NULL,
  `datec` datetime NOT NULL,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `name` varchar(255) NOT NULL,
  `ip` varchar(128) DEFAULT NULL,
  `pathoffile` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_overwrite_trans`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_overwrite_trans` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `entity` int NOT NULL DEFAULT '1',
  `lang` varchar(5) DEFAULT NULL,
  `transkey` varchar(128) DEFAULT NULL,
  `transvalue` text,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_overwrite_trans` (`entity`,`lang`,`transkey`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_paiement`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_paiement` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `ref` varchar(30) DEFAULT NULL,
  `ref_ext` varchar(255) DEFAULT NULL,
  `entity` int NOT NULL DEFAULT '1',
  `datec` datetime DEFAULT NULL,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `datep` datetime DEFAULT NULL,
  `amount` double(24,8) DEFAULT '0.00000000',
  `multicurrency_amount` double(24,8) DEFAULT '0.00000000',
  `fk_paiement` int NOT NULL,
  `num_paiement` varchar(50) DEFAULT NULL,
  `note` text,
  `ext_payment_id` varchar(255) DEFAULT NULL,
  `ext_payment_site` varchar(128) DEFAULT NULL,
  `fk_bank` int NOT NULL DEFAULT '0',
  `fk_user_creat` int DEFAULT NULL,
  `fk_user_modif` int DEFAULT NULL,
  `statut` smallint NOT NULL DEFAULT '0',
  `fk_export_compta` int NOT NULL DEFAULT '0',
  `pos_change` double(24,8) DEFAULT '0.00000000',
  PRIMARY KEY (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_paiement_facture`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_paiement_facture` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `fk_paiement` int DEFAULT NULL,
  `fk_facture` int DEFAULT NULL,
  `amount` double(24,8) DEFAULT '0.00000000',
  `multicurrency_code` varchar(3) DEFAULT NULL,
  `multicurrency_tx` double(24,8) DEFAULT '1.00000000',
  `multicurrency_amount` double(24,8) DEFAULT '0.00000000',
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_paiement_facture` (`fk_paiement`,`fk_facture`),
  KEY `idx_paiement_facture_fk_facture` (`fk_facture`),
  KEY `idx_paiement_facture_fk_paiement` (`fk_paiement`),
  CONSTRAINT `fk_paiement_facture_fk_facture` FOREIGN KEY (`fk_facture`) REFERENCES `llx_facture` (`rowid`),
  CONSTRAINT `fk_paiement_facture_fk_paiement` FOREIGN KEY (`fk_paiement`) REFERENCES `llx_paiement` (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_paiementcharge`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_paiementcharge` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `fk_charge` int DEFAULT NULL,
  `datec` datetime DEFAULT NULL,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `datep` datetime DEFAULT NULL,
  `amount` double(24,8) DEFAULT '0.00000000',
  `fk_typepaiement` int NOT NULL,
  `num_paiement` varchar(50) DEFAULT NULL,
  `note` text,
  `fk_bank` int NOT NULL,
  `fk_user_creat` int DEFAULT NULL,
  `fk_user_modif` int DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  KEY `idx_paiementcharge_fk_charge` (`fk_charge`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_paiementfourn`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_paiementfourn` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `ref` varchar(30) DEFAULT NULL,
  `entity` int DEFAULT '1',
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `datec` datetime DEFAULT NULL,
  `datep` datetime DEFAULT NULL,
  `amount` double(24,8) DEFAULT '0.00000000',
  `multicurrency_amount` double(24,8) DEFAULT '0.00000000',
  `fk_user_author` int DEFAULT NULL,
  `fk_user_modif` int DEFAULT NULL,
  `fk_paiement` int NOT NULL,
  `num_paiement` varchar(50) DEFAULT NULL,
  `note` text,
  `fk_bank` int NOT NULL,
  `statut` smallint NOT NULL DEFAULT '0',
  `model_pdf` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_paiementfourn_facturefourn`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_paiementfourn_facturefourn` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `fk_paiementfourn` int DEFAULT NULL,
  `fk_facturefourn` int DEFAULT NULL,
  `amount` double(24,8) DEFAULT '0.00000000',
  `multicurrency_code` varchar(3) DEFAULT NULL,
  `multicurrency_tx` double(24,8) DEFAULT '1.00000000',
  `multicurrency_amount` double(24,8) DEFAULT '0.00000000',
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_paiementfourn_facturefourn` (`fk_paiementfourn`,`fk_facturefourn`),
  KEY `idx_paiementfourn_facturefourn_fk_facture` (`fk_facturefourn`),
  KEY `idx_paiementfourn_facturefourn_fk_paiement` (`fk_paiementfourn`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_payment_donation`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_payment_donation` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `fk_donation` int DEFAULT NULL,
  `datec` datetime DEFAULT NULL,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `datep` datetime DEFAULT NULL,
  `amount` double(24,8) DEFAULT '0.00000000',
  `fk_typepayment` int NOT NULL,
  `num_payment` varchar(50) DEFAULT NULL,
  `note` text,
  `ext_payment_id` varchar(255) DEFAULT NULL,
  `ext_payment_site` varchar(128) DEFAULT NULL,
  `fk_bank` int NOT NULL,
  `fk_user_creat` int DEFAULT NULL,
  `fk_user_modif` int DEFAULT NULL,
  PRIMARY KEY (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_payment_expensereport`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_payment_expensereport` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `fk_expensereport` int DEFAULT NULL,
  `datec` datetime DEFAULT NULL,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `datep` datetime DEFAULT NULL,
  `amount` double(24,8) DEFAULT '0.00000000',
  `fk_typepayment` int NOT NULL,
  `num_payment` varchar(50) DEFAULT NULL,
  `note` text,
  `fk_bank` int NOT NULL,
  `fk_user_creat` int DEFAULT NULL,
  `fk_user_modif` int DEFAULT NULL,
  PRIMARY KEY (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_payment_loan`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_payment_loan` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `fk_loan` int DEFAULT NULL,
  `datec` datetime DEFAULT NULL,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `datep` datetime DEFAULT NULL,
  `amount_capital` double(24,8) DEFAULT '0.00000000',
  `amount_insurance` double(24,8) DEFAULT '0.00000000',
  `amount_interest` double(24,8) DEFAULT '0.00000000',
  `fk_typepayment` int NOT NULL,
  `num_payment` varchar(50) DEFAULT NULL,
  `note_private` text,
  `note_public` text,
  `fk_bank` int NOT NULL,
  `fk_user_creat` int DEFAULT NULL,
  `fk_user_modif` int DEFAULT NULL,
  PRIMARY KEY (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_payment_salary`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_payment_salary` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `ref` varchar(30) DEFAULT NULL,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `datec` datetime DEFAULT NULL,
  `fk_user` int DEFAULT NULL,
  `datep` datetime DEFAULT NULL,
  `datev` date DEFAULT NULL,
  `salary` double(24,8) DEFAULT NULL,
  `amount` double(24,8) NOT NULL DEFAULT '0.00000000',
  `fk_projet` int DEFAULT NULL,
  `fk_typepayment` int NOT NULL,
  `num_payment` varchar(50) DEFAULT NULL,
  `label` varchar(255) DEFAULT NULL,
  `datesp` date DEFAULT NULL,
  `dateep` date DEFAULT NULL,
  `entity` int NOT NULL DEFAULT '1',
  `note` text,
  `fk_bank` int DEFAULT NULL,
  `fk_user_author` int DEFAULT NULL,
  `fk_user_modif` int DEFAULT NULL,
  `fk_salary` int DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  KEY `idx_payment_salary_ref` (`num_payment`),
  KEY `idx_payment_salary_user` (`fk_user`,`entity`),
  KEY `idx_payment_salary_datep` (`datep`),
  KEY `idx_payment_salary_datesp` (`datesp`),
  KEY `idx_payment_salary_dateep` (`dateep`),
  CONSTRAINT `fk_payment_salary_user` FOREIGN KEY (`fk_user`) REFERENCES `llx_user` (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_payment_various`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_payment_various` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `ref` varchar(30) DEFAULT NULL,
  `num_payment` varchar(50) DEFAULT NULL,
  `label` varchar(255) DEFAULT NULL,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `datec` datetime DEFAULT NULL,
  `datep` date DEFAULT NULL,
  `datev` date DEFAULT NULL,
  `sens` smallint NOT NULL DEFAULT '0',
  `amount` double(24,8) NOT NULL DEFAULT '0.00000000',
  `fk_typepayment` int NOT NULL,
  `accountancy_code` varchar(32) DEFAULT NULL,
  `subledger_account` varchar(32) DEFAULT NULL,
  `fk_projet` int DEFAULT NULL,
  `entity` int NOT NULL DEFAULT '1',
  `note` text,
  `fk_bank` int DEFAULT NULL,
  `fk_user_author` int DEFAULT NULL,
  `fk_user_modif` int DEFAULT NULL,
  PRIMARY KEY (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_payment_vat`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_payment_vat` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `fk_tva` int DEFAULT NULL,
  `datec` datetime DEFAULT NULL,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `datep` datetime DEFAULT NULL,
  `amount` double(24,8) DEFAULT '0.00000000',
  `fk_typepaiement` int NOT NULL,
  `num_paiement` varchar(50) DEFAULT NULL,
  `note` text,
  `fk_bank` int NOT NULL,
  `fk_user_creat` int DEFAULT NULL,
  `fk_user_modif` int DEFAULT NULL,
  PRIMARY KEY (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_paymentexpensereport_expensereport`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_paymentexpensereport_expensereport` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `fk_payment` int DEFAULT NULL,
  `fk_expensereport` int DEFAULT NULL,
  `amount` double(24,8) DEFAULT '0.00000000',
  `multicurrency_code` varchar(3) DEFAULT NULL,
  `multicurrency_tx` double(24,8) DEFAULT '1.00000000',
  `multicurrency_amount` double(24,8) DEFAULT '0.00000000',
  PRIMARY KEY (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_pos_cash_fence`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_pos_cash_fence` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `entity` int NOT NULL DEFAULT '1',
  `ref` varchar(64) DEFAULT NULL,
  `label` varchar(255) DEFAULT NULL,
  `opening` double(24,8) DEFAULT '0.00000000',
  `cash` double(24,8) DEFAULT '0.00000000',
  `card` double(24,8) DEFAULT '0.00000000',
  `cheque` double(24,8) DEFAULT '0.00000000',
  `status` int DEFAULT NULL,
  `date_creation` datetime NOT NULL,
  `date_valid` datetime DEFAULT NULL,
  `day_close` int DEFAULT NULL,
  `month_close` int DEFAULT NULL,
  `year_close` int DEFAULT NULL,
  `posmodule` varchar(30) DEFAULT NULL,
  `posnumber` varchar(30) DEFAULT NULL,
  `fk_user_creat` int DEFAULT NULL,
  `fk_user_valid` int DEFAULT NULL,
  `tms` timestamp NULL DEFAULT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_pos_cash_fence_extrafields`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_pos_cash_fence_extrafields` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_object` int NOT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_pos_cash_fence_extrafields` (`fk_object`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_prelevement`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_prelevement` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `fk_facture` int DEFAULT NULL,
  `fk_facture_fourn` int DEFAULT NULL,
  `fk_salary` int DEFAULT NULL,
  `fk_prelevement_lignes` int NOT NULL,
  PRIMARY KEY (`rowid`),
  KEY `idx_prelevement_fk_prelevement_lignes` (`fk_prelevement_lignes`),
  CONSTRAINT `fk_prelevement_fk_prelevement_lignes` FOREIGN KEY (`fk_prelevement_lignes`) REFERENCES `llx_prelevement_lignes` (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_prelevement_bons`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_prelevement_bons` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `type` varchar(16) DEFAULT 'debit-order',
  `ref` varchar(12) DEFAULT NULL,
  `entity` int NOT NULL DEFAULT '1',
  `datec` datetime DEFAULT NULL,
  `amount` double(24,8) DEFAULT '0.00000000',
  `statut` smallint DEFAULT '0',
  `credite` smallint DEFAULT '0',
  `note` text,
  `date_trans` datetime DEFAULT NULL,
  `method_trans` smallint DEFAULT NULL,
  `fk_user_trans` int DEFAULT NULL,
  `date_credit` datetime DEFAULT NULL,
  `fk_user_credit` int DEFAULT NULL,
  `fk_bank_account` int DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_prelevement_bons_ref` (`ref`,`entity`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_prelevement_demande`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_prelevement_demande` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `entity` int NOT NULL DEFAULT '1',
  `fk_facture` int DEFAULT NULL,
  `fk_facture_fourn` int DEFAULT NULL,
  `fk_salary` int DEFAULT NULL,
  `sourcetype` varchar(32) DEFAULT NULL,
  `amount` double(24,8) NOT NULL,
  `date_demande` datetime NOT NULL,
  `traite` smallint DEFAULT '0',
  `date_traite` datetime DEFAULT NULL,
  `fk_prelevement_bons` int DEFAULT NULL,
  `fk_user_demande` int NOT NULL,
  `fk_societe_rib` int DEFAULT NULL,
  `code_banque` varchar(128) DEFAULT NULL,
  `code_guichet` varchar(6) DEFAULT NULL,
  `number` varchar(255) DEFAULT NULL,
  `cle_rib` varchar(5) DEFAULT NULL,
  `type` varchar(12) DEFAULT '',
  `ext_payment_id` varchar(255) DEFAULT NULL,
  `ext_payment_site` varchar(128) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  KEY `idx_prelevement_demande_fk_facture` (`fk_facture`),
  KEY `idx_prelevement_demande_fk_facture_fourn` (`fk_facture_fourn`),
  KEY `idx_prelevement_demande_ext_payment_id` (`ext_payment_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_prelevement_lignes`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_prelevement_lignes` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `fk_prelevement_bons` int DEFAULT NULL,
  `fk_soc` int NOT NULL,
  `fk_user` int DEFAULT NULL,
  `statut` smallint DEFAULT '0',
  `client_nom` varchar(255) DEFAULT NULL,
  `amount` double(24,8) DEFAULT '0.00000000',
  `code_banque` varchar(128) DEFAULT NULL,
  `code_guichet` varchar(6) DEFAULT NULL,
  `number` varchar(255) DEFAULT NULL,
  `cle_rib` varchar(5) DEFAULT NULL,
  `note` text,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`rowid`),
  KEY `idx_prelevement_lignes_fk_prelevement_bons` (`fk_prelevement_bons`),
  CONSTRAINT `fk_prelevement_lignes_fk_prelevement_bons` FOREIGN KEY (`fk_prelevement_bons`) REFERENCES `llx_prelevement_bons` (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_prelevement_rejet`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_prelevement_rejet` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `fk_prelevement_lignes` int DEFAULT NULL,
  `date_rejet` datetime DEFAULT NULL,
  `motif` int DEFAULT NULL,
  `date_creation` datetime DEFAULT NULL,
  `fk_user_creation` int DEFAULT NULL,
  `note` text,
  `afacturer` tinyint DEFAULT '0',
  `fk_facture` int DEFAULT NULL,
  PRIMARY KEY (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_printing`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_printing` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `datec` datetime DEFAULT NULL,
  `printer_name` text NOT NULL,
  `printer_location` text NOT NULL,
  `printer_id` varchar(255) NOT NULL,
  `copy` int NOT NULL DEFAULT '1',
  `module` varchar(16) NOT NULL,
  `driver` varchar(16) NOT NULL,
  `userid` int DEFAULT NULL,
  PRIMARY KEY (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_product`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_product` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `ref` varchar(128) CHARACTER SET utf8mb3 COLLATE utf8mb3_unicode_ci NOT NULL,
  `entity` int NOT NULL DEFAULT '1',
  `ref_ext` varchar(128) CHARACTER SET utf8mb3 COLLATE utf8mb3_unicode_ci DEFAULT NULL,
  `datec` datetime DEFAULT NULL,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_parent` int DEFAULT '0',
  `label` varchar(255) CHARACTER SET utf8mb3 COLLATE utf8mb3_unicode_ci NOT NULL,
  `description` text CHARACTER SET utf8mb3 COLLATE utf8mb3_unicode_ci,
  `note_public` mediumtext CHARACTER SET utf8mb3 COLLATE utf8mb3_unicode_ci,
  `note` mediumtext CHARACTER SET utf8mb3 COLLATE utf8mb3_unicode_ci,
  `customcode` varchar(32) CHARACTER SET utf8mb3 COLLATE utf8mb3_unicode_ci DEFAULT NULL,
  `fk_country` int DEFAULT NULL,
  `fk_state` int DEFAULT NULL,
  `price` double(24,8) DEFAULT '0.00000000',
  `price_ttc` double(24,8) DEFAULT '0.00000000',
  `price_min` double(24,8) DEFAULT '0.00000000',
  `price_min_ttc` double(24,8) DEFAULT '0.00000000',
  `price_base_type` varchar(3) CHARACTER SET utf8mb3 COLLATE utf8mb3_unicode_ci DEFAULT 'HT',
  `price_label` varchar(255) CHARACTER SET utf8mb3 COLLATE utf8mb3_unicode_ci DEFAULT NULL,
  `cost_price` double(24,8) DEFAULT NULL,
  `default_vat_code` varchar(10) CHARACTER SET utf8mb3 COLLATE utf8mb3_unicode_ci DEFAULT NULL,
  `tva_tx` double(7,4) DEFAULT NULL,
  `recuperableonly` int NOT NULL DEFAULT '0',
  `localtax1_tx` double(7,4) DEFAULT '0.0000',
  `localtax1_type` varchar(10) CHARACTER SET utf8mb3 COLLATE utf8mb3_unicode_ci NOT NULL DEFAULT '0',
  `localtax2_tx` double(7,4) DEFAULT '0.0000',
  `localtax2_type` varchar(10) CHARACTER SET utf8mb3 COLLATE utf8mb3_unicode_ci NOT NULL DEFAULT '0',
  `fk_user_author` int DEFAULT NULL,
  `fk_user_modif` int DEFAULT NULL,
  `tosell` tinyint DEFAULT '1',
  `tobuy` tinyint DEFAULT '1',
  `tobatch` tinyint NOT NULL DEFAULT '0',
  `sell_or_eat_by_mandatory` tinyint NOT NULL DEFAULT '0',
  `batch_mask` varchar(32) CHARACTER SET utf8mb3 COLLATE utf8mb3_unicode_ci DEFAULT NULL,
  `fk_product_type` int DEFAULT '0',
  `duration` varchar(6) CHARACTER SET utf8mb3 COLLATE utf8mb3_unicode_ci DEFAULT NULL,
  `seuil_stock_alerte` float DEFAULT NULL,
  `url` varchar(255) CHARACTER SET utf8mb3 COLLATE utf8mb3_unicode_ci DEFAULT NULL,
  `barcode` varchar(180) CHARACTER SET utf8mb3 COLLATE utf8mb3_unicode_ci DEFAULT NULL,
  `fk_barcode_type` int DEFAULT NULL,
  `accountancy_code_sell` varchar(32) CHARACTER SET utf8mb3 COLLATE utf8mb3_unicode_ci DEFAULT NULL,
  `accountancy_code_sell_intra` varchar(32) CHARACTER SET utf8mb3 COLLATE utf8mb3_unicode_ci DEFAULT NULL,
  `accountancy_code_sell_export` varchar(32) CHARACTER SET utf8mb3 COLLATE utf8mb3_unicode_ci DEFAULT NULL,
  `accountancy_code_buy` varchar(32) CHARACTER SET utf8mb3 COLLATE utf8mb3_unicode_ci DEFAULT NULL,
  `accountancy_code_buy_intra` varchar(32) CHARACTER SET utf8mb3 COLLATE utf8mb3_unicode_ci DEFAULT NULL,
  `accountancy_code_buy_export` varchar(32) CHARACTER SET utf8mb3 COLLATE utf8mb3_unicode_ci DEFAULT NULL,
  `partnumber` varchar(32) CHARACTER SET utf8mb3 COLLATE utf8mb3_unicode_ci DEFAULT NULL,
  `net_measure` float DEFAULT NULL,
  `net_measure_units` tinyint DEFAULT NULL,
  `weight` float DEFAULT NULL,
  `weight_units` tinyint DEFAULT NULL,
  `length` float DEFAULT NULL,
  `length_units` tinyint DEFAULT NULL,
  `width` float DEFAULT NULL,
  `width_units` tinyint DEFAULT NULL,
  `height` float DEFAULT NULL,
  `height_units` tinyint DEFAULT NULL,
  `surface` float DEFAULT NULL,
  `surface_units` tinyint DEFAULT NULL,
  `volume` float DEFAULT NULL,
  `volume_units` tinyint DEFAULT NULL,
  `stockable_product` int NOT NULL DEFAULT '1',
  `stock` double DEFAULT NULL,
  `pmp` double(24,8) NOT NULL DEFAULT '0.00000000',
  `fifo` double(24,8) DEFAULT NULL,
  `lifo` double(24,8) DEFAULT NULL,
  `fk_default_warehouse` int DEFAULT NULL,
  `fk_default_bom` int DEFAULT NULL,
  `fk_default_workstation` int DEFAULT NULL,
  `canvas` varchar(32) CHARACTER SET utf8mb3 COLLATE utf8mb3_unicode_ci DEFAULT NULL,
  `finished` tinyint DEFAULT NULL,
  `lifetime` int DEFAULT NULL,
  `qc_frequency` int DEFAULT NULL,
  `hidden` tinyint DEFAULT '0',
  `import_key` varchar(14) CHARACTER SET utf8mb3 COLLATE utf8mb3_unicode_ci DEFAULT NULL,
  `model_pdf` varchar(255) CHARACTER SET utf8mb3 COLLATE utf8mb3_unicode_ci DEFAULT NULL,
  `fk_price_expression` int DEFAULT NULL,
  `desiredstock` float DEFAULT '0',
  `fk_unit` int DEFAULT NULL,
  `price_autogen` tinyint DEFAULT '0',
  `fk_project` int DEFAULT NULL,
  `mandatory_period` tinyint DEFAULT '0',
  `last_main_doc` varchar(255) CHARACTER SET utf8mb3 COLLATE utf8mb3_unicode_ci DEFAULT NULL,
  `packaging` float(24,8) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_product_ref` (`ref`,`entity`),
  UNIQUE KEY `uk_product_barcode` (`barcode`,`fk_barcode_type`,`entity`),
  KEY `idx_product_label` (`label`),
  KEY `idx_product_barcode` (`barcode`),
  KEY `idx_product_import_key` (`import_key`),
  KEY `idx_product_seuil_stock_alerte` (`seuil_stock_alerte`),
  KEY `idx_product_fk_country` (`fk_country`),
  KEY `idx_product_fk_user_author` (`fk_user_author`),
  KEY `idx_product_fk_barcode_type` (`fk_barcode_type`),
  KEY `idx_product_fk_project` (`fk_project`),
  KEY `idx_product_entity_fk_product_type` (`entity`,`fk_product_type`),
  KEY `fk_product_fk_unit` (`fk_unit`),
  KEY `fk_product_finished` (`finished`),
  CONSTRAINT `fk_product_barcode_type` FOREIGN KEY (`fk_barcode_type`) REFERENCES `llx_c_barcode_type` (`rowid`),
  CONSTRAINT `fk_product_finished` FOREIGN KEY (`finished`) REFERENCES `llx_c_product_nature` (`code`),
  CONSTRAINT `fk_product_fk_country` FOREIGN KEY (`fk_country`) REFERENCES `llx_c_country` (`rowid`),
  CONSTRAINT `fk_product_fk_unit` FOREIGN KEY (`fk_unit`) REFERENCES `llx_c_units` (`rowid`)
) ENGINE=InnoDB AUTO_INCREMENT=111 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_product_association`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_product_association` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `fk_product_pere` int NOT NULL DEFAULT '0',
  `fk_product_fils` int NOT NULL DEFAULT '0',
  `qty` double DEFAULT NULL,
  `incdec` int DEFAULT '1',
  `rang` int DEFAULT '0',
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_product_association` (`fk_product_pere`,`fk_product_fils`),
  KEY `idx_product_association_fils` (`fk_product_fils`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_product_attribute`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_product_attribute` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `ref` varchar(255) NOT NULL,
  `ref_ext` varchar(255) DEFAULT NULL,
  `label` varchar(255) NOT NULL,
  `position` int NOT NULL DEFAULT '0',
  `entity` int NOT NULL DEFAULT '1',
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_product_attribute_ref` (`ref`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_product_attribute_value`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_product_attribute_value` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `fk_product_attribute` int NOT NULL,
  `ref` varchar(180) NOT NULL,
  `value` varchar(255) NOT NULL,
  `entity` int NOT NULL DEFAULT '1',
  `position` int NOT NULL DEFAULT '0',
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_product_attribute_value` (`fk_product_attribute`,`ref`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_product_batch`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_product_batch` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_product_stock` int NOT NULL,
  `eatby` datetime DEFAULT NULL,
  `sellby` datetime DEFAULT NULL,
  `batch` varchar(128) NOT NULL,
  `qty` double NOT NULL DEFAULT '0',
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_product_batch` (`fk_product_stock`,`batch`),
  KEY `idx_fk_product_stock` (`fk_product_stock`),
  KEY `idx_batch` (`batch`),
  CONSTRAINT `fk_product_batch_fk_product_stock` FOREIGN KEY (`fk_product_stock`) REFERENCES `llx_product_stock` (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_product_customer_price`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_product_customer_price` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `entity` int NOT NULL DEFAULT '1',
  `datec` datetime DEFAULT NULL,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_product` int NOT NULL,
  `fk_soc` int NOT NULL,
  `ref_customer` varchar(128) DEFAULT NULL,
  `date_begin` date DEFAULT NULL,
  `date_end` date DEFAULT NULL,
  `price` double(24,8) DEFAULT '0.00000000',
  `price_ttc` double(24,8) DEFAULT '0.00000000',
  `price_min` double(24,8) DEFAULT '0.00000000',
  `price_min_ttc` double(24,8) DEFAULT '0.00000000',
  `price_base_type` varchar(3) DEFAULT 'HT',
  `default_vat_code` varchar(10) DEFAULT NULL,
  `tva_tx` double(7,4) DEFAULT NULL,
  `recuperableonly` int NOT NULL DEFAULT '0',
  `localtax1_tx` double(7,4) DEFAULT '0.0000',
  `localtax1_type` varchar(10) NOT NULL DEFAULT '0',
  `localtax2_tx` double(7,4) DEFAULT '0.0000',
  `localtax2_type` varchar(10) NOT NULL DEFAULT '0',
  `discount_percent` double DEFAULT '0',
  `fk_user` int DEFAULT NULL,
  `price_label` varchar(255) DEFAULT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_customer_price_fk_product_fk_soc` (`fk_product`,`fk_soc`,`date_begin`),
  KEY `idx_product_customer_price_fk_user` (`fk_user`),
  KEY `idx_product_customer_price_fk_soc` (`fk_soc`),
  CONSTRAINT `fk_product_customer_price_fk_product` FOREIGN KEY (`fk_product`) REFERENCES `llx_product` (`rowid`),
  CONSTRAINT `fk_product_customer_price_fk_soc` FOREIGN KEY (`fk_soc`) REFERENCES `llx_societe` (`rowid`),
  CONSTRAINT `fk_product_customer_price_fk_user` FOREIGN KEY (`fk_user`) REFERENCES `llx_user` (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_product_customer_price_extrafields`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_product_customer_price_extrafields` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_object` int NOT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_product_customer_price_extrafields` (`fk_object`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_product_customer_price_log`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_product_customer_price_log` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `entity` int NOT NULL DEFAULT '1',
  `datec` datetime DEFAULT NULL,
  `fk_product` int NOT NULL,
  `fk_soc` int NOT NULL DEFAULT '0',
  `ref_customer` varchar(30) DEFAULT NULL,
  `date_begin` date DEFAULT NULL,
  `date_end` date DEFAULT NULL,
  `price` double(24,8) DEFAULT '0.00000000',
  `price_ttc` double(24,8) DEFAULT '0.00000000',
  `price_min` double(24,8) DEFAULT '0.00000000',
  `price_min_ttc` double(24,8) DEFAULT '0.00000000',
  `price_base_type` varchar(3) DEFAULT 'HT',
  `default_vat_code` varchar(10) DEFAULT NULL,
  `tva_tx` double(7,4) DEFAULT NULL,
  `recuperableonly` int NOT NULL DEFAULT '0',
  `localtax1_tx` double(7,4) DEFAULT '0.0000',
  `localtax1_type` varchar(10) NOT NULL DEFAULT '0',
  `localtax2_tx` double(7,4) DEFAULT '0.0000',
  `localtax2_type` varchar(10) NOT NULL DEFAULT '0',
  `discount_percent` double DEFAULT '0',
  `fk_user` int DEFAULT NULL,
  `price_label` varchar(255) DEFAULT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_product_extrafields`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_product_extrafields` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_object` int NOT NULL,
  `import_key` varchar(14) CHARACTER SET utf8mb3 COLLATE utf8mb3_unicode_ci DEFAULT NULL,
  `precio_oferta` double(24,8) DEFAULT NULL,
  `ficha_equipo_resumen` text COLLATE utf8mb3_unicode_ci,
  `ficha_equipo_detalle` text COLLATE utf8mb3_unicode_ci,
  `ficha_equipo_nota` text COLLATE utf8mb3_unicode_ci,
  `ficha_equipo_fuente` varchar(255) COLLATE utf8mb3_unicode_ci DEFAULT NULL,
  `ficha_producto_tecnica` text COLLATE utf8mb3_unicode_ci,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_product_extrafields` (`fk_object`)
) ENGINE=InnoDB AUTO_INCREMENT=111 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_product_fournisseur_price`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_product_fournisseur_price` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `entity` int NOT NULL DEFAULT '1',
  `datec` datetime DEFAULT NULL,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_product` int DEFAULT NULL,
  `fk_soc` int DEFAULT NULL,
  `ref_fourn` varchar(128) DEFAULT NULL,
  `desc_fourn` text,
  `fk_availability` int DEFAULT NULL,
  `price` double(24,8) DEFAULT '0.00000000',
  `quantity` double DEFAULT NULL,
  `remise_percent` double NOT NULL DEFAULT '0',
  `remise` double NOT NULL DEFAULT '0',
  `unitprice` double(24,8) DEFAULT '0.00000000',
  `charges` double(24,8) DEFAULT '0.00000000',
  `default_vat_code` varchar(10) DEFAULT NULL,
  `barcode` varchar(180) DEFAULT NULL,
  `fk_barcode_type` int DEFAULT NULL,
  `tva_tx` double(7,4) NOT NULL,
  `localtax1_tx` double(7,4) DEFAULT '0.0000',
  `localtax1_type` varchar(10) NOT NULL DEFAULT '0',
  `localtax2_tx` double(7,4) DEFAULT '0.0000',
  `localtax2_type` varchar(10) NOT NULL DEFAULT '0',
  `info_bits` int NOT NULL DEFAULT '0',
  `fk_user` int DEFAULT NULL,
  `fk_supplier_price_expression` int DEFAULT NULL,
  `delivery_time_days` int DEFAULT NULL,
  `supplier_reputation` varchar(10) DEFAULT NULL,
  `packaging` double DEFAULT NULL,
  `fk_multicurrency` int DEFAULT NULL,
  `multicurrency_code` varchar(3) DEFAULT NULL,
  `multicurrency_tx` double(24,8) DEFAULT '1.00000000',
  `multicurrency_unitprice` double(24,8) DEFAULT NULL,
  `multicurrency_price` double(24,8) DEFAULT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  `status` int DEFAULT '1',
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_product_fournisseur_price_ref` (`ref_fourn`,`fk_soc`,`quantity`,`entity`),
  UNIQUE KEY `uk_product_barcode` (`barcode`,`fk_barcode_type`,`entity`),
  KEY `idx_product_fournisseur_price_fk_user` (`fk_user`),
  KEY `idx_product_fourn_price_fk_product` (`fk_product`,`entity`),
  KEY `idx_product_fourn_price_fk_soc` (`fk_soc`,`entity`),
  KEY `idx_product_barcode` (`barcode`),
  KEY `idx_product_fk_barcode_type` (`fk_barcode_type`),
  CONSTRAINT `fk_product_fournisseur_price_barcode_type` FOREIGN KEY (`fk_barcode_type`) REFERENCES `llx_c_barcode_type` (`rowid`),
  CONSTRAINT `fk_product_fournisseur_price_fk_product` FOREIGN KEY (`fk_product`) REFERENCES `llx_product` (`rowid`),
  CONSTRAINT `fk_product_fournisseur_price_fk_user` FOREIGN KEY (`fk_user`) REFERENCES `llx_user` (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_product_fournisseur_price_extrafields`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_product_fournisseur_price_extrafields` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_object` int NOT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_product_fournisseur_price_extrafields` (`fk_object`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_product_fournisseur_price_log`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_product_fournisseur_price_log` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `datec` datetime DEFAULT NULL,
  `fk_product_fournisseur` int NOT NULL,
  `price` double(24,8) DEFAULT '0.00000000',
  `quantity` double DEFAULT NULL,
  `fk_user` int DEFAULT NULL,
  `fk_multicurrency` int DEFAULT NULL,
  `multicurrency_code` varchar(3) DEFAULT NULL,
  `multicurrency_tx` double(24,8) DEFAULT '1.00000000',
  `multicurrency_unitprice` double(24,8) DEFAULT NULL,
  `multicurrency_price` double(24,8) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  KEY `idx_product_fournisseur_price_log_fk_product_fournisseur` (`fk_product_fournisseur`),
  KEY `idx_product_fournisseur_price_log_fk_user` (`fk_user`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_product_lang`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_product_lang` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `fk_product` int NOT NULL DEFAULT '0',
  `lang` varchar(5) NOT NULL DEFAULT '0',
  `label` varchar(255) NOT NULL,
  `description` text,
  `note` mediumtext,
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_product_lang` (`fk_product`,`lang`),
  CONSTRAINT `fk_product_lang_fk_product` FOREIGN KEY (`fk_product`) REFERENCES `llx_product` (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_product_lot`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_product_lot` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `entity` int DEFAULT '1',
  `fk_product` int NOT NULL,
  `batch` varchar(128) DEFAULT NULL,
  `note_public` text,
  `note_private` text,
  `eatby` date DEFAULT NULL,
  `sellby` date DEFAULT NULL,
  `eol_date` datetime DEFAULT NULL,
  `manufacturing_date` datetime DEFAULT NULL,
  `scrapping_date` datetime DEFAULT NULL,
  `qc_frequency` int DEFAULT NULL,
  `lifetime` int DEFAULT NULL,
  `barcode` varchar(180) DEFAULT NULL,
  `fk_barcode_type` int DEFAULT NULL,
  `model_pdf` varchar(255) DEFAULT NULL,
  `last_main_doc` varchar(255) DEFAULT NULL,
  `datec` datetime DEFAULT NULL,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_user_creat` int DEFAULT NULL,
  `fk_user_modif` int DEFAULT NULL,
  `import_key` int DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_product_lot` (`fk_product`,`batch`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_product_lot_extrafields`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_product_lot_extrafields` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_object` int NOT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_product_lot_extrafields` (`fk_object`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_product_price`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_product_price` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `entity` int NOT NULL DEFAULT '1',
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_product` int NOT NULL,
  `date_price` datetime NOT NULL,
  `price_level` smallint DEFAULT '1',
  `price` double(24,8) DEFAULT NULL,
  `price_ttc` double(24,8) DEFAULT NULL,
  `price_min` double(24,8) DEFAULT NULL,
  `price_min_ttc` double(24,8) DEFAULT NULL,
  `price_base_type` varchar(3) CHARACTER SET utf8mb3 COLLATE utf8mb3_unicode_ci DEFAULT 'HT',
  `default_vat_code` varchar(10) CHARACTER SET utf8mb3 COLLATE utf8mb3_unicode_ci DEFAULT NULL,
  `tva_tx` double(7,4) NOT NULL DEFAULT '0.0000',
  `recuperableonly` int NOT NULL DEFAULT '0',
  `localtax1_tx` double(7,4) DEFAULT '0.0000',
  `localtax1_type` varchar(10) CHARACTER SET utf8mb3 COLLATE utf8mb3_unicode_ci NOT NULL DEFAULT '0',
  `localtax2_tx` double(7,4) DEFAULT '0.0000',
  `localtax2_type` varchar(10) CHARACTER SET utf8mb3 COLLATE utf8mb3_unicode_ci NOT NULL DEFAULT '0',
  `fk_user_author` int DEFAULT NULL,
  `price_label` varchar(255) CHARACTER SET utf8mb3 COLLATE utf8mb3_unicode_ci DEFAULT NULL,
  `tosell` tinyint DEFAULT '1',
  `price_by_qty` int NOT NULL DEFAULT '0',
  `fk_price_expression` int DEFAULT NULL,
  `import_key` varchar(14) CHARACTER SET utf8mb3 COLLATE utf8mb3_unicode_ci DEFAULT NULL,
  `fk_multicurrency` int DEFAULT NULL,
  `multicurrency_code` varchar(3) CHARACTER SET utf8mb3 COLLATE utf8mb3_unicode_ci DEFAULT NULL,
  `multicurrency_tx` double(24,8) DEFAULT '1.00000000',
  `multicurrency_price` double(24,8) DEFAULT NULL,
  `multicurrency_price_ttc` double(24,8) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  KEY `idx_product_price_fk_user_author` (`fk_user_author`),
  KEY `idx_product_price_fk_product` (`fk_product`),
  CONSTRAINT `fk_product_price_user_author` FOREIGN KEY (`fk_product`) REFERENCES `llx_product` (`rowid`)
) ENGINE=InnoDB AUTO_INCREMENT=111 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_product_price_by_qty`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_product_price_by_qty` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `fk_product_price` int NOT NULL,
  `price` double(24,8) DEFAULT '0.00000000',
  `price_base_type` varchar(3) CHARACTER SET utf8mb3 COLLATE utf8mb3_unicode_ci DEFAULT 'HT',
  `quantity` double DEFAULT NULL,
  `remise_percent` double NOT NULL DEFAULT '0',
  `remise` double NOT NULL DEFAULT '0',
  `unitprice` double(24,8) DEFAULT '0.00000000',
  `fk_user_creat` int DEFAULT NULL,
  `fk_user_modif` int DEFAULT NULL,
  `fk_multicurrency` int DEFAULT NULL,
  `multicurrency_code` varchar(3) CHARACTER SET utf8mb3 COLLATE utf8mb3_unicode_ci DEFAULT NULL,
  `multicurrency_tx` double(24,8) DEFAULT '1.00000000',
  `multicurrency_price` double(24,8) DEFAULT NULL,
  `multicurrency_price_ttc` double(24,8) DEFAULT NULL,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `import_key` varchar(14) CHARACTER SET utf8mb3 COLLATE utf8mb3_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_product_price_by_qty_level` (`fk_product_price`,`quantity`),
  KEY `idx_product_price_by_qty_fk_product_price` (`fk_product_price`),
  CONSTRAINT `fk_product_price_by_qty_fk_product_price` FOREIGN KEY (`fk_product_price`) REFERENCES `llx_product_price` (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_product_price_extrafields`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_product_price_extrafields` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_object` int NOT NULL,
  `import_key` varchar(14) CHARACTER SET utf8mb3 COLLATE utf8mb3_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_product_price_extrafields` (`fk_object`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_product_pricerules`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_product_pricerules` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `level` int NOT NULL,
  `fk_level` int NOT NULL,
  `var_percent` double NOT NULL,
  `var_min_percent` double NOT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `unique_level` (`level`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_product_stock`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_product_stock` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_product` int NOT NULL,
  `fk_entrepot` int NOT NULL,
  `reel` double DEFAULT NULL,
  `import_key` varchar(14) CHARACTER SET utf8mb3 COLLATE utf8mb3_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_product_stock` (`fk_product`,`fk_entrepot`),
  KEY `idx_product_stock_fk_product` (`fk_product`),
  KEY `idx_product_stock_fk_entrepot` (`fk_entrepot`),
  CONSTRAINT `fk_entrepot_entrepot_rowid` FOREIGN KEY (`fk_entrepot`) REFERENCES `llx_entrepot` (`rowid`),
  CONSTRAINT `fk_product_product_rowid` FOREIGN KEY (`fk_product`) REFERENCES `llx_product` (`rowid`)
) ENGINE=InnoDB AUTO_INCREMENT=111 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_product_thirdparty`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_product_thirdparty` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `fk_product` int NOT NULL,
  `fk_soc` int NOT NULL,
  `fk_product_thirdparty_relation_type` int NOT NULL,
  `date_start` datetime DEFAULT NULL,
  `date_end` datetime DEFAULT NULL,
  `fk_project` int DEFAULT NULL,
  `description` text,
  `note_public` text,
  `note_private` text,
  `date_creation` datetime NOT NULL,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_user_creat` int NOT NULL,
  `fk_user_modif` int DEFAULT NULL,
  `last_main_doc` varchar(255) DEFAULT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  `model_pdf` varchar(255) DEFAULT NULL,
  `status` int NOT NULL DEFAULT '1',
  PRIMARY KEY (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_product_warehouse_properties`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_product_warehouse_properties` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_product` int NOT NULL,
  `fk_entrepot` int NOT NULL,
  `seuil_stock_alerte` float DEFAULT '0',
  `desiredstock` float DEFAULT '0',
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_projet`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_projet` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `fk_project` int DEFAULT NULL,
  `fk_soc` int DEFAULT NULL,
  `datec` datetime DEFAULT NULL,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `dateo` date DEFAULT NULL,
  `datee` date DEFAULT NULL,
  `ref` varchar(50) DEFAULT NULL,
  `ref_ext` varchar(50) DEFAULT NULL,
  `entity` int NOT NULL DEFAULT '1',
  `title` varchar(255) NOT NULL,
  `description` text,
  `fk_user_creat` int NOT NULL,
  `fk_user_modif` int DEFAULT NULL,
  `public` int DEFAULT NULL,
  `fk_statut` int NOT NULL DEFAULT '0',
  `fk_opp_status` int DEFAULT NULL,
  `opp_percent` double(5,2) DEFAULT NULL,
  `fk_opp_status_end` int DEFAULT NULL,
  `date_close` datetime DEFAULT NULL,
  `fk_user_close` int DEFAULT NULL,
  `note_private` text,
  `note_public` text,
  `email_msgid` varchar(175) DEFAULT NULL,
  `email_date` datetime DEFAULT NULL,
  `opp_amount` double(24,8) DEFAULT NULL,
  `budget_amount` double(24,8) DEFAULT NULL,
  `usage_opportunity` int DEFAULT '0',
  `usage_task` int DEFAULT '1',
  `usage_bill_time` int DEFAULT '0',
  `usage_organize_event` int DEFAULT '0',
  `date_start_event` datetime DEFAULT NULL,
  `date_end_event` datetime DEFAULT NULL,
  `location` varchar(255) DEFAULT NULL,
  `accept_conference_suggestions` int DEFAULT '0',
  `accept_booth_suggestions` int DEFAULT '0',
  `max_attendees` int DEFAULT '0',
  `price_registration` double(24,8) DEFAULT NULL,
  `price_booth` double(24,8) DEFAULT NULL,
  `model_pdf` varchar(255) DEFAULT NULL,
  `ip` varchar(250) DEFAULT NULL,
  `last_main_doc` varchar(255) DEFAULT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  `extraparams` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_projet_ref` (`ref`,`entity`),
  KEY `idx_projet_fk_soc` (`fk_soc`),
  KEY `idx_projet_ref` (`ref`),
  KEY `idx_projet_fk_statut` (`fk_statut`),
  KEY `idx_projet_fk_opp_status` (`fk_opp_status`),
  CONSTRAINT `fk_projet_fk_soc` FOREIGN KEY (`fk_soc`) REFERENCES `llx_societe` (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_projet_extrafields`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_projet_extrafields` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_object` int NOT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_projet_extrafields` (`fk_object`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_projet_task`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_projet_task` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `ref` varchar(50) DEFAULT NULL,
  `entity` int NOT NULL DEFAULT '1',
  `fk_projet` int NOT NULL,
  `fk_task_parent` int NOT NULL DEFAULT '0',
  `datec` datetime DEFAULT NULL,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `dateo` datetime DEFAULT NULL,
  `datee` datetime DEFAULT NULL,
  `datev` datetime DEFAULT NULL,
  `label` varchar(255) NOT NULL,
  `description` text,
  `duration_effective` double DEFAULT '0',
  `planned_workload` double DEFAULT '0',
  `progress` int DEFAULT '0',
  `priority` int DEFAULT '0',
  `budget_amount` double(24,8) DEFAULT NULL,
  `fk_user_creat` int DEFAULT NULL,
  `fk_user_modif` int DEFAULT NULL,
  `fk_user_valid` int DEFAULT NULL,
  `fk_statut` smallint NOT NULL DEFAULT '0',
  `note_private` text,
  `note_public` text,
  `rang` int DEFAULT '0',
  `model_pdf` varchar(255) DEFAULT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  `billable` smallint DEFAULT '1',
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_projet_task_ref` (`ref`,`entity`),
  KEY `idx_projet_task_fk_projet` (`fk_projet`),
  KEY `idx_projet_task_fk_user_creat` (`fk_user_creat`),
  KEY `idx_projet_task_fk_user_valid` (`fk_user_valid`),
  CONSTRAINT `fk_projet_task_fk_projet` FOREIGN KEY (`fk_projet`) REFERENCES `llx_projet` (`rowid`),
  CONSTRAINT `fk_projet_task_fk_user_creat` FOREIGN KEY (`fk_user_creat`) REFERENCES `llx_user` (`rowid`),
  CONSTRAINT `fk_projet_task_fk_user_valid` FOREIGN KEY (`fk_user_valid`) REFERENCES `llx_user` (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_projet_task_extrafields`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_projet_task_extrafields` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_object` int NOT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_projet_task_extrafields` (`fk_object`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_propal`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_propal` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `ref` varchar(30) NOT NULL,
  `entity` int NOT NULL DEFAULT '1',
  `ref_ext` varchar(255) DEFAULT NULL,
  `ref_client` varchar(255) DEFAULT NULL,
  `fk_soc` int DEFAULT NULL,
  `fk_projet` int DEFAULT NULL,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `datec` datetime DEFAULT NULL,
  `datep` date DEFAULT NULL,
  `fin_validite` datetime DEFAULT NULL,
  `date_valid` datetime DEFAULT NULL,
  `date_signature` datetime DEFAULT NULL,
  `date_cloture` datetime DEFAULT NULL,
  `fk_user_author` int DEFAULT NULL,
  `fk_user_modif` int DEFAULT NULL,
  `fk_user_valid` int DEFAULT NULL,
  `fk_user_signature` int DEFAULT NULL,
  `fk_user_cloture` int DEFAULT NULL,
  `fk_statut` smallint NOT NULL DEFAULT '0',
  `price` double DEFAULT '0',
  `remise_percent` double DEFAULT '0',
  `remise_absolue` double DEFAULT '0',
  `remise` double DEFAULT '0',
  `total_ht` double(24,8) DEFAULT '0.00000000',
  `total_tva` double(24,8) DEFAULT '0.00000000',
  `localtax1` double(24,8) DEFAULT '0.00000000',
  `localtax2` double(24,8) DEFAULT '0.00000000',
  `total_ttc` double(24,8) DEFAULT '0.00000000',
  `fk_account` int DEFAULT NULL,
  `fk_currency` varchar(3) DEFAULT NULL,
  `fk_cond_reglement` int DEFAULT NULL,
  `deposit_percent` varchar(63) DEFAULT NULL,
  `fk_mode_reglement` int DEFAULT NULL,
  `online_sign_ip` varchar(48) DEFAULT NULL,
  `online_sign_name` varchar(64) DEFAULT NULL,
  `note_private` text,
  `note_public` text,
  `model_pdf` varchar(255) DEFAULT NULL,
  `model_pdf_pos_sign` varchar(32) DEFAULT NULL,
  `last_main_doc` varchar(255) DEFAULT NULL,
  `date_livraison` date DEFAULT NULL,
  `fk_shipping_method` int DEFAULT NULL,
  `fk_warehouse` int DEFAULT NULL,
  `fk_availability` int DEFAULT NULL,
  `fk_input_reason` int DEFAULT NULL,
  `fk_incoterms` int DEFAULT NULL,
  `location_incoterms` varchar(255) DEFAULT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  `extraparams` varchar(255) DEFAULT NULL,
  `fk_delivery_address` int DEFAULT NULL,
  `fk_multicurrency` int DEFAULT NULL,
  `multicurrency_code` varchar(3) DEFAULT NULL,
  `multicurrency_tx` double(24,8) DEFAULT '1.00000000',
  `multicurrency_total_ht` double(24,8) DEFAULT '0.00000000',
  `multicurrency_total_tva` double(24,8) DEFAULT '0.00000000',
  `multicurrency_total_ttc` double(24,8) DEFAULT '0.00000000',
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_propal_ref` (`ref`,`entity`),
  KEY `idx_propal_fk_soc` (`fk_soc`),
  KEY `idx_propal_fk_user_author` (`fk_user_author`),
  KEY `idx_propal_fk_user_valid` (`fk_user_valid`),
  KEY `idx_propal_fk_user_signature` (`fk_user_signature`),
  KEY `idx_propal_fk_user_cloture` (`fk_user_cloture`),
  KEY `idx_propal_fk_projet` (`fk_projet`),
  KEY `idx_propal_fk_account` (`fk_account`),
  KEY `idx_propal_fk_currency` (`fk_currency`),
  KEY `idx_propal_fk_warehouse` (`fk_warehouse`),
  CONSTRAINT `fk_propal_fk_projet` FOREIGN KEY (`fk_projet`) REFERENCES `llx_projet` (`rowid`),
  CONSTRAINT `fk_propal_fk_soc` FOREIGN KEY (`fk_soc`) REFERENCES `llx_societe` (`rowid`),
  CONSTRAINT `fk_propal_fk_user_author` FOREIGN KEY (`fk_user_author`) REFERENCES `llx_user` (`rowid`),
  CONSTRAINT `fk_propal_fk_user_cloture` FOREIGN KEY (`fk_user_cloture`) REFERENCES `llx_user` (`rowid`),
  CONSTRAINT `fk_propal_fk_user_signature` FOREIGN KEY (`fk_user_signature`) REFERENCES `llx_user` (`rowid`),
  CONSTRAINT `fk_propal_fk_user_valid` FOREIGN KEY (`fk_user_valid`) REFERENCES `llx_user` (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_propal_extrafields`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_propal_extrafields` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_object` int NOT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_propal_extrafields` (`fk_object`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_propal_merge_pdf_product`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_propal_merge_pdf_product` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `fk_product` int NOT NULL,
  `file_name` varchar(200) NOT NULL,
  `lang` varchar(5) DEFAULT NULL,
  `fk_user_author` int DEFAULT NULL,
  `fk_user_mod` int NOT NULL,
  `datec` datetime NOT NULL,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_propaldet`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_propaldet` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `fk_propal` int NOT NULL,
  `fk_parent_line` int DEFAULT NULL,
  `fk_product` int DEFAULT NULL,
  `label` varchar(255) DEFAULT NULL,
  `description` text,
  `fk_remise_except` int DEFAULT NULL,
  `vat_src_code` varchar(10) DEFAULT '',
  `tva_tx` double(7,4) DEFAULT '0.0000',
  `localtax1_tx` double(7,4) DEFAULT '0.0000',
  `localtax1_type` varchar(10) DEFAULT NULL,
  `localtax2_tx` double(7,4) DEFAULT '0.0000',
  `localtax2_type` varchar(10) DEFAULT NULL,
  `qty` double DEFAULT NULL,
  `remise_percent` double DEFAULT '0',
  `remise` double DEFAULT '0',
  `price` double DEFAULT NULL,
  `subprice` double(24,8) DEFAULT '0.00000000',
  `subprice_ttc` double(24,8) DEFAULT '0.00000000',
  `total_ht` double(24,8) DEFAULT '0.00000000',
  `total_tva` double(24,8) DEFAULT '0.00000000',
  `total_localtax1` double(24,8) DEFAULT '0.00000000',
  `total_localtax2` double(24,8) DEFAULT '0.00000000',
  `total_ttc` double(24,8) DEFAULT '0.00000000',
  `product_type` int DEFAULT '0',
  `date_start` datetime DEFAULT NULL,
  `date_end` datetime DEFAULT NULL,
  `info_bits` int DEFAULT '0',
  `buy_price_ht` double(24,8) DEFAULT '0.00000000',
  `fk_product_fournisseur_price` int DEFAULT NULL,
  `special_code` int DEFAULT '0',
  `rang` int DEFAULT '0',
  `fk_unit` int DEFAULT NULL,
  `fk_multicurrency` int DEFAULT NULL,
  `multicurrency_code` varchar(3) DEFAULT NULL,
  `multicurrency_subprice` double(24,8) DEFAULT '0.00000000',
  `multicurrency_subprice_ttc` double(24,8) DEFAULT '0.00000000',
  `multicurrency_total_ht` double(24,8) DEFAULT '0.00000000',
  `multicurrency_total_tva` double(24,8) DEFAULT '0.00000000',
  `multicurrency_total_ttc` double(24,8) DEFAULT '0.00000000',
  `import_key` varchar(14) DEFAULT NULL,
  `extraparams` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  KEY `idx_propaldet_fk_propal` (`fk_propal`),
  KEY `idx_propaldet_fk_product` (`fk_product`),
  KEY `fk_propaldet_fk_unit` (`fk_unit`),
  CONSTRAINT `fk_propaldet_fk_propal` FOREIGN KEY (`fk_propal`) REFERENCES `llx_propal` (`rowid`),
  CONSTRAINT `fk_propaldet_fk_unit` FOREIGN KEY (`fk_unit`) REFERENCES `llx_c_units` (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_propaldet_extrafields`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_propaldet_extrafields` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_object` int NOT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_propaldet_extrafields` (`fk_object`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_reception`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_reception` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `ref` varchar(30) NOT NULL,
  `entity` int NOT NULL DEFAULT '1',
  `fk_soc` int NOT NULL,
  `fk_projet` int DEFAULT NULL,
  `ref_ext` varchar(30) DEFAULT NULL,
  `ref_supplier` varchar(255) DEFAULT NULL,
  `date_creation` datetime DEFAULT NULL,
  `fk_user_author` int DEFAULT NULL,
  `fk_user_modif` int DEFAULT NULL,
  `date_valid` datetime DEFAULT NULL,
  `fk_user_valid` int DEFAULT NULL,
  `date_delivery` datetime DEFAULT NULL,
  `date_reception` datetime DEFAULT NULL,
  `fk_shipping_method` int DEFAULT NULL,
  `tracking_number` varchar(50) DEFAULT NULL,
  `fk_statut` smallint DEFAULT '0',
  `billed` smallint DEFAULT '0',
  `height` float DEFAULT NULL,
  `width` float DEFAULT NULL,
  `size_units` int DEFAULT NULL,
  `size` float DEFAULT NULL,
  `weight_units` int DEFAULT NULL,
  `weight` float DEFAULT NULL,
  `note_private` text,
  `note_public` text,
  `model_pdf` varchar(255) DEFAULT NULL,
  `fk_incoterms` int DEFAULT NULL,
  `location_incoterms` varchar(255) DEFAULT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  `extraparams` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `idx_reception_uk_ref` (`ref`,`entity`),
  KEY `idx_reception_fk_soc` (`fk_soc`),
  KEY `idx_reception_fk_user_author` (`fk_user_author`),
  KEY `idx_reception_fk_user_valid` (`fk_user_valid`),
  KEY `idx_reception_fk_shipping_method` (`fk_shipping_method`),
  CONSTRAINT `fk_reception_fk_shipping_method` FOREIGN KEY (`fk_shipping_method`) REFERENCES `llx_c_shipment_mode` (`rowid`),
  CONSTRAINT `fk_reception_fk_soc` FOREIGN KEY (`fk_soc`) REFERENCES `llx_societe` (`rowid`),
  CONSTRAINT `fk_reception_fk_user_author` FOREIGN KEY (`fk_user_author`) REFERENCES `llx_user` (`rowid`),
  CONSTRAINT `fk_reception_fk_user_valid` FOREIGN KEY (`fk_user_valid`) REFERENCES `llx_user` (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_reception_extrafields`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_reception_extrafields` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_object` int NOT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_reception_extrafields` (`fk_object`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_receptiondet_batch`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_receptiondet_batch` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `fk_reception` int DEFAULT NULL,
  `fk_element` int DEFAULT NULL,
  `fk_elementdet` int DEFAULT NULL,
  `element_type` varchar(50) NOT NULL DEFAULT 'supplier_order',
  `fk_product` int DEFAULT NULL,
  `qty` float DEFAULT NULL,
  `fk_entrepot` int DEFAULT NULL,
  `fk_projet` int DEFAULT NULL,
  `comment` varchar(255) DEFAULT NULL,
  `batch` varchar(128) DEFAULT NULL,
  `eatby` date DEFAULT NULL,
  `sellby` date DEFAULT NULL,
  `status` int DEFAULT NULL,
  `fk_user` int DEFAULT NULL,
  `datec` datetime DEFAULT NULL,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `cost_price` double(24,8) DEFAULT '0.00000000',
  `extraparams` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  KEY `idx_receptiondet_batch_fk_element` (`fk_element`),
  KEY `idx_receptiondet_batch_fk_reception` (`fk_reception`),
  KEY `idx_receptiondet_batch_fk_product` (`fk_product`),
  KEY `idx_receptiondet_batch_fk_elementdet` (`fk_elementdet`),
  CONSTRAINT `fk_receptiondet_batch_fk_reception` FOREIGN KEY (`fk_reception`) REFERENCES `llx_reception` (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_receptiondet_batch_extrafields`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_receptiondet_batch_extrafields` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_object` int NOT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_receptiondet_batch_extrafields` (`fk_object`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_resource`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_resource` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `entity` int NOT NULL DEFAULT '1',
  `ref` varchar(255) DEFAULT NULL,
  `asset_number` varchar(255) DEFAULT NULL,
  `description` text,
  `fk_code_type_resource` varchar(32) DEFAULT NULL,
  `address` varchar(255) DEFAULT NULL,
  `zip` varchar(25) DEFAULT NULL,
  `town` varchar(50) DEFAULT NULL,
  `photo_filename` varchar(255) DEFAULT NULL,
  `max_users` int DEFAULT NULL,
  `phone` varchar(30) DEFAULT NULL,
  `email` varchar(255) DEFAULT NULL,
  `url` varchar(255) DEFAULT NULL,
  `datec` datetime DEFAULT NULL,
  `date_valid` datetime DEFAULT NULL,
  `fk_user_author` int DEFAULT NULL,
  `fk_user_modif` int DEFAULT NULL,
  `fk_user_valid` int DEFAULT NULL,
  `fk_statut` smallint NOT NULL DEFAULT '0',
  `note_public` text,
  `note_private` text,
  `import_key` varchar(14) DEFAULT NULL,
  `extraparams` varchar(255) DEFAULT NULL,
  `fk_country` int DEFAULT NULL,
  `fk_state` int DEFAULT NULL,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_resource_ref` (`ref`,`entity`),
  KEY `fk_code_type_resource_idx` (`fk_code_type_resource`),
  KEY `idx_resource_fk_country` (`fk_country`),
  KEY `idx_resource_fk_state` (`fk_state`),
  CONSTRAINT `fk_resource_fk_country` FOREIGN KEY (`fk_country`) REFERENCES `llx_c_country` (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_resource_extrafields`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_resource_extrafields` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_object` int NOT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_resource_extrafields` (`fk_object`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_rights_def`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_rights_def` (
  `id` int NOT NULL,
  `entity` int NOT NULL DEFAULT '1',
  `libelle` varchar(255) DEFAULT NULL,
  `module` varchar(64) DEFAULT NULL,
  `module_origin` varchar(64) DEFAULT NULL,
  `module_position` int NOT NULL DEFAULT '0',
  `family_position` int NOT NULL DEFAULT '0',
  `perms` varchar(50) DEFAULT NULL,
  `subperms` varchar(50) DEFAULT NULL,
  `type` varchar(1) DEFAULT NULL,
  `bydefault` tinyint DEFAULT '0',
  `enabled` text,
  PRIMARY KEY (`id`,`entity`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_salary`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_salary` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `ref` varchar(30) DEFAULT NULL,
  `ref_ext` varchar(255) DEFAULT NULL,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `datec` datetime DEFAULT NULL,
  `fk_user` int NOT NULL,
  `datep` date DEFAULT NULL,
  `datev` date DEFAULT NULL,
  `salary` double(24,8) DEFAULT NULL,
  `amount` double(24,8) NOT NULL DEFAULT '0.00000000',
  `fk_projet` int DEFAULT NULL,
  `fk_typepayment` int NOT NULL,
  `num_payment` varchar(50) DEFAULT NULL,
  `label` varchar(255) DEFAULT NULL,
  `datesp` date DEFAULT NULL,
  `dateep` date DEFAULT NULL,
  `entity` int NOT NULL DEFAULT '1',
  `note` text,
  `note_public` text,
  `fk_bank` int DEFAULT NULL,
  `paye` smallint NOT NULL DEFAULT '0',
  `fk_account` int DEFAULT NULL,
  `fk_user_author` int DEFAULT NULL,
  `fk_user_modif` int DEFAULT NULL,
  PRIMARY KEY (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_salary_extrafields`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_salary_extrafields` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_object` int NOT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_salary_extrafields` (`fk_object`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_societe`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_societe` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `nom` varchar(128) DEFAULT NULL,
  `name_alias` varchar(128) DEFAULT NULL,
  `entity` int NOT NULL DEFAULT '1',
  `ref_ext` varchar(255) DEFAULT NULL,
  `statut` tinyint DEFAULT '0',
  `parent` int DEFAULT NULL,
  `status` tinyint DEFAULT '1',
  `code_client` varchar(24) DEFAULT NULL,
  `code_fournisseur` varchar(24) DEFAULT NULL,
  `tp_payment_reference` varchar(25) DEFAULT NULL,
  `accountancy_code_customer_general` varchar(32) DEFAULT NULL,
  `code_compta` varchar(32) DEFAULT NULL,
  `accountancy_code_supplier_general` varchar(32) DEFAULT NULL,
  `code_compta_fournisseur` varchar(32) DEFAULT NULL,
  `address` varchar(255) DEFAULT NULL,
  `zip` varchar(25) DEFAULT NULL,
  `town` varchar(50) DEFAULT NULL,
  `fk_departement` int DEFAULT '0',
  `fk_pays` int DEFAULT '0',
  `geolat` double(24,8) DEFAULT NULL,
  `geolong` double(24,8) DEFAULT NULL,
  `geopoint` point DEFAULT NULL,
  `georesultcode` varchar(16) DEFAULT NULL,
  `phone` varchar(30) DEFAULT NULL,
  `phone_mobile` varchar(30) DEFAULT NULL,
  `fax` varchar(30) DEFAULT NULL,
  `url` varchar(255) DEFAULT NULL,
  `email` varchar(128) DEFAULT NULL,
  `fk_account` int DEFAULT '0',
  `socialnetworks` text,
  `fk_effectif` int DEFAULT '0',
  `fk_typent` int DEFAULT NULL,
  `fk_forme_juridique` int DEFAULT '0',
  `fk_currency` varchar(3) DEFAULT NULL,
  `siren` varchar(128) DEFAULT NULL,
  `siret` varchar(128) DEFAULT NULL,
  `ape` varchar(128) DEFAULT NULL,
  `idprof4` varchar(128) DEFAULT NULL,
  `idprof5` varchar(128) DEFAULT NULL,
  `idprof6` varchar(128) DEFAULT NULL,
  `tva_intra` varchar(20) DEFAULT NULL,
  `capital` double(24,8) DEFAULT NULL,
  `fk_stcomm` int NOT NULL DEFAULT '0',
  `note_private` text,
  `note_public` text,
  `model_pdf` varchar(255) DEFAULT NULL,
  `last_main_doc` varchar(255) DEFAULT NULL,
  `prefix_comm` varchar(5) DEFAULT NULL,
  `client` tinyint DEFAULT '0',
  `fournisseur` tinyint DEFAULT '0',
  `supplier_account` varchar(32) DEFAULT NULL,
  `fk_prospectlevel` varchar(12) DEFAULT NULL,
  `fk_incoterms` int DEFAULT NULL,
  `location_incoterms` varchar(255) DEFAULT NULL,
  `customer_bad` tinyint DEFAULT '0',
  `customer_rate` double DEFAULT '0',
  `supplier_rate` double DEFAULT '0',
  `remise_client` double DEFAULT '0',
  `remise_supplier` double DEFAULT '0',
  `mode_reglement` tinyint DEFAULT NULL,
  `cond_reglement` tinyint DEFAULT NULL,
  `deposit_percent` varchar(63) DEFAULT NULL,
  `transport_mode` tinyint DEFAULT NULL,
  `mode_reglement_supplier` tinyint DEFAULT NULL,
  `cond_reglement_supplier` tinyint DEFAULT NULL,
  `transport_mode_supplier` tinyint DEFAULT NULL,
  `fk_shipping_method` int DEFAULT NULL,
  `tva_assuj` tinyint DEFAULT '1',
  `vat_reverse_charge` tinyint DEFAULT '0',
  `localtax1_assuj` tinyint DEFAULT '0',
  `localtax1_value` double(7,4) DEFAULT NULL,
  `localtax2_assuj` tinyint DEFAULT '0',
  `localtax2_value` double(7,4) DEFAULT NULL,
  `barcode` varchar(180) DEFAULT NULL,
  `fk_barcode_type` int DEFAULT '0',
  `price_level` int DEFAULT NULL,
  `outstanding_limit` double(24,8) DEFAULT NULL,
  `order_min_amount` double(24,8) DEFAULT NULL,
  `supplier_order_min_amount` double(24,8) DEFAULT NULL,
  `default_lang` varchar(6) DEFAULT NULL,
  `logo` varchar(255) DEFAULT NULL,
  `logo_squarred` varchar(255) DEFAULT NULL,
  `canvas` varchar(32) DEFAULT NULL,
  `fk_warehouse` int DEFAULT NULL,
  `webservices_url` varchar(255) DEFAULT NULL,
  `webservices_key` varchar(128) DEFAULT NULL,
  `accountancy_code_sell` varchar(32) DEFAULT NULL,
  `accountancy_code_buy` varchar(32) DEFAULT NULL,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `datec` datetime DEFAULT NULL,
  `fk_user_creat` int DEFAULT NULL,
  `fk_user_modif` int DEFAULT NULL,
  `fk_multicurrency` int DEFAULT NULL,
  `multicurrency_code` varchar(3) DEFAULT NULL,
  `ip` varchar(250) DEFAULT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_societe_prefix_comm` (`prefix_comm`,`entity`),
  UNIQUE KEY `uk_societe_code_client` (`code_client`,`entity`),
  UNIQUE KEY `uk_societe_code_fournisseur` (`code_fournisseur`,`entity`),
  UNIQUE KEY `uk_societe_barcode` (`barcode`,`fk_barcode_type`,`entity`),
  KEY `idx_societe_nom` (`nom`),
  KEY `idx_societe_user_creat` (`fk_user_creat`),
  KEY `idx_societe_user_modif` (`fk_user_modif`),
  KEY `idx_societe_stcomm` (`fk_stcomm`),
  KEY `idx_societe_pays` (`fk_pays`),
  KEY `idx_societe_account` (`fk_account`),
  KEY `idx_societe_prospectlevel` (`fk_prospectlevel`),
  KEY `idx_societe_typent` (`fk_typent`),
  KEY `idx_societe_forme_juridique` (`fk_forme_juridique`),
  KEY `idx_societe_shipping_method` (`fk_shipping_method`)
) ENGINE=InnoDB AUTO_INCREMENT=15 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_societe_account`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_societe_account` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `entity` int DEFAULT '1',
  `login` varchar(128) NOT NULL,
  `pass_encoding` varchar(24) DEFAULT NULL,
  `pass_crypted` varchar(128) DEFAULT NULL,
  `pass_temp` varchar(128) DEFAULT NULL,
  `fk_soc` int DEFAULT NULL,
  `fk_website` int DEFAULT NULL,
  `site` varchar(128) NOT NULL,
  `site_account` varchar(128) DEFAULT NULL,
  `key_account` varchar(128) DEFAULT NULL,
  `note_private` text,
  `date_last_login` datetime DEFAULT NULL,
  `date_previous_login` datetime DEFAULT NULL,
  `date_last_reset_password` datetime DEFAULT NULL,
  `date_creation` datetime NOT NULL,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_user_creat` int NOT NULL,
  `fk_user_modif` int DEFAULT NULL,
  `ip` varchar(250) DEFAULT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  `status` int DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_societe_account_login_website` (`entity`,`login`,`site`,`fk_website`),
  UNIQUE KEY `uk_societe_account_key_account_soc` (`entity`,`fk_soc`,`key_account`,`site`,`fk_website`),
  KEY `idx_societe_account_rowid` (`rowid`),
  KEY `idx_societe_account_login` (`login`),
  KEY `idx_societe_account_status` (`status`),
  KEY `idx_societe_account_fk_website` (`fk_website`),
  KEY `idx_societe_account_fk_soc` (`fk_soc`),
  CONSTRAINT `llx_societe_account_fk_societe` FOREIGN KEY (`fk_soc`) REFERENCES `llx_societe` (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_societe_commerciaux`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_societe_commerciaux` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `fk_soc` int DEFAULT NULL,
  `fk_user` int DEFAULT NULL,
  `fk_c_type_contact_code` varchar(32) NOT NULL DEFAULT 'SALESREPTHIRD',
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_societe_commerciaux_c_type_contact` (`fk_soc`,`fk_user`,`fk_c_type_contact_code`),
  KEY `fk_societe_commerciaux_fk_user` (`fk_user`),
  CONSTRAINT `fk_societe_commerciaux_fk_soc` FOREIGN KEY (`fk_soc`) REFERENCES `llx_societe` (`rowid`),
  CONSTRAINT `fk_societe_commerciaux_fk_user` FOREIGN KEY (`fk_user`) REFERENCES `llx_user` (`rowid`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_societe_contacts`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_societe_contacts` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `entity` int NOT NULL DEFAULT '1',
  `date_creation` datetime NOT NULL,
  `fk_soc` int NOT NULL,
  `fk_c_type_contact` int NOT NULL,
  `fk_socpeople` int NOT NULL,
  `tms` timestamp NULL DEFAULT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `idx_societe_contacts_idx1` (`entity`,`fk_soc`,`fk_c_type_contact`,`fk_socpeople`),
  KEY `fk_societe_contacts_fk_c_type_contact` (`fk_c_type_contact`),
  KEY `fk_societe_contacts_fk_soc` (`fk_soc`),
  KEY `fk_societe_contacts_fk_socpeople` (`fk_socpeople`),
  CONSTRAINT `fk_societe_contacts_fk_c_type_contact` FOREIGN KEY (`fk_c_type_contact`) REFERENCES `llx_c_type_contact` (`rowid`),
  CONSTRAINT `fk_societe_contacts_fk_soc` FOREIGN KEY (`fk_soc`) REFERENCES `llx_societe` (`rowid`),
  CONSTRAINT `fk_societe_contacts_fk_socpeople` FOREIGN KEY (`fk_socpeople`) REFERENCES `llx_socpeople` (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_societe_extrafields`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_societe_extrafields` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_object` int NOT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_societe_extrafields` (`fk_object`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_societe_prices`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_societe_prices` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `fk_soc` int DEFAULT '0',
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `datec` datetime DEFAULT NULL,
  `fk_user_author` int DEFAULT NULL,
  `price_level` tinyint DEFAULT '1',
  PRIMARY KEY (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_societe_remise`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_societe_remise` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `entity` int NOT NULL DEFAULT '1',
  `fk_soc` int NOT NULL,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `datec` datetime DEFAULT NULL,
  `fk_user_author` int DEFAULT NULL,
  `remise_client` double(7,4) NOT NULL DEFAULT '0.0000',
  `note` text,
  PRIMARY KEY (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_societe_remise_except`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_societe_remise_except` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `entity` int NOT NULL DEFAULT '1',
  `fk_soc` int NOT NULL,
  `discount_type` int NOT NULL DEFAULT '0',
  `datec` datetime DEFAULT NULL,
  `amount_ht` double(24,8) NOT NULL,
  `amount_tva` double(24,8) NOT NULL DEFAULT '0.00000000',
  `amount_ttc` double(24,8) NOT NULL DEFAULT '0.00000000',
  `tva_tx` double(7,4) NOT NULL DEFAULT '0.0000',
  `vat_src_code` varchar(10) DEFAULT '',
  `fk_user` int NOT NULL,
  `fk_facture_line` int DEFAULT NULL,
  `fk_facture` int DEFAULT NULL,
  `fk_facture_source` int DEFAULT NULL,
  `fk_invoice_supplier_line` int DEFAULT NULL,
  `fk_invoice_supplier` int DEFAULT NULL,
  `fk_invoice_supplier_source` int DEFAULT NULL,
  `description` text NOT NULL,
  `multicurrency_code` varchar(3) DEFAULT NULL,
  `multicurrency_tx` double(24,8) DEFAULT NULL,
  `multicurrency_amount_ht` double(24,8) NOT NULL DEFAULT '0.00000000',
  `multicurrency_amount_tva` double(24,8) NOT NULL DEFAULT '0.00000000',
  `multicurrency_amount_ttc` double(24,8) NOT NULL DEFAULT '0.00000000',
  PRIMARY KEY (`rowid`),
  KEY `idx_societe_remise_except_fk_user` (`fk_user`),
  KEY `idx_societe_remise_except_fk_soc` (`fk_soc`),
  KEY `idx_societe_remise_except_fk_facture_line` (`fk_facture_line`),
  KEY `idx_societe_remise_except_fk_facture` (`fk_facture`),
  KEY `idx_societe_remise_except_fk_facture_source` (`fk_facture_source`),
  KEY `idx_societe_remise_except_discount_type` (`discount_type`),
  KEY `fk_soc_remise_fk_invoice_supplier_line` (`fk_invoice_supplier_line`),
  KEY `fk_societe_remise_fk_invoice_supplier_source` (`fk_invoice_supplier`),
  CONSTRAINT `fk_soc_remise_fk_facture_line` FOREIGN KEY (`fk_facture_line`) REFERENCES `llx_facturedet` (`rowid`),
  CONSTRAINT `fk_soc_remise_fk_invoice_supplier_line` FOREIGN KEY (`fk_invoice_supplier_line`) REFERENCES `llx_facture_fourn_det` (`rowid`),
  CONSTRAINT `fk_soc_remise_fk_soc` FOREIGN KEY (`fk_soc`) REFERENCES `llx_societe` (`rowid`),
  CONSTRAINT `fk_societe_remise_fk_facture` FOREIGN KEY (`fk_facture`) REFERENCES `llx_facture` (`rowid`),
  CONSTRAINT `fk_societe_remise_fk_facture_source` FOREIGN KEY (`fk_facture_source`) REFERENCES `llx_facture` (`rowid`),
  CONSTRAINT `fk_societe_remise_fk_invoice_supplier` FOREIGN KEY (`fk_invoice_supplier`) REFERENCES `llx_facture_fourn` (`rowid`),
  CONSTRAINT `fk_societe_remise_fk_invoice_supplier_source` FOREIGN KEY (`fk_invoice_supplier`) REFERENCES `llx_facture_fourn` (`rowid`),
  CONSTRAINT `fk_societe_remise_fk_user` FOREIGN KEY (`fk_user`) REFERENCES `llx_user` (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_societe_remise_supplier`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_societe_remise_supplier` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `entity` int NOT NULL DEFAULT '1',
  `fk_soc` int NOT NULL,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `datec` datetime DEFAULT NULL,
  `fk_user_author` int DEFAULT NULL,
  `remise_supplier` double(7,4) NOT NULL DEFAULT '0.0000',
  `note` text,
  PRIMARY KEY (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_societe_rib`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_societe_rib` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `entity` int NOT NULL DEFAULT '1',
  `type` varchar(32) NOT NULL DEFAULT 'ban',
  `label` varchar(180) DEFAULT NULL,
  `fk_soc` int NOT NULL,
  `datec` datetime DEFAULT NULL,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `bank` varchar(255) DEFAULT NULL,
  `code_banque` varchar(128) DEFAULT NULL,
  `code_guichet` varchar(6) DEFAULT NULL,
  `number` varchar(255) DEFAULT NULL,
  `cle_rib` varchar(5) DEFAULT NULL,
  `bic` varchar(20) DEFAULT NULL,
  `bic_intermediate` varchar(11) DEFAULT NULL,
  `iban_prefix` varchar(100) DEFAULT NULL,
  `cci` varchar(100) DEFAULT NULL,
  `domiciliation` varchar(255) DEFAULT NULL,
  `proprio` varchar(60) DEFAULT NULL,
  `owner_address` varchar(255) DEFAULT NULL,
  `default_rib` smallint NOT NULL DEFAULT '0',
  `state_id` int DEFAULT NULL,
  `fk_country` int DEFAULT NULL,
  `currency_code` varchar(3) DEFAULT NULL,
  `model_pdf` varchar(255) DEFAULT NULL,
  `last_main_doc` varchar(255) DEFAULT NULL,
  `rum` varchar(32) DEFAULT NULL,
  `date_rum` date DEFAULT NULL,
  `frstrecur` varchar(16) DEFAULT 'FRST',
  `last_four` varchar(4) DEFAULT NULL,
  `card_type` varchar(255) DEFAULT NULL,
  `cvn` varchar(255) DEFAULT NULL,
  `exp_date_month` int DEFAULT NULL,
  `exp_date_year` int DEFAULT NULL,
  `country_code` varchar(10) DEFAULT NULL,
  `approved` int DEFAULT '0',
  `email` varchar(255) DEFAULT NULL,
  `ending_date` date DEFAULT NULL,
  `max_total_amount_of_all_payments` double(24,8) DEFAULT NULL,
  `preapproval_key` varchar(255) DEFAULT NULL,
  `starting_date` date DEFAULT NULL,
  `total_amount_of_all_payments` double(24,8) DEFAULT NULL,
  `stripe_card_ref` varchar(128) DEFAULT NULL,
  `stripe_account` varchar(128) DEFAULT NULL,
  `ext_payment_site` varchar(128) DEFAULT NULL,
  `extraparams` varchar(255) DEFAULT NULL,
  `date_signature` datetime DEFAULT NULL,
  `online_sign_ip` varchar(48) DEFAULT NULL,
  `online_sign_name` varchar(64) DEFAULT NULL,
  `comment` varchar(255) DEFAULT NULL,
  `ipaddress` varchar(68) DEFAULT NULL,
  `status` int NOT NULL DEFAULT '1',
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_societe_rib` (`entity`,`label`,`fk_soc`),
  KEY `llx_societe_rib_fk_societe` (`fk_soc`),
  CONSTRAINT `llx_societe_rib_fk_societe` FOREIGN KEY (`fk_soc`) REFERENCES `llx_societe` (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_socpeople`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_socpeople` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `datec` datetime DEFAULT NULL,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_soc` int DEFAULT NULL,
  `entity` int NOT NULL DEFAULT '1',
  `ref_ext` varchar(255) DEFAULT NULL,
  `name_alias` varchar(255) DEFAULT NULL,
  `fk_parent` int DEFAULT NULL,
  `civility` varchar(6) DEFAULT NULL,
  `lastname` varchar(50) DEFAULT NULL,
  `firstname` varchar(50) DEFAULT NULL,
  `address` varchar(255) DEFAULT NULL,
  `zip` varchar(25) DEFAULT NULL,
  `town` varchar(255) DEFAULT NULL,
  `fk_departement` int DEFAULT NULL,
  `fk_pays` int DEFAULT '0',
  `geolat` double(24,8) DEFAULT NULL,
  `geolong` double(24,8) DEFAULT NULL,
  `geopoint` point DEFAULT NULL,
  `georesultcode` varchar(16) DEFAULT NULL,
  `birthday` date DEFAULT NULL,
  `poste` varchar(255) DEFAULT NULL,
  `phone` varchar(30) DEFAULT NULL,
  `phone_perso` varchar(30) DEFAULT NULL,
  `phone_mobile` varchar(30) DEFAULT NULL,
  `fax` varchar(30) DEFAULT NULL,
  `url` varchar(255) DEFAULT NULL,
  `email` varchar(255) DEFAULT NULL,
  `socialnetworks` text,
  `photo` varchar(255) DEFAULT NULL,
  `no_email` smallint NOT NULL DEFAULT '0',
  `priv` smallint NOT NULL DEFAULT '0',
  `fk_prospectlevel` varchar(12) DEFAULT NULL,
  `fk_stcommcontact` int NOT NULL DEFAULT '0',
  `fk_user_creat` int DEFAULT '0',
  `fk_user_modif` int DEFAULT NULL,
  `note_private` text,
  `note_public` text,
  `default_lang` varchar(6) DEFAULT NULL,
  `canvas` varchar(32) DEFAULT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  `statut` tinyint NOT NULL DEFAULT '1',
  `ip` varchar(250) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  KEY `idx_socpeople_fk_soc` (`fk_soc`),
  KEY `idx_socpeople_fk_user_creat` (`fk_user_creat`),
  KEY `idx_socpeople_lastname` (`lastname`),
  CONSTRAINT `fk_socpeople_fk_soc` FOREIGN KEY (`fk_soc`) REFERENCES `llx_societe` (`rowid`),
  CONSTRAINT `fk_socpeople_user_creat_user_rowid` FOREIGN KEY (`fk_user_creat`) REFERENCES `llx_user` (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_socpeople_extrafields`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_socpeople_extrafields` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_object` int NOT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_socpeople_extrafields` (`fk_object`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_stock_mouvement`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_stock_mouvement` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `datem` datetime DEFAULT NULL,
  `fk_product` int NOT NULL,
  `batch` varchar(128) DEFAULT NULL,
  `eatby` date DEFAULT NULL,
  `sellby` date DEFAULT NULL,
  `fk_entrepot` int NOT NULL,
  `value` double DEFAULT NULL,
  `price` double(24,8) DEFAULT '0.00000000',
  `type_mouvement` smallint DEFAULT NULL,
  `fk_user_author` int DEFAULT NULL,
  `label` varchar(255) DEFAULT NULL,
  `inventorycode` varchar(128) DEFAULT NULL,
  `fk_project` int DEFAULT NULL,
  `fk_origin` int DEFAULT NULL,
  `origintype` varchar(64) DEFAULT NULL,
  `model_pdf` varchar(255) DEFAULT NULL,
  `fk_projet` int NOT NULL DEFAULT '0',
  PRIMARY KEY (`rowid`),
  KEY `idx_stock_mouvement_fk_product` (`fk_product`),
  KEY `idx_stock_mouvement_fk_entrepot` (`fk_entrepot`)
) ENGINE=InnoDB AUTO_INCREMENT=26 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_stock_mouvement_extrafields`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_stock_mouvement_extrafields` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_object` int NOT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_stock_mouvement_extrafields` (`fk_object`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_subscription`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_subscription` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `datec` datetime DEFAULT NULL,
  `fk_adherent` int DEFAULT NULL,
  `fk_type` int DEFAULT NULL,
  `dateadh` datetime DEFAULT NULL,
  `datef` datetime DEFAULT NULL,
  `subscription` double(24,8) DEFAULT NULL,
  `fk_bank` int DEFAULT NULL,
  `fk_user_creat` int DEFAULT NULL,
  `fk_user_valid` int DEFAULT NULL,
  `note` text,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_subscription` (`fk_adherent`,`dateadh`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_supplier_proposal`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_supplier_proposal` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `ref` varchar(30) NOT NULL,
  `entity` int NOT NULL DEFAULT '1',
  `ref_ext` varchar(255) DEFAULT NULL,
  `fk_soc` int DEFAULT NULL,
  `fk_projet` int DEFAULT NULL,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `datec` datetime DEFAULT NULL,
  `date_valid` datetime DEFAULT NULL,
  `date_cloture` datetime DEFAULT NULL,
  `fk_user_author` int DEFAULT NULL,
  `fk_user_modif` int DEFAULT NULL,
  `fk_user_valid` int DEFAULT NULL,
  `fk_user_cloture` int DEFAULT NULL,
  `fk_statut` smallint NOT NULL DEFAULT '0',
  `price` double DEFAULT '0',
  `remise_percent` double DEFAULT '0',
  `remise_absolue` double DEFAULT '0',
  `remise` double DEFAULT '0',
  `total_ht` double(24,8) DEFAULT '0.00000000',
  `total_tva` double(24,8) DEFAULT '0.00000000',
  `localtax1` double(24,8) DEFAULT '0.00000000',
  `localtax2` double(24,8) DEFAULT '0.00000000',
  `total_ttc` double(24,8) DEFAULT '0.00000000',
  `fk_account` int DEFAULT NULL,
  `fk_currency` varchar(3) DEFAULT NULL,
  `fk_cond_reglement` int DEFAULT NULL,
  `fk_mode_reglement` int DEFAULT NULL,
  `note_private` text,
  `note_public` text,
  `model_pdf` varchar(255) DEFAULT NULL,
  `last_main_doc` varchar(255) DEFAULT NULL,
  `date_livraison` date DEFAULT NULL,
  `fk_shipping_method` int DEFAULT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  `extraparams` varchar(255) DEFAULT NULL,
  `fk_multicurrency` int DEFAULT NULL,
  `multicurrency_code` varchar(3) DEFAULT NULL,
  `multicurrency_tx` double(24,8) DEFAULT '1.00000000',
  `multicurrency_total_ht` double(24,8) DEFAULT '0.00000000',
  `multicurrency_total_tva` double(24,8) DEFAULT '0.00000000',
  `multicurrency_total_ttc` double(24,8) DEFAULT '0.00000000',
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_supplier_proposal_ref` (`ref`,`entity`),
  KEY `idx_supplier_proposal_fk_soc` (`fk_soc`),
  KEY `idx_supplier_proposal_fk_user_author` (`fk_user_author`),
  KEY `idx_supplier_proposal_fk_user_valid` (`fk_user_valid`),
  KEY `idx_supplier_proposal_fk_projet` (`fk_projet`),
  KEY `idx_supplier_proposal_fk_account` (`fk_account`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_supplier_proposal_extrafields`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_supplier_proposal_extrafields` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_object` int NOT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_supplier_proposal_extrafields` (`fk_object`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_supplier_proposaldet`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_supplier_proposaldet` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `fk_supplier_proposal` int NOT NULL,
  `fk_parent_line` int DEFAULT NULL,
  `fk_product` int DEFAULT NULL,
  `label` varchar(255) DEFAULT NULL,
  `description` text,
  `fk_remise_except` int DEFAULT NULL,
  `vat_src_code` varchar(10) DEFAULT '',
  `tva_tx` double(7,4) DEFAULT '0.0000',
  `localtax1_tx` double(7,4) DEFAULT '0.0000',
  `localtax1_type` varchar(10) DEFAULT NULL,
  `localtax2_tx` double(7,4) DEFAULT '0.0000',
  `localtax2_type` varchar(10) DEFAULT NULL,
  `qty` double DEFAULT NULL,
  `remise_percent` double DEFAULT '0',
  `remise` double DEFAULT '0',
  `price` double DEFAULT NULL,
  `subprice` double(24,8) DEFAULT '0.00000000',
  `subprice_ttc` double(24,8) DEFAULT '0.00000000',
  `total_ht` double(24,8) DEFAULT '0.00000000',
  `total_tva` double(24,8) DEFAULT '0.00000000',
  `total_localtax1` double(24,8) DEFAULT '0.00000000',
  `total_localtax2` double(24,8) DEFAULT '0.00000000',
  `total_ttc` double(24,8) DEFAULT '0.00000000',
  `product_type` int DEFAULT '0',
  `date_start` datetime DEFAULT NULL,
  `date_end` datetime DEFAULT NULL,
  `info_bits` int DEFAULT '0',
  `buy_price_ht` double(24,8) DEFAULT '0.00000000',
  `fk_product_fournisseur_price` int DEFAULT NULL,
  `special_code` int DEFAULT '0',
  `rang` int DEFAULT '0',
  `ref_fourn` varchar(128) DEFAULT NULL,
  `fk_multicurrency` int DEFAULT NULL,
  `multicurrency_code` varchar(3) DEFAULT NULL,
  `multicurrency_subprice` double(24,8) DEFAULT '0.00000000',
  `multicurrency_subprice_ttc` double(24,8) DEFAULT '0.00000000',
  `multicurrency_total_ht` double(24,8) DEFAULT '0.00000000',
  `multicurrency_total_tva` double(24,8) DEFAULT '0.00000000',
  `multicurrency_total_ttc` double(24,8) DEFAULT '0.00000000',
  `fk_unit` int DEFAULT NULL,
  `extraparams` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  KEY `idx_supplier_proposaldet_fk_supplier_proposal` (`fk_supplier_proposal`),
  KEY `idx_supplier_proposaldet_fk_product` (`fk_product`),
  KEY `fk_supplier_proposaldet_fk_unit` (`fk_unit`),
  CONSTRAINT `fk_supplier_proposaldet_fk_supplier_proposal` FOREIGN KEY (`fk_supplier_proposal`) REFERENCES `llx_supplier_proposal` (`rowid`),
  CONSTRAINT `fk_supplier_proposaldet_fk_unit` FOREIGN KEY (`fk_unit`) REFERENCES `llx_c_units` (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_supplier_proposaldet_extrafields`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_supplier_proposaldet_extrafields` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_object` int NOT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_supplier_proposaldet_extrafields` (`fk_object`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_ticket`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_ticket` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `entity` int DEFAULT '1',
  `ref` varchar(128) NOT NULL,
  `track_id` varchar(128) NOT NULL,
  `fk_soc` int DEFAULT '0',
  `fk_project` int DEFAULT '0',
  `fk_contract` int DEFAULT '0',
  `origin_email` varchar(128) DEFAULT NULL,
  `origin_replyto` varchar(128) DEFAULT NULL,
  `origin_references` text,
  `fk_user_create` int DEFAULT NULL,
  `fk_user_assign` int DEFAULT NULL,
  `subject` varchar(255) DEFAULT NULL,
  `message` mediumtext,
  `fk_statut` int DEFAULT NULL,
  `resolution` int DEFAULT NULL,
  `progress` int DEFAULT '0',
  `timing` varchar(20) DEFAULT NULL,
  `type_code` varchar(32) DEFAULT NULL,
  `category_code` varchar(32) DEFAULT NULL,
  `severity_code` varchar(32) DEFAULT NULL,
  `datec` datetime DEFAULT NULL,
  `date_read` datetime DEFAULT NULL,
  `date_last_msg_sent` datetime DEFAULT NULL,
  `date_close` datetime DEFAULT NULL,
  `notify_tiers_at_create` tinyint DEFAULT NULL,
  `email_msgid` varchar(255) DEFAULT NULL,
  `email_date` datetime DEFAULT NULL,
  `ip` varchar(250) DEFAULT NULL,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `model_pdf` varchar(255) DEFAULT NULL,
  `last_main_doc` varchar(255) DEFAULT NULL,
  `extraparams` varchar(255) DEFAULT NULL,
  `barcode` varchar(255) DEFAULT NULL,
  `fk_barcode_type` int DEFAULT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_ticket_track_id` (`track_id`),
  UNIQUE KEY `uk_ticket_ref` (`ref`,`entity`),
  UNIQUE KEY `uk_ticket_barcode_barcode_type` (`barcode`,`fk_barcode_type`,`entity`),
  KEY `idx_ticket_entity` (`entity`),
  KEY `idx_ticket_fk_soc` (`fk_soc`),
  KEY `idx_ticket_fk_user_assign` (`fk_user_assign`),
  KEY `idx_ticket_fk_project` (`fk_project`),
  KEY `idx_ticket_fk_statut` (`fk_statut`),
  KEY `llx_ticket_fk_product_barcode_type` (`fk_barcode_type`),
  CONSTRAINT `llx_ticket_fk_product_barcode_type` FOREIGN KEY (`fk_barcode_type`) REFERENCES `llx_c_barcode_type` (`rowid`)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_ticket_extrafields`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_ticket_extrafields` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_object` int NOT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  KEY `idx_ticket_extrafields` (`fk_object`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_tva`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_tva` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `datec` datetime DEFAULT NULL,
  `datep` date DEFAULT NULL,
  `datev` date DEFAULT NULL,
  `amount` double(24,8) NOT NULL DEFAULT '0.00000000',
  `fk_typepayment` int DEFAULT NULL,
  `num_payment` varchar(50) DEFAULT NULL,
  `label` varchar(255) DEFAULT NULL,
  `entity` int NOT NULL DEFAULT '1',
  `note` text,
  `paye` smallint NOT NULL DEFAULT '0',
  `fk_account` int DEFAULT NULL,
  `fk_user_creat` int DEFAULT NULL,
  `fk_user_modif` int DEFAULT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_user`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_user` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `entity` int NOT NULL DEFAULT '1',
  `ref_employee` varchar(50) DEFAULT NULL,
  `ref_ext` varchar(50) DEFAULT NULL,
  `admin` smallint DEFAULT '0',
  `employee` tinyint DEFAULT '1',
  `fk_establishment` int DEFAULT '0',
  `datec` datetime DEFAULT NULL,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_user_creat` int DEFAULT NULL,
  `fk_user_modif` int DEFAULT NULL,
  `login` varchar(50) NOT NULL,
  `pass_encoding` varchar(24) DEFAULT NULL,
  `pass` varchar(128) DEFAULT NULL,
  `pass_crypted` varchar(128) DEFAULT NULL,
  `pass_temp` varchar(128) DEFAULT NULL,
  `api_key` varchar(128) DEFAULT NULL,
  `gender` varchar(10) DEFAULT NULL,
  `civility` varchar(6) DEFAULT NULL,
  `lastname` varchar(50) DEFAULT NULL,
  `firstname` varchar(50) DEFAULT NULL,
  `address` varchar(255) DEFAULT NULL,
  `zip` varchar(25) DEFAULT NULL,
  `town` varchar(50) DEFAULT NULL,
  `fk_state` int DEFAULT '0',
  `fk_country` int DEFAULT '0',
  `birth` date DEFAULT NULL,
  `birth_place` varchar(64) DEFAULT NULL,
  `job` varchar(128) DEFAULT NULL,
  `office_phone` varchar(30) DEFAULT NULL,
  `office_fax` varchar(30) DEFAULT NULL,
  `user_mobile` varchar(30) DEFAULT NULL,
  `personal_mobile` varchar(30) DEFAULT NULL,
  `email` varchar(255) DEFAULT NULL,
  `personal_email` varchar(255) DEFAULT NULL,
  `email_oauth2` varchar(255) DEFAULT NULL,
  `signature` longtext,
  `socialnetworks` text,
  `fk_soc` int DEFAULT NULL,
  `fk_socpeople` int DEFAULT NULL,
  `fk_member` int DEFAULT NULL,
  `fk_user` int DEFAULT NULL,
  `fk_user_expense_validator` int DEFAULT NULL,
  `fk_user_holiday_validator` int DEFAULT NULL,
  `national_registration_number` varchar(50) DEFAULT NULL,
  `idpers1` varchar(128) DEFAULT NULL,
  `idpers2` varchar(128) DEFAULT NULL,
  `idpers3` varchar(128) DEFAULT NULL,
  `note_public` text,
  `note_private` text,
  `model_pdf` varchar(255) DEFAULT NULL,
  `last_main_doc` varchar(255) DEFAULT NULL,
  `datelastlogin` datetime DEFAULT NULL,
  `datepreviouslogin` datetime DEFAULT NULL,
  `datelastpassvalidation` datetime DEFAULT NULL,
  `datestartvalidity` datetime DEFAULT NULL,
  `dateendvalidity` datetime DEFAULT NULL,
  `flagdelsessionsbefore` datetime DEFAULT NULL,
  `iplastlogin` varchar(250) DEFAULT NULL,
  `ippreviouslogin` varchar(250) DEFAULT NULL,
  `ldap_sid` varchar(255) DEFAULT NULL,
  `openid` varchar(255) DEFAULT NULL,
  `statut` tinyint DEFAULT '1',
  `photo` varchar(255) DEFAULT NULL,
  `lang` varchar(6) DEFAULT NULL,
  `color` varchar(6) DEFAULT NULL,
  `barcode` varchar(255) DEFAULT NULL,
  `fk_barcode_type` int DEFAULT '0',
  `accountancy_code_user_general` varchar(32) DEFAULT NULL,
  `accountancy_code` varchar(32) DEFAULT NULL,
  `nb_holiday` int DEFAULT '0',
  `thm` double(24,8) DEFAULT NULL,
  `tjm` double(24,8) DEFAULT NULL,
  `salary` double(24,8) DEFAULT NULL,
  `salaryextra` double(24,8) DEFAULT NULL,
  `dateemployment` date DEFAULT NULL,
  `dateemploymentend` date DEFAULT NULL,
  `weeklyhours` double(16,8) DEFAULT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  `default_range` int DEFAULT NULL,
  `default_c_exp_tax_cat` int DEFAULT NULL,
  `fk_warehouse` int DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_user_login` (`login`,`entity`),
  UNIQUE KEY `uk_user_fk_socpeople` (`fk_socpeople`),
  UNIQUE KEY `uk_user_fk_member` (`fk_member`),
  UNIQUE KEY `uk_user_api_key` (`api_key`),
  KEY `idx_user_fk_societe` (`fk_soc`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_user_alert`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_user_alert` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `type` int DEFAULT NULL,
  `fk_contact` int DEFAULT NULL,
  `fk_user` int DEFAULT NULL,
  PRIMARY KEY (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_user_clicktodial`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_user_clicktodial` (
  `fk_user` int NOT NULL,
  `url` varchar(255) DEFAULT NULL,
  `login` varchar(32) DEFAULT NULL,
  `pass` varchar(64) DEFAULT NULL,
  `poste` varchar(20) DEFAULT NULL,
  PRIMARY KEY (`fk_user`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_user_employment`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_user_employment` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `entity` int NOT NULL DEFAULT '1',
  `ref` varchar(50) DEFAULT NULL,
  `ref_ext` varchar(50) DEFAULT NULL,
  `fk_user` int DEFAULT NULL,
  `datec` datetime DEFAULT NULL,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_user_creat` int DEFAULT NULL,
  `fk_user_modif` int DEFAULT NULL,
  `job` varchar(128) DEFAULT NULL,
  `status` int NOT NULL,
  `salary` double(24,8) DEFAULT NULL,
  `salaryextra` double(24,8) DEFAULT NULL,
  `weeklyhours` double(16,8) DEFAULT NULL,
  `dateemployment` date DEFAULT NULL,
  `dateemploymentend` date DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_user_employment` (`ref`,`entity`),
  KEY `fk_user_employment_fk_user` (`fk_user`),
  CONSTRAINT `fk_user_employment_fk_user` FOREIGN KEY (`fk_user`) REFERENCES `llx_user` (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_user_extrafields`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_user_extrafields` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_object` int NOT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_user_extrafields` (`fk_object`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_user_param`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_user_param` (
  `fk_user` int NOT NULL,
  `entity` int NOT NULL DEFAULT '1',
  `param` varchar(180) NOT NULL,
  `value` text NOT NULL,
  UNIQUE KEY `uk_user_param` (`fk_user`,`param`,`entity`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_user_rib`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_user_rib` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `fk_user` int NOT NULL,
  `entity` int NOT NULL DEFAULT '1',
  `datec` datetime DEFAULT NULL,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `label` varchar(30) DEFAULT NULL,
  `bank` varchar(255) DEFAULT NULL,
  `code_banque` varchar(128) DEFAULT NULL,
  `code_guichet` varchar(6) DEFAULT NULL,
  `number` varchar(255) DEFAULT NULL,
  `cle_rib` varchar(5) DEFAULT NULL,
  `bic` varchar(11) DEFAULT NULL,
  `bic_intermediate` varchar(11) DEFAULT NULL,
  `iban_prefix` varchar(100) DEFAULT NULL,
  `domiciliation` varchar(255) DEFAULT NULL,
  `proprio` varchar(60) DEFAULT NULL,
  `owner_address` varchar(255) DEFAULT NULL,
  `state_id` int DEFAULT NULL,
  `fk_country` int DEFAULT NULL,
  `currency_code` varchar(3) DEFAULT NULL,
  `default_rib` smallint NOT NULL DEFAULT '0',
  PRIMARY KEY (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_user_rights`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_user_rights` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `entity` int NOT NULL DEFAULT '1',
  `fk_user` int NOT NULL,
  `fk_id` int NOT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_user_rights` (`entity`,`fk_user`,`fk_id`),
  KEY `fk_user_rights_fk_user_user` (`fk_user`),
  CONSTRAINT `fk_user_rights_fk_user_user` FOREIGN KEY (`fk_user`) REFERENCES `llx_user` (`rowid`)
) ENGINE=InnoDB AUTO_INCREMENT=126 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_usergroup`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_usergroup` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `nom` varchar(180) NOT NULL,
  `entity` int NOT NULL DEFAULT '1',
  `datec` datetime DEFAULT NULL,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `note` text,
  `model_pdf` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_usergroup_name` (`nom`,`entity`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_usergroup_extrafields`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_usergroup_extrafields` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `tms` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fk_object` int NOT NULL,
  `import_key` varchar(14) DEFAULT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_usergroup_extrafields` (`fk_object`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_usergroup_rights`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_usergroup_rights` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `entity` int NOT NULL DEFAULT '1',
  `fk_usergroup` int NOT NULL,
  `fk_id` int NOT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_usergroup_rights` (`entity`,`fk_usergroup`,`fk_id`),
  KEY `fk_usergroup_rights_fk_usergroup` (`fk_usergroup`),
  CONSTRAINT `fk_usergroup_rights_fk_usergroup` FOREIGN KEY (`fk_usergroup`) REFERENCES `llx_usergroup` (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `llx_usergroup_user`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `llx_usergroup_user` (
  `rowid` int NOT NULL AUTO_INCREMENT,
  `entity` int NOT NULL DEFAULT '1',
  `fk_user` int NOT NULL,
  `fk_usergroup` int NOT NULL,
  PRIMARY KEY (`rowid`),
  UNIQUE KEY `uk_usergroup_user` (`entity`,`fk_user`,`fk_usergroup`),
  KEY `fk_usergroup_user_fk_user` (`fk_user`),
  KEY `fk_usergroup_user_fk_usergroup` (`fk_usergroup`),
  CONSTRAINT `fk_usergroup_user_fk_user` FOREIGN KEY (`fk_user`) REFERENCES `llx_user` (`rowid`),
  CONSTRAINT `fk_usergroup_user_fk_usergroup` FOREIGN KEY (`fk_usergroup`) REFERENCES `llx_usergroup` (`rowid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `password_resets`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `password_resets` (
  `user_id` int unsigned NOT NULL,
  `token_hash` binary(32) NOT NULL,
  `requested_at` datetime NOT NULL,
  `expires_at` datetime NOT NULL,
  PRIMARY KEY (`user_id`),
  UNIQUE KEY `password_resets_token` (`token_hash`),
  CONSTRAINT `password_resets_user_fk` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `sessions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sessions` (
  `token_hash` binary(32) NOT NULL,
  `user_id` int unsigned NOT NULL,
  `expires_at` datetime NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`token_hash`),
  KEY `sessions_expiry` (`expires_at`),
  KEY `sessions_user` (`user_id`),
  CONSTRAINT `sessions_user_fk` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `users`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `users` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(120) COLLATE utf8mb4_unicode_ci NOT NULL,
  `email` varchar(254) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `password_hash` varchar(255) CHARACTER SET ascii COLLATE ascii_general_ci NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `nick` varchar(40) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `fecha_nacimiento` date DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `users_email_unique` (`email`)
) ENGINE=InnoDB AUTO_INCREMENT=34 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

LOCK TABLES `llx_accounting_journal` WRITE;
/*!40000 ALTER TABLE `llx_accounting_journal` DISABLE KEYS */;
INSERT INTO `llx_accounting_journal` VALUES (1,1,'VT','ACCOUNTING_SELL_JOURNAL',2,1),(2,1,'AC','ACCOUNTING_PURCHASE_JOURNAL',3,1),(3,1,'BQ','FinanceJournal',4,1),(4,1,'OD','ACCOUNTING_MISCELLANEOUS_JOURNAL',1,1),(5,1,'AN','ACCOUNTING_HAS_NEW_JOURNAL',9,1),(6,1,'ER','ExpenseReportsJournal',5,1),(7,1,'INV','InventoryJournal',8,1);
/*!40000 ALTER TABLE `llx_accounting_journal` ENABLE KEYS */;
UNLOCK TABLES;

LOCK TABLES `llx_accounting_system` WRITE;
/*!40000 ALTER TABLE `llx_accounting_system` DISABLE KEYS */;
INSERT INTO `llx_accounting_system` VALUES (1,1,'PCG25-DEV','The developed accountancy french plan 2025',1,NULL,NULL),(2,1,'PCG18-ASSOC','French foundation chart of accounts 2018',1,NULL,NULL),(3,1,'PCGAFR14-DEV','The developed farm accountancy french plan 2014',1,NULL,NULL),(4,2,'PCMN-BASE','The base accountancy belgium plan',1,NULL,NULL),(5,2,'MAR-VERKORT','The base accountancy belgium plan Dutch',1,NULL,NULL),(6,4,'PCG08-PYME','The PYME accountancy spanish plan',1,NULL,NULL),(7,4,'PCG08-PYME-CAT','The PYME accountancy spanish plan in catalan language',1,NULL,NULL),(8,5,'SKR03','Standardkontenrahmen SKR 03',1,NULL,NULL),(9,5,'SKR04','Standardkontenrahmen SKR 04',1,NULL,NULL),(10,6,'PCG_SUISSE','Switzerland plan',1,NULL,NULL),(11,7,'ENG-BASE','England plan',1,NULL,NULL),(12,10,'PCT','The Tunisia plan',1,NULL,NULL),(13,12,'PCG','The Moroccan chart of accounts',1,NULL,NULL),(14,13,'NSCF','Nouveau système comptable financier',1,NULL,NULL),(15,17,'NL-VERKORT','Verkort rekeningschema',1,NULL,NULL),(16,20,'BAS-K1-MINI','The Swedish mini chart of accounts',1,NULL,NULL),(17,41,'AT-BASE','Plan Austria',1,NULL,NULL),(18,67,'PC-MIPYME','The PYME accountancy Chile plan',1,NULL,NULL),(19,80,'DK-STD','Standardkontoplan fra SKAT',1,NULL,NULL),(20,84,'EC-SUPERCIAS','Plan de cuentas Ecuador',1,NULL,NULL),(21,70,'CO-PUC','Plan único de cuentas Colombia',1,NULL,NULL),(22,140,'PCN2020-LUXEMBURG','Plan comptable normalisé 2020 Luxembourgeois',1,NULL,NULL),(23,188,'RO-BASE','Plan de conturi romanesc',1,NULL,NULL),(24,102,'Ε.Λ.Π.','Ελληνικά Λογιστικά Πρότυπα',1,NULL,NULL),(25,49,'SYSCOHADA-BJ','Plan comptable Ouest-Africain',1,NULL,NULL),(26,60,'SYSCOHADA-BF','Plan comptable Ouest-Africain',1,NULL,NULL),(27,73,'SYSCOHADA-CD','Plan comptable Ouest-Africain',1,NULL,NULL),(28,65,'SYSCOHADA-CF','Plan comptable Ouest-Africain',1,NULL,NULL),(29,72,'SYSCOHADA-CG','Plan comptable Ouest-Africain',1,NULL,NULL),(30,21,'SYSCOHADA-CI','Plan comptable Ouest-Africain',1,NULL,NULL),(31,24,'SYSCOHADA-CM','Plan comptable Ouest-Africain',1,NULL,NULL),(32,16,'SYSCOHADA-GA','Plan comptable Ouest-Africain',1,NULL,NULL),(33,87,'SYSCOHADA-GQ','Plan comptable Ouest-Africain',1,NULL,NULL),(34,71,'SYSCOHADA-KM','Plan comptable Ouest-Africain',1,NULL,NULL),(35,147,'SYSCOHADA-ML','Plan comptable Ouest-Africain',1,NULL,NULL),(36,168,'SYSCOHADA-NE','Plan comptable Ouest-Africain',1,NULL,NULL),(37,22,'SYSCOHADA-SN','Plan comptable Ouest-Africain',1,NULL,NULL),(38,66,'SYSCOHADA-TD','Plan comptable Ouest-Africain',1,NULL,NULL),(39,15,'SYSCOHADA-TG','Plan comptable Ouest-Africain',1,NULL,NULL),(40,11,'US-BASE','USA basic chart of accounts',1,NULL,NULL),(41,11,'US-GAAP-BASIC','USA GAAP basic chart of accounts',1,NULL,NULL),(42,14,'CA-ENG-BASE','Canadian basic chart of accounts - English',1,NULL,NULL),(43,154,'SAT/24-2019','Catalogo y codigo agrupador fiscal del 2019',1,NULL,NULL),(44,123,'JPN-BASE','日本 勘定科目表 基本版',1,NULL,NULL);
/*!40000 ALTER TABLE `llx_accounting_system` ENABLE KEYS */;
UNLOCK TABLES;

LOCK TABLES `llx_boxes_def` WRITE;
/*!40000 ALTER TABLE `llx_boxes_def` DISABLE KEYS */;
INSERT INTO `llx_boxes_def` VALUES (1,'box_lastlogin.php',1,0,'2026-11-30 15:43:19',NULL),(2,'box_birthdays.php',1,0,'2026-11-30 15:43:19',NULL),(3,'box_dolibarr_state_board.php',1,0,'2026-11-30 15:43:19',NULL),(4,'box_actions.php',1,0,'2026-11-30 15:43:23',NULL),(5,'box_actions_future.php',1,0,'2026-11-30 15:43:23',NULL),(6,'box_produits.php',1,0,'2026-11-30 15:43:55',NULL),(7,'box_produits_alerte_stock.php',1,0,'2026-11-30 15:43:55',NULL),(8,'box_graph_product_distribution.php',1,0,'2026-11-30 15:43:55',NULL),(9,'box_clients.php',1,0,'2026-12-08 20:04:10',NULL),(10,'box_prospect.php',1,0,'2026-12-08 20:04:10',NULL),(11,'box_contacts.php',1,0,'2026-12-08 20:04:10',NULL),(12,'box_activity.php',1,0,'2026-12-08 20:04:10','(WarningUsingThisBoxSlowDown)'),(13,'box_goodcustomers.php',1,0,'2026-12-08 20:04:10','(WarningUsingThisBoxSlowDown)'),(14,'box_factures_imp.php',1,0,'2026-12-08 20:04:10',NULL),(15,'box_factures.php',1,0,'2026-12-08 20:04:10',NULL),(16,'box_graph_invoices_permonth.php',1,0,'2026-12-08 20:04:10',NULL),(17,'box_customers_outstanding_bill_reached.php',1,0,'2026-12-08 20:04:10',NULL),(18,'box_commandes.php',1,0,'2026-12-08 20:04:11',NULL),(19,'box_graph_orders_permonth.php',1,0,'2026-12-08 20:04:11',NULL),(20,'box_last_ticket.php',1,0,'2026-12-08 20:04:12',NULL),(21,'box_last_modified_ticket.php',1,0,'2026-12-08 20:04:12',NULL),(22,'box_graph_ticket_by_severity.php',1,0,'2026-12-08 20:04:12',NULL),(23,'box_graph_nb_ticket_last_x_days.php',1,0,'2026-12-08 20:04:12',NULL),(24,'box_graph_nb_tickets_type.php',1,0,'2026-12-08 20:04:12',NULL),(25,'box_new_vs_close_ticket.php',1,0,'2026-12-08 20:04:12',NULL);
/*!40000 ALTER TABLE `llx_boxes_def` ENABLE KEYS */;
UNLOCK TABLES;

LOCK TABLES `llx_c_action_trigger` WRITE;
/*!40000 ALTER TABLE `llx_c_action_trigger` DISABLE KEYS */;
INSERT INTO `llx_c_action_trigger` VALUES (1,'societe','COMPANY_CREATE',NULL,'Third party created','Executed when a third party is created',1),(2,'societe','COMPANY_MODIFY',NULL,'Third party update','Executed when you update third party',1),(3,'societe','COMPANY_SENTBYMAIL',NULL,'Mails sent from third party card','Executed when you send email from third party card',1),(4,'societe','COMPANY_DELETE',NULL,'Third party deleted','Executed when you delete third party',1),(5,'societe','COMPANY_RIB_CREATE',NULL,'Third party payment information created','Executed when a third party payment information is created',1),(6,'societe','COMPANY_RIB_MODIFY',NULL,'Third party payment information updated','Executed when a third party payment information is updated',1),(7,'societe','COMPANY_RIB_DELETE',NULL,'Third party payment information deleted','Executed when a third party payment information is deleted',1),(8,'propal','PROPAL_VALIDATE',NULL,'Customer proposal validated','Executed when a commercial proposal is validated',2),(9,'propal','PROPAL_MODIFY',NULL,'Customer proposal modified','Executed when a customer proposal is modified',2),(10,'propal','PROPAL_SENTBYMAIL',NULL,'Commercial proposal sent by mail','Executed when a commercial proposal is sent by mail',3),(11,'propal','PROPAL_CLOSE_SIGNED',NULL,'Customer proposal closed signed','Executed when a customer proposal is closed signed',2),(12,'propal','PROPAL_CLOSE_REFUSED',NULL,'Customer proposal closed refused','Executed when a customer proposal is closed refused',2),(13,'propal','PROPAL_CLASSIFY_BILLED',NULL,'Customer proposal set billed','Executed when a customer proposal is set to billed',2),(14,'propal','PROPAL_DELETE',NULL,'Customer proposal deleted','Executed when a customer proposal is deleted',2),(15,'commande','ORDER_VALIDATE',NULL,'Customer order validate','Executed when a customer order is validated',4),(16,'commande','ORDER_CLOSE',NULL,'Customer order classify delivered','Executed when a customer order is set delivered',5),(17,'commande','ORDER_MODIFY',NULL,'Customer order modified','Executed when a customer order is set modified',5),(18,'commande','ORDER_CLASSIFY_BILLED',NULL,'Customer order classify billed','Executed when a customer order is set to billed',5),(19,'commande','ORDER_CANCEL',NULL,'Customer order canceled','Executed when a customer order is canceled',5),(20,'commande','ORDER_SENTBYMAIL',NULL,'Customer order sent by mail','Executed when a customer order is sent by mail ',5),(21,'commande','ORDER_DELETE',NULL,'Customer order deleted','Executed when a customer order is deleted',5),(22,'facture','BILL_VALIDATE',NULL,'Customer invoice validated','Executed when a customer invoice is approved',6),(23,'facture','BILL_MODIFY',NULL,'Customer invoice modified','Executed when a customer invoice is modified',7),(24,'facture','BILL_PAYED',NULL,'Customer invoice payed','Executed when a customer invoice is payed',7),(25,'facture','BILL_CANCEL',NULL,'Customer invoice canceled','Executed when a customer invoice is canceled',8),(26,'facture','BILL_SENTBYMAIL',NULL,'Customer invoice sent by mail','Executed when a customer invoice is sent by mail',9),(27,'facture','BILL_UNVALIDATE',NULL,'Customer invoice unvalidated','Executed when a customer invoice status set back to draft',9),(28,'facture','BILL_DELETE',NULL,'Customer invoice deleted','Executed when a customer invoice is deleted',9),(29,'proposal_supplier','PROPOSAL_SUPPLIER_VALIDATE',NULL,'Price request validated','Executed when a commercial proposal is validated',10),(30,'proposal_supplier','PROPOSAL_SUPPLIER_MODIFY',NULL,'Price request modified','Executed when a commercial proposal is modified',10),(31,'proposal_supplier','PROPOSAL_SUPPLIER_SENTBYMAIL',NULL,'Price request sent by mail','Executed when a commercial proposal is sent by mail',10),(32,'proposal_supplier','PROPOSAL_SUPPLIER_CLOSE_SIGNED',NULL,'Price request closed signed','Executed when a customer proposal is closed signed',10),(33,'proposal_supplier','PROPOSAL_SUPPLIER_CLOSE_REFUSED',NULL,'Price request closed refused','Executed when a customer proposal is closed refused',10),(34,'proposal_supplier','PROPOSAL_SUPPLIER_DELETE',NULL,'Price request deleted','Executed when a customer proposal delete',10),(35,'order_supplier','ORDER_SUPPLIER_VALIDATE',NULL,'Purchase order validated','Executed when a supplier order is validated',12),(36,'order_supplier','ORDER_SUPPLIER_APPROVE',NULL,'Purchase order request approved','Executed when a supplier order is approved',13),(37,'order_supplier','ORDER_SUPPLIER_MODIFY',NULL,'Purchase order request modified','Executed when a supplier order is modified',13),(38,'order_supplier','ORDER_SUPPLIER_SUBMIT',NULL,'Purchase order request submited','Executed when a supplier order is approved',13),(39,'order_supplier','ORDER_SUPPLIER_RECEIVE',NULL,'Purchase order request received','Executed when a supplier order is received',13),(40,'order_supplier','ORDER_SUPPLIER_REFUSE',NULL,'Purchase order request refused','Executed when a supplier order is refused',13),(41,'order_supplier','ORDER_SUPPLIER_CANCEL',NULL,'Purchase order request canceled','Executed when a supplier order is canceled',13),(42,'order_supplier','ORDER_SUPPLIER_SENTBYMAIL',NULL,'Purchase order sent by mail','Executed when a supplier order is sent by mail',14),(43,'order_supplier','ORDER_SUPPLIER_CLASSIFY_BILLED',NULL,'Purchase order set billed','Executed when a supplier order is set as billed',14),(44,'order_supplier','ORDER_SUPPLIER_DELETE',NULL,'Purchase order deleted','Executed when a supplier order is deleted',14),(45,'invoice_supplier','BILL_SUPPLIER_VALIDATE',NULL,'Supplier invoice validated','Executed when a supplier invoice is validated',15),(46,'invoice_supplier','BILL_SUPPLIER_MODIFY',NULL,'Supplier invoice modified','Executed when a supplier invoice is modified',15),(47,'invoice_supplier','BILL_SUPPLIER_UNVALIDATE',NULL,'Supplier invoice unvalidated','Executed when a supplier invoice status is set back to draft',15),(48,'invoice_supplier','BILL_SUPPLIER_PAYED',NULL,'Supplier invoice payed','Executed when a supplier invoice is payed',16),(49,'invoice_supplier','BILL_SUPPLIER_SENTBYMAIL',NULL,'Supplier invoice sent by mail','Executed when a supplier invoice is sent by mail',17),(50,'invoice_supplier','BILL_SUPPLIER_CANCELED',NULL,'Supplier invoice cancelled','Executed when a supplier invoice is cancelled',17),(51,'invoice_supplier','BILL_SUPPLIER_DELETE',NULL,'Supplier invoice deleted','Executed when a supplier invoice is deleted',17),(52,'contrat','CONTRACT_VALIDATE',NULL,'Contract validated','Executed when a contract is validated',18),(53,'contrat','CONTRACT_MODIFY',NULL,'Contract modified','Executed when a contract is modified',18),(54,'contrat','CONTRACT_SENTBYMAIL',NULL,'Contract sent by mail','Executed when a contract is sent by mail',18),(55,'contrat','CONTRACT_DELETE',NULL,'Contract deleted','Executed when a contract is deleted',18),(56,'shipping','SHIPPING_VALIDATE',NULL,'Shipping validated','Executed when a shipping is validated',20),(57,'shipping','SHIPPING_MODIFY',NULL,'Shipping modified','Executed when a shipping is modified',20),(58,'shipping','SHIPPING_SENTBYMAIL',NULL,'Shipping sent by mail','Executed when a shipping is sent by mail',21),(59,'shipping','SHIPPING_DELETE',NULL,'Shipping sent is deleted','Executed when a shipping is deleted',21),(60,'reception','RECEPTION_VALIDATE',NULL,'Reception validated','Executed when a reception is validated',22),(61,'reception','RECEPTION_SENTBYMAIL',NULL,'Reception sent by mail','Executed when a reception is sent by mail',22),(62,'member','MEMBER_VALIDATE',NULL,'Member validated','Executed when a member is validated',22),(63,'member','MEMBER_MODIFY',NULL,'Member modified','Executed when a member is modified',23),(64,'member','MEMBER_SENTBYMAIL',NULL,'Mails sent from member card','Executed when you send email from member card',23),(65,'member','MEMBER_SUBSCRIPTION_CREATE',NULL,'Member subscribtion recorded','Executed when a member subscribtion is deleted',24),(66,'member','MEMBER_SUBSCRIPTION_MODIFY',NULL,'Member subscribtion modified','Executed when a member subscribtion is modified',24),(67,'member','MEMBER_SUBSCRIPTION_DELETE',NULL,'Member subscribtion deleted','Executed when a member subscribtion is deleted',24),(68,'member','MEMBER_RESILIATE',NULL,'Member resiliated','Executed when a member is resiliated',25),(69,'member','MEMBER_DELETE',NULL,'Member deleted','Executed when a member is deleted',26),(70,'member','MEMBER_EXCLUDE',NULL,'Member excluded','Executed when a member is excluded',27),(71,'ficheinter','FICHINTER_VALIDATE',NULL,'Intervention validated','Executed when a intervention is validated',30),(72,'ficheinter','FICHINTER_MODIFY',NULL,'Intervention modified','Executed when a intervention is modify',30),(73,'ficheinter','FICHINTER_CLASSIFY_BILLED',NULL,'Intervention set billed','Executed when a intervention is set to billed (when option FICHINTER_CLASSIFY_BILLED is set)',32),(74,'ficheinter','FICHINTER_CLASSIFY_UNBILLED',NULL,'Intervention set unbilled','Executed when a intervention is set to unbilled (when option FICHINTER_CLASSIFY_BILLED is set)',33),(75,'ficheinter','FICHINTER_REOPEN',NULL,'Intervention opened','Executed when a intervention is re-opened',34),(76,'ficheinter','FICHINTER_SENTBYMAIL',NULL,'Intervention sent by mail','Executed when a intervention is sent by mail',35),(77,'ficheinter','FICHINTER_DELETE',NULL,'Intervention is deleted','Executed when a intervention is deleted',35),(78,'ficheinter','FICHINTER_CLOSE',NULL,'Intervention is done','Executed when a intervention is done',36),(79,'product','PRODUCT_CREATE',NULL,'Product or service created','Executed when a product or sevice is created',40),(80,'product','PRODUCT_MODIFY',NULL,'Product or service modified','Executed when a product or sevice is modified',41),(81,'product','PRODUCT_DELETE',NULL,'Product or service deleted','Executed when a product or sevice is deleted',42),(82,'expensereport','EXPENSE_REPORT_CREATE',NULL,'Expense report created','Executed when an expense report is created',201),(83,'expensereport','EXPENSE_REPORT_VALIDATE',NULL,'Expense report validated','Executed when an expense report is validated',202),(84,'expensereport','EXPENSE_REPORT_MODIFY',NULL,'Expense report modified','Executed when an expense report is modified',202),(85,'expensereport','EXPENSE_REPORT_APPROVE',NULL,'Expense report approved','Executed when an expense report is approved',203),(86,'expensereport','EXPENSE_REPORT_PAID',NULL,'Expense report billed','Executed when an expense report is set as billed',204),(87,'expensereport','EXPENSE_REPORT_DELETE',NULL,'Expense report deleted','Executed when an expense report is deleted',205),(88,'project','PROJECT_CREATE',NULL,'Project creation','Executed when a project is created',140),(89,'project','PROJECT_VALIDATE',NULL,'Project validation','Executed when a project is validated',141),(90,'project','PROJECT_MODIFY',NULL,'Project modified','Executed when a project is modified',142),(91,'project','PROJECT_DELETE',NULL,'Project deleted','Executed when a project is deleted',143),(92,'project','PROJECT_SENTBYMAIL',NULL,'Project sent by mail','Executed when a project is sent by email',144),(93,'project','PROJECT_CLOSE',NULL,'Project closed','Executed when a project is closed',145),(94,'ticket','TICKET_CREATE',NULL,'Ticket created','Executed when a ticket is created',161),(95,'ticket','TICKET_MODIFY',NULL,'Ticket modified','Executed when a ticket is modified',163),(96,'ticket','TICKET_ASSIGNED',NULL,'Ticket assigned','Executed when a ticket is modified',164),(97,'ticket','TICKET_CLOSE',NULL,'Ticket closed','Executed when a ticket is closed',165),(98,'ticket','TICKET_SENTBYMAIL',NULL,'Ticket message sent by email','Executed when a message is sent from the ticket record',166),(99,'ticket','TICKET_DELETE',NULL,'Ticket deleted','Executed when a ticket is deleted',167),(100,'user','USER_SENTBYMAIL',NULL,'Email sent','Executed when an email is sent from user card',300),(101,'user','USER_CREATE',NULL,'User created','Executed when a user is created',301),(102,'user','USER_MODIFY',NULL,'User update','Executed when a user is updated',302),(103,'user','USER_DELETE',NULL,'User update','Executed when a user is deleted',303),(104,'user','USER_NEW_PASSWORD',NULL,'User update','Executed when a user is change password',304),(105,'user','USER_ENABLEDISABLE',NULL,'User update','Executed when a user is enable or disable',305),(106,'bom','BOM_VALIDATE',NULL,'BOM validated','Executed when a BOM is validated',650),(107,'bom','BOM_UNVALIDATE',NULL,'BOM unvalidated','Executed when a BOM is unvalidated',651),(108,'bom','BOM_CLOSE',NULL,'BOM disabled','Executed when a BOM is disabled',652),(109,'bom','BOM_REOPEN',NULL,'BOM reopen','Executed when a BOM is re-open',653),(110,'bom','BOM_DELETE',NULL,'BOM deleted','Executed when a BOM deleted',654),(111,'mrp','MRP_MO_VALIDATE',NULL,'MO validated','Executed when a MO is validated',660),(112,'mrp','MRP_MO_PRODUCED',NULL,'MO produced','Executed when a MO is produced',661),(113,'mrp','MRP_MO_DELETE',NULL,'MO deleted','Executed when a MO is deleted',662),(114,'mrp','MRP_MO_CANCEL',NULL,'MO canceled','Executed when a MO is canceled',663),(115,'contact','CONTACT_CREATE',NULL,'Contact address created','Executed when a contact is created',50),(116,'contact','CONTACT_MODIFY',NULL,'Contact address update','Executed when a contact is updated',51),(117,'contact','CONTACT_SENTBYMAIL',NULL,'Mails sent from third party card','Executed when you send email from contact address record',52),(118,'contact','CONTACT_DELETE',NULL,'Contact address deleted','Executed when a contact is deleted',53),(119,'recruitment','RECRUITMENTJOBPOSITION_CREATE',NULL,'Job created','Executed when a job is created',7500),(120,'recruitment','RECRUITMENTJOBPOSITION_MODIFY',NULL,'Job modified','Executed when a job is modified',7502),(121,'recruitment','RECRUITMENTJOBPOSITION_SENTBYMAIL',NULL,'Mails sent from job record','Executed when you send email from job record',7504),(122,'recruitment','RECRUITMENTJOBPOSITION_DELETE',NULL,'Job deleted','Executed when a job is deleted',7506),(123,'recruitment','RECRUITMENTCANDIDATURE_CREATE',NULL,'Candidature created','Executed when a candidature is created',7510),(124,'recruitment','RECRUITMENTCANDIDATURE_MODIFY',NULL,'Candidature modified','Executed when a candidature is modified',7512),(125,'recruitment','RECRUITMENTCANDIDATURE_SENTBYMAIL',NULL,'Mails sent from candidature record','Executed when you send email from candidature record',7514),(126,'recruitment','RECRUITMENTCANDIDATURE_DELETE',NULL,'Candidature deleted','Executed when a candidature is deleted',7516),(127,'project','TASK_CREATE',NULL,'Task created','Executed when a project task is created',150),(128,'project','TASK_MODIFY',NULL,'Task modified','Executed when a project task is modified',151),(129,'project','TASK_DELETE',NULL,'Task deleted','Executed when a project task is deleted',152),(130,'agenda','ACTION_CREATE',NULL,'Action added','Executed when an action is added to the agenda',700),(131,'holiday','HOLIDAY_CREATE',NULL,'Holiday created','Executed when a holiday is created',800),(132,'holiday','HOLIDAY_MODIFY',NULL,'Holiday modified','Executed when a holiday is modified',801),(133,'holiday','HOLIDAY_VALIDATE',NULL,'Holiday validated','Executed when a holiday is validated',802),(134,'holiday','HOLIDAY_APPROVE',NULL,'Holiday approved','Executed when a holiday is aprouved',803),(135,'holiday','HOLIDAY_CANCEL',NULL,'Holiday canceled','Executed when a holiday is canceled',802),(136,'holiday','HOLIDAY_DELETE',NULL,'Holiday deleted','Executed when a holiday is deleted',804),(137,'hrm','HRM_EVALUATION_CREATE',NULL,'HR Evaluation created','Executed when an evaluation is created',4000),(138,'hrm','HRM_EVALUATION_MODIFY',NULL,'HR Evaluation modified','Executed when an evaluation is modified',4001),(139,'hrm','HRM_EVALUATION_VALIDATE',NULL,'HR Evaluation validated','Executed when an evaluation is validated',4002),(140,'hrm','HRM_EVALUATION_UNVALIDATE',NULL,'HR Evaluation back to draft','Executed when an evaluation is back to draft',4003),(141,'hrm','HRM_EVALUATION_DELETE',NULL,'HR Evaluation deleted','Executed when an evaluation is dleted',4005),(142,'facturerec','BILLREC_CREATE',NULL,'Template invoices created','Executed when a Template invoices is created',900),(143,'facturerec','BILLREC_MODIFY',NULL,'Template invoices update','Executed when a Template invoices is updated',901),(144,'facturerec','BILLREC_DELETE',NULL,'Template invoices deleted','Executed when a Template invoices is deleted',902),(145,'partnership','PARTNERSHIP_CREATE',NULL,'Partnership created','Executed when a partnership is created',58000),(146,'partnership','PARTNERSHIP_MODIFY',NULL,'Partnership modified','Executed when a partnership is modified',58002),(147,'partnership','PARTNERSHIP_SENTBYMAIL',NULL,'Mails sent from partnership file','Executed when you send email from partnership file',58004),(148,'partnership','PARTNERSHIP_DELETE',NULL,'Partnership deleted','Executed when a partnership is deleted',58006),(149,'knowledgemanagement','KNOWLEDGERECORD_CREATE',NULL,'Knowledgerecord created','Executed when a knowledgerecord is created',57001),(150,'knowledgemanagement','KNOWLEDGERECORD_MODIFY',NULL,'Knowledgerecord modified','Executed when a knowledgerecord is modified',57002),(151,'knowledgemanagement','KNOWLEDGERECORD_VALIDATE',NULL,'Knowledgerecord Evaluation validated','Executed when an evaluation is validated',57004),(152,'knowledgemanagement','KNOWLEDGERECORD_REOPEN',NULL,'Knowledgerecord reopen','Executed when an evaluation is back to draft',57004),(153,'knowledgemanagement','KNOWLEDGERECORD_UNVALIDATE',NULL,'Knowledgerecord unvalidated','Executed when an evaluation is back to draft',57004),(154,'knowledgemanagement','KNOWLEDGERECORD_CANCEL',NULL,'Knowledgerecord cancel','Executed when an evaluation to cancel',57004),(155,'knowledgemanagement','KNOWLEDGERECORD_SENTBYMAIL',NULL,'Mails sent from knowledgerecord file','knowledgerecord when you send email from knowledgerecord file',57004),(156,'knowledgemanagement','KNOWLEDGERECORD_DELETE',NULL,'Knowledgerecord deleted','Executed when a knowledgerecord is deleted',57006);
/*!40000 ALTER TABLE `llx_c_action_trigger` ENABLE KEYS */;
UNLOCK TABLES;

LOCK TABLES `llx_c_actioncomm` WRITE;
/*!40000 ALTER TABLE `llx_c_actioncomm` DISABLE KEYS */;
INSERT INTO `llx_c_actioncomm` VALUES (1,'AC_TEL','system','Phone call',NULL,1,NULL,NULL,NULL,2),(2,'AC_FAX','system','Send Fax',NULL,0,NULL,NULL,NULL,3),(4,'AC_EMAIL','system','Send Email',NULL,0,NULL,NULL,NULL,4),(5,'AC_RDV','system','Rendez-vous',NULL,1,NULL,NULL,NULL,1),(6,'AC_EMAIL_IN','system','Reception Email',NULL,0,NULL,NULL,NULL,4),(11,'AC_INT','system','Intervention on site',NULL,1,NULL,NULL,NULL,4),(40,'AC_OTH_AUTO','systemauto','Other (automatically inserted events)',NULL,1,NULL,NULL,NULL,20),(50,'AC_OTH','system','Other (manually inserted events)',NULL,1,NULL,NULL,NULL,5),(60,'AC_EO_ONLINECONF','module','Online/Virtual conference','conference@eventorganization',1,NULL,NULL,NULL,60),(61,'AC_EO_INDOORCONF','module','Indoor conference','conference@eventorganization',1,NULL,NULL,NULL,61),(62,'AC_EO_ONLINEBOOTH','module','Online/Virtual booth','booth@eventorganization',1,NULL,NULL,NULL,62),(63,'AC_EO_INDOORBOOTH','module','Indoor booth','booth@eventorganization',1,NULL,NULL,NULL,63);
/*!40000 ALTER TABLE `llx_c_actioncomm` ENABLE KEYS */;
UNLOCK TABLES;

LOCK TABLES `llx_c_availability` WRITE;
/*!40000 ALTER TABLE `llx_c_availability` DISABLE KEYS */;
INSERT INTO `llx_c_availability` VALUES (1,'AV_NOW','Immediate',NULL,0,1,10),(2,'AV_1D','1 day','d',1,1,11),(3,'AV_2D','2 days','d',2,1,12),(4,'AV_3D','3 days','d',3,1,13),(5,'AV_4D','4 days','d',4,1,14),(6,'AV_5D','5 days','d',5,1,15),(7,'AV_1W','1 week','w',1,1,20),(8,'AV_2W','2 weeks','w',2,1,30),(9,'AV_3W','3 weeks','w',3,1,40),(10,'AV_4W','4 weeks','w',4,1,50),(11,'AV_5W','5 weeks','w',5,1,60),(12,'AV_6W','6 weeks','w',6,1,70),(13,'AV_8W','8 weeks','w',8,1,80),(14,'AV_10W','10 weeks','w',10,1,90),(15,'AV_12W','12 weeks','w',12,1,100),(16,'AV_14W','14 weeks','w',14,1,110),(17,'AV_16W','16 weeks','w',16,1,120);
/*!40000 ALTER TABLE `llx_c_availability` ENABLE KEYS */;
UNLOCK TABLES;

LOCK TABLES `llx_c_barcode_type` WRITE;
/*!40000 ALTER TABLE `llx_c_barcode_type` DISABLE KEYS */;
/*!40000 ALTER TABLE `llx_c_barcode_type` ENABLE KEYS */;
UNLOCK TABLES;

LOCK TABLES `llx_c_chargesociales` WRITE;
/*!40000 ALTER TABLE `llx_c_chargesociales` DISABLE KEYS */;
INSERT INTO `llx_c_chargesociales` VALUES (1,'Securite sociale (URSSAF / MSA)',1,1,'TAXSECU',NULL,1,NULL),(2,'Securite sociale des indépendants (URSSAF)',1,1,'TAXSSI',NULL,1,NULL),(10,'Taxe apprentissage',1,1,'TAXAPP',NULL,1,NULL),(11,'Formation professionnelle continue',1,1,'TAXFPC',NULL,1,NULL),(12,'Cotisation fonciere des entreprises (CFE)',1,1,'TAXCFE',NULL,1,NULL),(13,'Cotisation sur la valeur ajoutee des entreprises (CVAE)',1,1,'TAXCVAE',NULL,1,NULL),(20,'Taxe fonciere',1,1,'TAXFON',NULL,1,NULL),(25,'Prelevement à la source (PAS)',0,1,'TAXPAS',NULL,1,NULL),(30,'Prevoyance',1,1,'TAXPREV',NULL,1,NULL),(40,'Mutuelle',1,1,'TAXMUT',NULL,1,NULL),(50,'Retraite',1,1,'TAXRET',NULL,1,NULL),(60,'Taxe sur vehicule societe (TVS)',0,1,'TAXTVS',NULL,1,NULL),(70,'impôts sur les sociétés (IS)',0,1,'TAXIS',NULL,1,NULL),(201,'ONSS',1,1,'TAXBEONSS',NULL,2,NULL),(210,'Precompte professionnel',1,1,'TAXBEPREPRO',NULL,2,NULL),(220,'Prime existence',1,1,'TAXBEPRIEXI',NULL,2,NULL),(230,'Precompte immobilier',1,1,'TAXBEPREIMMO',NULL,2,NULL),(4101,'Krankenversicherung',1,1,'TAXATKV',NULL,41,NULL),(4102,'Unfallversicherung',1,1,'TAXATUV',NULL,41,NULL),(4103,'Pensionsversicherung',1,1,'TAXATPV',NULL,41,NULL),(4104,'Arbeitslosenversicherung',1,1,'TAXATAV',NULL,41,NULL),(4105,'Insolvenzentgeltsicherungsfond',1,1,'TAXATIESG',NULL,41,NULL),(4106,'Wohnbauförderung',1,1,'TAXATWF',NULL,41,NULL),(4107,'Arbeiterkammerumlage',1,1,'TAXATAK',NULL,41,NULL),(4108,'Mitarbeitervorsorgekasse',1,1,'TAXATMVK',NULL,41,NULL),(4109,'Familienlastenausgleichsfond',1,1,'TAXATFLAF',NULL,41,NULL),(10201,'Αναλυτική Περιοδική Δήλωση (ΑΠΔ)',1,1,'ΑΠΔ',NULL,102,NULL),(10202,'Φόρος Μισθωτών Υπηρεσιών (ΦΜΥ)',1,1,'ΦΜΥ',NULL,102,NULL),(10203,'Ασφαλιστικές εισφορές (ΕΦΚΑ)',1,1,'ΕΦΚΑ',NULL,102,NULL),(10204,'Προκαταβολή Φόρου Εισοδήματος',0,1,'ΕΦΟΡΙΑ',NULL,102,NULL),(10205,'Ενιαίος Φόρος Ιδιοκτησίας Ακινήτων (ΕΝ.Φ.Ι.Α) ',0,1,'ΕΝΦΙΑ',NULL,102,NULL),(10206,'Ετήσιο τέλος διατήρησης Μερίδας στο Γ.Ε.ΜΗ.',1,1,'ΓΕΜΗ',NULL,102,NULL),(10207,'Επαγγελματικό Επιμελητήριο',1,1,'ΕΕ',NULL,102,NULL),(10208,'Εμπορικό και Βιομηχανικό Επιμελητηρίο',1,1,'ΕΒΕ',NULL,102,NULL),(10209,'Τέλη Κυκλοφορίας',1,1,'ΤΕΛΗ',NULL,102,NULL),(10210,'Ασφάλιση οχήματος',1,1,'ΑΣΦΑΛΕΙΑ',NULL,102,NULL),(10211,'Ενοίκιο',1,1,'ΕΝΟΙΚΙΟ',NULL,102,NULL),(10212,'Κοινόχρηστα',1,1,'ΚΟΙΝΟ',NULL,102,NULL),(10213,'Ηλεκτροδότηση',1,1,'ΡΕΥΜΑ',NULL,102,NULL);
/*!40000 ALTER TABLE `llx_c_chargesociales` ENABLE KEYS */;
UNLOCK TABLES;

LOCK TABLES `llx_c_civility` WRITE;
/*!40000 ALTER TABLE `llx_c_civility` DISABLE KEYS */;
INSERT INTO `llx_c_civility` VALUES (1,'MME','Madame',1,NULL),(2,'MR','Monsieur',1,NULL),(3,'MLE','Mademoiselle',1,NULL),(4,'MTRE','Maître',1,NULL),(5,'DR','Docteur',1,NULL);
/*!40000 ALTER TABLE `llx_c_civility` ENABLE KEYS */;
UNLOCK TABLES;

LOCK TABLES `llx_c_country` WRITE;
/*!40000 ALTER TABLE `llx_c_country` DISABLE KEYS */;
INSERT INTO `llx_c_country` VALUES (0,'',NULL,NULL,'-',0,0,1,1),(1,'FR','FRA','250','France',1,1,1,0),(2,'BE','BEL','056','Belgium',1,1,1,0),(3,'IT','ITA','380','Italy',1,1,1,0),(4,'ES','ESP','724','Spain',1,1,1,0),(5,'DE','DEU','276','Germany',1,1,1,0),(6,'CH','CHE','756','Switzerland',0,1,1,0),(7,'GB','GBR','826','United Kingdom',0,1,1,0),(8,'IE','IRL','372','Ireland',1,1,1,0),(9,'CN','CHN','156','China',0,0,1,0),(10,'TN','TUN','788','Tunisia',0,0,1,0),(11,'US','USA','840','United States',0,0,1,0),(12,'MA','MAR','504','Morocco',0,0,1,0),(13,'DZ','DZA','012','Algeria',0,0,1,0),(14,'CA','CAN','124','Canada',0,0,1,0),(15,'TG','TGO','768','Togo',0,0,1,0),(16,'GA','GAB','266','Gabon',0,0,1,0),(17,'NL','NLD','528','Netherlands',1,1,1,0),(18,'HU','HUN','348','Hungary',1,1,1,0),(19,'RU','RUS','643','Russia',0,0,1,0),(20,'SE','SWE','752','Sweden',1,1,1,0),(21,'CI','CIV','384','Ivory Cost',0,0,1,0),(22,'SN','SEN','686','Senegal',0,0,1,0),(23,'AR','ARG','032','Argentina',0,0,1,0),(24,'CM','CMR','120','Cameroun',0,0,1,0),(25,'PT','PRT','620','Portugal',1,1,1,0),(26,'SA','SAU','682','Saudi Arabia',0,0,1,0),(27,'MC','MCO','492','Monaco',1,1,1,0),(28,'AU','AUS','036','Australia',0,0,1,0),(29,'SG','SGP','702','Singapore',0,0,1,0),(30,'AF','AFG','004','Afghanistan',0,0,1,0),(31,'AX','ALA','248','Åland Islands',0,0,1,0),(32,'AL','ALB','008','Albania',0,1,1,0),(33,'AS','ASM','016','American Samoa',0,0,1,0),(34,'AD','AND','020','Andorra',0,1,1,0),(35,'AO','AGO','024','Angola',0,0,1,0),(36,'AI','AIA','660','Anguilla',0,0,1,0),(37,'AQ','ATA','010','Antarctica',0,0,1,0),(38,'AG','ATG','028','Antigua and Barbuda',0,0,1,0),(39,'AM','ARM','051','Armenia',0,0,1,0),(40,'AW','ABW','533','Aruba',0,0,1,0),(41,'AT','AUT','040','Austria',1,1,1,0),(42,'AZ','AZE','031','Azerbaijan',0,0,1,0),(43,'BS','BHS','044','Bahamas',0,0,1,0),(44,'BH','BHR','048','Bahrain',0,0,1,0),(45,'BD','BGD','050','Bangladesh',0,0,1,0),(46,'BB','BRB','052','Barbados',0,0,1,0),(47,'BY','BLR','112','Belarus',0,0,1,0),(48,'BZ','BLZ','084','Belize',0,0,1,0),(49,'BJ','BEN','204','Benin',0,0,1,0),(50,'BM','BMU','060','Bermuda',0,0,1,0),(51,'BT','BTN','064','Bhutan',0,0,1,0),(52,'BO','BOL','068','Bolivia',0,0,1,0),(53,'BA','BIH','070','Bosnia and Herzegovina',0,0,1,0),(54,'BW','BWA','072','Botswana',0,0,1,0),(55,'BV','BVT','074','Bouvet Island',0,0,0,0),(56,'BR','BRA','076','Brazil',0,0,1,0),(57,'IO','IOT','086','British Indian Ocean Territory',0,0,1,0),(58,'BN','BRN','096','Brunei',0,0,1,0),(59,'BG','BGR','100','Bulgaria',1,1,1,0),(60,'BF','BFA','854','Burkina Faso',0,0,1,0),(61,'BI','BDI','108','Burundi',0,0,1,0),(62,'KH','KHM','116','Cambodia',0,0,1,0),(63,'CV','CPV','132','Cape Verde',0,0,1,0),(64,'KY','CYM','136','Cayman Islands',0,0,1,0),(65,'CF','CAF','140','Central African Republic (CAR/RCA)',0,0,1,0),(66,'TD','TCD','148','Chad',0,0,1,0),(67,'CL','CHL','152','Chile',0,0,1,0),(68,'CX','CXR','162','Christmas Island',0,0,1,0),(69,'CC','CCK','166','Cocos Islands (Keeling)',0,0,1,0),(70,'CO','COL','170','Colombia',0,0,1,0),(71,'KM','COM','174','Comoros',0,0,1,0),(72,'CG','COG','178','Congo',0,0,1,0),(73,'CD','COD','180','DR Congo (RDC)',0,0,1,0),(74,'CK','COK','184','Cook Islands‎‎',0,0,1,0),(75,'CR','CRI','188','Costa Rica',0,0,1,0),(76,'HR','HRV','191','Croatia',1,1,1,0),(77,'CU','CUB','192','Cuba',0,0,1,0),(78,'CY','CYP','196','Cyprus',1,1,1,0),(79,'CZ','CZE','203','Czech Republic',1,1,1,0),(80,'DK','DNK','208','Denmark',1,1,1,0),(81,'DJ','DJI','262','Djibouti',0,0,1,0),(82,'DM','DMA','212','Dominica',0,0,1,0),(83,'DO','DOM','214','Dominican Republic',0,0,1,0),(84,'EC','ECU','218','Republic of Ecuador',0,0,1,0),(85,'EG','EGY','818','Egypt',0,0,1,0),(86,'SV','SLV','222','El Salvador',0,0,1,0),(87,'GQ','GNQ','226','Equatorial Guinea',0,0,1,0),(88,'ER','ERI','232','Eritrea',0,0,1,0),(89,'EE','EST','233','Estonia',1,1,1,0),(90,'ET','ETH','231','Ethiopia',0,0,1,0),(91,'FK','FLK','238','Falkland Islands',0,0,1,0),(92,'FO','FRO','234','Faroe Islands',0,0,1,0),(93,'FJ','FJI','242','Fidji Islands',0,0,1,0),(94,'FI','FIN','246','Finland',1,1,1,0),(95,'GF','GUF','254','French Guiana',0,0,1,0),(96,'PF','PYF','258','French Polynesia',0,0,1,0),(97,'TF','ATF','260','French Southern and Antarctic Lands',0,0,1,0),(98,'GM','GMB','270','Gambia',0,0,1,0),(99,'GE','GEO','268','Georgia',0,0,1,0),(100,'GH','GHA','288','Ghana',0,0,1,0),(101,'GI','GIB','292','Gibraltar',0,0,1,0),(102,'GR','GRC','300','Greece',1,1,1,0),(103,'GL','GRL','304','Greenland',0,0,1,0),(104,'GD','GRD','308','Grenade',0,0,1,0),(106,'GU','GUM','316','Guam',0,0,1,0),(107,'GT','GTM','320','Guatemala',0,0,1,0),(108,'GN','GIN','324','Guinea',0,0,1,0),(109,'GW','GNB','624','Guinea-Bissao',0,0,1,0),(111,'HT','HTI','332','Haiti',0,0,1,0),(112,'HM','HMD','334','Heard Island and McDonald Islands',0,0,1,0),(113,'VA','VAT','336','Vatican City (Saint-Siège)',0,1,1,0),(114,'HN','HND','340','Honduras',0,0,1,0),(115,'HK','HKG','344','Hong Kong',0,0,1,0),(116,'IS','ISL','352','Iceland',0,1,1,0),(117,'IN','IND','356','India',0,0,1,0),(118,'ID','IDN','360','Indonesia',0,0,1,0),(119,'IR','IRN','364','Iran',0,0,1,0),(120,'IQ','IRQ','368','Iraq',0,0,1,0),(121,'IL','ISR','376','Israel',0,0,1,0),(122,'JM','JAM','388','Jamaica',0,0,1,0),(123,'JP','JPN','392','Japan',0,0,1,0),(124,'JO','JOR','400','Jordan',0,0,1,0),(125,'KZ','KAZ','398','Kazakhstan',0,0,1,0),(126,'KE','KEN','404','Kenya',0,0,1,0),(127,'KI','KIR','296','Kiribati',0,0,1,0),(128,'KP','PRK','408','North Corea',0,0,1,0),(129,'KR','KOR','410','South Corea',0,0,1,0),(130,'KW','KWT','414','Koweït',0,0,1,0),(131,'KG','KGZ','417','Kirghizistan',0,0,1,0),(132,'LA','LAO','418','Laos',0,0,1,0),(133,'LV','LVA','428','Latvia',1,1,1,0),(134,'LB','LBN','422','Lebanon',0,0,1,0),(135,'LS','LSO','426','Lesotho',0,0,1,0),(136,'LR','LBR','430','Liberia',0,0,1,0),(137,'LY','LBY','434','Libya',0,0,1,0),(138,'LI','LIE','438','Liechtenstein',0,1,1,0),(139,'LT','LTU','440','Lithuania',1,1,1,0),(140,'LU','LUX','442','Luxembourg',1,1,1,0),(141,'MO','MAC','446','Macao',0,0,1,0),(142,'MK','MKD','807','North Macedonia',0,1,1,0),(143,'MG','MDG','450','Madagascar',0,0,1,0),(144,'MW','MWI','454','Malawi',0,0,1,0),(145,'MY','MYS','458','Malaysia',0,0,1,0),(146,'MV','MDV','462','Maldives',0,0,1,0),(147,'ML','MLI','466','Mali',0,0,1,0),(148,'MT','MLT','470','Malta',1,1,1,0),(149,'MH','MHL','584','Marshall Islands',0,0,1,0),(151,'MR','MRT','478','Mauritania',0,0,1,0),(152,'MU','MUS','480','Mauritius',0,0,1,0),(153,'YT','MYT','175','Mayotte',0,0,1,0),(154,'MX','MEX','484','Mexico',0,0,1,0),(155,'FM','FSM','583','Micronesia',0,0,1,0),(156,'MD','MDA','498','Moldova',0,1,1,0),(157,'MN','MNG','496','Mongolia',0,0,1,0),(158,'MS','MSR','500','Montserrat',0,0,1,0),(159,'MZ','MOZ','508','Mozambique',0,0,1,0),(160,'MM','MMR','104','Myanmar',0,0,1,0),(161,'NA','NAM','516','Namibia',0,0,1,0),(162,'NR','NRU','520','Nauru',0,0,1,0),(163,'NP','NPL','524','Népal',0,0,1,0),(165,'NC','NCL','540','New Caledonia',0,0,1,0),(166,'NZ','NZL','554','New Zealand',0,0,1,0),(167,'NI','NIC','558','Nicaragua',0,0,1,0),(168,'NE','NER','562','Niger',0,0,1,0),(169,'NG','NGA','566','Nigeria',0,0,1,0),(170,'NU','NIU','570','Niue',0,0,1,0),(171,'NF','NFK','574','Norfolk Island',0,0,1,0),(172,'MP','MNP','580','Northern Mariana Islands',0,0,1,0),(173,'NO','NOR','578','Norway',0,1,1,0),(174,'OM','OMN','512','Oman',0,0,1,0),(175,'PK','PAK','586','Pakistan',0,0,1,0),(176,'PW','PLW','585','Palau',0,0,1,0),(177,'PS','PSE','275','Palestine',0,0,1,0),(178,'PA','PAN','591','Panama',0,0,1,0),(179,'PG','PNG','598','Papua New Guinea',0,0,1,0),(180,'PY','PRY','600','Paraguay',0,0,1,0),(181,'PE','PER','604','Peru',0,0,1,0),(182,'PH','PHL','608','Philippines',0,0,1,0),(183,'PN','PCN','612','Pitcairn Islands',0,0,1,0),(184,'PL','POL','616','Poland',1,1,1,0),(185,'PR','PRI','630','Puerto Rico',0,0,1,0),(186,'QA','QAT','634','Qatar',0,0,1,0),(188,'RO','ROU','642','Romania',1,1,1,0),(189,'RW','RWA','646','Rwanda',0,0,1,0),(190,'SH','SHN','654','Saint Helena',0,0,1,0),(191,'KN','KNA','659','Saint Kitts and Nevis',0,0,1,0),(192,'LC','LCA','662','Saint Lucia',0,0,1,0),(193,'PM','SPM','666','Saint Pierre and Miquelon',0,1,1,0),(194,'VC','VCT','670','Saint Vincent and the Grenadines',0,0,1,0),(195,'WS','WSM','882','Samoa',0,0,1,0),(196,'SM','SMR','674','San Marino ',0,1,1,0),(197,'ST','STP','678','Saint Thomas and Prince',0,0,1,0),(198,'RS','SRB','688','Serbia',0,1,1,0),(199,'SC','SYC','690','Seychelles',0,0,1,0),(200,'SL','SLE','694','Sierra Leone',0,0,1,0),(201,'SK','SVK','703','Slovakia',1,1,1,0),(202,'SI','SVN','705','Slovenia',1,1,1,0),(203,'SB','SLB','090','Solomon Islands',0,0,1,0),(204,'SO','SOM','706','Somalia',0,0,1,0),(205,'ZA','ZAF','710','South Africa',0,0,1,0),(206,'GS','SGS','239','South Georgia and the South Sandwich Islands ',0,0,1,0),(207,'LK','LKA','144','Sri Lanka',0,0,1,0),(208,'SD','SDN','729','Sudan',0,0,1,0),(209,'SR','SUR','740','Suriname',0,0,1,0),(210,'SJ','SJM','744','Svalbard and Jan Mayen',0,0,1,0),(211,'SZ','SWZ','748','Swaziland / Eswatini',0,0,1,0),(212,'SY','SYR','760','Syria',0,0,1,0),(213,'TW','TWN','158','Taiwan',0,0,1,0),(214,'TJ','TJK','762','Tajikistan',0,0,1,0),(215,'TZ','TZA','834','Tanzania',0,0,1,0),(216,'TH','THA','764','Thailand',0,0,1,0),(217,'TL','TLS','626','Timor-Leste',0,0,1,0),(218,'TK','TKL','772','Tokelau',0,0,1,0),(219,'TO','TON','776','Tonga',0,0,1,0),(220,'TT','TTO','780','Trinidad and Tobago',0,0,1,0),(221,'TR','TUR','792','Turkey',0,0,1,0),(222,'TM','TKM','795','Turkmenistan',0,0,1,0),(223,'TC','TCA','796','Turks and Caicos Islands',0,0,1,0),(224,'TV','TUV','798','Tuvalu',0,0,1,0),(225,'UG','UGA','800','Uganda',0,0,1,0),(226,'UA','UKR','804','Ukraine',0,0,1,0),(227,'AE','ARE','784','United Arab Emirates',0,0,1,0),(228,'UM','UMI','581','United States Minor Outlying Islands',0,0,1,0),(229,'UY','URY','858','Uruguay',0,0,1,0),(230,'UZ','UZB','860','Uzbekistan',0,0,1,0),(231,'VU','VUT','548','Vanuatu',0,0,1,0),(232,'VE','VEN','862','Venezuela',0,0,1,0),(233,'VN','VNM','704','Vietnam',0,0,1,0),(234,'VG','VGB','092','British Virgin Islands',0,0,1,0),(235,'VI','VIR','850','Virgin Islands of the United States',0,0,1,0),(236,'WF','WLF','876','Wallis and Futuna',0,0,1,0),(237,'EH','ESH','732','Western Sahara',0,0,1,0),(238,'YE','YEM','887','Yemen',0,0,1,0),(239,'ZM','ZMB','894','Zambia',0,0,1,0),(240,'ZW','ZWE','716','Zimbabwe',0,0,1,0),(241,'GG','GGY','831','Guernsey',0,1,1,0),(242,'IM','IMN','833','Isle of Man',0,1,1,0),(243,'JE','JEY','832','Jersey',0,1,1,0),(244,'ME','MNE','499','Montenegro',0,1,1,0),(245,'BL','BLM','652','Saint-Barthélemy',0,0,1,0),(246,'MF','MAF','663','Saint-Martin',0,0,1,0),(247,'XK','XKX',NULL,'Kosovo',0,0,1,0),(300,'CW','CUW','531','Curaçao',0,0,1,0),(301,'SX','SXM','534','Sint Maarten',0,0,1,0);
/*!40000 ALTER TABLE `llx_c_country` ENABLE KEYS */;
UNLOCK TABLES;

LOCK TABLES `llx_c_currencies` WRITE;
/*!40000 ALTER TABLE `llx_c_currencies` DISABLE KEYS */;
INSERT INTO `llx_c_currencies` VALUES ('AED','United Arab Emirates Dirham',NULL,1),('AFN','Afghanistan Afghani','[1547]',1),('ALL','Albania Lek','[76,101,107]',1),('ANG','Netherlands Antilles Guilder','[402]',1),('AOA','Angola Kwanza',NULL,1),('ARP','Pesos argentins',NULL,0),('ARS','Argentino Peso','[36]',1),('ATS','Shiliing autrichiens',NULL,0),('AUD','Australia Dollar','[36]',1),('AWG','Aruba Guilder','[402]',1),('AZN','Azerbaijan New Manat','[1084,1072,1085]',1),('BAM','Bosnia and Herzegovina Convertible Marka','[75,77]',1),('BBD','Barbados Dollar','[36]',1),('BDT','Bangladeshi Taka','[2547]',1),('BEF','Francs belges',NULL,0),('BGN','Bulgaria Lev','[1083,1074]',1),('BHD','Bahrain',NULL,1),('BIF','Burundi Franc',NULL,1),('BMD','Bermuda Dollar','[36]',1),('BND','Brunei Darussalam Dollar','[36]',1),('BOB','Bolivia Boliviano','[66,115]',1),('BRL','Brazil Real','[82,36]',1),('BSD','Bahamas Dollar','[36]',1),('BWP','Botswana Pula','[80]',1),('BYR','Belarus Ruble','[112,46]',1),('BZD','Belize Dollar','[66,90,36]',1),('CAD','Canada Dollar','[36]',1),('CHF','Switzerland Franc','[67,72,70]',1),('CLP','Chile Peso','[36]',1),('CNY','China Yuan Renminbi','[165]',1),('COP','Colombia Peso','[36]',1),('CRC','Costa Rica Colon','[8353]',1),('CUP','Cuba Peso','[8369]',1),('CVE','Cap Verde Escudo','[4217]',1),('CZK','Czech Republic Koruna','[75,269]',1),('DEM','Deutsche Mark',NULL,0),('DKK','Denmark Krone','[107,114]',1),('DOP','Dominican Republic Peso','[82,68,36]',1),('DZD','Algeria Dinar',NULL,1),('ECS','Ecuador Sucre','[83,47,46]',1),('EEK','Estonia Kroon','[107,114]',1),('EGP','Egypt Pound','[163]',1),('ESP','Pesete',NULL,0),('ETB','Ethiopian Birr',NULL,1),('EUR','Euro Member Countries','[8364]',1),('FIM','Mark finlandais',NULL,0),('FJD','Fiji Dollar','[36]',1),('FKP','Falkland Islands (Malvinas) Pound','[163]',1),('FRF','Francs francais',NULL,0),('GBP','United Kingdom Pound','[163]',1),('GGP','Guernsey Pound','[163]',1),('GHC','Ghana Cedis','[162]',1),('GIP','Gibraltar Pound','[163]',1),('GNF','Guinea Franc','[70,71]',1),('GRD','Drachme (grece)',NULL,0),('GTQ','Guatemala Quetzal','[81]',1),('GYD','Guyana Dollar','[36]',1),('HKD','Hong Kong Dollar','[36]',1),('HNL','Honduras Lempira','[76]',1),('HRK','Croatia Kuna','[107,110]',1),('HUF','Hungary Forint','[70,116]',1),('IDR','Indonesia Rupiah','[82,112]',1),('IEP','Livres irlandaises',NULL,0),('ILS','Israel Shekel','[8362]',1),('IMP','Isle of Man Pound','[163]',1),('INR','India Rupee','[8377]',1),('IRR','Iran Rial','[65020]',1),('ISK','Iceland Krona','[107,114]',1),('ITL','Lires',NULL,0),('JEP','Jersey Pound','[163]',1),('JMD','Jamaica Dollar','[74,36]',1),('JPY','Japan Yen','[165]',1),('KES','Kenya Shilling',NULL,1),('KGS','Kyrgyzstan Som','[1083,1074]',1),('KHR','Cambodia Riel','[6107]',1),('KPW','Korea (North) Won','[8361]',1),('KRW','Korea (South) Won','[8361]',1),('KYD','Cayman Islands Dollar','[36]',1),('KZT','Kazakhstan Tenge','[1083,1074]',1),('LAK','Laos Kip','[8365]',1),('LBP','Lebanon Pound','[163]',1),('LKR','Sri Lanka Rupee','[8360]',1),('LRD','Liberia Dollar','[36]',1),('LTL','Lithuania Litas','[76,116]',1),('LUF','Francs luxembourgeois',NULL,0),('LVL','Latvia Lat','[76,115]',1),('MAD','Morocco Dirham',NULL,1),('MDL','Moldova Leu',NULL,1),('MGA','Ariary',NULL,1),('MKD','Macedonia Denar','[1076,1077,1085]',1),('MMK','Myanmar Kyat','[75]',1),('MNT','Mongolia Tughrik','[8366]',1),('MRO','Mauritania Ouguiya',NULL,0),('MRU','Mauritania Ouguiya','[77,85]',1),('MUR','Mauritius Rupee','[8360]',1),('MXN','Mexico Peso','[36]',1),('MXP','Pesos Mexicans',NULL,0),('MYR','Malaysia Ringgit','[82,77]',1),('MZN','Mozambique Metical','[77,84]',1),('NAD','Namibia Dollar','[36]',1),('NGN','Nigeria Naira','[8358]',1),('NIO','Nicaragua Cordoba','[67,36]',1),('NLG','Florins',NULL,0),('NOK','Norway Krone','[107,114]',1),('NPR','Nepal Rupee','[8360]',1),('NZD','New Zealand Dollar','[36]',1),('OMR','Oman Rial','[65020]',1),('PAB','Panama Balboa','[66,47,46]',1),('PEN','Perú Sol','[83,47]',1),('PHP','Philippines Peso','[8369]',1),('PKR','Pakistan Rupee','[8360]',1),('PLN','Poland Zloty','[122,322]',1),('PTE','Escudos',NULL,0),('PYG','Paraguay Guarani','[71,115]',1),('QAR','Qatar Riyal','[65020]',1),('RON','Romania New Leu','[108,101,105]',1),('RSD','Serbia Dinar','[1044,1080,1085,46]',1),('RUB','Russia Ruble','[1088,1091,1073]',1),('SAR','Saudi Arabia Riyal','[65020]',1),('SBD','Solomon Islands Dollar','[36]',1),('SCR','Seychelles Rupee','[8360]',1),('SEK','Sweden Krona','[107,114]',1),('SGD','Singapore Dollar','[36]',1),('SHP','Saint Helena Pound','[163]',1),('SKK','Couronnes slovaques',NULL,0),('SOS','Somalia Shilling','[83]',1),('SRD','Suriname Dollar','[36]',1),('SUR','Rouble',NULL,0),('SVC','El Salvador Colon','[36]',1),('SYP','Syria Pound','[163]',1),('THB','Thailand Baht','[3647]',1),('TND','Tunisia Dinar',NULL,1),('TRL','Turkey Lira','[84,76]',0),('TRY','Turkey Lira','[8378]',1),('TTD','Trinidad and Tobago Dollar','[84,84,36]',1),('TVD','Tuvalu Dollar','[36]',1),('TWD','Taiwan New Dollar','[78,84,36]',1),('UAH','Ukraine Hryvna','[8372]',1),('USD','United States Dollar','[36]',1),('UYU','Uruguay Peso','[36,85]',1),('UZS','Uzbekistan Som','[1083,1074]',1),('VEF','Venezuela Bolivar Fuerte','[66,115]',1),('VND','Viet Nam Dong','[8363]',1),('XAF','Communaute Financiere Africaine (BEAC) CFA Franc',NULL,1),('XCD','East Caribbean Dollar','[36]',1),('XEU','Ecus',NULL,0),('XOF','Communaute Financiere Africaine (BCEAO) Franc',NULL,1),('XPF','Franc CFP','[70]',1),('YER','Yemen Rial','[65020]',1),('ZAR','South Africa Rand','[82]',1),('ZWD','Zimbabwe Dollar','[90,36]',1);
/*!40000 ALTER TABLE `llx_c_currencies` ENABLE KEYS */;
UNLOCK TABLES;

LOCK TABLES `llx_c_departements` WRITE;
/*!40000 ALTER TABLE `llx_c_departements` DISABLE KEYS */;
INSERT INTO `llx_c_departements` VALUES (1,'0',0,'0',0,'-','-',1),(2,'01',1301,'',0,'','Adrar',1),(3,'02',1301,'',0,'','Chlef',1),(4,'03',1301,'',0,'','Laghouat',1),(5,'04',1301,'',0,'','Oum El Bouaghi',1),(6,'05',1301,'',0,'','Batna',1),(7,'06',1301,'',0,'','Béjaïa',1),(8,'07',1301,'',0,'','Biskra',1),(9,'08',1301,'',0,'','Béchar',1),(10,'09',1301,'',0,'','Blida',1),(11,'10',1301,'',0,'','Bouira',1),(12,'11',1301,'',0,'','Tamanrasset',1),(13,'12',1301,'',0,'','Tébessa',1),(14,'13',1301,'',0,'','Tlemcen',1),(15,'14',1301,'',0,'','Tiaret',1),(16,'15',1301,'',0,'','Tizi Ouzou',1),(17,'16',1301,'',0,'','Alger',1),(18,'17',1301,'',0,'','Djelfa',1),(19,'18',1301,'',0,'','Jijel',1),(20,'19',1301,'',0,'','Sétif',1),(21,'20',1301,'',0,'','Saïda',1),(22,'21',1301,'',0,'','Skikda',1),(23,'22',1301,'',0,'','Sidi Bel Abbès',1),(24,'23',1301,'',0,'','Annaba',1),(25,'24',1301,'',0,'','Guelma',1),(26,'25',1301,'',0,'','Constantine',1),(27,'26',1301,'',0,'','Médéa',1),(28,'27',1301,'',0,'','Mostaganem',1),(29,'28',1301,'',0,'','M\'Sila',1),(30,'29',1301,'',0,'','Mascara',1),(31,'30',1301,'',0,'','Ouargla',1),(32,'31',1301,'',0,'','Oran',1),(33,'32',1301,'',0,'','El Bayadh',1),(34,'33',1301,'',0,'','Illizi',1),(35,'34',1301,'',0,'','Bordj Bou Arreridj',1),(36,'35',1301,'',0,'','Boumerdès',1),(37,'36',1301,'',0,'','El Tarf',1),(38,'37',1301,'',0,'','Tindouf',1),(39,'38',1301,'',0,'','Tissemsilt',1),(40,'39',1301,'',0,'','El Oued',1),(41,'40',1301,'',0,'','Khenchela',1),(42,'41',1301,'',0,'','Souk Ahras',1),(43,'42',1301,'',0,'','Tipaza',1),(44,'43',1301,'',0,'','Mila',1),(45,'44',1301,'',0,'','Aïn Defla',1),(46,'45',1301,'',0,'','Naâma',1),(47,'46',1301,'',0,'','Aïn Témouchent',1),(48,'47',1301,'',0,'','Ghardaïa',1),(49,'48',1301,'',0,'','Relizane',1),(50,'49',1301,'',0,'','Timimoun',1),(51,'50',1301,'',0,'','Bordj Badji Mokhtar',1),(52,'51',1301,'',0,'','Ouled Djellal',1),(53,'52',1301,'',0,'','Béni Abbès',1),(54,'53',1301,'',0,'','In Salah',1),(55,'54',1301,'',0,'','In Guezzam',1),(56,'55',1301,'',0,'','Touggourt',1),(57,'56',1301,'',0,'','Djanet',1),(58,'57',1301,'',0,'','El M\'Ghair',1),(59,'58',1301,'',0,'','El Ménéa',1),(60,'AD-002',34000,'AD100',NULL,NULL,'Canillo',1),(61,'AD-003',34000,'AD200',NULL,NULL,'Encamp',1),(62,'AD-004',34000,'AD400',NULL,NULL,'La Massana',1),(63,'AD-005',34000,'AD300',NULL,NULL,'Ordino',1),(64,'AD-006',34000,'AD600',NULL,NULL,'Sant Julià de Lòria',1),(65,'AD-007',34000,'AD500',NULL,NULL,'Andorra la Vella',1),(66,'AD-008',34000,'AD700',NULL,NULL,'Escaldes-Engordany',1),(67,'AO-ABO',35001,NULL,NULL,'BENGO','Bengo',1),(68,'AO-BGU',35001,NULL,NULL,'BENGUELA','Benguela',1),(69,'AO-BIE',35001,NULL,NULL,'BIÉ','Bié',1),(70,'AO-CAB',35001,NULL,NULL,'CABINDA','Cabinda',1),(71,'AO-CCU',35001,NULL,NULL,'KUANDO KUBANGO','Kuando Kubango',1),(72,'AO-CNO',35001,NULL,NULL,'KWANZA NORTE','Kwanza Norte',1),(73,'AO-CUS',35001,NULL,NULL,'KWANZA SUL','Kwanza Sul',1),(74,'AO-CNN',35001,NULL,NULL,'CUNENE','Cunene',1),(75,'AO-HUA',35001,NULL,NULL,'HUAMBO','Huambo',1),(76,'AO-HUI',35001,NULL,NULL,'HUÍLA','Huila',1),(77,'AO-LUA',35001,NULL,NULL,'LUANDA','Luanda',1),(78,'AO-LNO',35001,NULL,NULL,'LUNDA-NORTE','Lunda-Norte',1),(79,'AO-LSU',35001,NULL,NULL,'LUNDA-SUL','Lunda-Sul',1),(80,'AO-MAL',35001,NULL,NULL,'MALANGE','Malange',1),(81,'AO-MOX',35001,NULL,NULL,'MOXICO','Moxico',1),(82,'AO-NAM',35001,NULL,NULL,'NAMÍBE','Namíbe',1),(83,'AO-UIG',35001,NULL,NULL,'UÍGE','Uíge',1),(84,'AO-ZAI',35001,NULL,NULL,'ZAÍRE','Zaíre',1),(85,'2301',2301,'',0,'CATAMARCA','Catamarca',1),(86,'2302',2301,'',0,'JUJUY','Jujuy',1),(87,'2303',2301,'',0,'TUCAMAN','Tucamán',1),(88,'2304',2301,'',0,'SANTIAGO DEL ESTERO','Santiago del Estero',1),(89,'2305',2301,'',0,'SALTA','Salta',1),(90,'2306',2302,'',0,'CHACO','Chaco',1),(91,'2307',2302,'',0,'CORRIENTES','Corrientes',1),(92,'2308',2302,'',0,'ENTRE RIOS','Entre Ríos',1),(93,'2309',2302,'',0,'FORMOSA','Formosa',1),(94,'2310',2302,'',0,'SANTA FE','Santa Fe',1),(95,'2311',2303,'',0,'LA RIOJA','La Rioja',1),(96,'2312',2303,'',0,'MENDOZA','Mendoza',1),(97,'2313',2303,'',0,'SAN JUAN','San Juan',1),(98,'2314',2303,'',0,'SAN LUIS','San Luis',1),(99,'2315',2304,'',0,'CORDOBA','Córdoba',1),(100,'2316',2304,'',0,'BUENOS AIRES','Buenos Aires',1),(101,'2317',2304,'',0,'CABA','Caba',1),(102,'2318',2305,'',0,'LA PAMPA','La Pampa',1),(103,'2319',2305,'',0,'NEUQUEN','Neuquén',1),(104,'2320',2305,'',0,'RIO NEGRO','Río Negro',1),(105,'2321',2305,'',0,'CHUBUT','Chubut',1),(106,'2322',2305,'',0,'SANTA CRUZ','Santa Cruz',1),(107,'2323',2305,'',0,'TIERRA DEL FUEGO','Tierra del Fuego',1),(108,'2324',2305,'',0,'ISLAS MALVINAS','Islas Malvinas',1),(109,'2325',2305,'',0,'ANTARTIDA','Antártida',1),(110,'2326',2305,'',0,'MISIONES','Misiones',1),(111,'NSW',2801,'',1,'','New South Wales',1),(112,'VIC',2801,'',1,'','Victoria',1),(113,'QLD',2801,'',1,'','Queensland',1),(114,'SA',2801,'',1,'','South Australia',1),(115,'ACT',2801,'',1,'','Australia Capital Territory',1),(116,'TAS',2801,'',1,'','Tasmania',1),(117,'WA',2801,'',1,'','Western Australia',1),(118,'NT',2801,'',1,'','Northern Territory',1),(119,'B',4101,NULL,NULL,'BURGENLAND','Burgenland',1),(120,'K',4101,NULL,NULL,'KAERNTEN','Kärnten',1),(121,'N',4101,NULL,NULL,'NIEDEROESTERREICH','Niederösterreich',1),(122,'O',4101,NULL,NULL,'OBEROESTERREICH','Oberösterreich',1),(123,'S',4101,NULL,NULL,'SALZBURG','Salzburg',1),(124,'ST',4101,NULL,NULL,'STEIERMARK','Steiermark',1),(125,'T',4101,NULL,NULL,'TIROL','Tirol',1),(126,'V',4101,NULL,NULL,'VORARLBERG','Vorarlberg',1),(127,'W',4101,NULL,NULL,'WIEN','Wien',1),(128,'CC',4601,'Oistins',0,'CC','Christ Church',1),(129,'SA',4601,'Greenland',0,'SA','Saint Andrew',1),(130,'SG',4601,'Bulkeley',0,'SG','Saint George',1),(131,'JA',4601,'Holetown',0,'JA','Saint James',1),(132,'SJ',4601,'Four Roads',0,'SJ','Saint John',1),(133,'SB',4601,'Bathsheba',0,'SB','Saint Joseph',1),(134,'SL',4601,'Crab Hill',0,'SL','Saint Lucy',1),(135,'SM',4601,'Bridgetown',0,'SM','Saint Michael',1),(136,'SP',4601,'Speightstown',0,'SP','Saint Peter',1),(137,'SC',4601,'Crane',0,'SC','Saint Philip',1),(138,'ST',4601,'Hillaby',0,'ST','Saint Thomas',1),(139,'01',201,'',1,'ANVERS','Anvers',1),(140,'02',203,'',3,'BRUXELLES-CAPITALE','Bruxelles-Capitale',1),(141,'03',202,'',2,'BRABANT-WALLON','Brabant-Wallon',1),(142,'04',201,'',1,'BRABANT-FLAMAND','Brabant-Flamand',1),(143,'05',201,'',1,'FLANDRE-OCCIDENTALE','Flandre-Occidentale',1),(144,'06',201,'',1,'FLANDRE-ORIENTALE','Flandre-Orientale',1),(145,'07',202,'',2,'HAINAUT','Hainaut',1),(146,'08',202,'',2,'LIEGE','Liège',1),(147,'09',202,'',1,'LIMBOURG','Limbourg',1),(148,'10',202,'',2,'LUXEMBOURG','Luxembourg',1),(149,'11',202,'',2,'NAMUR','Namur',1),(150,'AC',5601,'ACRE',0,'AC','Acre',1),(151,'AL',5601,'ALAGOAS',0,'AL','Alagoas',1),(152,'AP',5601,'AMAPA',0,'AP','Amapá',1),(153,'AM',5601,'AMAZONAS',0,'AM','Amazonas',1),(154,'BA',5601,'BAHIA',0,'BA','Bahia',1),(155,'CE',5601,'CEARA',0,'CE','Ceará',1),(156,'ES',5601,'ESPIRITO SANTO',0,'ES','Espirito Santo',1),(157,'GO',5601,'GOIAS',0,'GO','Goiás',1),(158,'MA',5601,'MARANHAO',0,'MA','Maranhão',1),(159,'MT',5601,'MATO GROSSO',0,'MT','Mato Grosso',1),(160,'MS',5601,'MATO GROSSO DO SUL',0,'MS','Mato Grosso do Sul',1),(161,'MG',5601,'MINAS GERAIS',0,'MG','Minas Gerais',1),(162,'PA',5601,'PARA',0,'PA','Pará',1),(163,'PB',5601,'PARAIBA',0,'PB','Paraiba',1),(164,'PR',5601,'PARANA',0,'PR','Paraná',1),(165,'PE',5601,'PERNAMBUCO',0,'PE','Pernambuco',1),(166,'PI',5601,'PIAUI',0,'PI','Piauí',1),(167,'RJ',5601,'RIO DE JANEIRO',0,'RJ','Rio de Janeiro',1),(168,'RN',5601,'RIO GRANDE DO NORTE',0,'RN','Rio Grande do Norte',1),(169,'RS',5601,'RIO GRANDE DO SUL',0,'RS','Rio Grande do Sul',1),(170,'RO',5601,'RONDONIA',0,'RO','Rondônia',1),(171,'RR',5601,'RORAIMA',0,'RR','Roraima',1),(172,'SC',5601,'SANTA CATARINA',0,'SC','Santa Catarina',1),(173,'SE',5601,'SERGIPE',0,'SE','Sergipe',1),(174,'SP',5601,'SAO PAULO',0,'SP','Sao Paulo',1),(175,'TO',5601,'TOCANTINS',0,'TO','Tocantins',1),(176,'DF',5601,'DISTRITO FEDERAL',0,'DF','Distrito Federal',1),(177,'ON',1401,'',1,'','Ontario',1),(178,'QC',1401,'',1,'','Quebec',1),(179,'NS',1401,'',1,'','Nova Scotia',1),(180,'NB',1401,'',1,'','New Brunswick',1),(181,'MB',1401,'',1,'','Manitoba',1),(182,'BC',1401,'',1,'','British Columbia',1),(183,'PE',1401,'',1,'','Prince Edward Island',1),(184,'SK',1401,'',1,'','Saskatchewan',1),(185,'AB',1401,'',1,'','Alberta',1),(186,'NL',1401,'',1,'','Newfoundland and Labrador',1),(187,'YT',1401,'',1,'','Yukon',1),(188,'NT',1401,'',1,'','Northwest Territories',1),(189,'NU',1401,'',1,'','Nunavut',1),(190,'011',6701,'',0,'011','Iquique',1),(191,'014',6701,'',0,'014','Tamarugal',1),(192,'021',6702,'',0,'021','Antofagasa',1),(193,'022',6702,'',0,'022','El Loa',1),(194,'023',6702,'',0,'023','Tocopilla',1),(195,'031',6703,'',0,'031','Copiapó',1),(196,'032',6703,'',0,'032','Chañaral',1),(197,'033',6703,'',0,'033','Huasco',1),(198,'041',6704,'',0,'041','Elqui',1),(199,'042',6704,'',0,'042','Choapa',1),(200,'043',6704,'',0,'043','Limarí',1),(201,'051',6705,'',0,'051','Valparaíso',1),(202,'052',6705,'',0,'052','Isla de Pascua',1),(203,'053',6705,'',0,'053','Los Andes',1),(204,'054',6705,'',0,'054','Petorca',1),(205,'055',6705,'',0,'055','Quillota',1),(206,'056',6705,'',0,'056','San Antonio',1),(207,'057',6705,'',0,'057','San Felipe de Aconcagua',1),(208,'058',6705,'',0,'058','Marga Marga',1),(209,'061',6706,'',0,'061','Cachapoal',1),(210,'062',6706,'',0,'062','Cardenal Caro',1),(211,'063',6706,'',0,'063','Colchagua',1),(212,'071',6707,'',0,'071','Talca',1),(213,'072',6707,'',0,'072','Cauquenes',1),(214,'073',6707,'',0,'073','Curicó',1),(215,'074',6707,'',0,'074','Linares',1),(216,'081',6708,'',0,'081','Concepción',1),(217,'082',6708,'',0,'082','Arauco',1),(218,'083',6708,'',0,'083','Biobío',1),(219,'084',6708,'',0,'084','Ñuble',1),(220,'091',6709,'',0,'091','Cautín',1),(221,'092',6709,'',0,'092','Malleco',1),(222,'101',6710,'',0,'101','Llanquihue',1),(223,'102',6710,'',0,'102','Chiloé',1),(224,'103',6710,'',0,'103','Osorno',1),(225,'104',6710,'',0,'104','Palena',1),(226,'111',6711,'',0,'111','Coihaique',1),(227,'112',6711,'',0,'112','Aisén',1),(228,'113',6711,'',0,'113','Capitán Prat',1),(229,'114',6711,'',0,'114','General Carrera',1),(230,'121',6712,'',0,'121','Magallanes',1),(231,'122',6712,'',0,'122','Antártica Chilena',1),(232,'123',6712,'',0,'123','Tierra del Fuego',1),(233,'124',6712,'',0,'124','Última Esperanza',1),(234,'131',6713,'',0,'131','Santiago',1),(235,'132',6713,'',0,'132','Cordillera',1),(236,'133',6713,'',0,'133','Chacabuco',1),(237,'134',6713,'',0,'134','Maipo',1),(238,'135',6713,'',0,'135','Melipilla',1),(239,'136',6713,'',0,'136','Talagante',1),(240,'141',6714,'',0,'141','Valdivia',1),(241,'142',6714,'',0,'142','Ranco',1),(242,'151',6715,'',0,'151','Arica',1),(243,'152',6715,'',0,'152','Parinacota',1),(244,'ANT',7001,'',0,'ANT','Antioquia',1),(245,'BOL',7001,'',0,'BOL','Bolívar',1),(246,'BOY',7001,'',0,'BOY','Boyacá',1),(247,'CAL',7001,'',0,'CAL','Caldas',1),(248,'CAU',7001,'',0,'CAU','Cauca',1),(249,'CUN',7001,'',0,'CUN','Cundinamarca',1),(250,'HUI',7001,'',0,'HUI','Huila',1),(251,'LAG',7001,'',0,'LAG','La Guajira',1),(252,'MET',7001,'',0,'MET','Meta',1),(253,'NAR',7001,'',0,'NAR','Nariño',1),(254,'NDS',7001,'',0,'NDS','Norte de Santander',1),(255,'SAN',7001,'',0,'SAN','Santander',1),(256,'SUC',7001,'',0,'SUC','Sucre',1),(257,'TOL',7001,'',0,'TOL','Tolima',1),(258,'VAC',7001,'',0,'VAC','Valle del Cauca',1),(259,'RIS',7001,'',0,'RIS','Risalda',1),(260,'ATL',7001,'',0,'ATL','Atlántico',1),(261,'COR',7001,'',0,'COR','Córdoba',1),(262,'SAP',7001,'',0,'SAP','San Andrés, Providencia y Santa Catalina',1),(263,'ARA',7001,'',0,'ARA','Arauca',1),(264,'CAS',7001,'',0,'CAS','Casanare',1),(265,'AMA',7001,'',0,'AMA','Amazonas',1),(266,'CAQ',7001,'',0,'CAQ','Caquetá',1),(267,'CHO',7001,'',0,'CHO','Chocó',1),(268,'GUA',7001,'',0,'GUA','Guainía',1),(269,'GUV',7001,'',0,'GUV','Guaviare',1),(270,'PUT',7001,'',0,'PUT','Putumayo',1),(271,'QUI',7001,'',0,'QUI','Quindío',1),(272,'VAU',7001,'',0,'VAU','Vaupés',1),(273,'BOG',7001,'',0,'BOG','Bogotá',1),(274,'VID',7001,'',0,'VID','Vichada',1),(275,'CES',7001,'',0,'CES','Cesar',1),(276,'MAG',7001,'',0,'MAG','Magdalena',1),(277,'HR-01',7601,'Bjelovar',0,NULL,'Bjelovarsko-bilogorska županija',1),(278,'HR-02',7601,'Karlovac',0,NULL,'Karlovačka županija',1),(279,'HR-03',7601,'Koprivnica',0,NULL,'Koprivničko-križevačka županija',1),(280,'HR-04',7601,'Krapina',0,NULL,'Krapinsko-zagorska županija',1),(281,'HR-05',7601,'Gospić',0,NULL,'Ličko-senjska županija',1),(282,'HR-06',7601,'Čakovec',0,NULL,'Međimurska županija',1),(283,'HR-07',7601,'Rijeka',0,NULL,'Primorsko-goranska županija',1),(284,'HR-08',7601,'Sisak',0,NULL,'Sisačko-moslavačka županija',1),(285,'HR-09',7601,'Varaždin',0,NULL,'Varaždinska županija',1),(286,'HR-10',7601,'Zagreb',0,NULL,'Zagrebačka županija',1),(287,'HR-11',7601,'Zagreb',0,NULL,'Grad Zagreb',1),(288,'HR-12',7602,'Zadar',0,NULL,'Zadarska županija',1),(289,'HR-13',7602,'Šibenik',0,NULL,'Šibensko-kninska županija',1),(290,'HR-14',7602,'Split',0,NULL,'Splitsko-dalmatinska županija',1),(291,'HR-15',7602,'Dubrovnik',0,NULL,'Dubrovačko-neretvanska županija',1),(292,'HR-16',7603,'Slavonski Brod',0,NULL,'Brodsko-posavska županija',1),(293,'HR-17',7603,'Osijek',0,NULL,'Osječko-baranjska županija',1),(294,'HR-18',7603,'Požega',0,NULL,'Požeško-slavonska županija',1),(295,'HR-19',7603,'Virovitica',0,NULL,'Virovitičko-podravska županija',1),(296,'HR-20',7603,'Vukovar',0,NULL,'Vukovarsko-srijemska županija',1),(297,'HR-21',7604,'Pazin',0,NULL,'Istarska županija',1),(298,'971',1,'97105',3,'GUADELOUPE','Guadeloupe',1),(299,'972',2,'97209',3,'MARTINIQUE','Martinique',1),(300,'973',3,'97302',3,'GUYANE','Guyane',1),(301,'974',4,'97411',3,'REUNION','Réunion',1),(302,'976',6,'97601',3,'MAYOTTE','Mayotte',1),(303,'01',84,'01053',5,'AIN','Ain',1),(304,'02',32,'02408',5,'AISNE','Aisne',1),(305,'03',84,'03190',5,'ALLIER','Allier',1),(306,'04',93,'04070',4,'ALPES-DE-HAUTE-PROVENCE','Alpes-de-Haute-Provence',1),(307,'05',93,'05061',4,'HAUTES-ALPES','Hautes-Alpes',1),(308,'06',93,'06088',4,'ALPES-MARITIMES','Alpes-Maritimes',1),(309,'07',84,'07186',5,'ARDECHE','Ardèche',1),(310,'08',44,'08105',4,'ARDENNES','Ardennes',1),(311,'09',76,'09122',5,'ARIEGE','Ariège',1),(312,'10',44,'10387',5,'AUBE','Aube',1),(313,'11',76,'11069',5,'AUDE','Aude',1),(314,'12',76,'12202',5,'AVEYRON','Aveyron',1),(315,'13',93,'13055',4,'BOUCHES-DU-RHONE','Bouches-du-Rhône',1),(316,'14',28,'14118',2,'CALVADOS','Calvados',1),(317,'15',84,'15014',2,'CANTAL','Cantal',1),(318,'16',75,'16015',3,'CHARENTE','Charente',1),(319,'17',75,'17300',3,'CHARENTE-MARITIME','Charente-Maritime',1),(320,'18',24,'18033',2,'CHER','Cher',1),(321,'19',75,'19272',3,'CORREZE','Corrèze',1),(322,'2A',94,'2A004',3,'CORSE-DU-SUD','Corse-du-Sud',1),(323,'2B',94,'2B033',3,'HAUTE-CORSE','Haute-Corse',1),(324,'21',27,'21231',3,'COTE-D OR','Côte-d Or',1),(325,'22',53,'22278',4,'COTES-D ARMOR','Côtes-d Armor',1),(326,'23',75,'23096',3,'CREUSE','Creuse',1),(327,'24',75,'24322',3,'DORDOGNE','Dordogne',1),(328,'25',27,'25056',2,'DOUBS','Doubs',1),(329,'26',84,'26362',3,'DROME','Drôme',1),(330,'27',28,'27229',5,'EURE','Eure',1),(331,'28',24,'28085',1,'EURE-ET-LOIR','Eure-et-Loir',1),(332,'29',53,'29232',2,'FINISTERE','Finistère',1),(333,'30',76,'30189',2,'GARD','Gard',1),(334,'31',76,'31555',3,'HAUTE-GARONNE','Haute-Garonne',1),(335,'32',76,'32013',2,'GERS','Gers',1),(336,'33',75,'33063',3,'GIRONDE','Gironde',1),(337,'34',76,'34172',5,'HERAULT','Hérault',1),(338,'35',53,'35238',1,'ILLE-ET-VILAINE','Ille-et-Vilaine',1),(339,'36',24,'36044',5,'INDRE','Indre',1),(340,'37',24,'37261',1,'INDRE-ET-LOIRE','Indre-et-Loire',1),(341,'38',84,'38185',5,'ISERE','Isère',1),(342,'39',27,'39300',2,'JURA','Jura',1),(343,'40',75,'40192',4,'LANDES','Landes',1),(344,'41',24,'41018',0,'LOIR-ET-CHER','Loir-et-Cher',1),(345,'42',84,'42218',3,'LOIRE','Loire',1),(346,'43',84,'43157',3,'HAUTE-LOIRE','Haute-Loire',1),(347,'44',52,'44109',3,'LOIRE-ATLANTIQUE','Loire-Atlantique',1),(348,'45',24,'45234',2,'LOIRET','Loiret',1),(349,'46',76,'46042',2,'LOT','Lot',1),(350,'47',75,'47001',0,'LOT-ET-GARONNE','Lot-et-Garonne',1),(351,'48',76,'48095',3,'LOZERE','Lozère',1),(352,'49',52,'49007',0,'MAINE-ET-LOIRE','Maine-et-Loire',1),(353,'50',28,'50502',3,'MANCHE','Manche',1),(354,'51',44,'51108',3,'MARNE','Marne',1),(355,'52',44,'52121',3,'HAUTE-MARNE','Haute-Marne',1),(356,'53',52,'53130',3,'MAYENNE','Mayenne',1),(357,'54',44,'54395',0,'MEURTHE-ET-MOSELLE','Meurthe-et-Moselle',1),(358,'55',44,'55029',3,'MEUSE','Meuse',1),(359,'56',53,'56260',2,'MORBIHAN','Morbihan',1),(360,'57',44,'57463',3,'MOSELLE','Moselle',1),(361,'58',27,'58194',3,'NIEVRE','Nièvre',1),(362,'59',32,'59350',2,'NORD','Nord',1),(363,'60',32,'60057',5,'OISE','Oise',1),(364,'61',28,'61001',5,'ORNE','Orne',1),(365,'62',32,'62041',2,'PAS-DE-CALAIS','Pas-de-Calais',1),(366,'63',84,'63113',2,'PUY-DE-DOME','Puy-de-Dôme',1),(367,'64',75,'64445',4,'PYRENEES-ATLANTIQUES','Pyrénées-Atlantiques',1),(368,'65',76,'65440',4,'HAUTES-PYRENEES','Hautes-Pyrénées',1),(369,'66',76,'66136',4,'PYRENEES-ORIENTALES','Pyrénées-Orientales',1),(370,'67',44,'67482',2,'BAS-RHIN','Bas-Rhin',1),(371,'68',44,'68066',2,'HAUT-RHIN','Haut-Rhin',1),(372,'69',84,'69123',2,'RHONE','Rhône',1),(373,'70',27,'70550',3,'HAUTE-SAONE','Haute-Saône',1),(374,'71',27,'71270',0,'SAONE-ET-LOIRE','Saône-et-Loire',1),(375,'72',52,'72181',3,'SARTHE','Sarthe',1),(376,'73',84,'73065',3,'SAVOIE','Savoie',1),(377,'74',84,'74010',3,'HAUTE-SAVOIE','Haute-Savoie',1),(378,'75',11,'75056',0,'PARIS','Paris',1),(379,'76',28,'76540',3,'SEINE-MARITIME','Seine-Maritime',1),(380,'77',11,'77288',0,'SEINE-ET-MARNE','Seine-et-Marne',1),(381,'78',11,'78646',4,'YVELINES','Yvelines',1),(382,'79',75,'79191',4,'DEUX-SEVRES','Deux-Sèvres',1),(383,'80',32,'80021',3,'SOMME','Somme',1),(384,'81',76,'81004',2,'TARN','Tarn',1),(385,'82',76,'82121',0,'TARN-ET-GARONNE','Tarn-et-Garonne',1),(386,'83',93,'83137',2,'VAR','Var',1),(387,'84',93,'84007',0,'VAUCLUSE','Vaucluse',1),(388,'85',52,'85191',3,'VENDEE','Vendée',1),(389,'86',75,'86194',3,'VIENNE','Vienne',1),(390,'87',75,'87085',3,'HAUTE-VIENNE','Haute-Vienne',1),(391,'88',44,'88160',4,'VOSGES','Vosges',1),(392,'89',27,'89024',5,'YONNE','Yonne',1),(393,'90',27,'90010',0,'TERRITOIRE DE BELFORT','Territoire de Belfort',1),(394,'91',11,'91228',5,'ESSONNE','Essonne',1),(395,'92',11,'92050',4,'HAUTS-DE-SEINE','Hauts-de-Seine',1),(396,'93',11,'93008',3,'SEINE-SAINT-DENIS','Seine-Saint-Denis',1),(397,'94',11,'94028',2,'VAL-DE-MARNE','Val-de-Marne',1),(398,'95',11,'95500',2,'VAL-D OISE','Val-d Oise',1),(399,'BW',501,NULL,NULL,'BADEN-WÜRTTEMBERG','Baden-Württemberg',1),(400,'BY',501,NULL,NULL,'BAYERN','Bayern',1),(401,'BE',501,NULL,NULL,'BERLIN','Berlin',1),(402,'BB',501,NULL,NULL,'BRANDENBURG','Brandenburg',1),(403,'HB',501,NULL,NULL,'BREMEN','Bremen',1),(404,'HH',501,NULL,NULL,'HAMBURG','Hamburg',1),(405,'HE',501,NULL,NULL,'HESSEN','Hessen',1),(406,'MV',501,NULL,NULL,'MECKLENBURG-VORPOMMERN','Mecklenburg-Vorpommern',1),(407,'NI',501,NULL,NULL,'NIEDERSACHSEN','Niedersachsen',1),(408,'NW',501,NULL,NULL,'NORDRHEIN-WESTFALEN','Nordrhein-Westfalen',1),(409,'RP',501,NULL,NULL,'RHEINLAND-PFALZ','Rheinland-Pfalz',1),(410,'SL',501,NULL,NULL,'SAARLAND','Saarland',1),(411,'SN',501,NULL,NULL,'SACHSEN','Sachsen',1),(412,'ST',501,NULL,NULL,'SACHSEN-ANHALT','Sachsen-Anhalt',1),(413,'SH',501,NULL,NULL,'SCHLESWIG-HOLSTEIN','Schleswig-Holstein',1),(414,'TH',501,NULL,NULL,'THÜRINGEN','Thüringen',1),(415,'66',10201,'',0,'','Αθήνα',1),(416,'67',10205,'',0,'','Δράμα',1),(417,'01',10205,'',0,'','Έβρος',1),(418,'02',10205,'',0,'','Θάσος',1),(419,'03',10205,'',0,'','Καβάλα',1),(420,'04',10205,'',0,'','Ξάνθη',1),(421,'05',10205,'',0,'','Ροδόπη',1),(422,'06',10203,'',0,'','Ημαθία',1),(423,'07',10203,'',0,'','Θεσσαλονίκη',1),(424,'08',10203,'',0,'','Κιλκίς',1),(425,'09',10203,'',0,'','Πέλλα',1),(426,'10',10203,'',0,'','Πιερία',1),(427,'11',10203,'',0,'','Σέρρες',1),(428,'12',10203,'',0,'','Χαλκιδική',1),(429,'13',10206,'',0,'','Άρτα',1),(430,'14',10206,'',0,'','Θεσπρωτία',1),(431,'15',10206,'',0,'','Ιωάννινα',1),(432,'16',10206,'',0,'','Πρέβεζα',1),(433,'17',10213,'',0,'','Γρεβενά',1),(434,'18',10213,'',0,'','Καστοριά',1),(435,'19',10213,'',0,'','Κοζάνη',1),(436,'20',10213,'',0,'','Φλώρινα',1),(437,'21',10212,'',0,'','Καρδίτσα',1),(438,'22',10212,'',0,'','Λάρισα',1),(439,'23',10212,'',0,'','Μαγνησία',1),(440,'24',10212,'',0,'','Τρίκαλα',1),(441,'25',10212,'',0,'','Σποράδες',1),(442,'26',10212,'',0,'','Βοιωτία',1),(443,'27',10202,'',0,'','Εύβοια',1),(444,'28',10202,'',0,'','Ευρυτανία',1),(445,'29',10202,'',0,'','Φθιώτιδα',1),(446,'30',10202,'',0,'','Φωκίδα',1),(447,'31',10209,'',0,'','Αργολίδα',1),(448,'32',10209,'',0,'','Αρκαδία',1),(449,'33',10209,'',0,'','Κορινθία',1),(450,'34',10209,'',0,'','Λακωνία',1),(451,'35',10209,'',0,'','Μεσσηνία',1),(452,'36',10211,'',0,'','Αιτωλοακαρνανία',1),(453,'37',10211,'',0,'','Αχαΐα',1),(454,'38',10211,'',0,'','Ηλεία',1),(455,'39',10207,'',0,'','Ζάκυνθος',1),(456,'40',10207,'',0,'','Κέρκυρα',1),(457,'41',10207,'',0,'','Κεφαλληνία',1),(458,'42',10207,'',0,'','Ιθάκη',1),(459,'43',10207,'',0,'','Λευκάδα',1),(460,'44',10208,'',0,'','Ικαρία',1),(461,'45',10208,'',0,'','Λέσβος',1),(462,'46',10208,'',0,'','Λήμνος',1),(463,'47',10208,'',0,'','Σάμος',1),(464,'48',10208,'',0,'','Χίος',1),(465,'49',10210,'',0,'','Άνδρος',1),(466,'50',10210,'',0,'','Θήρα',1),(467,'51',10210,'',0,'','Κάλυμνος',1),(468,'52',10210,'',0,'','Κάρπαθος',1),(469,'53',10210,'',0,'','Κέα-Κύθνος',1),(470,'54',10210,'',0,'','Κω',1),(471,'55',10210,'',0,'','Μήλος',1),(472,'56',10210,'',0,'','Μύκονος',1),(473,'57',10210,'',0,'','Νάξος',1),(474,'58',10210,'',0,'','Πάρος',1),(475,'59',10210,'',0,'','Ρόδος',1),(476,'60',10210,'',0,'','Σύρος',1),(477,'61',10210,'',0,'','Τήνος',1),(478,'62',10204,'',0,'','Ηράκλειο',1),(479,'63',10204,'',0,'','Λασίθι',1),(480,'64',10204,'',0,'','Ρέθυμνο',1),(481,'65',10204,'',0,'','Χανιά',1),(482,'AT',11401,'',0,'AT','Atlántida',1),(483,'CH',11401,'',0,'CH','Choluteca',1),(484,'CL',11401,'',0,'CL','Colón',1),(485,'CM',11401,'',0,'CM','Comayagua',1),(486,'CO',11401,'',0,'CO','Copán',1),(487,'CR',11401,'',0,'CR','Cortés',1),(488,'EP',11401,'',0,'EP','El Paraíso',1),(489,'FM',11401,'',0,'FM','Francisco Morazán',1),(490,'GD',11401,'',0,'GD','Gracias a Dios',1),(491,'IN',11401,'',0,'IN','Intibucá',1),(492,'IB',11401,'',0,'IB','Islas de la Bahía',1),(493,'LP',11401,'',0,'LP','La Paz',1),(494,'LM',11401,'',0,'LM','Lempira',1),(495,'OC',11401,'',0,'OC','Ocotepeque',1),(496,'OL',11401,'',0,'OL','Olancho',1),(497,'SB',11401,'',0,'SB','Santa Bárbara',1),(498,'VL',11401,'',0,'VL','Valle',1),(499,'YO',11401,'',0,'YO','Yoro',1),(500,'DC',11401,'',0,'DC','Distrito Central',1),(501,'HU-BU',180100,'HU101',NULL,NULL,'Budapest',1),(502,'HU-PE',180100,'HU102',NULL,NULL,'Pest',1),(503,'HU-FE',182100,'HU211',NULL,NULL,'Fejér',1),(504,'HU-KE',182100,'HU212',NULL,NULL,'Komárom-Esztergom',1),(505,'HU-VE',182100,'HU213',NULL,NULL,'Veszprém',1),(506,'HU-GS',182200,'HU221',NULL,NULL,'Győr-Moson-Sopron',1),(507,'HU-VA',182200,'HU222',NULL,NULL,'Vas',1),(508,'HU-ZA',182200,'HU223',NULL,NULL,'Zala',1),(509,'HU-BA',182300,'HU231',NULL,NULL,'Baranya',1),(510,'HU-SO',182300,'HU232',NULL,NULL,'Somogy',1),(511,'HU-TO',182300,'HU233',NULL,NULL,'Tolna',1),(512,'HU-BZ',183100,'HU311',NULL,NULL,'Borsod-Abaúj-Zemplén',1),(513,'HU-HE',183100,'HU312',NULL,NULL,'Heves',1),(514,'HU-NO',183100,'HU313',NULL,NULL,'Nógrád',1),(515,'HU-HB',183200,'HU321',NULL,NULL,'Hajdú-Bihar',1),(516,'HU-JN',183200,'HU322',NULL,NULL,'Jász-Nagykun-Szolnok',1),(517,'HU-SZ',183200,'HU323',NULL,NULL,'Szabolcs-Szatmár-Bereg',1),(518,'HU-BK',183300,'HU331',NULL,NULL,'Bács-Kiskun',1),(519,'HU-BE',183300,'HU332',NULL,NULL,'Békés',1),(520,'HU-CS',183300,'HU333',NULL,NULL,'Csongrád',1),(521,'AG',315,NULL,NULL,NULL,'AGRIGENTO',1),(522,'AL',312,NULL,NULL,NULL,'ALESSANDRIA',1),(523,'AN',310,NULL,NULL,NULL,'ANCONA',1),(524,'AO',319,NULL,NULL,NULL,'AOSTA',1),(525,'AR',316,NULL,NULL,NULL,'AREZZO',1),(526,'AP',310,NULL,NULL,NULL,'ASCOLI PICENO',1),(527,'AT',312,NULL,NULL,NULL,'ASTI',1),(528,'AV',304,NULL,NULL,NULL,'AVELLINO',1),(529,'BA',313,NULL,NULL,NULL,'BARI',1),(530,'BT',313,NULL,NULL,NULL,'BARLETTA-ANDRIA-TRANI',1),(531,'BL',320,NULL,NULL,NULL,'BELLUNO',1),(532,'BN',304,NULL,NULL,NULL,'BENEVENTO',1),(533,'BG',309,NULL,NULL,NULL,'BERGAMO',1),(534,'BI',312,NULL,NULL,NULL,'BIELLA',1),(535,'BO',305,NULL,NULL,NULL,'BOLOGNA',1),(536,'BZ',317,NULL,NULL,NULL,'BOLZANO',1),(537,'BS',309,NULL,NULL,NULL,'BRESCIA',1),(538,'BR',313,NULL,NULL,NULL,'BRINDISI',1),(539,'CA',314,NULL,NULL,NULL,'CAGLIARI',1),(540,'CL',315,NULL,NULL,NULL,'CALTANISSETTA',1),(541,'CB',311,NULL,NULL,NULL,'CAMPOBASSO',1),(542,'CI',314,NULL,NULL,NULL,'CARBONIA-IGLESIAS',1),(543,'CE',304,NULL,NULL,NULL,'CASERTA',1),(544,'CT',315,NULL,NULL,NULL,'CATANIA',1),(545,'CZ',303,NULL,NULL,NULL,'CATANZARO',1),(546,'CH',301,NULL,NULL,NULL,'CHIETI',1),(547,'CO',309,NULL,NULL,NULL,'COMO',1),(548,'CS',303,NULL,NULL,NULL,'COSENZA',1),(549,'CR',309,NULL,NULL,NULL,'CREMONA',1),(550,'KR',303,NULL,NULL,NULL,'CROTONE',1),(551,'CN',312,NULL,NULL,NULL,'CUNEO',1),(552,'EN',315,NULL,NULL,NULL,'ENNA',1),(553,'FM',310,NULL,NULL,NULL,'FERMO',1),(554,'FE',305,NULL,NULL,NULL,'FERRARA',1),(555,'FI',316,NULL,NULL,NULL,'FIRENZE',1),(556,'FG',313,NULL,NULL,NULL,'FOGGIA',1),(557,'FC',305,NULL,NULL,NULL,'FORLI-CESENA',1),(558,'FR',307,NULL,NULL,NULL,'FROSINONE',1),(559,'GE',308,NULL,NULL,NULL,'GENOVA',1),(560,'GO',306,NULL,NULL,NULL,'GORIZIA',1),(561,'GR',316,NULL,NULL,NULL,'GROSSETO',1),(562,'IM',308,NULL,NULL,NULL,'IMPERIA',1),(563,'IS',311,NULL,NULL,NULL,'ISERNIA',1),(564,'SP',308,NULL,NULL,NULL,'LA SPEZIA',1),(565,'AQ',301,NULL,NULL,NULL,'L AQUILA',1),(566,'LT',307,NULL,NULL,NULL,'LATINA',1),(567,'LE',313,NULL,NULL,NULL,'LECCE',1),(568,'LC',309,NULL,NULL,NULL,'LECCO',1),(569,'LI',316,NULL,NULL,NULL,'LIVORNO',1),(570,'LO',309,NULL,NULL,NULL,'LODI',1),(571,'LU',316,NULL,NULL,NULL,'LUCCA',1),(572,'MC',310,NULL,NULL,NULL,'MACERATA',1),(573,'MN',309,NULL,NULL,NULL,'MANTOVA',1),(574,'MS',316,NULL,NULL,NULL,'MASSA-CARRARA',1),(575,'MT',302,NULL,NULL,NULL,'MATERA',1),(576,'VS',314,NULL,NULL,NULL,'MEDIO CAMPIDANO',1),(577,'ME',315,NULL,NULL,NULL,'MESSINA',1),(578,'MI',309,NULL,NULL,NULL,'MILANO',1),(579,'MB',309,NULL,NULL,NULL,'MONZA e BRIANZA',1),(580,'MO',305,NULL,NULL,NULL,'MODENA',1),(581,'NA',304,NULL,NULL,NULL,'NAPOLI',1),(582,'NO',312,NULL,NULL,NULL,'NOVARA',1),(583,'NU',314,NULL,NULL,NULL,'NUORO',1),(584,'OG',314,NULL,NULL,NULL,'OGLIASTRA',1),(585,'OT',314,NULL,NULL,NULL,'OLBIA-TEMPIO',1),(586,'OR',314,NULL,NULL,NULL,'ORISTANO',1),(587,'PD',320,NULL,NULL,NULL,'PADOVA',1),(588,'PA',315,NULL,NULL,NULL,'PALERMO',1),(589,'PR',305,NULL,NULL,NULL,'PARMA',1),(590,'PV',309,NULL,NULL,NULL,'PAVIA',1),(591,'PG',318,NULL,NULL,NULL,'PERUGIA',1),(592,'PU',310,NULL,NULL,NULL,'PESARO e URBINO',1),(593,'PE',301,NULL,NULL,NULL,'PESCARA',1),(594,'PC',305,NULL,NULL,NULL,'PIACENZA',1),(595,'PI',316,NULL,NULL,NULL,'PISA',1),(596,'PT',316,NULL,NULL,NULL,'PISTOIA',1),(597,'PN',306,NULL,NULL,NULL,'PORDENONE',1),(598,'PZ',302,NULL,NULL,NULL,'POTENZA',1),(599,'PO',316,NULL,NULL,NULL,'PRATO',1),(600,'RG',315,NULL,NULL,NULL,'RAGUSA',1),(601,'RA',305,NULL,NULL,NULL,'RAVENNA',1),(602,'RC',303,NULL,NULL,NULL,'REGGIO CALABRIA',1),(603,'RE',305,NULL,NULL,NULL,'REGGIO NELL EMILIA',1),(604,'RI',307,NULL,NULL,NULL,'RIETI',1),(605,'RN',305,NULL,NULL,NULL,'RIMINI',1),(606,'RM',307,NULL,NULL,NULL,'ROMA',1),(607,'RO',320,NULL,NULL,NULL,'ROVIGO',1),(608,'SA',304,NULL,NULL,NULL,'SALERNO',1),(609,'SS',314,NULL,NULL,NULL,'SASSARI',1),(610,'SV',308,NULL,NULL,NULL,'SAVONA',1),(611,'SI',316,NULL,NULL,NULL,'SIENA',1),(612,'SR',315,NULL,NULL,NULL,'SIRACUSA',1),(613,'SO',309,NULL,NULL,NULL,'SONDRIO',1),(614,'TA',313,NULL,NULL,NULL,'TARANTO',1),(615,'TE',301,NULL,NULL,NULL,'TERAMO',1),(616,'TR',318,NULL,NULL,NULL,'TERNI',1),(617,'TO',312,NULL,NULL,NULL,'TORINO',1),(618,'TP',315,NULL,NULL,NULL,'TRAPANI',1),(619,'TN',317,NULL,NULL,NULL,'TRENTO',1),(620,'TV',320,NULL,NULL,NULL,'TREVISO',1),(621,'TS',306,NULL,NULL,NULL,'TRIESTE',1),(622,'UD',306,NULL,NULL,NULL,'UDINE',1),(623,'VA',309,NULL,NULL,NULL,'VARESE',1),(624,'VE',320,NULL,NULL,NULL,'VENEZIA',1),(625,'VB',312,NULL,NULL,NULL,'VERBANO-CUSIO-OSSOLA',1),(626,'VC',312,NULL,NULL,NULL,'VERCELLI',1),(627,'VR',320,NULL,NULL,NULL,'VERONA',1),(628,'VV',303,NULL,NULL,NULL,'VIBO VALENTIA',1),(629,'VI',320,NULL,NULL,NULL,'VICENZA',1),(630,'VT',307,NULL,NULL,NULL,'VITERBO',1),(631,'01',12301,'',0,'北海','北海道',1),(632,'02',12301,'',0,'青森','青森県',1),(633,'03',12301,'',0,'岩手','岩手県',1),(634,'04',12301,'',0,'宮城','宮城県',1),(635,'05',12301,'',0,'秋田','秋田県',1),(636,'06',12301,'',0,'山形','山形県',1),(637,'07',12301,'',0,'福島','福島県',1),(638,'08',12301,'',0,'茨城','茨城県',1),(639,'09',12301,'',0,'栃木','栃木県',1),(640,'10',12301,'',0,'群馬','群馬県',1),(641,'11',12301,'',0,'埼玉','埼玉県',1),(642,'12',12301,'',0,'千葉','千葉県',1),(643,'13',12301,'',0,'東京','東京都',1),(644,'14',12301,'',0,'神奈川','神奈川県',1),(645,'15',12301,'',0,'新潟','新潟県',1),(646,'16',12301,'',0,'富山','富山県',1),(647,'17',12301,'',0,'石川','石川県',1),(648,'18',12301,'',0,'福井','福井県',1),(649,'19',12301,'',0,'山梨','山梨県',1),(650,'20',12301,'',0,'長野','長野県',1),(651,'21',12301,'',0,'岐阜','岐阜県',1),(652,'22',12301,'',0,'静岡','静岡県',1),(653,'23',12301,'',0,'愛知','愛知県',1),(654,'24',12301,'',0,'三重','三重県',1),(655,'25',12301,'',0,'滋賀','滋賀県',1),(656,'26',12301,'',0,'京都','京都府',1),(657,'27',12301,'',0,'大阪','大阪府',1),(658,'28',12301,'',0,'兵庫','兵庫県',1),(659,'29',12301,'',0,'奈良','奈良県',1),(660,'30',12301,'',0,'和歌山','和歌山県',1),(661,'31',12301,'',0,'鳥取','鳥取県',1),(662,'32',12301,'',0,'島根','島根県',1),(663,'33',12301,'',0,'岡山','岡山県',1),(664,'34',12301,'',0,'広島','広島県',1),(665,'35',12301,'',0,'山口','山口県',1),(666,'36',12301,'',0,'徳島','徳島県',1),(667,'37',12301,'',0,'香川','香川県',1),(668,'38',12301,'',0,'愛媛','愛媛県',1),(669,'39',12301,'',0,'高知','高知県',1),(670,'40',12301,'',0,'福岡','福岡県',1),(671,'41',12301,'',0,'佐賀','佐賀県',1),(672,'42',12301,'',0,'長崎','長崎県',1),(673,'43',12301,'',0,'熊本','熊本県',1),(674,'44',12301,'',0,'大分','大分県',1),(675,'45',12301,'',0,'宮崎','宮崎県',1),(676,'46',12301,'',0,'鹿児島','鹿児島県',1),(677,'47',12301,'',0,'沖縄','沖縄県',1),(678,'LU0001',14001,'',0,'','Clervaux',1),(679,'LU0002',14001,'',0,'','Diekirch',1),(680,'LU0003',14001,'',0,'','Redange',1),(681,'LU0004',14001,'',0,'','Vianden',1),(682,'LU0005',14001,'',0,'','Wiltz',1),(683,'LU0006',14002,'',0,'','Echternach',1),(684,'LU0007',14002,'',0,'','Grevenmacher',1),(685,'LU0008',14002,'',0,'','Remich',1),(686,'LU0009',14003,'',0,'','Capellen',1),(687,'LU0010',14003,'',0,'','Esch-sur-Alzette',1),(688,'LU0011',14003,'',0,'','Luxembourg',1),(689,'LU0012',14003,'',0,'','Mersch',1),(690,'MA',1209,'',0,'','Province de Benslimane',1),(691,'MA1',1209,'',0,'','Province de Berrechid',1),(692,'MA2',1209,'',0,'','Province de Khouribga',1),(693,'MA3',1209,'',0,'','Province de Settat',1),(694,'MA4',1210,'',0,'','Province d\'El Jadida',1),(695,'MA5',1210,'',0,'','Province de Safi',1),(696,'MA6',1210,'',0,'','Province de Sidi Bennour',1),(697,'MA7',1210,'',0,'','Province de Youssoufia',1),(698,'MA6B',1205,'',0,'','Préfecture de Fès',1),(699,'MA7B',1205,'',0,'','Province de Boulemane',1),(700,'MA8',1205,'',0,'','Province de Moulay Yacoub',1),(701,'MA9',1205,'',0,'','Province de Sefrou',1),(702,'MA8A',1202,'',0,'','Province de Kénitra',1),(703,'MA9A',1202,'',0,'','Province de Sidi Kacem',1),(704,'MA10',1202,'',0,'','Province de Sidi Slimane',1),(705,'MA11',1208,'',0,'','Préfecture de Casablanca',1),(706,'MA12',1208,'',0,'','Préfecture de Mohammédia',1),(707,'MA13',1208,'',0,'','Province de Médiouna',1),(708,'MA14',1208,'',0,'','Province de Nouaceur',1),(709,'MA15',1214,'',0,'','Province d\'Assa-Zag',1),(710,'MA16',1214,'',0,'','Province d\'Es-Semara',1),(711,'MA17A',1214,'',0,'','Province de Guelmim',1),(712,'MA18',1214,'',0,'','Province de Tata',1),(713,'MA19',1214,'',0,'','Province de Tan-Tan',1),(714,'MA15',1215,'',0,'','Province de Boujdour',1),(715,'MA16',1215,'',0,'','Province de Lâayoune',1),(716,'MA17',1215,'',0,'','Province de Tarfaya',1),(717,'MA18',1211,'',0,'','Préfecture de Marrakech',1),(718,'MA19',1211,'',0,'','Province d\'Al Haouz',1),(719,'MA20',1211,'',0,'','Province de Chichaoua',1),(720,'MA21',1211,'',0,'','Province d\'El Kelâa des Sraghna',1),(721,'MA22',1211,'',0,'','Province d\'Essaouira',1),(722,'MA23',1211,'',0,'','Province de Rehamna',1),(723,'MA24',1206,'',0,'','Préfecture de Meknès',1),(724,'MA25',1206,'',0,'','Province d’El Hajeb',1),(725,'MA26',1206,'',0,'','Province d\'Errachidia',1),(726,'MA27',1206,'',0,'','Province d’Ifrane',1),(727,'MA28',1206,'',0,'','Province de Khénifra',1),(728,'MA29',1206,'',0,'','Province de Midelt',1),(729,'MA30',1204,'',0,'','Préfecture d\'Oujda-Angad',1),(730,'MA31',1204,'',0,'','Province de Berkane',1),(731,'MA32',1204,'',0,'','Province de Driouch',1),(732,'MA33',1204,'',0,'','Province de Figuig',1),(733,'MA34',1204,'',0,'','Province de Jerada',1),(734,'MA35',1204,'',0,'','Province de Nador',1),(735,'MA36',1204,'',0,'','Province de Taourirt',1),(736,'MA37',1216,'',0,'','Province d\'Aousserd',1),(737,'MA38',1216,'',0,'','Province d\'Oued Ed-Dahab',1),(738,'MA39',1207,'',0,'','Préfecture de Rabat',1),(739,'MA40',1207,'',0,'','Préfecture de Skhirat-Témara',1),(740,'MA41',1207,'',0,'','Préfecture de Salé',1),(741,'MA42',1207,'',0,'','Province de Khémisset',1),(742,'MA43',1213,'',0,'','Préfecture d\'Agadir Ida-Outanane',1),(743,'MA44',1213,'',0,'','Préfecture d\'Inezgane-Aït Melloul',1),(744,'MA45',1213,'',0,'','Province de Chtouka-Aït Baha',1),(745,'MA46',1213,'',0,'','Province d\'Ouarzazate',1),(746,'MA47',1213,'',0,'','Province de Sidi Ifni',1),(747,'MA48',1213,'',0,'','Province de Taroudant',1),(748,'MA49',1213,'',0,'','Province de Tinghir',1),(749,'MA50',1213,'',0,'','Province de Tiznit',1),(750,'MA51',1213,'',0,'','Province de Zagora',1),(751,'MA52',1212,'',0,'','Province d\'Azilal',1),(752,'MA53',1212,'',0,'','Province de Beni Mellal',1),(753,'MA54',1212,'',0,'','Province de Fquih Ben Salah',1),(754,'MA55',1201,'',0,'','Préfecture de M\'diq-Fnideq',1),(755,'MA56',1201,'',0,'','Préfecture de Tanger-Asilah',1),(756,'MA57',1201,'',0,'','Province de Chefchaouen',1),(757,'MA58',1201,'',0,'','Province de Fahs-Anjra',1),(758,'MA59',1201,'',0,'','Province de Larache',1),(759,'MA60',1201,'',0,'','Province d\'Ouezzane',1),(760,'MA61',1201,'',0,'','Province de Tétouan',1),(761,'MA62',1203,'',0,'','Province de Guercif',1),(762,'MA63',1203,'',0,'','Province d\'Al Hoceïma',1),(763,'MA64',1203,'',0,'','Province de Taounate',1),(764,'MA65',1203,'',0,'','Province de Taza',1),(765,'MA6A',1205,'',0,'','Préfecture de Fès',1),(766,'MA7A',1205,'',0,'','Province de Boulemane',1),(767,'MA15A',1214,'',0,'','Province d\'Assa-Zag',1),(768,'MA16A',1214,'',0,'','Province d\'Es-Semara',1),(769,'MA18A',1211,'',0,'','Préfecture de Marrakech',1),(770,'MA19A',1214,'',0,'','Province de Tan-Tan',1),(771,'MA19B',1214,'',0,'','Province de Tan-Tan',1),(772,'GR',1701,NULL,NULL,NULL,'Groningen',1),(773,'FR',1701,NULL,NULL,NULL,'Friesland',1),(774,'DR',1701,NULL,NULL,NULL,'Drenthe',1),(775,'OV',1701,NULL,NULL,NULL,'Overijssel',1),(776,'GD',1701,NULL,NULL,NULL,'Gelderland',1),(777,'FL',1701,NULL,NULL,NULL,'Flevoland',1),(778,'UT',1701,NULL,NULL,NULL,'Utrecht',1),(779,'NH',1701,NULL,NULL,NULL,'Noord-Holland',1),(780,'ZH',1701,NULL,NULL,NULL,'Zuid-Holland',1),(781,'ZL',1701,NULL,NULL,NULL,'Zeeland',1),(782,'NB',1701,NULL,NULL,NULL,'Noord-Brabant',1),(783,'LB',1701,NULL,NULL,NULL,'Limburg',1),(784,'PA-1',17801,'',0,'','Bocas del Toro',1),(785,'PA-2',17801,'',0,'','Coclé',1),(786,'PA-3',17801,'',0,'','Colón',1),(787,'PA-4',17801,'',0,'','Chiriquí',1),(788,'PA-5',17801,'',0,'','Darién',1),(789,'PA-6',17801,'',0,'','Herrera',1),(790,'PA-7',17801,'',0,'','Los Santos',1),(791,'PA-8',17801,'',0,'','Panamá',1),(792,'PA-9',17801,'',0,'','Veraguas',1),(793,'PA-13',17801,'',0,'','Panamá Oeste',1),(794,'0101',18101,'',0,'','Chachapoyas',1),(795,'0102',18101,'',0,'','Bagua',1),(796,'0103',18101,'',0,'','Bongará',1),(797,'0104',18101,'',0,'','Condorcanqui',1),(798,'0105',18101,'',0,'','Luya',1),(799,'0106',18101,'',0,'','Rodríguez de Mendoza',1),(800,'0107',18101,'',0,'','Utcubamba',1),(801,'0201',18102,'',0,'','Huaraz',1),(802,'0202',18102,'',0,'','Aija',1),(803,'0203',18102,'',0,'','Antonio Raymondi',1),(804,'0204',18102,'',0,'','Asunción',1),(805,'0205',18102,'',0,'','Bolognesi',1),(806,'0206',18102,'',0,'','Carhuaz',1),(807,'0207',18102,'',0,'','Carlos Fermín Fitzcarrald',1),(808,'0208',18102,'',0,'','Casma',1),(809,'0209',18102,'',0,'','Corongo',1),(810,'0210',18102,'',0,'','Huari',1),(811,'0211',18102,'',0,'','Huarmey',1),(812,'0212',18102,'',0,'','Huaylas',1),(813,'0213',18102,'',0,'','Mariscal Luzuriaga',1),(814,'0214',18102,'',0,'','Ocros',1),(815,'0215',18102,'',0,'','Pallasca',1),(816,'0216',18102,'',0,'','Pomabamba',1),(817,'0217',18102,'',0,'','Recuay',1),(818,'0218',18102,'',0,'','Papá',1),(819,'0219',18102,'',0,'','Sihuas',1),(820,'0220',18102,'',0,'','Yungay',1),(821,'0301',18103,'',0,'','Abancay',1),(822,'0302',18103,'',0,'','Andahuaylas',1),(823,'0303',18103,'',0,'','Antabamba',1),(824,'0304',18103,'',0,'','Aymaraes',1),(825,'0305',18103,'',0,'','Cotabambas',1),(826,'0306',18103,'',0,'','Chincheros',1),(827,'0307',18103,'',0,'','Grau',1),(828,'0401',18104,'',0,'','Arequipa',1),(829,'0402',18104,'',0,'','Camaná',1),(830,'0403',18104,'',0,'','Caravelí',1),(831,'0404',18104,'',0,'','Castilla',1),(832,'0405',18104,'',0,'','Caylloma',1),(833,'0406',18104,'',0,'','Condesuyos',1),(834,'0407',18104,'',0,'','Islay',1),(835,'0408',18104,'',0,'','La Unión',1),(836,'0501',18105,'',0,'','Huamanga',1),(837,'0502',18105,'',0,'','Cangallo',1),(838,'0503',18105,'',0,'','Huanca Sancos',1),(839,'0504',18105,'',0,'','Huanta',1),(840,'0505',18105,'',0,'','La Mar',1),(841,'0506',18105,'',0,'','Lucanas',1),(842,'0507',18105,'',0,'','Parinacochas',1),(843,'0508',18105,'',0,'','Páucar del Sara Sara',1),(844,'0509',18105,'',0,'','Sucre',1),(845,'0510',18105,'',0,'','Víctor Fajardo',1),(846,'0511',18105,'',0,'','Vilcas Huamán',1),(847,'0601',18106,'',0,'','Cajamarca',1),(848,'0602',18106,'',0,'','Cajabamba',1),(849,'0603',18106,'',0,'','Celendín',1),(850,'0604',18106,'',0,'','Chota',1),(851,'0605',18106,'',0,'','Contumazá',1),(852,'0606',18106,'',0,'','Cutervo',1),(853,'0607',18106,'',0,'','Hualgayoc',1),(854,'0608',18106,'',0,'','Jaén',1),(855,'0609',18106,'',0,'','San Ignacio',1),(856,'0610',18106,'',0,'','San Marcos',1),(857,'0611',18106,'',0,'','San Miguel',1),(858,'0612',18106,'',0,'','San Pablo',1),(859,'0613',18106,'',0,'','Santa Cruz',1),(860,'0701',18107,'',0,'','Callao',1),(861,'0801',18108,'',0,'','Cusco',1),(862,'0802',18108,'',0,'','Acomayo',1),(863,'0803',18108,'',0,'','Anta',1),(864,'0804',18108,'',0,'','Calca',1),(865,'0805',18108,'',0,'','Canas',1),(866,'0806',18108,'',0,'','Canchis',1),(867,'0807',18108,'',0,'','Chumbivilcas',1),(868,'0808',18108,'',0,'','Espinar',1),(869,'0809',18108,'',0,'','La Convención',1),(870,'0810',18108,'',0,'','Paruro',1),(871,'0811',18108,'',0,'','Paucartambo',1),(872,'0812',18108,'',0,'','Quispicanchi',1),(873,'0813',18108,'',0,'','Urubamba',1),(874,'0901',18109,'',0,'','Huancavelica',1),(875,'0902',18109,'',0,'','Acobamba',1),(876,'0903',18109,'',0,'','Angaraes',1),(877,'0904',18109,'',0,'','Castrovirreyna',1),(878,'0905',18109,'',0,'','Churcampa',1),(879,'0906',18109,'',0,'','Huaytará',1),(880,'0907',18109,'',0,'','Tayacaja',1),(881,'1001',18110,'',0,'','Huánuco',1),(882,'1002',18110,'',0,'','Ambón',1),(883,'1003',18110,'',0,'','Dos de Mayo',1),(884,'1004',18110,'',0,'','Huacaybamba',1),(885,'1005',18110,'',0,'','Huamalíes',1),(886,'1006',18110,'',0,'','Leoncio Prado',1),(887,'1007',18110,'',0,'','Marañón',1),(888,'1008',18110,'',0,'','Pachitea',1),(889,'1009',18110,'',0,'','Puerto Inca',1),(890,'1010',18110,'',0,'','Lauricocha',1),(891,'1011',18110,'',0,'','Yarowilca',1),(892,'1101',18111,'',0,'','Ica',1),(893,'1102',18111,'',0,'','Chincha',1),(894,'1103',18111,'',0,'','Nazca',1),(895,'1104',18111,'',0,'','Palpa',1),(896,'1105',18111,'',0,'','Pisco',1),(897,'1201',18112,'',0,'','Huancayo',1),(898,'1202',18112,'',0,'','Concepción',1),(899,'1203',18112,'',0,'','Chanchamayo',1),(900,'1204',18112,'',0,'','Jauja',1),(901,'1205',18112,'',0,'','Junín',1),(902,'1206',18112,'',0,'','Satipo',1),(903,'1207',18112,'',0,'','Tarma',1),(904,'1208',18112,'',0,'','Yauli',1),(905,'1209',18112,'',0,'','Chupaca',1),(906,'1301',18113,'',0,'','Trujillo',1),(907,'1302',18113,'',0,'','Ascope',1),(908,'1303',18113,'',0,'','Bolívar',1),(909,'1304',18113,'',0,'','Chepén',1),(910,'1305',18113,'',0,'','Julcán',1),(911,'1306',18113,'',0,'','Otuzco',1),(912,'1307',18113,'',0,'','Pacasmayo',1),(913,'1308',18113,'',0,'','Pataz',1),(914,'1309',18113,'',0,'','Sánchez Carrión',1),(915,'1310',18113,'',0,'','Santiago de Chuco',1),(916,'1311',18113,'',0,'','Gran Chimú',1),(917,'1312',18113,'',0,'','Virú',1),(918,'1401',18114,'',0,'','Chiclayo',1),(919,'1402',18114,'',0,'','Ferreñafe',1),(920,'1403',18114,'',0,'','Lambayeque',1),(921,'1501',18115,'',0,'','Lima',1),(922,'1502',18116,'',0,'','Huaura',1),(923,'1503',18116,'',0,'','Barranca',1),(924,'1504',18116,'',0,'','Cajatambo',1),(925,'1505',18116,'',0,'','Canta',1),(926,'1506',18116,'',0,'','Cañete',1),(927,'1507',18116,'',0,'','Huaral',1),(928,'1508',18116,'',0,'','Huarochirí',1),(929,'1509',18116,'',0,'','Oyón',1),(930,'1510',18116,'',0,'','Yauyos',1),(931,'1601',18117,'',0,'','Maynas',1),(932,'1602',18117,'',0,'','Alto Amazonas',1),(933,'1603',18117,'',0,'','Loreto',1),(934,'1604',18117,'',0,'','Mariscal Ramón Castilla',1),(935,'1605',18117,'',0,'','Requena',1),(936,'1606',18117,'',0,'','Ucayali',1),(937,'1607',18117,'',0,'','Datem del Marañón',1),(938,'1701',18118,'',0,'','Tambopata',1),(939,'1702',18118,'',0,'','Manú',1),(940,'1703',18118,'',0,'','Tahuamanu',1),(941,'1801',18119,'',0,'','Mariscal Nieto',1),(942,'1802',18119,'',0,'','General Sánchez Cerro',1),(943,'1803',18119,'',0,'','Ilo',1),(944,'1901',18120,'',0,'','Pasco',1),(945,'1902',18120,'',0,'','Daniel Alcides Carrión',1),(946,'1903',18120,'',0,'','Oxapampa',1),(947,'2001',18121,'',0,'','Piura',1),(948,'2002',18121,'',0,'','Ayabaca',1),(949,'2003',18121,'',0,'','Huancabamba',1),(950,'2004',18121,'',0,'','Morropón',1),(951,'2005',18121,'',0,'','Paita',1),(952,'2006',18121,'',0,'','Sullana',1),(953,'2007',18121,'',0,'','Talara',1),(954,'2008',18121,'',0,'','Sechura',1),(955,'2101',18122,'',0,'','Puno',1),(956,'2102',18122,'',0,'','Azángaro',1),(957,'2103',18122,'',0,'','Carabaya',1),(958,'2104',18122,'',0,'','Chucuito',1),(959,'2105',18122,'',0,'','El Collao',1),(960,'2106',18122,'',0,'','Huancané',1),(961,'2107',18122,'',0,'','Lampa',1),(962,'2108',18122,'',0,'','Melgar',1),(963,'2109',18122,'',0,'','Moho',1),(964,'2110',18122,'',0,'','San Antonio de Putina',1),(965,'2111',18122,'',0,'','San Román',1),(966,'2112',18122,'',0,'','Sandia',1),(967,'2113',18122,'',0,'','Yunguyo',1),(968,'2201',18123,'',0,'','Moyobamba',1),(969,'2202',18123,'',0,'','Bellavista',1),(970,'2203',18123,'',0,'','El Dorado',1),(971,'2204',18123,'',0,'','Huallaga',1),(972,'2205',18123,'',0,'','Lamas',1),(973,'2206',18123,'',0,'','Mariscal Cáceres',1),(974,'2207',18123,'',0,'','Picota',1),(975,'2208',18123,'',0,'','La Rioja',1),(976,'2209',18123,'',0,'','San Martín',1),(977,'2210',18123,'',0,'','Tocache',1),(978,'2301',18124,'',0,'','Tacna',1),(979,'2302',18124,'',0,'','Candarave',1),(980,'2303',18124,'',0,'','Jorge Basadre',1),(981,'2304',18124,'',0,'','Tarata',1),(982,'2401',18125,'',0,'','Tumbes',1),(983,'2402',18125,'',0,'','Contralmirante Villar',1),(984,'2403',18125,'',0,'','Zarumilla',1),(985,'2501',18126,'',0,'','Coronel Portillo',1),(986,'2502',18126,'',0,'','Atalaya',1),(987,'2503',18126,'',0,'','Padre Abad',1),(988,'2504',18126,'',0,'','Purús',1),(989,'PT-AV',15001,NULL,NULL,'AVEIRO','Aveiro',1),(990,'PT-AC',15002,NULL,NULL,'AZORES','Azores',1),(991,'PT-BE',15001,NULL,NULL,'BEJA','Beja',1),(992,'PT-BR',15001,NULL,NULL,'BRAGA','Braga',1),(993,'PT-BA',15001,NULL,NULL,'BRAGANCA','Bragança',1),(994,'PT-CB',15001,NULL,NULL,'CASTELO BRANCO','Castelo Branco',1),(995,'PT-CO',15001,NULL,NULL,'COIMBRA','Coimbra',1),(996,'PT-EV',15001,NULL,NULL,'EVORA','Évora',1),(997,'PT-FA',15001,NULL,NULL,'FARO','Faro',1),(998,'PT-GU',15001,NULL,NULL,'GUARDA','Guarda',1),(999,'PT-LE',15001,NULL,NULL,'LEIRIA','Leiria',1),(1000,'PT-LI',15001,NULL,NULL,'LISBON','Lisboa',1),(1001,'PT-AML',15001,NULL,NULL,'AREA METROPOLITANA LISBOA','Área Metropolitana de Lisboa',1),(1002,'PT-MA',15002,NULL,NULL,'MADEIRA','Madeira',1),(1003,'PT-PA',15001,NULL,NULL,'PORTALEGRE','Portalegre',1),(1004,'PT-PO',15001,NULL,NULL,'PORTO','Porto',1),(1005,'PT-SA',15001,NULL,NULL,'SANTAREM','Santarém',1),(1006,'PT-SE',15001,NULL,NULL,'SETUBAL','Setúbal',1),(1007,'PT-VC',15001,NULL,NULL,'VIANA DO CASTELO','Viana Do Castelo',1),(1008,'PT-VR',15001,NULL,NULL,'VILA REAL','Vila Real',1),(1009,'PT-VI',15001,NULL,NULL,'VISEU','Viseu',1),(1010,'AB',18801,'',0,'','Alba',1),(1011,'AR',18801,'',0,'','Arad',1),(1012,'AG',18801,'',0,'','Argeș',1),(1013,'BC',18801,'',0,'','Bacău',1),(1014,'BH',18801,'',0,'','Bihor',1),(1015,'BN',18801,'',0,'','Bistrița-Năsăud',1),(1016,'BT',18801,'',0,'','Botoșani',1),(1017,'BV',18801,'',0,'','Brașov',1),(1018,'BR',18801,'',0,'','Brăila',1),(1019,'BU',18801,'',0,'','Bucuresti',1),(1020,'BZ',18801,'',0,'','Buzău',1),(1021,'CL',18801,'',0,'','Călărași',1),(1022,'CS',18801,'',0,'','Caraș-Severin',1),(1023,'CJ',18801,'',0,'','Cluj',1),(1024,'CT',18801,'',0,'','Constanța',1),(1025,'CV',18801,'',0,'','Covasna',1),(1026,'DB',18801,'',0,'','Dâmbovița',1),(1027,'DJ',18801,'',0,'','Dolj',1),(1028,'GL',18801,'',0,'','Galați',1),(1029,'GR',18801,'',0,'','Giurgiu',1),(1030,'GJ',18801,'',0,'','Gorj',1),(1031,'HR',18801,'',0,'','Harghita',1),(1032,'HD',18801,'',0,'','Hunedoara',1),(1033,'IL',18801,'',0,'','Ialomița',1),(1034,'IS',18801,'',0,'','Iași',1),(1035,'IF',18801,'',0,'','Ilfov',1),(1036,'MM',18801,'',0,'','Maramureș',1),(1037,'MH',18801,'',0,'','Mehedinți',1),(1038,'MS',18801,'',0,'','Mureș',1),(1039,'NT',18801,'',0,'','Neamț',1),(1040,'OT',18801,'',0,'','Olt',1),(1041,'PH',18801,'',0,'','Prahova',1),(1042,'SM',18801,'',0,'','Satu Mare',1),(1043,'SJ',18801,'',0,'','Sălaj',1),(1044,'SB',18801,'',0,'','Sibiu',1),(1045,'SV',18801,'',0,'','Suceava',1),(1046,'TR',18801,'',0,'','Teleorman',1),(1047,'TM',18801,'',0,'','Timiș',1),(1048,'TL',18801,'',0,'','Tulcea',1),(1049,'VS',18801,'',0,'','Vaslui',1),(1050,'VL',18801,'',0,'','Vâlcea',1),(1051,'VN',18801,'',0,'','Vrancea',1),(1052,'SS',8601,'',0,'','San Salvador',1),(1053,'LL',8601,'',0,'','La Libertad',1),(1054,'CH',8601,'',0,'','Chalatenango',1),(1055,'CA',8601,'',0,'','Cabañas',1),(1056,'LP',8601,'',0,'','La Paz',1),(1057,'SV',8601,'',0,'','San Vicente',1),(1058,'CU',8601,'',0,'','Cuscatlan',1),(1059,'US',8602,'',0,'','Usulutan',1),(1060,'SM',8602,'',0,'','San Miguel',1),(1061,'MO',8602,'',0,'','Morazan',1),(1062,'LU',8602,'',0,'','La Union',1),(1063,'AH',8603,'',0,'','Ahuachapan',1),(1064,'SA',8603,'',0,'','Santa Ana',1),(1065,'SO',8603,'',0,'','Sonsonate',1),(1066,'SI031',20203,NULL,NULL,'MURA','Mura',1),(1067,'SI032',20203,NULL,NULL,'DRAVA','Drava',1),(1068,'SI033',20203,NULL,NULL,'CARINTHIA','Carinthia',1),(1069,'SI034',20203,NULL,NULL,'SAVINJA','Savinja',1),(1070,'SI035',20203,NULL,NULL,'CENTRAL SAVA','Central Sava',1),(1071,'SI036',20203,NULL,NULL,'LOWER SAVA','Lower Sava',1),(1072,'SI037',20203,NULL,NULL,'SOUTHEAST SLOVENIA','Southeast Slovenia',1),(1073,'SI038',20203,NULL,NULL,'LITTORAL–INNER CARNIOLA','Littoral–Inner Carniola',1),(1074,'SI041',20204,NULL,NULL,'CENTRAL SLOVENIA','Central Slovenia',1),(1075,'SI038',20204,NULL,NULL,'UPPER CARNIOLA','Upper Carniola',1),(1076,'SI043',20204,NULL,NULL,'GORIZIA','Gorizia',1),(1077,'SI044',20204,NULL,NULL,'COASTAL–KARST','Coastal–Karst',1),(1078,'AG',601,NULL,NULL,'ARGOVIE','Argovie',1),(1079,'AI',601,NULL,NULL,'APPENZELL RHODES INTERIEURES','Appenzell Rhodes intérieures',1),(1080,'AR',601,NULL,NULL,'APPENZELL RHODES EXTERIEURES','Appenzell Rhodes extérieures',1),(1081,'BE',601,NULL,NULL,'BERNE','Berne',1),(1082,'BL',601,NULL,NULL,'BALE CAMPAGNE','Bâle Campagne',1),(1083,'BS',601,NULL,NULL,'BALE VILLE','Bâle Ville',1),(1084,'FR',601,NULL,NULL,'FRIBOURG','Fribourg',1),(1085,'GE',601,NULL,NULL,'GENEVE','Genève',1),(1086,'GL',601,NULL,NULL,'GLARIS','Glaris',1),(1087,'GR',601,NULL,NULL,'GRISONS','Grisons',1),(1088,'JU',601,NULL,NULL,'JURA','Jura',1),(1089,'LU',601,NULL,NULL,'LUCERNE','Lucerne',1),(1090,'NE',601,NULL,NULL,'NEUCHATEL','Neuchâtel',1),(1091,'NW',601,NULL,NULL,'NIDWALD','Nidwald',1),(1092,'OW',601,NULL,NULL,'OBWALD','Obwald',1),(1093,'SG',601,NULL,NULL,'SAINT-GALL','Saint-Gall',1),(1094,'SH',601,NULL,NULL,'SCHAFFHOUSE','Schaffhouse',1),(1095,'SO',601,NULL,NULL,'SOLEURE','Soleure',1),(1096,'SZ',601,NULL,NULL,'SCHWYZ','Schwyz',1),(1097,'TG',601,NULL,NULL,'THURGOVIE','Thurgovie',1),(1098,'TI',601,NULL,NULL,'TESSIN','Tessin',1),(1099,'UR',601,NULL,NULL,'URI','Uri',1),(1100,'VD',601,NULL,NULL,'VAUD','Vaud',1),(1101,'VS',601,NULL,NULL,'VALAIS','Valais',1),(1102,'ZG',601,NULL,NULL,'ZUG','Zug',1),(1103,'ZH',601,NULL,NULL,'ZURICH','Zürich',1),(1104,'TW-KLU',21301,'KLU',NULL,NULL,'基隆市',1),(1105,'TW-TPE',21301,'TPE',NULL,NULL,'臺北市',1),(1106,'TW-TPH',21301,'TPH',NULL,NULL,'新北市',1),(1107,'TW-TYC',21301,'TYC',NULL,NULL,'桃園市',1),(1108,'TW-HSH',21301,'HSH',NULL,NULL,'新竹縣',1),(1109,'TW-HSC',21301,'HSC',NULL,NULL,'新竹市',1),(1110,'TW-MAL',21301,'MAL',NULL,NULL,'苗栗縣',1),(1111,'TW-MAC',21301,'MAC',NULL,NULL,'苗栗市',1),(1112,'TW-TXG',21301,'TXG',NULL,NULL,'臺中市',1),(1113,'TW-CWH',21301,'CWH',NULL,NULL,'彰化縣',1),(1114,'TW-CWS',21301,'CWS',NULL,NULL,'彰化市',1),(1115,'TW-NTC',21301,'NTC',NULL,NULL,'南投市',1),(1116,'TW-NTO',21301,'NTO',NULL,NULL,'南投縣',1),(1117,'TW-YLH',21301,'YLH',NULL,NULL,'雲林縣',1),(1118,'TW-CHY',21301,'CHY',NULL,NULL,'嘉義縣',1),(1119,'TW-CYI',21301,'CYI',NULL,NULL,'嘉義市',1),(1120,'TW-TNN',21301,'TNN',NULL,NULL,'臺南市',1),(1121,'TW-KHH',21301,'KHH',NULL,NULL,'高雄市',1),(1122,'TW-IUH',21301,'IUH',NULL,NULL,'屏東縣',1),(1123,'TW-PTS',21301,'PTS',NULL,NULL,'屏東市',1),(1124,'TW-ILN',21301,'ILN',NULL,NULL,'宜蘭縣',1),(1125,'TW-ILC',21301,'ILC',NULL,NULL,'宜蘭市',1),(1126,'TW-HWA',21301,'HWA',NULL,NULL,'花蓮縣',1),(1127,'TW-HWC',21301,'HWC',NULL,NULL,'花蓮市',1),(1128,'TW-TTC',21301,'TTC',NULL,NULL,'臺東市',1),(1129,'TW-TTT',21301,'TTT',NULL,NULL,'臺東縣',1),(1130,'TW-PEH',21301,'PEH',NULL,NULL,'澎湖縣',1),(1131,'TW-GNI',21301,'GNI',NULL,NULL,'綠島',1),(1132,'TW-KYD',21301,'KYD',NULL,NULL,'蘭嶼',1),(1133,'TW-KMN',21301,'KMN',NULL,NULL,'金門縣',1),(1134,'TW-LNN',21301,'LNN',NULL,NULL,'連江縣',1),(1135,'TN01',1001,'',0,'','Ariana',1),(1136,'TN02',1001,'',0,'','Béja',1),(1137,'TN03',1001,'',0,'','Ben Arous',1),(1138,'TN04',1001,'',0,'','Bizerte',1),(1139,'TN05',1001,'',0,'','Gabès',1),(1140,'TN06',1001,'',0,'','Gafsa',1),(1141,'TN07',1001,'',0,'','Jendouba',1),(1142,'TN08',1001,'',0,'','Kairouan',1),(1143,'TN09',1001,'',0,'','Kasserine',1),(1144,'TN10',1001,'',0,'','Kébili',1),(1145,'TN11',1001,'',0,'','La Manouba',1),(1146,'TN12',1001,'',0,'','Le Kef',1),(1147,'TN13',1001,'',0,'','Mahdia',1),(1148,'TN14',1001,'',0,'','Médenine',1),(1149,'TN15',1001,'',0,'','Monastir',1),(1150,'TN16',1001,'',0,'','Nabeul',1),(1151,'TN17',1001,'',0,'','Sfax',1),(1152,'TN18',1001,'',0,'','Sidi Bouzid',1),(1153,'TN19',1001,'',0,'','Siliana',1),(1154,'TN20',1001,'',0,'','Sousse',1),(1155,'TN21',1001,'',0,'','Tataouine',1),(1156,'TN22',1001,'',0,'','Tozeur',1),(1157,'TN23',1001,'',0,'','Tunis',1),(1158,'TN24',1001,'',0,'','Zaghouan',1),(1159,'AL',1101,'',0,'ALABAMA','Alabama',1),(1160,'AK',1101,'',0,'ALASKA','Alaska',1),(1161,'AZ',1101,'',0,'ARIZONA','Arizona',1),(1162,'AR',1101,'',0,'ARKANSAS','Arkansas',1),(1163,'CA',1101,'',0,'CALIFORNIA','California',1),(1164,'CO',1101,'',0,'COLORADO','Colorado',1),(1165,'CT',1101,'',0,'CONNECTICUT','Connecticut',1),(1166,'DE',1101,'',0,'DELAWARE','Delaware',1),(1167,'FL',1101,'',0,'FLORIDA','Florida',1),(1168,'GA',1101,'',0,'GEORGIA','Georgia',1),(1169,'HI',1101,'',0,'HAWAII','Hawaii',1),(1170,'ID',1101,'',0,'IDAHO','Idaho',1),(1171,'IL',1101,'',0,'ILLINOIS','Illinois',1),(1172,'IN',1101,'',0,'INDIANA','Indiana',1),(1173,'IA',1101,'',0,'IOWA','Iowa',1),(1174,'KS',1101,'',0,'KANSAS','Kansas',1),(1175,'KY',1101,'',0,'KENTUCKY','Kentucky',1),(1176,'LA',1101,'',0,'LOUISIANA','Louisiana',1),(1177,'ME',1101,'',0,'MAINE','Maine',1),(1178,'MD',1101,'',0,'MARYLAND','Maryland',1),(1179,'MA',1101,'',0,'MASSACHUSSETTS','Massachusetts',1),(1180,'MI',1101,'',0,'MICHIGAN','Michigan',1),(1181,'MN',1101,'',0,'MINNESOTA','Minnesota',1),(1182,'MS',1101,'',0,'MISSISSIPPI','Mississippi',1),(1183,'MO',1101,'',0,'MISSOURI','Missouri',1),(1184,'MT',1101,'',0,'MONTANA','Montana',1),(1185,'NE',1101,'',0,'NEBRASKA','Nebraska',1),(1186,'NV',1101,'',0,'NEVADA','Nevada',1),(1187,'NH',1101,'',0,'NEW HAMPSHIRE','New Hampshire',1),(1188,'NJ',1101,'',0,'NEW JERSEY','New Jersey',1),(1189,'NM',1101,'',0,'NEW MEXICO','New Mexico',1),(1190,'NY',1101,'',0,'NEW YORK','New York',1),(1191,'NC',1101,'',0,'NORTH CAROLINA','North Carolina',1),(1192,'ND',1101,'',0,'NORTH DAKOTA','North Dakota',1),(1193,'OH',1101,'',0,'OHIO','Ohio',1),(1194,'OK',1101,'',0,'OKLAHOMA','Oklahoma',1),(1195,'OR',1101,'',0,'OREGON','Oregon',1),(1196,'PA',1101,'',0,'PENNSYLVANIA','Pennsylvania',1),(1197,'RI',1101,'',0,'RHODE ISLAND','Rhode Island',1),(1198,'SC',1101,'',0,'SOUTH CAROLINA','South Carolina',1),(1199,'SD',1101,'',0,'SOUTH DAKOTA','South Dakota',1),(1200,'TN',1101,'',0,'TENNESSEE','Tennessee',1),(1201,'TX',1101,'',0,'TEXAS','Texas',1),(1202,'UT',1101,'',0,'UTAH','Utah',1),(1203,'VT',1101,'',0,'VERMONT','Vermont',1),(1204,'VA',1101,'',0,'VIRGINIA','Virginia',1),(1205,'WA',1101,'',0,'WASHINGTON','Washington',1),(1206,'WV',1101,'',0,'WEST VIRGINIA','West Virginia',1),(1207,'WI',1101,'',0,'WISCONSIN','Wisconsin',1),(1208,'WY',1101,'',0,'WYOMING','Wyoming',1),(1209,'001',5201,'',0,'','Belisario Boeto',1),(1210,'002',5201,'',0,'','Hernando Siles',1),(1211,'003',5201,'',0,'','Jaime Zudáñez',1),(1212,'004',5201,'',0,'','Juana Azurduy de Padilla',1),(1213,'005',5201,'',0,'','Luis Calvo',1),(1214,'006',5201,'',0,'','Nor Cinti',1),(1215,'007',5201,'',0,'','Oropeza',1),(1216,'008',5201,'',0,'','Sud Cinti',1),(1217,'009',5201,'',0,'','Tomina',1),(1218,'010',5201,'',0,'','Yamparáez',1),(1219,'011',5202,'',0,'','Abel Iturralde',1),(1220,'012',5202,'',0,'','Aroma',1),(1221,'013',5202,'',0,'','Bautista Saavedra',1),(1222,'014',5202,'',0,'','Caranavi',1),(1223,'015',5202,'',0,'','Eliodoro Camacho',1),(1224,'016',5202,'',0,'','Franz Tamayo',1),(1225,'017',5202,'',0,'','Gualberto Villarroel',1),(1226,'018',5202,'',0,'','Ingaví',1),(1227,'019',5202,'',0,'','Inquisivi',1),(1228,'020',5202,'',0,'','José Ramón Loayza',1),(1229,'021',5202,'',0,'','Larecaja',1),(1230,'022',5202,'',0,'','Los Andes (Bolivia)',1),(1231,'023',5202,'',0,'','Manco Kapac',1),(1232,'024',5202,'',0,'','Muñecas',1),(1233,'025',5202,'',0,'','Nor Yungas',1),(1234,'026',5202,'',0,'','Omasuyos',1),(1235,'027',5202,'',0,'','Pacajes',1),(1236,'028',5202,'',0,'','Pedro Domingo Murillo',1),(1237,'029',5202,'',0,'','Sud Yungas',1),(1238,'030',5202,'',0,'','General José Manuel Pando',1),(1239,'031',5203,'',0,'','Arani',1),(1240,'032',5203,'',0,'','Arque',1),(1241,'033',5203,'',0,'','Ayopaya',1),(1242,'034',5203,'',0,'','Bolívar (Bolivia)',1),(1243,'035',5203,'',0,'','Campero',1),(1244,'036',5203,'',0,'','Capinota',1),(1245,'037',5203,'',0,'','Cercado (Cochabamba)',1),(1246,'038',5203,'',0,'','Esteban Arze',1),(1247,'039',5203,'',0,'','Germán Jordán',1),(1248,'040',5203,'',0,'','José Carrasco',1),(1249,'041',5203,'',0,'','Mizque',1),(1250,'042',5203,'',0,'','Punata',1),(1251,'043',5203,'',0,'','Quillacollo',1),(1252,'044',5203,'',0,'','Tapacarí',1),(1253,'045',5203,'',0,'','Tiraque',1),(1254,'046',5203,'',0,'','Chapare',1),(1255,'047',5204,'',0,'','Carangas',1),(1256,'048',5204,'',0,'','Cercado (Oruro)',1),(1257,'049',5204,'',0,'','Eduardo Avaroa',1),(1258,'050',5204,'',0,'','Ladislao Cabrera',1),(1259,'051',5204,'',0,'','Litoral de Atacama',1),(1260,'052',5204,'',0,'','Mejillones',1),(1261,'053',5204,'',0,'','Nor Carangas',1),(1262,'054',5204,'',0,'','Pantaleón Dalence',1),(1263,'055',5204,'',0,'','Poopó',1),(1264,'056',5204,'',0,'','Sabaya',1),(1265,'057',5204,'',0,'','Sajama',1),(1266,'058',5204,'',0,'','San Pedro de Totora',1),(1267,'059',5204,'',0,'','Saucarí',1),(1268,'060',5204,'',0,'','Sebastián Pagador',1),(1269,'061',5204,'',0,'','Sud Carangas',1),(1270,'062',5204,'',0,'','Tomás Barrón',1),(1271,'063',5205,'',0,'','Alonso de Ibáñez',1),(1272,'064',5205,'',0,'','Antonio Quijarro',1),(1273,'065',5205,'',0,'','Bernardino Bilbao',1),(1274,'066',5205,'',0,'','Charcas (Potosí)',1),(1275,'067',5205,'',0,'','Chayanta',1),(1276,'068',5205,'',0,'','Cornelio Saavedra',1),(1277,'069',5205,'',0,'','Daniel Campos',1),(1278,'070',5205,'',0,'','Enrique Baldivieso',1),(1279,'071',5205,'',0,'','José María Linares',1),(1280,'072',5205,'',0,'','Modesto Omiste',1),(1281,'073',5205,'',0,'','Nor Chichas',1),(1282,'074',5205,'',0,'','Nor Lípez',1),(1283,'075',5205,'',0,'','Rafael Bustillo',1),(1284,'076',5205,'',0,'','Sud Chichas',1),(1285,'077',5205,'',0,'','Sud Lípez',1),(1286,'078',5205,'',0,'','Tomás Frías',1),(1287,'079',5206,'',0,'','Aniceto Arce',1),(1288,'080',5206,'',0,'','Burdet O\'Connor',1),(1289,'081',5206,'',0,'','Cercado (Tarija)',1),(1290,'082',5206,'',0,'','Eustaquio Méndez',1),(1291,'083',5206,'',0,'','José María Avilés',1),(1292,'084',5206,'',0,'','Gran Chaco',1),(1293,'085',5207,'',0,'','Andrés Ibáñez',1),(1294,'086',5207,'',0,'','Caballero',1),(1295,'087',5207,'',0,'','Chiquitos',1),(1296,'088',5207,'',0,'','Cordillera (Bolivia)',1),(1297,'089',5207,'',0,'','Florida',1),(1298,'090',5207,'',0,'','Germán Busch',1),(1299,'091',5207,'',0,'','Guarayos',1),(1300,'092',5207,'',0,'','Ichilo',1),(1301,'093',5207,'',0,'','Obispo Santistevan',1),(1302,'094',5207,'',0,'','Sara',1),(1303,'095',5207,'',0,'','Vallegrande',1),(1304,'096',5207,'',0,'','Velasco',1),(1305,'097',5207,'',0,'','Warnes',1),(1306,'098',5207,'',0,'','Ángel Sandóval',1),(1307,'099',5207,'',0,'','Ñuflo de Chaves',1),(1308,'100',5208,'',0,'','Cercado (Beni)',1),(1309,'101',5208,'',0,'','Iténez',1),(1310,'102',5208,'',0,'','Mamoré',1),(1311,'103',5208,'',0,'','Marbán',1),(1312,'104',5208,'',0,'','Moxos',1),(1313,'105',5208,'',0,'','Vaca Díez',1),(1314,'106',5208,'',0,'','Yacuma',1),(1315,'107',5208,'',0,'','General José Ballivián Segurola',1),(1316,'108',5209,'',0,'','Abuná',1),(1317,'109',5209,'',0,'','Madre de Dios',1),(1318,'110',5209,'',0,'','Manuripi',1),(1319,'111',5209,'',0,'','Nicolás Suárez',1),(1320,'112',5209,'',0,'','General Federico Román',1),(1321,'VI',419,'01',19,'ALAVA','Álava',1),(1322,'AB',404,'02',4,'ALBACETE','Albacete',1),(1323,'A',411,'03',11,'ALICANTE','Alicante',1),(1324,'AL',401,'04',1,'ALMERIA','Almería',1),(1325,'O',418,'33',18,'ASTURIAS','Asturias',1),(1326,'AV',403,'05',3,'AVILA','Ávila',1),(1327,'BA',412,'06',12,'BADAJOZ','Badajoz',1),(1328,'B',406,'08',6,'BARCELONA','Barcelona',1),(1329,'BU',403,'09',8,'BURGOS','Burgos',1),(1330,'CC',412,'10',12,'CACERES','Cáceres',1),(1331,'CA',401,'11',1,'CADIZ','Cádiz',1),(1332,'S',410,'39',10,'CANTABRIA','Cantabria',1),(1333,'CS',411,'12',11,'CASTELLON','Castellón',1),(1334,'CE',407,'51',7,'CEUTA','Ceuta',1),(1335,'CR',404,'13',4,'CIUDAD REAL','Ciudad Real',1),(1336,'CO',401,'14',1,'CORDOBA','Córdoba',1),(1337,'CU',404,'16',4,'CUENCA','Cuenca',1),(1338,'GI',406,'17',6,'GERONA','Gerona',1),(1339,'GR',401,'18',1,'GRANADA','Granada',1),(1340,'GU',404,'19',4,'GUADALAJARA','Guadalajara',1),(1341,'SS',419,'20',19,'GUIPUZCOA','Guipúzcoa',1),(1342,'H',401,'21',1,'HUELVA','Huelva',1),(1343,'HU',402,'22',2,'HUESCA','Huesca',1),(1344,'PM',414,'07',14,'ISLAS BALEARES','Islas Baleares',1),(1345,'J',401,'23',1,'JAEN','Jaén',1),(1346,'C',413,'15',13,'LA CORUÑA','La Coruña',1),(1347,'LO',415,'26',15,'LA RIOJA','La Rioja',1),(1348,'GC',405,'35',5,'LAS PALMAS','Las Palmas',1),(1349,'LE',403,'24',3,'LEON','León',1),(1350,'L',406,'25',6,'LERIDA','Lérida',1),(1351,'LU',413,'27',13,'LUGO','Lugo',1),(1352,'M',416,'28',16,'MADRID','Madrid',1),(1353,'MA',401,'29',1,'MALAGA','Málaga',1),(1354,'ML',409,'52',9,'MELILLA','Melilla',1),(1355,'MU',417,'30',17,'MURCIA','Murcia',1),(1356,'NA',408,'31',8,'NAVARRA','Navarra',1),(1357,'OR',413,'32',13,'ORENSE','Orense',1),(1358,'P',403,'34',3,'PALENCIA','Palencia',1),(1359,'PO',413,'36',13,'PONTEVEDRA','Pontevedra',1),(1360,'SA',403,'37',3,'SALAMANCA','Salamanca',1),(1361,'TF',405,'38',5,'STA. CRUZ DE TENERIFE','Santa Cruz de Tenerife',1),(1362,'SG',403,'40',3,'SEGOVIA','Segovia',1),(1363,'SE',401,'41',1,'SEVILLA','Sevilla',1),(1364,'SO',403,'42',3,'SORIA','Soria',1),(1365,'T',406,'43',6,'TARRAGONA','Tarragona',1),(1366,'TE',402,'44',2,'TERUEL','Teruel',1),(1367,'TO',404,'45',5,'TOLEDO','Toledo',1),(1368,'V',411,'46',11,'VALENCIA','Valencia',1),(1369,'VA',403,'47',3,'VALLADOLID','Valladolid',1),(1370,'BI',419,'48',19,'VIZCAYA','Vizcaya',1),(1371,'ZA',403,'49',3,'ZAMORA','Zamora',1),(1372,'Z',402,'50',1,'ZARAGOZA','Zaragoza',1),(1373,'701',701,NULL,0,NULL,'Bedfordshire',1),(1374,'702',701,NULL,0,NULL,'Berkshire',1),(1375,'703',701,NULL,0,NULL,'Bristol, City of',1),(1376,'704',701,NULL,0,NULL,'Buckinghamshire',1),(1377,'705',701,NULL,0,NULL,'Cambridgeshire',1),(1378,'706',701,NULL,0,NULL,'Cheshire',1),(1379,'707',701,NULL,0,NULL,'Cleveland',1),(1380,'708',701,NULL,0,NULL,'Cornwall',1),(1381,'709',701,NULL,0,NULL,'Cumberland',1),(1382,'710',701,NULL,0,NULL,'Cumbria',1),(1383,'711',701,NULL,0,NULL,'Derbyshire',1),(1384,'712',701,NULL,0,NULL,'Devon',1),(1385,'713',701,NULL,0,NULL,'Dorset',1),(1386,'714',701,NULL,0,NULL,'Co. Durham',1),(1387,'715',701,NULL,0,NULL,'East Riding of Yorkshire',1),(1388,'716',701,NULL,0,NULL,'East Sussex',1),(1389,'717',701,NULL,0,NULL,'Essex',1),(1390,'718',701,NULL,0,NULL,'Gloucestershire',1),(1391,'719',701,NULL,0,NULL,'Greater Manchester',1),(1392,'720',701,NULL,0,NULL,'Hampshire',1),(1393,'721',701,NULL,0,NULL,'Hertfordshire',1),(1394,'722',701,NULL,0,NULL,'Hereford and Worcester',1),(1395,'723',701,NULL,0,NULL,'Herefordshire',1),(1396,'724',701,NULL,0,NULL,'Huntingdonshire',1),(1397,'725',701,NULL,0,NULL,'Isle of Man',1),(1398,'726',701,NULL,0,NULL,'Isle of Wight',1),(1399,'727',701,NULL,0,NULL,'Jersey',1),(1400,'728',701,NULL,0,NULL,'Kent',1),(1401,'729',701,NULL,0,NULL,'Lancashire',1),(1402,'730',701,NULL,0,NULL,'Leicestershire',1),(1403,'731',701,NULL,0,NULL,'Lincolnshire',1),(1404,'732',701,NULL,0,NULL,'London - City of London',1),(1405,'733',701,NULL,0,NULL,'Merseyside',1),(1406,'734',701,NULL,0,NULL,'Middlesex',1),(1407,'735',701,NULL,0,NULL,'Norfolk',1),(1408,'736',701,NULL,0,NULL,'North Yorkshire',1),(1409,'737',701,NULL,0,NULL,'North Riding of Yorkshire',1),(1410,'738',701,NULL,0,NULL,'Northamptonshire',1),(1411,'739',701,NULL,0,NULL,'Northumberland',1),(1412,'740',701,NULL,0,NULL,'Nottinghamshire',1),(1413,'741',701,NULL,0,NULL,'Oxfordshire',1),(1414,'742',701,NULL,0,NULL,'Rutland',1),(1415,'743',701,NULL,0,NULL,'Shropshire',1),(1416,'744',701,NULL,0,NULL,'Somerset',1),(1417,'745',701,NULL,0,NULL,'Staffordshire',1),(1418,'746',701,NULL,0,NULL,'Suffolk',1),(1419,'747',701,NULL,0,NULL,'Surrey',1),(1420,'748',701,NULL,0,NULL,'Sussex',1),(1421,'749',701,NULL,0,NULL,'Tyne and Wear',1),(1422,'750',701,NULL,0,NULL,'Warwickshire',1),(1423,'751',701,NULL,0,NULL,'West Midlands',1),(1424,'752',701,NULL,0,NULL,'West Sussex',1),(1425,'753',701,NULL,0,NULL,'West Yorkshire',1),(1426,'754',701,NULL,0,NULL,'West Riding of Yorkshire',1),(1427,'755',701,NULL,0,NULL,'Wiltshire',1),(1428,'756',701,NULL,0,NULL,'Worcestershire',1),(1429,'757',701,NULL,0,NULL,'Yorkshire',1),(1430,'758',702,NULL,0,NULL,'Anglesey',1),(1431,'759',702,NULL,0,NULL,'Breconshire',1),(1432,'760',702,NULL,0,NULL,'Caernarvonshire',1),(1433,'761',702,NULL,0,NULL,'Cardiganshire',1),(1434,'762',702,NULL,0,NULL,'Carmarthenshire',1),(1435,'763',702,NULL,0,NULL,'Ceredigion',1),(1436,'764',702,NULL,0,NULL,'Denbighshire',1),(1437,'765',702,NULL,0,NULL,'Flintshire',1),(1438,'766',702,NULL,0,NULL,'Glamorgan',1),(1439,'767',702,NULL,0,NULL,'Gwent',1),(1440,'768',702,NULL,0,NULL,'Gwynedd',1),(1441,'769',702,NULL,0,NULL,'Merionethshire',1),(1442,'770',702,NULL,0,NULL,'Monmouthshire',1),(1443,'771',702,NULL,0,NULL,'Mid Glamorgan',1),(1444,'772',702,NULL,0,NULL,'Montgomeryshire',1),(1445,'773',702,NULL,0,NULL,'Pembrokeshire',1),(1446,'774',702,NULL,0,NULL,'Powys',1),(1447,'775',702,NULL,0,NULL,'Radnorshire',1),(1448,'776',702,NULL,0,NULL,'South Glamorgan',1),(1449,'777',703,NULL,0,NULL,'Aberdeen, City of',1),(1450,'778',703,NULL,0,NULL,'Angus',1),(1451,'779',703,NULL,0,NULL,'Argyll',1),(1452,'780',703,NULL,0,NULL,'Ayrshire',1),(1453,'781',703,NULL,0,NULL,'Banffshire',1),(1454,'782',703,NULL,0,NULL,'Berwickshire',1),(1455,'783',703,NULL,0,NULL,'Bute',1),(1456,'784',703,NULL,0,NULL,'Caithness',1),(1457,'785',703,NULL,0,NULL,'Clackmannanshire',1),(1458,'786',703,NULL,0,NULL,'Dumfriesshire',1),(1459,'787',703,NULL,0,NULL,'Dumbartonshire',1),(1460,'788',703,NULL,0,NULL,'Dundee, City of',1),(1461,'789',703,NULL,0,NULL,'East Lothian',1),(1462,'790',703,NULL,0,NULL,'Fife',1),(1463,'791',703,NULL,0,NULL,'Inverness',1),(1464,'792',703,NULL,0,NULL,'Kincardineshire',1),(1465,'793',703,NULL,0,NULL,'Kinross-shire',1),(1466,'794',703,NULL,0,NULL,'Kirkcudbrightshire',1),(1467,'795',703,NULL,0,NULL,'Lanarkshire',1),(1468,'796',703,NULL,0,NULL,'Midlothian',1),(1469,'797',703,NULL,0,NULL,'Morayshire',1),(1470,'798',703,NULL,0,NULL,'Nairnshire',1),(1471,'799',703,NULL,0,NULL,'Orkney',1),(1472,'800',703,NULL,0,NULL,'Peebleshire',1),(1473,'801',703,NULL,0,NULL,'Perthshire',1),(1474,'802',703,NULL,0,NULL,'Renfrewshire',1),(1475,'803',703,NULL,0,NULL,'Ross & Cromarty',1),(1476,'804',703,NULL,0,NULL,'Roxburghshire',1),(1477,'805',703,NULL,0,NULL,'Selkirkshire',1),(1478,'806',703,NULL,0,NULL,'Shetland',1),(1479,'807',703,NULL,0,NULL,'Stirlingshire',1),(1480,'808',703,NULL,0,NULL,'Sutherland',1),(1481,'809',703,NULL,0,NULL,'West Lothian',1),(1482,'810',703,NULL,0,NULL,'Wigtownshire',1),(1483,'811',704,NULL,0,NULL,'Antrim',1),(1484,'812',704,NULL,0,NULL,'Armagh',1),(1485,'813',704,NULL,0,NULL,'Co. Down',1),(1486,'814',704,NULL,0,NULL,'Co. Fermanagh',1),(1487,'815',704,NULL,0,NULL,'Co. Londonderry',1),(1488,'AN',11701,NULL,0,'AN','Andaman & Nicobar',1),(1489,'AP',11701,NULL,0,'AP','Andhra Pradesh',1),(1490,'AR',11701,NULL,0,'AR','Arunachal Pradesh',1),(1491,'AS',11701,NULL,0,'AS','Assam',1),(1492,'BR',11701,NULL,0,'BR','Bihar',1),(1493,'CG',11701,NULL,0,'CG','Chattisgarh',1),(1494,'CH',11701,NULL,0,'CH','Chandigarh',1),(1495,'DD',11701,NULL,0,'DD','Daman & Diu',1),(1496,'DL',11701,NULL,0,'DL','Delhi',1),(1497,'DN',11701,NULL,0,'DN','Dadra and Nagar Haveli',1),(1498,'GA',11701,NULL,0,'GA','Goa',1),(1499,'GJ',11701,NULL,0,'GJ','Gujarat',1),(1500,'HP',11701,NULL,0,'HP','Himachal Pradesh',1),(1501,'HR',11701,NULL,0,'HR','Haryana',1),(1502,'JH',11701,NULL,0,'JH','Jharkhand',1),(1503,'JK',11701,NULL,0,'JK','Jammu & Kashmir',1),(1504,'KA',11701,NULL,0,'KA','Karnataka',1),(1505,'KL',11701,NULL,0,'KL','Kerala',1),(1506,'LD',11701,NULL,0,'LD','Lakshadweep',1),(1507,'MH',11701,NULL,0,'MH','Maharashtra',1),(1508,'ML',11701,NULL,0,'ML','Meghalaya',1),(1509,'MN',11701,NULL,0,'MN','Manipur',1),(1510,'MP',11701,NULL,0,'MP','Madhya Pradesh',1),(1511,'MZ',11701,NULL,0,'MZ','Mizoram',1),(1512,'NL',11701,NULL,0,'NL','Nagaland',1),(1513,'OR',11701,NULL,0,'OR','Orissa',1),(1514,'PB',11701,NULL,0,'PB','Punjab',1),(1515,'PY',11701,NULL,0,'PY','Puducherry',1),(1516,'RJ',11701,NULL,0,'RJ','Rajasthan',1),(1517,'SK',11701,NULL,0,'SK','Sikkim',1),(1518,'TE',11701,NULL,0,'TE','Telangana',1),(1519,'TN',11701,NULL,0,'TN','Tamil Nadu',1),(1520,'TR',11701,NULL,0,'TR','Tripura',1),(1521,'UL',11701,NULL,0,'UL','Uttarakhand',1),(1522,'UP',11701,NULL,0,'UP','Uttar Pradesh',1),(1523,'WB',11701,NULL,0,'WB','West Bengal',1),(1524,'BA',11801,NULL,0,'BA','Bali',1),(1525,'BB',11801,NULL,0,'BB','Bangka Belitung',1),(1526,'BT',11801,NULL,0,'BT','Banten',1),(1527,'BE',11801,NULL,0,'BA','Bengkulu',1),(1528,'YO',11801,NULL,0,'YO','DI Yogyakarta',1),(1529,'JK',11801,NULL,0,'JK','DKI Jakarta',1),(1530,'GO',11801,NULL,0,'GO','Gorontalo',1),(1531,'JA',11801,NULL,0,'JA','Jambi',1),(1532,'JB',11801,NULL,0,'JB','Jawa Barat',1),(1533,'JT',11801,NULL,0,'JT','Jawa Tengah',1),(1534,'JI',11801,NULL,0,'JI','Jawa Timur',1),(1535,'KB',11801,NULL,0,'KB','Kalimantan Barat',1),(1536,'KS',11801,NULL,0,'KS','Kalimantan Selatan',1),(1537,'KT',11801,NULL,0,'KT','Kalimantan Tengah',1),(1538,'KI',11801,NULL,0,'KI','Kalimantan Timur',1),(1539,'KU',11801,NULL,0,'KU','Kalimantan Utara',1),(1540,'KR',11801,NULL,0,'KR','Kepulauan Riau',1),(1541,'LA',11801,NULL,0,'LA','Lampung',1),(1542,'MA',11801,NULL,0,'MA','Maluku',1),(1543,'MU',11801,NULL,0,'MU','Maluku Utara',1),(1544,'AC',11801,NULL,0,'AC','Nanggroe Aceh Darussalam',1),(1545,'NB',11801,NULL,0,'NB','Nusa Tenggara Barat',1),(1546,'NT',11801,NULL,0,'NT','Nusa Tenggara Timur',1),(1547,'PA',11801,NULL,0,'PA','Papua',1),(1548,'PB',11801,NULL,0,'PB','Papua Barat',1),(1549,'RI',11801,NULL,0,'RI','Riau',1),(1550,'SR',11801,NULL,0,'SR','Sulawesi Barat',1),(1551,'SN',11801,NULL,0,'SN','Sulawesi Selatan',1),(1552,'ST',11801,NULL,0,'ST','Sulawesi Tengah',1),(1553,'SG',11801,NULL,0,'SG','Sulawesi Tenggara',1),(1554,'SA',11801,NULL,0,'SA','Sulawesi Utara',1),(1555,'SB',11801,NULL,0,'SB','Sumatera Barat',1),(1556,'SS',11801,NULL,0,'SS','Sumatera Selatan',1),(1557,'SU',11801,NULL,0,'SU','Sumatera Utara	',1),(1558,'CMX',15401,'',0,'CMX','Ciudad de México',1),(1559,'AGS',15401,'',0,'AGS','Aguascalientes',1),(1560,'BCN',15401,'',0,'BCN','Baja California Norte',1),(1561,'BCS',15401,'',0,'BCS','Baja California Sur',1),(1562,'CAM',15401,'',0,'CAM','Campeche',1),(1563,'CHP',15401,'',0,'CHP','Chiapas',1),(1564,'CHI',15401,'',0,'CHI','Chihuahua',1),(1565,'COA',15401,'',0,'COA','Coahuila',1),(1566,'COL',15401,'',0,'COL','Colima',1),(1567,'DUR',15401,'',0,'DUR','Durango',1),(1568,'GTO',15401,'',0,'GTO','Guanajuato',1),(1569,'GRO',15401,'',0,'GRO','Guerrero',1),(1570,'HGO',15401,'',0,'HGO','Hidalgo',1),(1571,'JAL',15401,'',0,'JAL','Jalisco',1),(1572,'MEX',15401,'',0,'MEX','México',1),(1573,'MIC',15401,'',0,'MIC','Michoacán de Ocampo',1),(1574,'MOR',15401,'',0,'MOR','Morelos',1),(1575,'NAY',15401,'',0,'NAY','Nayarit',1),(1576,'NLE',15401,'',0,'NLE','Nuevo León',1),(1577,'OAX',15401,'',0,'OAX','Oaxaca',1),(1578,'PUE',15401,'',0,'PUE','Puebla',1),(1579,'QRO',15401,'',0,'QRO','Querétaro',1),(1580,'ROO',15401,'',0,'ROO','Quintana Roo',1),(1581,'SLP',15401,'',0,'SLP','San Luis Potosí',1),(1582,'SIN',15401,'',0,'SIN','Sinaloa',1),(1583,'SON',15401,'',0,'SON','Sonora',1),(1584,'TAB',15401,'',0,'TAB','Tabasco',1),(1585,'TAM',15401,'',0,'TAM','Tamaulipas',1),(1586,'TLX',15401,'',0,'TLX','Tlaxcala',1),(1587,'VER',15401,'',0,'VER','Veracruz',1),(1588,'YUC',15401,'',0,'YUC','Yucatán',1),(1589,'ZAC',15401,'',0,'ZAC','Zacatecas',1),(1590,'VE-L',23201,'',0,'VE-L','Mérida',1),(1591,'VE-T',23201,'',0,'VE-T','Trujillo',1),(1592,'VE-E',23201,'',0,'VE-E','Barinas',1),(1593,'VE-M',23202,'',0,'VE-M','Miranda',1),(1594,'VE-W',23202,'',0,'VE-W','Vargas',1),(1595,'VE-A',23202,'',0,'VE-A','Distrito Capital',1),(1596,'VE-D',23203,'',0,'VE-D','Aragua',1),(1597,'VE-G',23203,'',0,'VE-G','Carabobo',1),(1598,'VE-I',23204,'',0,'VE-I','Falcón',1),(1599,'VE-K',23204,'',0,'VE-K','Lara',1),(1600,'VE-U',23204,'',0,'VE-U','Yaracuy',1),(1601,'VE-F',23205,'',0,'VE-F','Bolívar',1),(1602,'VE-X',23205,'',0,'VE-X','Amazonas',1),(1603,'VE-Y',23205,'',0,'VE-Y','Delta Amacuro',1),(1604,'VE-O',23206,'',0,'VE-O','Nueva Esparta',1),(1605,'VE-Z',23206,'',0,'VE-Z','Dependencias Federales',1),(1606,'VE-C',23207,'',0,'VE-C','Apure',1),(1607,'VE-J',23207,'',0,'VE-J','Guárico',1),(1608,'VE-H',23207,'',0,'VE-H','Cojedes',1),(1609,'VE-P',23207,'',0,'VE-P','Portuguesa',1),(1610,'VE-B',23208,'',0,'VE-B','Anzoátegui',1),(1611,'VE-N',23208,'',0,'VE-N','Monagas',1),(1612,'VE-R',23208,'',0,'VE-R','Sucre',1),(1613,'VE-V',23209,'',0,'VE-V','Zulia',1),(1614,'VE-S',23209,'',0,'VE-S','Táchira',1),(1615,'BI0001',6101,'',0,'','Bubanza',1),(1616,'BI0002',6101,'',0,'','Gihanga',1),(1617,'BI0003',6101,'',0,'','Musigati',1),(1618,'BI0004',6101,'',0,'','Mpanda',1),(1619,'BI0005',6101,'',0,'','Rugazi',1),(1620,'BI0006',6102,'',0,'','Muha',1),(1621,'BI0007',6102,'',0,'','Mukaza',1),(1622,'BI0008',6102,'',0,'','Ntahangwa',1),(1623,'BI0009',6103,'',0,'','Isale',1),(1624,'BI0010',6103,'',0,'','Kabezi',1),(1625,'BI0011',6103,'',0,'','Kanyosha',1),(1626,'BI0012',6103,'',0,'','Mubimbi',1),(1627,'BI0013',6103,'',0,'','Mugongomanga',1),(1628,'BI0014',6103,'',0,'','Mukike',1),(1629,'BI0015',6103,'',0,'','Mutambu',1),(1630,'BI0016',6103,'',0,'','Mutimbuzi',1),(1631,'BI0017',6103,'',0,'','Nyabiraba',1),(1632,'BI0018',6104,'',0,'','Bururi',1),(1633,'BI0019',6104,'',0,'','Matana',1),(1634,'BI0020',6104,'',0,'','Mugamba',1),(1635,'BI0021',6104,'',0,'','Rutovu',1),(1636,'BI0022',6104,'',0,'','Songa',1),(1637,'BI0023',6104,'',0,'','Vyanda',1),(1638,'BI0024',6105,'',0,'','Cankuzo',1),(1639,'BI0025',6105,'',0,'','Cendajuru',1),(1640,'BI0026',6105,'',0,'','Gisagara',1),(1641,'BI0027',6105,'',0,'','Kigamba',1),(1642,'BI0028',6105,'',0,'','Mishiha',1),(1643,'BI0029',6106,'',0,'','Buganda',1),(1644,'BI0030',6106,'',0,'','Bukinanyana',1),(1645,'BI0031',6106,'',0,'','Mabayi',1),(1646,'BI0032',6106,'',0,'','Mugina',1),(1647,'BI0033',6106,'',0,'','Murwi',1),(1648,'BI0034',6106,'',0,'','Rugombo',1),(1649,'BI0035',6107,'',0,'','Bugendana',1),(1650,'BI0036',6107,'',0,'','Bukirasazi',1),(1651,'BI0037',6107,'',0,'','Buraza',1),(1652,'BI0038',6107,'',0,'','Giheta',1),(1653,'BI0039',6107,'',0,'','Gishubi',1),(1654,'BI0040',6107,'',0,'','Gitega',1),(1655,'BI0041',6107,'',0,'','Itaba',1),(1656,'BI0042',6107,'',0,'','Makebuko',1),(1657,'BI0043',6107,'',0,'','Mutaho',1),(1658,'BI0044',6107,'',0,'','Nyanrusange',1),(1659,'BI0045',6107,'',0,'','Ryansoro',1),(1660,'BI0046',6108,'',0,'','Bugenyuzi',1),(1661,'BI0047',6108,'',0,'','Buhiga',1),(1662,'BI0048',6108,'',0,'','Gihogazi',1),(1663,'BI0049',6108,'',0,'','Gitaramuka',1),(1664,'BI0050',6108,'',0,'','Mutumba',1),(1665,'BI0051',6108,'',0,'','Nyabikere',1),(1666,'BI0052',6108,'',0,'','Shombo',1),(1667,'BI0053',6109,'',0,'','Butaganzwa',1),(1668,'BI0054',6109,'',0,'','Gahombo',1),(1669,'BI0055',6109,'',0,'','Gatara',1),(1670,'BI0056',6109,'',0,'','Kabarore',1),(1671,'BI0057',6109,'',0,'','Kayanza',1),(1672,'BI0058',6109,'',0,'','Matongo',1),(1673,'BI0059',6109,'',0,'','Muhanga',1),(1674,'BI0060',6109,'',0,'','Muruta',1),(1675,'BI0061',6109,'',0,'','Rango',1),(1676,'BI0062',6110,'',0,'','Bugabira',1),(1677,'BI0063',6110,'',0,'','Busoni',1),(1678,'BI0064',6110,'',0,'','Bwambarangwe',1),(1679,'BI0065',6110,'',0,'','Gitobe',1),(1680,'BI0066',6110,'',0,'','Kirundo',1),(1681,'BI0067',6110,'',0,'','Ntega',1),(1682,'BI0068',6110,'',0,'','Vumbi',1),(1683,'BI0069',6111,'',0,'','Kayogoro',1),(1684,'BI0070',6111,'',0,'','Kibago',1),(1685,'BI0071',6111,'',0,'','Mabanda',1),(1686,'BI0072',6111,'',0,'','Makamba',1),(1687,'BI0073',6111,'',0,'','Nyanza-Lac',1),(1688,'BI0074',6111,'',0,'','Vugizo',1),(1689,'BI0075',6112,'',0,'','Bukeye',1),(1690,'BI0076',6112,'',0,'','Kiganda',1),(1691,'BI0077',6112,'',0,'','Mbuye',1),(1692,'BI0078',6112,'',0,'','Muramvya',1),(1693,'BI0079',6112,'',0,'','Rutegama',1),(1694,'BI0080',6113,'',0,'','Buhinyuza',1),(1695,'BI0081',6113,'',0,'','Butihinda',1),(1696,'BI0082',6113,'',0,'','Gashoho',1),(1697,'BI0083',6113,'',0,'','Gasorwe',1),(1698,'BI0084',6113,'',0,'','Giteranyi',1),(1699,'BI0085',6113,'',0,'','Muyinga',1),(1700,'BI0086',6113,'',0,'','Mwakiro',1),(1701,'BI0087',6114,'',0,'','Bisoro',1),(1702,'BI0088',6114,'',0,'','Gisozi',1),(1703,'BI0089',6114,'',0,'','Kayokwe',1),(1704,'BI0090',6114,'',0,'','Ndava',1),(1705,'BI0091',6114,'',0,'','Nyabihanga',1),(1706,'BI0092',6114,'',0,'','Rusaka',1),(1707,'BI0093',6115,'',0,'','Busiga',1),(1708,'BI0094',6115,'',0,'','Gashikanwa',1),(1709,'BI0095',6115,'',0,'','Kiremba',1),(1710,'BI0096',6115,'',0,'','Marangara',1),(1711,'BI0097',6115,'',0,'','Mwumba',1),(1712,'BI0098',6115,'',0,'','Ngozi',1),(1713,'BI0099',6115,'',0,'','Nyamurenza',1),(1714,'BI0100',6115,'',0,'','Ruhororo',1),(1715,'BI0101',6115,'',0,'','Tangara',1),(1716,'BI0102',6116,'',0,'','Bugarama',1),(1717,'BI0103',6116,'',0,'','Burambi',1),(1718,'BI0104',6116,'',0,'','Buyengero',1),(1719,'BI0105',6116,'',0,'','Muhuta',1),(1720,'BI0106',6116,'',0,'','Rumonge',1),(1721,'BI0107',6117,'',0,'','Bukemba',1),(1722,'BI0108',6117,'',0,'','Giharo',1),(1723,'BI0109',6117,'',0,'','Gitanga',1),(1724,'BI0110',6117,'',0,'','Mpinga-Kayove',1),(1725,'BI0111',6117,'',0,'','Musongati',1),(1726,'BI0112',6117,'',0,'','Rutana',1),(1727,'BI0113',6118,'',0,'','Butaganzwa',1),(1728,'BI0114',6118,'',0,'','Butezi',1),(1729,'BI0115',6118,'',0,'','Bweru',1),(1730,'BI0116',6118,'',0,'','Gisuru',1),(1731,'BI0117',6118,'',0,'','Kinyinya',1),(1732,'BI0118',6118,'',0,'','Nyabitsinda',1),(1733,'BI0119',6118,'',0,'','Ruyigi',1),(1734,'AE-1',22701,'',0,'','Abu Dhabi',1),(1735,'AE-2',22701,'',0,'','Dubai',1),(1736,'AE-3',22701,'',0,'','Ajman',1),(1737,'AE-4',22701,'',0,'','Fujairah',1),(1738,'AE-5',22701,'',0,'','Ras al-Khaimah',1),(1739,'AE-6',22701,'',0,'','Sharjah',1),(1740,'AE-7',22701,'',0,'','Umm al-Quwain',1),(1741,'TR-01',22104,NULL,NULL,NULL,'Adana',1),(1742,'TR-02',22107,NULL,NULL,NULL,'Adıyaman',1),(1743,'TR-03',22103,NULL,NULL,NULL,'Afyon',1),(1744,'TR-04',22107,NULL,NULL,NULL,'Ağrı',1),(1745,'TR-05',22106,NULL,NULL,NULL,'Amasya',1),(1746,'TR-06',22102,NULL,NULL,NULL,'Ankara',1),(1747,'TR-07',22104,NULL,NULL,NULL,'Antalya',1),(1748,'TR-08',22106,NULL,NULL,NULL,'Artvin',1),(1749,'TR-09',22103,NULL,NULL,NULL,'Aydın',1),(1750,'TR-10',22101,NULL,NULL,NULL,'Balıkesir',1),(1751,'TR-11',22101,NULL,NULL,NULL,'Bilecik',1),(1752,'TR-12',22107,NULL,NULL,NULL,'Bingöl',1),(1753,'TR-13',22107,NULL,NULL,NULL,'Bitlis',1),(1754,'TR-14',22106,NULL,NULL,NULL,'Bolu',1),(1755,'TR-15',22104,NULL,NULL,NULL,'Burdur',1),(1756,'TR-16',22101,NULL,NULL,NULL,'Bursa',1),(1757,'TR-17',22101,NULL,NULL,NULL,'Çanakkale',1),(1758,'TR-18',22102,NULL,NULL,NULL,'Çankırı',1),(1759,'TR-19',22106,NULL,NULL,NULL,'Çorum',1),(1760,'TR-20',22104,NULL,NULL,NULL,'Denizli',1),(1761,'TR-21',22105,NULL,NULL,NULL,'Diyarbakır',1),(1762,'TR-22',22101,NULL,NULL,NULL,'Edirne',1),(1763,'TR-23',22107,NULL,NULL,NULL,'Elazığ',1),(1764,'TR-24',22107,NULL,NULL,NULL,'Erzincan',1),(1765,'TR-25',22107,NULL,NULL,NULL,'Erzurum',1),(1766,'TR-26',22102,NULL,NULL,NULL,'Eskişehir',1),(1767,'TR-27',22105,NULL,NULL,NULL,'Gaziantep',1),(1768,'TR-28',22106,NULL,NULL,NULL,'Giresun',1),(1769,'TR-29',22106,NULL,NULL,NULL,'Gümüşhane',1),(1770,'TR-30',22107,NULL,NULL,NULL,'Hakkari',1),(1771,'TR-31',22104,NULL,NULL,NULL,'Hatay',1),(1772,'TR-32',22104,NULL,NULL,NULL,'Isparta',1),(1773,'TR-33',22104,NULL,NULL,NULL,'İçel',1),(1774,'TR-34',22101,NULL,NULL,NULL,'İstanbul',1),(1775,'TR-35',22103,NULL,NULL,NULL,'İzmir',1),(1776,'TR-36',22107,NULL,NULL,NULL,'Kars',1),(1777,'TR-37',22106,NULL,NULL,NULL,'Kastamonu',1),(1778,'TR-38',22102,NULL,NULL,NULL,'Kayseri',1),(1779,'TR-39',22101,NULL,NULL,NULL,'Kırklareli',1),(1780,'TR-40',22102,NULL,NULL,NULL,'Kırşehir',1),(1781,'TR-41',22101,NULL,NULL,NULL,'Kocaeli',1),(1782,'TR-42',22102,NULL,NULL,NULL,'Konya',1),(1783,'TR-43',22103,NULL,NULL,NULL,'Kütahya',1),(1784,'TR-44',22107,NULL,NULL,NULL,'Malatya',1),(1785,'TR-45',22103,NULL,NULL,NULL,'Manisa',1),(1786,'TR-46',22104,NULL,NULL,NULL,'Kahramanmaraş',1),(1787,'TR-47',22105,NULL,NULL,NULL,'Mardin',1),(1788,'TR-48',22103,NULL,NULL,NULL,'Muğla',1),(1789,'TR-49',22107,NULL,NULL,NULL,'Muş',1),(1790,'TR-50',22102,NULL,NULL,NULL,'Nevşehir',1),(1791,'TR-51',22102,NULL,NULL,NULL,'Niğde',1),(1792,'TR-52',22106,NULL,NULL,NULL,'Ordu',1),(1793,'TR-53',22106,NULL,NULL,NULL,'Rize',1),(1794,'TR-54',22101,NULL,NULL,NULL,'Sakarya',1),(1795,'TR-55',22106,NULL,NULL,NULL,'Samsun',1),(1796,'TR-56',22105,NULL,NULL,NULL,'Siirt',1),(1797,'TR-57',22106,NULL,NULL,NULL,'Sinop',1),(1798,'TR-58',22102,NULL,NULL,NULL,'Sivas',1),(1799,'TR-59',22101,NULL,NULL,NULL,'Tekirdağ',1),(1800,'TR-60',22106,NULL,NULL,NULL,'Tokat',1),(1801,'TR-61',22106,NULL,NULL,NULL,'Trabzon',1),(1802,'TR-62',22107,NULL,NULL,NULL,'Tunceli',1),(1803,'TR-63',22105,NULL,NULL,NULL,'Şanlıurfa',1),(1804,'TR-63',22103,NULL,NULL,NULL,'Uşak',1),(1805,'TR-65',22107,NULL,NULL,NULL,'Van',1),(1806,'TR-66',22102,NULL,NULL,NULL,'Yozgat',1),(1807,'TR-67',22106,NULL,NULL,NULL,'Zonguldak',1),(1808,'TR-68',22102,NULL,NULL,NULL,'Aksaray',1),(1809,'TR-69',22106,NULL,NULL,NULL,'Bayburt',1),(1810,'TR-70',22102,NULL,NULL,NULL,'Karaman',1),(1811,'TR-71',22102,NULL,NULL,NULL,'Kırıkkale',1),(1812,'TR-72',22105,NULL,NULL,NULL,'Batman',1),(1813,'TR-73',22105,NULL,NULL,NULL,'Şırnak',1),(1814,'TR-74',22106,NULL,NULL,NULL,'Bartın',1),(1815,'TR-75',22107,NULL,NULL,NULL,'Ardahan',1),(1816,'TR-76',22107,NULL,NULL,NULL,'Iğdır',1),(1817,'TR-77',22101,NULL,NULL,NULL,'Yalova',1),(1818,'TR-78',22106,NULL,NULL,NULL,'Karabük',1),(1819,'TR-79',22105,NULL,NULL,NULL,'Kilis',1),(1820,'TR-80',22104,NULL,NULL,NULL,'Osmaniye',1),(1821,'TR-81',22106,NULL,NULL,NULL,'Düzce',1),(1822,'CU-PRI',7701,NULL,NULL,NULL,'Pinar del Rio',1),(1823,'CU-ART',7701,NULL,NULL,NULL,'Artemisa',1),(1824,'CU-HAB',7701,NULL,NULL,NULL,'La Habana',1),(1825,'CU-MYB',7701,NULL,NULL,NULL,'Mayabeque',1),(1826,'CU-MTZ',7701,NULL,NULL,NULL,'Matanzas',1),(1827,'CU-IJV',7701,NULL,NULL,NULL,'Isla de la Juventud',1),(1828,'CU-VLC',7702,NULL,NULL,NULL,'Villa Calra',1),(1829,'CU-CFG',7702,NULL,NULL,NULL,'Cienfuegos',1),(1830,'CU-SSP',7702,NULL,NULL,NULL,'Sancti Spiritus',1),(1831,'CU-CAV',7702,NULL,NULL,NULL,'Ciego de Avila',1),(1832,'CU-CMG',7702,NULL,NULL,NULL,'Camagüey',1),(1833,'CU-LTU',7703,NULL,NULL,NULL,'Las Tunas',1),(1834,'CU-GRM',7703,NULL,NULL,NULL,'Granma',1),(1835,'CU-SCU',7703,NULL,NULL,NULL,'Santiago de Cuba',1),(1836,'CU-GTM',7703,NULL,NULL,NULL,'Guantanamo',1),(1837,'CU-HLG',7703,NULL,NULL,NULL,'Holguin',1);
/*!40000 ALTER TABLE `llx_c_departements` ENABLE KEYS */;
UNLOCK TABLES;

LOCK TABLES `llx_c_ecotaxe` WRITE;
/*!40000 ALTER TABLE `llx_c_ecotaxe` DISABLE KEYS */;
INSERT INTO `llx_c_ecotaxe` VALUES (1,'25040','PETIT APPAREILS MENAGERS',0.25000000,'Eco-systèmes',1,1),(2,'25050','TRES PETIT APPAREILS MENAGERS',0.08000000,'Eco-systèmes',1,1),(3,'32070','ECRAN POIDS < 5 KG',2.08000000,'Eco-systèmes',1,1),(4,'32080','ECRAN POIDS > 5 KG',1.25000000,'Eco-systèmes',1,1),(5,'32051','ORDINATEUR PORTABLE',0.42000000,'Eco-systèmes',1,1),(6,'32061','TABLETTE INFORMATIQUE',0.84000000,'Eco-systèmes',1,1),(7,'36011','ORDINATEUR FIXE (UC)',1.15000000,'Eco-systèmes',1,1),(8,'36021','IMPRIMANTES',0.83000000,'Eco-systèmes',1,1),(9,'36030','IT (INFORMATIQUE ET TELECOMS)',0.83000000,'Eco-systèmes',1,1),(10,'36040','PETIT IT (CLAVIERS / SOURIS)',0.08000000,'Eco-systèmes',1,1),(11,'36050','TELEPHONIE MOBILE',0.02000000,'Eco-systèmes',1,1),(12,'36060','CONNECTIQUE CABLES',0.02000000,'Eco-systèmes',1,1),(13,'45010','GROS MATERIEL GRAND PUBLIC (TELEAGRANDISSEURS)',1.67000000,'Eco-systèmes',1,1),(14,'45020','MOYEN MATERIEL GRAND PUBLIC (LOUPES ELECTRONIQUES)',0.42000000,'Eco-systèmes',1,1),(15,'45030','PETIT MATERIEL GRAND PUBLIC (VIE QUOTIDIENNE)',0.08000000,'Eco-systèmes',1,1),(16,'75030','JOUETS < 0,5 KG',0.08000000,'Eco-systèmes',1,1),(17,'75040','JOUETS ENTRE 0,5 KG ET 10 KG',0.17000000,'Eco-systèmes',1,1),(18,'74050','JOUETS > 10 KG',1.67000000,'Eco-systèmes',1,1),(19,'85010','EQUIPEMENT MEDICAL < 0,5 KG',0.08000000,'Eco-systèmes',1,1);
/*!40000 ALTER TABLE `llx_c_ecotaxe` ENABLE KEYS */;
UNLOCK TABLES;

LOCK TABLES `llx_c_effectif` WRITE;
/*!40000 ALTER TABLE `llx_c_effectif` DISABLE KEYS */;
INSERT INTO `llx_c_effectif` VALUES (0,'EF0','-',1,NULL),(1,'EF1-5','1 - 5',1,NULL),(2,'EF6-10','6 - 10',1,NULL),(3,'EF11-50','11 - 50',1,NULL),(4,'EF51-100','51 - 100',1,NULL),(5,'EF101-500','101 - 500',1,NULL),(6,'EF500-','> 500',1,NULL);
/*!40000 ALTER TABLE `llx_c_effectif` ENABLE KEYS */;
UNLOCK TABLES;

LOCK TABLES `llx_c_email_senderprofile` WRITE;
/*!40000 ALTER TABLE `llx_c_email_senderprofile` DISABLE KEYS */;
/*!40000 ALTER TABLE `llx_c_email_senderprofile` ENABLE KEYS */;
UNLOCK TABLES;

LOCK TABLES `llx_c_email_templates` WRITE;
/*!40000 ALTER TABLE `llx_c_email_templates` DISABLE KEYS */;
INSERT INTO `llx_c_email_templates` VALUES (1,0,'banque','thirdparty','',0,NULL,NULL,'2026-11-30 15:43:17','(YourSEPAMandate)',1,0,'isModEnabled(\"societe\") && isModEnabled(\"banque\") && isModEnabled(\"prelevement\")',0,NULL,NULL,NULL,NULL,'__(YourSEPAMandate)__','0','__(Hello)__,<br><br>\n\n__(FindYourSEPAMandate)__ :<br>\n__MYCOMPANY_NAME__<br>\n__MYCOMPANY_FULLADDRESS__<br><br>\n__(Sincerely)__<br>\\__SENDEREMAIL_SIGNATURE__',NULL),(2,0,'adherent','member','',0,NULL,NULL,'2026-11-30 15:43:17','(SendingEmailOnAutoSubscription)',10,0,'isModEnabled(\"adherent\")',1,NULL,NULL,NULL,NULL,'[__[MAIN_INFO_SOCIETE_NOM]__] __(YourMembershipRequestWasReceived)__','0','__(Hello)__ __MEMBER_FULLNAME__,<br><br>\n\n__(ThisIsContentOfYourMembershipRequestWasReceived)__<br>\n<br>__ONLINE_PAYMENT_TEXT_AND_URL__<br>\n<br><br>\n__(Sincerely)__<br>__SENDEREMAIL_SIGNATURE__',NULL),(3,0,'adherent','member','',0,NULL,NULL,'2026-11-30 15:43:17','(SendingEmailOnMemberValidation)',20,0,'isModEnabled(\"adherent\")',1,NULL,NULL,NULL,NULL,'[__[MAIN_INFO_SOCIETE_NOM]__] __(YourMembershipWasValidated)__','0','__(Hello)__ __MEMBER_FULLNAME__,<br><br>\n\n__(ThisIsContentOfYourMembershipWasValidated)__<br>__(FirstName)__ : __MEMBER_FIRSTNAME__<br>__(LastName)__ : __MEMBER_LASTNAME__<br>__(ID)__ : __MEMBER_ID__<br>\n<br>__ONLINE_PAYMENT_TEXT_AND_URL__<br>\n<br><br>\n__(Sincerely)__<br>__SENDEREMAIL_SIGNATURE__',NULL),(4,0,'adherent','member','',0,NULL,NULL,'2026-11-30 15:43:17','(SendingEmailOnNewSubscription)',30,0,'isModEnabled(\"adherent\")',1,NULL,NULL,NULL,NULL,'[__[MAIN_INFO_SOCIETE_NOM]__] __(YourSubscriptionWasRecorded)__','1','__(Hello)__ __MEMBER_FULLNAME__,<br><br>\n\n__(ThisIsContentOfYourSubscriptionWasRecorded)__<br>\n\n<br><br>\n__(Sincerely)__<br>__SENDEREMAIL_SIGNATURE__',NULL),(5,0,'adherent','member','',0,NULL,NULL,'2026-11-30 15:43:17','(SendingReminderForExpiredSubscription)',40,0,'isModEnabled(\"adherent\")',1,NULL,NULL,NULL,NULL,'[__[MAIN_INFO_SOCIETE_NOM]__] __(SubscriptionReminderEmail)__','0','__(Hello)__ __MEMBER_FULLNAME__,<br><br>\n\n__(ThisIsContentOfSubscriptionReminderEmail)__<br>\n<br>__ONLINE_PAYMENT_TEXT_AND_URL__<br>\n<br><br>\n__(Sincerely)__<br>__SENDEREMAIL_SIGNATURE__',NULL),(6,0,'adherent','member','',0,NULL,NULL,'2026-11-30 15:43:17','(SendingEmailOnCancelation)',50,0,'isModEnabled(\"adherent\")',1,NULL,NULL,NULL,NULL,'[__[MAIN_INFO_SOCIETE_NOM]__] __(YourMembershipWasCanceled)__','0','__(Hello)__ __MEMBER_FULLNAME__,<br><br>\n\n__(YourMembershipWasCanceled)__<br>\n<br><br>\n__(Sincerely)__<br>__SENDEREMAIL_SIGNATURE__',NULL),(7,0,'adherent','member','',0,NULL,NULL,'2026-11-30 15:43:17','(SendingAnEMailToMember)',60,0,'isModEnabled(\"adherent\")',1,NULL,NULL,NULL,NULL,'[__[MAIN_INFO_SOCIETE_NOM]__] __(CardContent)__','0','__(Hello)__,<br><br>\n\n__(ThisIsContentOfYourCard)__<br>\n__(ID)__ : __ID__<br>\n__(Civility)__ : __MEMBER_CIVILITY__<br>\n__(Firstname)__ : __MEMBER_FIRSTNAME__<br>\n__(Lastname)__ : __MEMBER_LASTNAME__<br>\n__(Fullname)__ : __MEMBER_FULLNAME__<br>\n__(Company)__ : __MEMBER_COMPANY__<br>\n__(Address)__ : __MEMBER_ADDRESS__<br>\n__(Zip)__ : __MEMBER_ZIP__<br>\n__(Town)__ : __MEMBER_TOWN__<br>\n__(Country)__ : __MEMBER_COUNTRY__<br>\n__(Email)__ : __MEMBER_EMAIL__<br>\n__(Birthday)__ : __MEMBER_BIRTH__<br>\n__(Photo)__ : __MEMBER_PHOTO__<br>\n__(Login)__ : __MEMBER_LOGIN__<br>\n__(Phone)__ : __MEMBER_PHONE__<br>\n__(PhonePerso)__ : __MEMBER_PHONEPRO__<br>\n__(PhoneMobile)__ : __MEMBER_PHONEMOBILE__<br><br>\n__(Sincerely)__<br>__SENDEREMAIL_SIGNATURE__',NULL),(8,0,'recruitment','recruitmentcandidature_send','',0,NULL,NULL,'2026-11-30 15:43:17','(AnswerCandidature)',100,0,'isModEnabled(\"recruitment\")',1,NULL,NULL,NULL,NULL,'[__[MAIN_INFO_SOCIETE_NOM]__] __(YourCandidature)__','0','__(Hello)__ __CANDIDATE_FULLNAME__,<br><br>\n\n__(YourCandidatureAnswerMessage)__<br>__ONLINE_INTERVIEW_SCHEDULER_TEXT_AND_URL__\n<br><br>\n__(Sincerely)__<br>__SENDEREMAIL_SIGNATURE__',NULL),(9,0,'','conferenceorbooth','',0,NULL,NULL,'2026-11-30 15:43:17','(EventOrganizationEmailAskConf)',10,0,'1',1,NULL,NULL,NULL,NULL,'[__[MAIN_INFO_SOCIETE_NOM]__] __(EventOrganizationEmailAskConf)__',NULL,'__(Hello)__,<br /><br />__(OrganizationEventConfRequestWasReceived)__<br /><br /><br />__(Sincerely)__<br />__SENDEREMAIL_SIGNATURE__',NULL),(10,0,'','conferenceorbooth','',0,NULL,NULL,'2026-11-30 15:43:17','(EventOrganizationEmailAskBooth)',20,0,'1',1,NULL,NULL,NULL,NULL,'[__[MAIN_INFO_SOCIETE_NOM]__] __(EventOrganizationEmailAskBooth)__',NULL,'__(Hello)__,<br /><br />__(OrganizationEventBoothRequestWasReceived)__<br /><br /><br />__(Sincerely)__<br />__SENDEREMAIL_SIGNATURE__',NULL),(11,0,'','conferenceorbooth','',0,NULL,NULL,'2026-11-30 15:43:17','(EventOrganizationEmailBoothPayment)',30,0,'1',1,NULL,NULL,NULL,NULL,'[__[MAIN_INFO_SOCIETE_NOM]__] __(EventOrganizationEmailBoothPayment)__',NULL,'__(Hello)__,<br /><br />__(OrganizationEventPaymentOfBoothWasReceived)__<br /><br /><br />__(Sincerely)__<br />__SENDEREMAIL_SIGNATURE__',NULL),(12,0,'','conferenceorbooth','',0,NULL,NULL,'2026-11-30 15:43:17','(EventOrganizationEmailRegistrationPayment)',40,0,'1',1,NULL,NULL,NULL,NULL,'[__[MAIN_INFO_SOCIETE_NOM]__] __(EventOrganizationEmailRegistrationPayment)__',NULL,'__(Hello)__,<br /><br />__(OrganizationEventPaymentOfRegistrationWasReceived)__<br /><br />__(Sincerely)__<br />__SENDEREMAIL_SIGNATURE__',NULL),(13,0,'','conferenceorbooth','',0,NULL,NULL,'2026-11-30 15:43:17','(EventOrganizationMassEmailAttendees)',50,0,'1',1,NULL,NULL,NULL,NULL,'[__[MAIN_INFO_SOCIETE_NOM]__] __(EventOrganizationMassEmailAttendees)__',NULL,'__(Hello)__,<br /><br />__(OrganizationEventBulkMailToAttendees)__<br /><br />__(Sincerely)__<br />__SENDEREMAIL_SIGNATURE__',NULL),(14,0,'','conferenceorbooth','',0,NULL,NULL,'2026-11-30 15:43:17','(EventOrganizationMassEmailSpeakers)',60,0,'1',1,NULL,NULL,NULL,NULL,'[__[MAIN_INFO_SOCIETE_NOM]__] __(EventOrganizationMassEmailSpeakers)__',NULL,'__(Hello)__,<br /><br />__(OrganizationEventBulkMailToSpeakers)__<br /><br />__(Sincerely)__<br />__SENDEREMAIL_SIGNATURE__',NULL),(15,0,'partnership','partnership_send','',0,NULL,NULL,'2026-11-30 15:43:17','(SendingEmailOnPartnershipWillSoonBeCanceled)',100,0,'1',1,NULL,NULL,NULL,NULL,'[__[MAIN_INFO_SOCIETE_NOM]__] - __(YourPartnershipWillSoonBeCanceledTopic)__','0','<body>\n <p>__(Hello)__,<br><br>\n__(YourPartnershipWillSoonBeCanceledContent)__</p>\n<br />\n\n<br />\n\n            __(Sincerely)__ <br />\n            __[MAIN_INFO_SOCIETE_NOM]__ <br />\n </body>\n',NULL),(16,0,'partnership','partnership_send','',0,NULL,NULL,'2026-11-30 15:43:17','(SendingEmailOnPartnershipCanceled)',100,0,'1',1,NULL,NULL,NULL,NULL,'[__[MAIN_INFO_SOCIETE_NOM]__] - __(YourPartnershipCanceledTopic)__','0','<body>\n <p>__(Hello)__,<br><br>\n__(YourPartnershipCanceledContent)__</p>\n<br />\n\n<br />\n\n            __(Sincerely)__ <br />\n            __[MAIN_INFO_SOCIETE_NOM]__ <br />\n </body>\n',NULL),(17,0,'partnership','partnership_send','',0,NULL,NULL,'2026-11-30 15:43:17','(SendingEmailOnPartnershipRefused)',100,0,'1',1,NULL,NULL,NULL,NULL,'[__[MAIN_INFO_SOCIETE_NOM]__] - __(YourPartnershipRefusedTopic)__','0','<body>\n <p>__(Hello)__,<br><br>\n__(YourPartnershipRefusedContent)__</p>\n<br />\n\n<br />\n\n            __(Sincerely)__ <br />\n            __[MAIN_INFO_SOCIETE_NOM]__ <br />\n </body>\n',NULL),(18,0,'partnership','partnership_send','',0,NULL,NULL,'2026-11-30 15:43:17','(SendingEmailOnPartnershipAccepted)',100,0,'1',1,NULL,NULL,NULL,NULL,'[__[MAIN_INFO_SOCIETE_NOM]__] - __(YourPartnershipAcceptedTopic)__','0','<body>\n <p>__(Hello)__,<br><br>\n__(YourPartnershipAcceptedContent)__</p>\n<br />\n\n<br />\n\n            __(Sincerely)__ <br />\n            __[MAIN_INFO_SOCIETE_NOM]__ <br />\n </body>\n',NULL),(19,0,'supplier_invoice','invoice_supplier_send','',0,NULL,NULL,'2026-11-30 15:43:17','(SendingReminderEmailOnUnpaidSupplierInvoice)',100,0,'isModEnabled(\"supplier_invoice\")',1,NULL,NULL,NULL,NULL,'[__[MAIN_INFO_SOCIETE_NOM]__] - __(SupplierInvoice)__','0','__(Hello)__,<br /><br />__(SupplierInvoiceUnpaidContent)__<br />__URL_SUPPLIER_INVOICE__<br /><br />__(Sincerely)__<br />__SENDEREMAIL_SIGNATURE__',NULL);
/*!40000 ALTER TABLE `llx_c_email_templates` ENABLE KEYS */;
UNLOCK TABLES;

LOCK TABLES `llx_c_field_list` WRITE;
/*!40000 ALTER TABLE `llx_c_field_list` DISABLE KEYS */;
/*!40000 ALTER TABLE `llx_c_field_list` ENABLE KEYS */;
UNLOCK TABLES;

LOCK TABLES `llx_c_format_cards` WRITE;
/*!40000 ALTER TABLE `llx_c_format_cards` DISABLE KEYS */;
INSERT INTO `llx_c_format_cards` VALUES (1,'5160','Avery-5160, WL-875WX','letter','P','mm',5.58165000,12.70000000,3,10,3.55600000,0.00000000,65.87490000,25.40000000,7,0.00000000,0.00000000,1),(2,'5161','Avery-5161, WL-75WX','letter','P','mm',4.44500000,12.70000000,2,10,3.96800000,0.00000000,101.60000000,25.40000000,7,0.00000000,0.00000000,1),(3,'5162','Avery-5162, WL-100WX','letter','P','mm',3.87350000,22.35200000,2,7,4.95400000,0.00000000,101.60000000,33.78100000,8,0.00000000,0.00000000,1),(4,'5163','Avery-5163, WL-125WX','letter','P','mm',4.57200000,12.70000000,2,5,3.55600000,0.00000000,101.60000000,50.80000000,10,0.00000000,0.00000000,1),(5,'5164','Avery-5164 (inch)','letter','P','in',0.14800000,0.50000000,2,3,0.20310000,0.00000000,4.00000000,3.33000000,12,0.00000000,0.00000000,0),(6,'8600','Avery-8600','letter','P','mm',7.10000000,19.00000000,3,10,9.50000000,3.10000000,66.60000000,25.40000000,7,0.00000000,0.00000000,1),(7,'99012','DYMO 99012 89*36mm','custom','L','mm',1.00000000,1.00000000,1,1,0.00000000,0.00000000,36.00000000,89.00000000,10,36.00000000,89.00000000,1),(8,'99014','DYMO 99014 101*54mm','custom','L','mm',1.00000000,1.00000000,1,1,0.00000000,0.00000000,54.00000000,101.00000000,10,54.00000000,101.00000000,1),(9,'AVERYC32010','Avery-C32010','A4','P','mm',15.00000000,13.00000000,2,5,10.00000000,0.00000000,85.00000000,54.00000000,10,0.00000000,0.00000000,1),(10,'CARD','Dolibarr Business cards','A4','P','mm',15.00000000,15.00000000,2,5,0.00000000,0.00000000,85.00000000,54.00000000,10,0.00000000,0.00000000,1),(11,'L7163','Avery-L7163','A4','P','mm',5.00000000,15.00000000,2,7,2.50000000,0.00000000,99.10000000,38.10000000,8,0.00000000,0.00000000,1);
/*!40000 ALTER TABLE `llx_c_format_cards` ENABLE KEYS */;
UNLOCK TABLES;

LOCK TABLES `llx_c_forme_juridique` WRITE;
/*!40000 ALTER TABLE `llx_c_forme_juridique` DISABLE KEYS */;
INSERT INTO `llx_c_forme_juridique` VALUES (1,0,0,'-',0,1,NULL,0),(2,2301,23,'Monotributista',0,1,NULL,0),(3,2302,23,'Sociedad Civil',0,1,NULL,0),(4,2303,23,'Sociedades Comerciales',0,1,NULL,0),(5,2304,23,'Sociedades de Hecho',0,1,NULL,0),(6,2305,23,'Sociedades Irregulares',0,1,NULL,0),(7,2306,23,'Sociedad Colectiva',0,1,NULL,0),(8,2307,23,'Sociedad en Comandita Simple',0,1,NULL,0),(9,2308,23,'Sociedad de Capital e Industria',0,1,NULL,0),(10,2309,23,'Sociedad Accidental o en participación',0,1,NULL,0),(11,2310,23,'Sociedad de Responsabilidad Limitada',0,1,NULL,0),(12,2311,23,'Sociedad Anónima',0,1,NULL,0),(13,2312,23,'Sociedad Anónima con Participación Estatal Mayoritaria',0,1,NULL,0),(14,2313,23,'Sociedad en Comandita por Acciones (arts. 315 a 324, LSC)',0,1,NULL,0),(15,4100,41,'GmbH - Gesellschaft mit beschränkter Haftung',0,1,NULL,0),(16,4101,41,'GesmbH - Gesellschaft mit beschränkter Haftung',0,1,NULL,0),(17,4102,41,'AG - Aktiengesellschaft',0,1,NULL,0),(18,4103,41,'EWIV - Europäische wirtschaftliche Interessenvereinigung',0,1,NULL,0),(19,4104,41,'KEG - Kommanditerwerbsgesellschaft',0,1,NULL,0),(20,4105,41,'OEG - Offene Erwerbsgesellschaft',0,1,NULL,0),(21,4106,41,'OHG - Offene Handelsgesellschaft',0,1,NULL,0),(22,4107,41,'AG & Co KG - Kommanditgesellschaft',0,1,NULL,0),(23,4108,41,'GmbH & Co KG - Kommanditgesellschaft',0,1,NULL,0),(24,4109,41,'KG - Kommanditgesellschaft',0,1,NULL,0),(25,4110,41,'OG - Offene Gesellschaft',0,1,NULL,0),(26,4111,41,'GbR - Gesellschaft nach bürgerlichem Recht',0,1,NULL,0),(27,4112,41,'GesbR - Gesellschaft nach bürgerlichem Recht',0,1,NULL,0),(28,4113,41,'GesnbR - Gesellschaft nach bürgerlichem Recht',0,1,NULL,0),(29,4114,41,'e.U. - eingetragener Einzelunternehmer',0,1,NULL,0),(30,4115,41,'FlexKapG - Flexible Kapitalgesellschaft',0,1,NULL,0),(31,200,2,'Indépendant',0,1,NULL,0),(32,201,2,'SRL - Société à responsabilité limitée',0,1,NULL,0),(33,202,2,'SA   - Société Anonyme',0,1,NULL,0),(34,203,2,'SCRL - Société coopérative à responsabilité limitée',0,1,NULL,0),(35,204,2,'ASBL - Association sans but Lucratif',0,1,NULL,0),(36,205,2,'SCRI - Société coopérative à responsabilité illimitée',0,1,NULL,0),(37,206,2,'SCS  - Société en commandite simple',0,1,NULL,0),(38,207,2,'SCA  - Société en commandite par action',0,1,NULL,0),(39,208,2,'SNC  - Société en nom collectif',0,1,NULL,0),(40,209,2,'GIE  - Groupement d intérêt économique',0,1,NULL,0),(41,210,2,'GEIE - Groupement européen d intérêt économique',0,1,NULL,0),(42,220,2,'Eenmanszaak',0,1,NULL,0),(43,221,2,'BVBA - Besloten vennootschap met beperkte aansprakelijkheid',0,1,NULL,0),(44,222,2,'NV   - Naamloze Vennootschap',0,1,NULL,0),(45,223,2,'CVBA - Coöperatieve vennootschap met beperkte aansprakelijkheid',0,1,NULL,0),(46,224,2,'VZW  - Vereniging zonder winstoogmerk',0,1,NULL,0),(47,225,2,'CVOA - Coöperatieve vennootschap met onbeperkte aansprakelijkheid ',0,1,NULL,0),(48,226,2,'GCV  - Gewone commanditaire vennootschap',0,1,NULL,0),(49,227,2,'Comm.VA - Commanditaire vennootschap op aandelen',0,1,NULL,0),(50,228,2,'VOF  - Vennootschap onder firma',0,1,NULL,0),(51,229,2,'VS0  - Vennootschap met sociaal oogmerk',0,1,NULL,0),(52,9,1,'Organisme de placement collectif en valeurs mobilières sans personnalité morale',0,1,NULL,0),(53,10,1,'Entrepreneur individuel',0,1,NULL,0),(54,21,1,'Indivision',0,1,NULL,0),(55,22,1,'Société créée de fait',0,1,NULL,0),(56,23,1,'Société en participation',0,1,NULL,0),(57,24,1,'Fiducie',0,1,NULL,0),(58,27,1,'Paroisse hors zone concordataire',0,1,NULL,0),(59,28,1,'Assujetti unique à la TVA',0,1,NULL,0),(60,29,1,'Autre groupement de droit privé non doté de la personnalité morale',0,1,NULL,0),(61,31,1,'Personne morale de droit étranger, immatriculée au RCS',0,1,NULL,0),(62,32,1,'Personne morale de droit étranger, non immatriculée au RCS',0,1,NULL,0),(63,41,1,'Etablissement public ou régie à caractère industriel ou commercial',0,1,NULL,0),(64,51,1,'Société coopérative commerciale particulière',0,1,NULL,0),(65,52,1,'Société en nom collectif',0,1,NULL,0),(66,53,1,'Société en commandite',0,1,NULL,0),(67,54,1,'Société à responsabilité limitée (SARL)',0,1,NULL,0),(68,55,1,'Société anonyme à conseil d\'administration',0,1,NULL,0),(69,56,1,'Société anonyme à directoire',0,1,NULL,0),(70,57,1,'Société par actions simplifiée (SAS)',0,1,NULL,0),(71,58,1,'Société européenne',0,1,NULL,0),(72,61,1,'Caisse d\'épargne et de prévoyance',0,1,NULL,0),(73,62,1,'Groupement d\'intérêt économique (GIE)',0,1,NULL,0),(74,63,1,'Société coopérative agricole',0,1,NULL,0),(75,64,1,'Société d\'assurance mutuelle',0,1,NULL,0),(76,65,1,'Société civile',0,1,NULL,0),(77,66,1,'Société publiques locales',0,1,NULL,0),(78,69,1,'Autre personne morale de droit privé inscrite au RCS',0,1,NULL,0),(79,71,1,'Administration de l état',0,1,NULL,0),(80,72,1,'Collectivité territoriale',0,1,NULL,0),(81,73,1,'Etablissement public administratif',0,1,NULL,0),(82,74,1,'Personne morale de droit public administratif',0,1,NULL,0),(83,81,1,'Organisme gérant régime de protection social à adhésion obligatoire',0,1,NULL,0),(84,82,1,'Organisme mutualiste',0,1,NULL,0),(85,83,1,'Comité d entreprise',0,1,NULL,0),(86,84,1,'Organisme professionnel',0,1,NULL,0),(87,85,1,'Organisme de retraite à adhésion non obligatoire',0,1,NULL,0),(88,91,1,'Syndicat de propriétaires',0,1,NULL,0),(89,92,1,'Association loi 1901 ou assimilé',0,1,NULL,0),(90,93,1,'Fondation',0,1,NULL,0),(91,99,1,'Autre personne morale de droit privé',0,1,NULL,0),(92,500,5,'GmbH - Gesellschaft mit beschränkter Haftung',0,1,NULL,0),(93,501,5,'AG - Aktiengesellschaft ',0,1,NULL,0),(94,502,5,'GmbH&Co. KG - Gesellschaft mit beschränkter Haftung & Compagnie Kommanditgesellschaft',0,1,NULL,0),(95,503,5,'Gewerbe - Personengesellschaft',0,1,NULL,0),(96,504,5,'UG - Unternehmergesellschaft -haftungsbeschränkt-',0,1,NULL,0),(97,505,5,'GbR - Gesellschaft des bürgerlichen Rechts',0,1,NULL,0),(98,506,5,'KG - Kommanditgesellschaft',0,1,NULL,0),(99,507,5,'Ltd. - Limited Company',0,1,NULL,0),(100,508,5,'OHG - Offene Handelsgesellschaft',0,1,NULL,0),(101,509,5,'eG - eingetragene Genossenschaft',0,1,NULL,0),(102,510,5,'e.V. - eingetragener Verein',0,1,NULL,0),(103,8001,80,'Aktieselvskab A/S',0,1,NULL,0),(104,8002,80,'Anparts Selvskab ApS',0,1,NULL,0),(105,8003,80,'Personlig ejet selvskab',0,1,NULL,0),(106,8004,80,'Iværksætterselvskab IVS',0,1,NULL,0),(107,8005,80,'Interessentskab I/S',0,1,NULL,0),(108,8006,80,'Holdingselskab',0,1,NULL,0),(109,8007,80,'Selskab Med Begrænset Hæftelse SMBA',0,1,NULL,0),(110,8008,80,'Kommanditselskab K/S',0,1,NULL,0),(111,8009,80,'SPE-selskab',0,1,NULL,0),(112,8010,80,'Forening med begrænset ansvar (f.m.b.a.)',0,1,NULL,0),(113,8011,80,'Frivillig forening',0,1,NULL,0),(114,8012,80,'Almindelig forening',0,1,NULL,0),(115,8013,80,'Andelsboligforening',0,1,NULL,0),(116,8014,80,'Særlig forening',0,1,NULL,0),(117,10201,102,'Ατομική επιχείρηση',0,1,NULL,0),(118,10202,102,'Εταιρική  επιχείρηση',0,1,NULL,0),(119,10203,102,'Ομόρρυθμη Εταιρεία Ο.Ε',0,1,NULL,0),(120,10204,102,'Ετερόρρυθμη Εταιρεία Ε.Ε',0,1,NULL,0),(121,10205,102,'Εταιρεία Περιορισμένης Ευθύνης Ε.Π.Ε',0,1,NULL,0),(122,10206,102,'Ανώνυμη Εταιρεία Α.Ε',0,1,NULL,0),(123,10207,102,'Ανώνυμη ναυτιλιακή εταιρεία Α.Ν.Ε',0,1,NULL,0),(124,10208,102,'Συνεταιρισμός',0,1,NULL,0),(125,10209,102,'Συμπλοιοκτησία',0,1,NULL,0),(126,301,3,'Società semplice',0,1,NULL,0),(127,302,3,'Società in nome collettivo s.n.c.',0,1,NULL,0),(128,303,3,'Società in accomandita semplice s.a.s.',0,1,NULL,0),(129,304,3,'Società per azioni s.p.a.',0,1,NULL,0),(130,305,3,'Società a responsabilità limitata s.r.l.',0,1,NULL,0),(131,306,3,'Società in accomandita per azioni s.a.p.a.',0,1,NULL,0),(132,307,3,'Società cooperativa a r.l.',0,1,NULL,0),(133,308,3,'Società consortile',0,1,NULL,0),(134,309,3,'Società europea',0,1,NULL,0),(135,310,3,'Società cooperativa europea',0,1,NULL,0),(136,311,3,'Società unipersonale',0,1,NULL,0),(137,312,3,'Società di professionisti',0,1,NULL,0),(138,313,3,'Società di fatto',0,1,NULL,0),(139,315,3,'Società apparente',0,1,NULL,0),(140,316,3,'Impresa individuale ',0,1,NULL,0),(141,317,3,'Impresa coniugale',0,1,NULL,0),(142,318,3,'Impresa familiare',0,1,NULL,0),(143,319,3,'Consorzio cooperativo',0,1,NULL,0),(144,320,3,'Società cooperativa sociale',0,1,NULL,0),(145,321,3,'Società cooperativa di consumo',0,1,NULL,0),(146,322,3,'Società cooperativa agricola',0,1,NULL,0),(147,323,3,'A.T.I. Associazione temporanea di imprese',0,1,NULL,0),(148,324,3,'R.T.I. Raggruppamento temporaneo di imprese',0,1,NULL,0),(149,325,3,'Studio associato',0,1,NULL,0),(150,600,6,'Raison Individuelle',0,1,NULL,0),(151,601,6,'Société Simple',0,1,NULL,0),(152,602,6,'Société en nom collectif',0,1,NULL,0),(153,603,6,'Société en commandite',0,1,NULL,0),(154,604,6,'Société anonyme (SA)',0,1,NULL,0),(155,605,6,'Société en commandite par actions',0,1,NULL,0),(156,606,6,'Société à responsabilité limitée (SARL)',0,1,NULL,0),(157,607,6,'Société coopérative',0,1,NULL,0),(158,608,6,'Association',0,1,NULL,0),(159,609,6,'Fondation',0,1,NULL,0),(160,700,7,'Sole Trader',0,1,NULL,0),(161,701,7,'Partnership',0,1,NULL,0),(162,702,7,'Private Limited Company by shares (LTD)',0,1,NULL,0),(163,703,7,'Public Limited Company',0,1,NULL,0),(164,704,7,'Workers Cooperative',0,1,NULL,0),(165,705,7,'Limited Liability Partnership',0,1,NULL,0),(166,706,7,'Franchise',0,1,NULL,0),(167,1000,10,'Société à responsabilité limitée (SARL)',0,1,NULL,0),(168,1001,10,'Société en Nom Collectif (SNC)',0,1,NULL,0),(169,1002,10,'Société en Commandite Simple (SCS)',0,1,NULL,0),(170,1003,10,'société en participation',0,1,NULL,0),(171,1004,10,'Société Anonyme (SA)',0,1,NULL,0),(172,1005,10,'Société Unipersonnelle à Responsabilité Limitée (SUARL)',0,1,NULL,0),(173,1006,10,'Groupement d\'intérêt économique (GEI)',0,1,NULL,0),(174,1007,10,'Groupe de sociétés',0,1,NULL,0),(175,1701,17,'Eenmanszaak',0,1,NULL,0),(176,1702,17,'Maatschap',0,1,NULL,0),(177,1703,17,'Vennootschap onder firma',0,1,NULL,0),(178,1704,17,'Commanditaire vennootschap',0,1,NULL,0),(179,1705,17,'Besloten vennootschap (BV)',0,1,NULL,0),(180,1706,17,'Naamloze Vennootschap (NV)',0,1,NULL,0),(181,1707,17,'Vereniging',0,1,NULL,0),(182,1708,17,'Stichting',0,1,NULL,0),(183,1709,17,'Coöperatie met beperkte aansprakelijkheid (BA)',0,1,NULL,0),(184,1710,17,'Coöperatie met uitgesloten aansprakelijkheid (UA)',0,1,NULL,0),(185,1711,17,'Coöperatie met wettelijke aansprakelijkheid (WA)',0,1,NULL,0),(186,1712,17,'Onderlinge waarborgmaatschappij',0,1,NULL,0),(187,401,4,'Empresario Individual',0,1,NULL,0),(188,402,4,'Comunidad de Bienes',0,1,NULL,0),(189,403,4,'Sociedad Civil',0,1,NULL,0),(190,404,4,'Sociedad Colectiva',0,1,NULL,0),(191,405,4,'Sociedad Limitada',0,1,NULL,0),(192,406,4,'Sociedad Anónima',0,1,NULL,0),(193,407,4,'Sociedad Comanditaria por Acciones',0,1,NULL,0),(194,408,4,'Sociedad Comanditaria Simple',0,1,NULL,0),(195,409,4,'Sociedad Laboral',0,1,NULL,0),(196,410,4,'Sociedad Cooperativa',0,1,NULL,0),(197,411,4,'Sociedad de Garantía Recíproca',0,1,NULL,0),(198,412,4,'Entidad de Capital-Riesgo',0,1,NULL,0),(199,413,4,'Agrupación de Interés Económico',0,1,NULL,0),(200,414,4,'Sociedad de Inversión Mobiliaria',0,1,NULL,0),(201,415,4,'Agrupación sin Ánimo de Lucro',0,1,NULL,0),(202,15201,152,'Mauritius Private Company Limited By Shares',0,1,NULL,0),(203,15202,152,'Mauritius Company Limited By Guarantee',0,1,NULL,0),(204,15203,152,'Mauritius Public Company Limited By Shares',0,1,NULL,0),(205,15204,152,'Mauritius Foreign Company',0,1,NULL,0),(206,15205,152,'Mauritius GBC1 (Offshore Company)',0,1,NULL,0),(207,15206,152,'Mauritius GBC2 (International Company)',0,1,NULL,0),(208,15207,152,'Mauritius General Partnership',0,1,NULL,0),(209,15208,152,'Mauritius Limited Partnership',0,1,NULL,0),(210,15209,152,'Mauritius Sole Proprietorship',0,1,NULL,0),(211,15210,152,'Mauritius Trusts',0,1,NULL,0),(212,15401,154,'601 - General de Ley Personas Morales',0,1,NULL,0),(213,15402,154,'603 - Personas Morales con Fines no Lucrativos',0,1,NULL,0),(214,15403,154,'605 - Sueldos y Salarios e Ingresos Asimilados a Salarios',0,1,NULL,0),(215,15404,154,'606 - Arrendamiento',0,1,NULL,0),(216,15405,154,'607 - Régimen de Enajenación o Adquisición de Bienes',0,1,NULL,0),(217,15406,154,'608 - Demás ingresos',0,1,NULL,0),(218,15407,154,'610 - Residentes en el Extranjero sin Establecimiento Permanente en México',0,1,NULL,0),(219,15408,154,'611 - Ingresos por Dividendos (socios y accionistas)',0,1,NULL,0),(220,15409,154,'612 - Personas Físicas con Actividades Empresariales y Profesionales',0,1,NULL,0),(221,15410,154,'614 - Ingresos por intereses',0,1,NULL,0),(222,15411,154,'615 - Régimen de los ingresos por obtención de premios',0,1,NULL,0),(223,15412,154,'616 - Sin obligaciones fiscales',0,1,NULL,0),(224,15413,154,'620 - Sociedades Cooperativas de Producción que optan por diferir sus ingresos',0,1,NULL,0),(225,15414,154,'621 - Incorporación Fiscal',0,1,NULL,0),(226,15415,154,'622 - Actividades Agrícolas, Ganaderas, Silvícolas y Pesqueras',0,1,NULL,0),(227,15416,154,'623 - Opcional para Grupos de Sociedades',0,1,NULL,0),(228,15417,154,'624 - Coordinados',0,1,NULL,0),(229,15418,154,'625 - Régimen de las Actividades Empresariales con ingresos a través de Plataformas Tecnológicas',0,1,NULL,0),(230,15419,154,'626 - Régimen Simplificado de Confianza',0,1,NULL,0),(231,14001,140,'Entreprise individuelle',0,1,NULL,0),(232,14002,140,'Société en nom collectif (SENC)',0,1,NULL,0),(233,14003,140,'Société en commandite simple (SECS)',0,1,NULL,0),(234,14004,140,'Société en commandite par actions (SECA)',0,1,NULL,0),(235,14005,140,'Société à responsabilité limitée (SARL)',0,1,NULL,0),(236,14006,140,'Société anonyme (SA)',0,1,NULL,0),(237,14007,140,'Société coopérative (SC)',0,1,NULL,0),(238,14008,140,'Société européenne (SE)',0,1,NULL,0),(239,14009,140,'Société à responsabilité limitée simplifiée (SARL-S)',0,1,NULL,0),(240,18801,188,'AFJ - Alte forme juridice',0,1,NULL,0),(241,18802,188,'ASF - Asociatie familialã',0,1,NULL,0),(242,18803,188,'CON - Concesiune',0,1,NULL,0),(243,18804,188,'CRL - Soc civilã profesionala cu pers. juridica si rãspundere limitata (SPRL)',0,1,NULL,0),(244,18805,188,'INC - Închiriere',0,1,NULL,0),(245,18806,188,'LOC - Locaţie de gestiune',0,1,NULL,0),(246,18807,188,'OC1 - Organizaţie cooperatistã meşteşugãreascã',0,1,NULL,0),(247,18808,188,'OC2 - Organizaţie cooperatistã de consum',0,1,NULL,0),(248,18809,188,'OC3 - Organizaţie cooperatistã de credit',0,1,NULL,0),(249,18810,188,'PFA - Persoanã fizicã independentã',0,1,NULL,0),(250,18811,188,'RA - Regie autonomã',0,1,NULL,0),(251,18812,188,'SA - Societate comercialã pe acţiuni',0,1,NULL,0),(252,18813,188,'SCS - Societate comercialã în comanditã simplã',0,1,NULL,0),(253,18814,188,'SNC - Societate comercialã în nume colectiv',0,1,NULL,0),(254,18815,188,'SPI - Societate profesionala practicieni in insolventa (SPPI)',0,1,NULL,0),(255,18816,188,'SRL - Societate comercialã cu rãspundere limitatã',0,1,NULL,0),(256,18817,188,'URL - Intreprindere profesionala unipersonala cu rãspundere limitata (IPURL)',0,1,NULL,0),(257,17801,178,'Empresa individual',0,1,NULL,0),(258,17802,178,'Asociación General',0,1,NULL,0),(259,17803,178,'Sociedad de Responsabilidad Limitada',0,1,NULL,0),(260,17804,178,'Sociedad Civil',0,1,NULL,0),(261,17805,178,'Sociedad Anónima',0,1,NULL,0),(262,1300,13,'Personne physique',0,1,NULL,0),(263,1301,13,'Société à responsabilité limitée (SARL)',0,1,NULL,0),(264,1302,13,'Entreprise unipersonnelle à responsabilité limitée (EURL)',0,1,NULL,0),(265,1303,13,'Société en Nom Collectif (SNC)',0,1,NULL,0),(266,1304,13,'société par actions (SPA)',0,1,NULL,0),(267,1305,13,'Société en Commandite Simple (SCS)',0,1,NULL,0),(268,1306,13,'Société en commandite par actions (SCA)',0,1,NULL,0),(269,1307,13,'Société en participation',0,1,NULL,0),(270,1308,13,'Groupe de sociétés',0,1,NULL,0),(271,2001,20,'Aktiebolag',0,1,NULL,0),(272,2002,20,'Publikt aktiebolag (AB publ)',0,1,NULL,0),(273,2003,20,'Ekonomisk förening (ek. för.)',0,1,NULL,0),(274,2004,20,'Bostadsrättsförening (BRF)',0,1,NULL,0),(275,2005,20,'Hyresrättsförening (HRF)',0,1,NULL,0),(276,2006,20,'Kooperativ',0,1,NULL,0),(277,2007,20,'Enskild firma (EF)',0,1,NULL,0),(278,2008,20,'Handelsbolag (HB)',0,1,NULL,0),(279,2009,20,'Kommanditbolag (KB)',0,1,NULL,0),(280,2010,20,'Enkelt bolag',0,1,NULL,0),(281,2011,20,'Ideell förening',0,1,NULL,0),(282,2012,20,'Stiftelse',0,1,NULL,0),(283,6100,61,'Indépendant - Personne physique',0,1,NULL,0),(284,6101,61,'Société Unipersonnelle',0,1,NULL,0),(285,6102,61,'Société de personne à responsabilité limité (SPRL)',0,1,NULL,0),(286,6103,61,'Société anonyme (SA)',0,1,NULL,0),(287,6104,61,'Société coopérative',0,1,NULL,0),(288,7601,76,'Društvo s ograničenom odgovornošću (d.o.o.)',0,1,NULL,0),(289,7602,76,'Jednostavno društvo s ograničenom odgovornošću (j.d.o.o.)',0,1,NULL,0),(290,7603,76,'Dioničko društvo (d.d.)',0,1,NULL,0),(291,7604,76,'Obrt',0,1,NULL,0),(292,7605,76,'Javno trgovačko društvo (j.t.d.)',0,1,NULL,0),(293,7606,76,'Komanditno društvo (k.d.)',0,1,NULL,0),(294,7607,76,'Gospodarsko interesno udruženje (GIU)',0,1,NULL,0),(295,7608,76,'Predstavništvo',0,1,NULL,0),(296,7609,76,'Državno tijelo',0,1,NULL,0),(297,7610,76,'Kućna radinost',0,1,NULL,0),(298,7611,76,'Sporedno zanimanje',0,1,NULL,0),(299,12301,123,'株式会社',0,1,NULL,0),(300,12302,123,'有限会社',0,1,NULL,0),(301,12303,123,'合資会社',0,1,NULL,0),(302,12304,123,'合名会社',0,1,NULL,0),(303,12305,123,'相互会社',0,1,NULL,0),(304,12306,123,'医療法人',0,1,NULL,0),(305,12307,123,'財団法人',0,1,NULL,0),(306,12308,123,'社団法人',0,1,NULL,0),(307,12309,123,'社会福祉法人',0,1,NULL,0),(308,12310,123,'学校法人',0,1,NULL,0),(309,12311,123,'特定非営利活動法人',0,1,NULL,0),(310,12312,123,'ＮＰＯ法人',0,1,NULL,0),(311,12313,123,'商工組合',0,1,NULL,0),(312,12314,123,'林業組合',0,1,NULL,0),(313,12315,123,'同業組合',0,1,NULL,0),(314,12316,123,'農業協同組合',0,1,NULL,0),(315,12317,123,'漁業協同組合',0,1,NULL,0),(316,12318,123,'農事組合法人',0,1,NULL,0),(317,12319,123,'生活互助会',0,1,NULL,0),(318,12320,123,'協業組合',0,1,NULL,0),(319,12321,123,'協同組合',0,1,NULL,0),(320,12322,123,'生活協同組合',0,1,NULL,0),(321,12323,123,'連合会',0,1,NULL,0),(322,12324,123,'組合連合会',0,1,NULL,0),(323,12325,123,'協同組合連合会',0,1,NULL,0),(324,12329,123,'一般社団法人',0,1,NULL,0),(325,12330,123,'公益社団法人',0,1,NULL,0),(326,12331,123,'一般財団法人',0,1,NULL,0),(327,12332,123,'公益財団法人',0,1,NULL,0),(328,12333,123,'合同会社',0,1,NULL,0),(329,12399,123,'個人又はその他の法人',0,1,NULL,0);
/*!40000 ALTER TABLE `llx_c_forme_juridique` ENABLE KEYS */;
UNLOCK TABLES;

LOCK TABLES `llx_c_holiday_types` WRITE;
/*!40000 ALTER TABLE `llx_c_holiday_types` DISABLE KEYS */;
INSERT INTO `llx_c_holiday_types` VALUES (1,1,'LEAVE_SICK','Sick leave',0,0,0.00000,NULL,0,1,1),(2,1,'LEAVE_OTHER','Other leave',0,0,0.00000,NULL,0,2,1),(3,1,'LEAVE_PAID','Paid vacation',1,7,0.00000,NULL,0,3,0),(4,1,'LEAVE_RTT_FR','RTT',1,7,0.83000,1,0,4,1),(5,1,'LEAVE_PAID_FR','Paid vacation',1,30,2.08334,1,0,5,1),(6,1,'5D1Y','Κανονική άδεια(Πενθήμερο 1ο έτος)',1,0,1.66700,102,0,6,1),(7,1,'5D2Y','Κανονική άδεια(Πενθήμερο 2ο έτος)',1,0,1.75000,102,0,7,1),(8,1,'5D3-10Y','Κανονική άδεια(Πενθήμερο 3ο έως 10ο έτος)',1,0,1.83300,102,0,8,1),(9,1,'5D10-25Y','Κανονική άδεια(Πενθήμερο 10ο έως 25ο έτος)',1,0,2.08300,102,0,9,1),(10,1,'5D25+Y','Κανονική άδεια(Πενθήμερο 25+ έτη)',1,0,2.16600,102,0,10,1),(11,1,'6D1Y','Κανονική άδεια(Εξαήμερο 1ο έτος)',1,0,2.00000,102,0,11,1),(12,1,'6D2Y','Κανονική άδεια(Εξαήμερο 2ο έτος)',1,0,2.08300,102,0,12,1),(13,1,'6D3-10Y','Κανονική άδεια(Εξαήμερο 3ο έως 10ο έτος)',1,0,2.16600,102,0,13,1),(14,1,'6D10-25Y','Κανονική άδεια(Εξαήμερο 10ο έως 25ο έτος)',1,0,2.08300,102,0,14,1),(15,1,'6D25+Y','Κανονική άδεια(Εξαήμερο 25+ έτη)',1,0,2.16600,102,0,15,1),(16,1,'5D-WED','Πενθήμερη άδεια γάμου(με αποδοχές)',0,0,0.00000,102,0,16,0),(17,1,'6D-WED','Εξαήμερη άδεια γάμου(με αποδοχές)',0,0,0.00000,102,0,17,0),(18,1,'7D-AR','Επταήμερη άδεια ιατρικώς υποβοηθούμενης αναπαραγωγής(με αποδοχές)',0,0,0.00000,102,0,18,0),(19,1,'1D-BC','Μονοήμερη άδεια προγεννητικών εξετάσεων(με αποδοχές)',0,0,0.00000,102,0,19,0),(20,1,'1D-GYN','Μονοήμερη άδεια γυναικολογικού ελέγχου(με αποδοχές)',0,0,0.00000,102,0,20,0),(21,1,'149D-ML','Άδεια Μητρότητας (Άδεια κύησης – λοχείας)56 ημέρες πριν-93 ημέρες μετα(με αποδοχές)',0,0,0.00000,102,0,21,0),(22,1,'14D-PL','14ήμερη Άδεια πατρότητας(με αποδοχές)',0,0,0.00000,102,0,22,0),(23,1,'1-2H-CC','Άδεια φροντίδας παιδιών (μειωμένο ωράριο  https://www.kepea.gr/aarticle.php?id=1984)',0,0,0.00000,102,0,23,0),(24,1,'9M-M','Ειδική άδεια προστασίας μητρότητας 9 μηνών(χωρίς αποδοχές)',0,0,0.00000,102,0,24,0),(25,1,'4M-M','Τετράμηνη γονική Άδεια Ανατροφής Τέκνων(χωρίς αποδοχές)',0,0,0.00000,102,0,25,0),(26,1,'6-8D-SP','Εξαήμερη ή Οκταήμερη Άδεια για μονογονεϊκές οικογένειες(με αποδοχές)',0,0,0.00000,102,0,26,0),(27,1,'6-8-14D-FC','Αναρρωτική άδεια (άνευ αποδοχών, 6 ημέρες/έτος για ένα παιδί - 8 ημέρες/έτος για δύο και 14 ημέρες/έτος για τρία ή περισσότερα)',0,0,0.00000,102,0,27,0),(28,1,'10D-CD','Δεκαήμερη Γονική Άδεια για παιδί με σοβαρά νοσήματα και λόγω νοσηλείας παιδιών(με αποδοχές)',0,0,0.00000,102,0,28,0),(29,1,'30D-CD','Άδεια λόγω νοσηλείας των παιδιών(έως 30 ημέρες/έτος χωρίς αποδοχές)',0,0,0.00000,102,0,29,0),(30,1,'5D-CG','Άδεια φροντιστή(έως 5 ημέρες/έτος χωρίς αποδοχές)',0,0,0.00000,102,0,30,0),(31,1,'2D-CG','Άδεια απουσίας από την εργασία για λόγους ανωτέρας βίας(έως 2 ημέρες/έτος με αποδοχές)',0,0,0.00000,102,0,31,0),(32,1,'2D-SC','Άδεια για παρακολούθηση σχολικής επίδοσης(έως 2 ημέρες/έτος με αποδοχές)',0,0,0.00000,102,0,32,0),(33,1,'1D-BD','Μονοήμερη άδεια αιμοδοσίας(με αποδοχές)',0,0,0.00000,102,0,33,0),(34,1,'22D-BT','Άδεια για μετάγγιση αίματος & αιμοκάθαρση(έως 22 ημέρες/έτος με αποδοχές)',0,0,0.00000,102,0,34,0),(35,1,'30D-HIV','Άδεια λόγω AIDS(έως ένα (1) μήνα/έτος με αποδοχές)',0,0,0.00000,102,0,35,0),(36,1,'20D-CD','Άδεια πενθούντων γονέων(20 ημέρες με αποδοχές)',0,0,0.00000,102,0,36,0),(37,1,'2D-FD','Άδεια λόγω θανάτου συγγενούς(2 ημέρες με αποδοχές)',0,0,0.00000,102,0,37,0),(38,1,'DIS','Άδειες αναπήρων(30 ημέρες με αποδοχές)',0,0,0.00000,102,0,38,0),(39,1,'SE','Άδεια εξετάσεων μαθητών, σπουδαστών, φοιτητών(30 ημέρες χωρίς αποδοχές)',0,0,0.00000,102,0,39,0),(40,1,'NOT PAID','Άδεια άνευ αποδοχών(έως ένα (1) έτος)',0,0,0.00000,102,0,40,0);
/*!40000 ALTER TABLE `llx_c_holiday_types` ENABLE KEYS */;
UNLOCK TABLES;

LOCK TABLES `llx_c_hrm_department` WRITE;
/*!40000 ALTER TABLE `llx_c_hrm_department` DISABLE KEYS */;
INSERT INTO `llx_c_hrm_department` VALUES (1,5,'MANAGEMENT','Management',1),(3,15,'TRAINING','Training',1),(4,20,'IT','Inform. Technology (IT)',0),(5,25,'MARKETING','Marketing',0),(6,30,'SALES','Sales',1),(7,35,'LEGAL','Legal',0),(8,40,'FINANCIAL','Financial accounting',1),(9,45,'HUMANRES','Human resources',1),(10,50,'PURCHASING','Purchasing',1),(12,60,'CUSTOMSERV','Customer service',0),(14,70,'LOGISTIC','Logistics',1),(15,75,'CONSTRUCT','Engineering/design',0),(16,80,'PRODUCTION','Production',1),(17,85,'QUALITY','Quality assurance',0);
/*!40000 ALTER TABLE `llx_c_hrm_department` ENABLE KEYS */;
UNLOCK TABLES;

LOCK TABLES `llx_c_hrm_function` WRITE;
/*!40000 ALTER TABLE `llx_c_hrm_function` DISABLE KEYS */;
INSERT INTO `llx_c_hrm_function` VALUES (1,5,'EXECBOARD','Executive board',0,1),(2,10,'MANAGDIR','Managing director',1,1),(3,15,'ACCOUNTMANAG','Account manager',0,1),(4,20,'ENGAGDIR','Engagement director',1,1),(5,25,'DIRECTOR','Director',1,1),(6,30,'PROJMANAG','Project manager',0,1),(7,35,'DEPHEAD','Department head',0,1),(8,40,'SECRETAR','Secretary',0,1),(9,45,'EMPLOYEE','Department employee',0,1);
/*!40000 ALTER TABLE `llx_c_hrm_function` ENABLE KEYS */;
UNLOCK TABLES;

LOCK TABLES `llx_c_hrm_public_holiday` WRITE;
/*!40000 ALTER TABLE `llx_c_hrm_public_holiday` DISABLE KEYS */;
INSERT INTO `llx_c_hrm_public_holiday` VALUES (1,1,0,NULL,'NEWYEARDAY1','',1,1,0,1,NULL),(2,1,0,NULL,'LABORDAY1','',1,5,0,1,NULL),(3,1,0,NULL,'ASSOMPTIONDAY1','',15,8,0,1,NULL),(4,1,0,NULL,'CHRISTMASDAY1','',25,12,0,1,NULL),(5,1,1,NULL,'FR-VICTORYDAY','',8,5,0,1,NULL),(6,1,1,NULL,'FR-NATIONALDAY','',14,7,0,1,NULL),(7,1,1,NULL,'FR-ASSOMPTION','',15,8,0,1,NULL),(8,1,1,NULL,'FR-TOUSSAINT','',1,11,0,1,NULL),(9,1,1,NULL,'FR-ARMISTICE','',11,11,0,1,NULL),(10,1,1,NULL,'FR-EASTER','eastermonday',0,0,0,1,NULL),(11,1,1,NULL,'FR-ASCENSION','ascension',0,0,0,1,NULL),(12,1,1,NULL,'FR-PENTECOST','pentecost',0,0,0,1,NULL),(13,1,2,NULL,'BE-VICTORYDAY','',8,5,0,1,NULL),(14,1,2,NULL,'BE-NATIONALDAY','',21,7,0,1,NULL),(15,1,2,NULL,'BE-ASSOMPTION','',15,8,0,1,NULL),(16,1,2,NULL,'BE-TOUSSAINT','',1,11,0,1,NULL),(17,1,2,NULL,'BE-ARMISTICE','',11,11,0,1,NULL),(18,1,2,NULL,'BE-EASTER','eastermonday',0,0,0,1,NULL),(19,1,2,NULL,'BE-ASCENSION','ascension',0,0,0,1,NULL),(20,1,2,NULL,'BE-PENTECOST','pentecost',0,0,0,1,NULL),(21,1,3,NULL,'IT-LIBEAZIONE','',25,4,0,1,NULL),(22,1,3,NULL,'IT-EPIPHANY','',1,6,0,1,NULL),(23,1,3,NULL,'IT-REPUBBLICA','',2,6,0,1,NULL),(24,1,3,NULL,'IT-TUTTISANTIT','',1,11,0,1,NULL),(25,1,3,NULL,'IT-IMMACULE','',8,12,0,1,NULL),(26,1,3,NULL,'IT-SAINTSTEFAN','',26,12,0,1,NULL),(27,1,4,NULL,'ES-EASTER','easter',0,0,0,1,NULL),(28,1,4,NULL,'ES-REYE','',1,6,0,1,NULL),(29,1,4,NULL,'ES-HISPANIDAD','',12,10,0,1,NULL),(30,1,4,NULL,'ES-TOUSSAINT','',1,11,0,1,NULL),(31,1,4,NULL,'ES-CONSTITUIZION','',6,12,0,1,NULL),(32,1,4,NULL,'ES-IMMACULE','',8,12,0,1,NULL),(33,1,5,NULL,'DE-NEUJAHR','',1,1,0,1,NULL),(34,1,5,NULL,'DE-HL3KOEN--TLW','',6,1,0,0,NULL),(35,1,5,NULL,'DE-INTFRAUENTAG--TLW','',8,3,0,0,NULL),(36,1,5,NULL,'DE-KARFREITAG','goodfriday',0,0,0,1,NULL),(37,1,5,NULL,'DE-OSTERMONTAG','eastermonday',0,0,0,1,NULL),(38,1,5,NULL,'DE-TAGDERARBEIT','',1,5,0,1,NULL),(39,1,5,NULL,'DE-HIMMELFAHRT','ascension',0,0,0,1,NULL),(40,1,5,NULL,'DE-PFINGSTEN','pentecotemonday',0,0,0,1,NULL),(41,1,5,NULL,'DE-FRONLEICHNAM--TLW','fronleichnam',0,0,0,0,NULL),(42,1,5,NULL,'DE-MARIAEHIMMEL--TLW','',15,8,0,0,NULL),(43,1,5,NULL,'DE-WELTKINDERTAG--TLW','',20,9,0,0,NULL),(44,1,5,NULL,'DE-TAGDERDEUTEINHEIT','',3,10,0,1,NULL),(45,1,5,NULL,'DE-REFORMATIONSTAG--TLW','',31,10,0,0,NULL),(46,1,5,NULL,'DE-ALLERHEILIGEN--TLW','',1,11,0,0,NULL),(47,1,5,NULL,'DE-WEIHNACHTSTAG1','',25,12,0,1,NULL),(48,1,5,NULL,'DE-WEIHNACHTSTAG2','',26,12,0,1,NULL),(49,1,41,NULL,'AT-EASTER','eastermonday',0,0,0,1,NULL),(50,1,41,NULL,'AT-ASCENSION','ascension',0,0,0,1,NULL),(51,1,41,NULL,'AT-PENTECOST','pentecost',0,0,0,1,NULL),(52,1,41,NULL,'AT-FRONLEICHNAM','fronleichnam',0,0,0,1,NULL),(53,1,41,NULL,'AT-KONEGIE','',1,6,0,1,NULL),(54,1,41,NULL,'AT-26OKT','',26,10,0,1,NULL),(55,1,41,NULL,'AT-TOUSSAINT','',1,11,0,1,NULL),(56,1,41,NULL,'AT-IMMACULE','',8,12,0,1,NULL),(57,1,41,NULL,'AT-24DEC','',24,12,0,1,NULL),(58,1,41,NULL,'AT-SAINTSTEFAN','',26,12,0,1,NULL),(59,1,41,NULL,'AT-Silvester','',31,12,0,1,NULL),(60,1,102,NULL,'GR-ΠΡΩΤΟΧΡΟΝΙΑ','',1,1,0,1,NULL),(61,1,102,NULL,'GR-ΘΕΟΦΑΝΕΙΑ','',6,1,0,1,NULL),(62,1,102,NULL,'GR-25Η ΜΑΡΤΙΟΥ','',25,3,0,1,NULL),(63,1,102,NULL,'GR-ΠΡΩΤΟΜΑΓΙΑ','',1,5,0,1,NULL),(64,1,102,NULL,'GR-ΚΑΘΑΡΑ ΔΕΥΤΕΡΑ','ΚΑΘΑΡΑ_ΔΕΥΤΕΡΑ',0,0,0,1,NULL),(65,1,102,NULL,'GR-ΜΕΓΑΛΗ ΠΑΡΑΣΚΕΥΗ','ΜΕΓΑΛΗ_ΠΑΡΑΣΚΕΥΗ',0,0,0,1,NULL),(66,1,102,NULL,'GR-ΔΕΥΤΕΡΑ ΤΟΥ ΠΑΣΧΑ','ΔΕΥΤΕΡΑ_ΤΟΥ_ΠΑΣΧΑ',0,0,0,1,NULL),(67,1,102,NULL,'GR-ΤΟΥ ΑΓΙΟΥ ΠΝΕΥΜΑΤΟΣ','ΤΟΥ_ΑΓΙΟΥ_ΠΝΕΥΜΑΤΟΣ',0,0,0,1,NULL),(68,1,102,NULL,'GR-ΚΟΙΜΗΣΗ ΤΗΣ ΘΕΟΤΟΚΟΥ','',15,8,0,1,NULL),(69,1,102,NULL,'GR-28Η ΟΚΤΩΒΡΙΟΥ','',28,10,0,1,NULL),(70,1,102,NULL,'GR-ΧΡΙΣΤΟΥΓΕΝΝΑ','',25,12,0,1,NULL),(71,1,102,NULL,'GR-ΣΥΝΑΞΗ ΘΕΟΤΟΚΟΥ','',26,12,0,1,NULL),(72,1,117,NULL,'IN-REPUBLICDAY','',26,1,0,1,NULL),(73,1,117,NULL,'IN-GANDI','',2,10,0,1,NULL);
/*!40000 ALTER TABLE `llx_c_hrm_public_holiday` ENABLE KEYS */;
UNLOCK TABLES;

LOCK TABLES `llx_c_incoterms` WRITE;
/*!40000 ALTER TABLE `llx_c_incoterms` DISABLE KEYS */;
INSERT INTO `llx_c_incoterms` VALUES (1,'EXW','Ex Works','Ex Works, au départ non chargé, non dédouané sortie d\'usine (uniquement adapté aux flux domestiques, nationaux)',1),(2,'FCA','Free Carrier','Free Carrier, marchandises dédouanées et chargées dans le pays de départ, chez le vendeur ou chez le commissionnaire de transport de l\'acheteur',1),(3,'FAS','Free Alongside Ship','Free Alongside Ship, sur le quai du port de départ',1),(4,'FOB','Free On Board','Free On Board, chargé sur le bateau, les frais de chargement dans celui-ci étant fonction du liner term indiqué par la compagnie maritime (à la charge du vendeur)',1),(5,'CFR','Cost and Freight','Cost and Freight, chargé dans le bateau, livraison au port de départ, frais payés jusqu\'au port d\'arrivée, sans assurance pour le transport, non déchargé du navire à destination (les frais de déchargement sont inclus ou non au port d\'arrivée)',1),(6,'CIF','Cost, Insurance, Freight','Cost, Insurance and Freight, chargé sur le bateau, frais jusqu\'au port d\'arrivée, avec l\'assurance marchandise transportée souscrite par le vendeur pour le compte de l\'acheteur',1),(7,'CPT','Carriage Paid To','Carriage Paid To, livraison au premier transporteur, frais jusqu\'au déchargement du mode de transport, sans assurance pour le transport',1),(8,'CIP','Carriage Insurance Paid','Carriage and Insurance Paid to, idem CPT, avec assurance marchandise transportée souscrite par le vendeur pour le compte de l\'acheteur',1),(9,'DAT','Delivered At Terminal','Delivered At Terminal, marchandises (déchargées) livrées sur quai, dans un terminal maritime, fluvial, aérien, routier ou ferroviaire désigné (dédouanement import, et post-acheminement payés par l\'acheteur)',1),(10,'DAP','Delivered At Place','Delivered At Place, marchandises (non déchargées) mises à disposition de l\'acheteur dans le pays d\'importation au lieu précisé dans le contrat (déchargement, dédouanement import payé par l\'acheteur)',1),(11,'DDP','Delivered Duty Paid','Delivered Duty Paid, marchandises (non déchargées) livrées à destination finale, dédouanement import et taxes à la charge du vendeur ; l\'acheteur prend en charge uniquement le déchargement (si exclusion des taxes type TVA, le préciser clairement)',1),(12,'DPU','Delivered at Place Unloaded','Delivered at Place unloaded',1);
/*!40000 ALTER TABLE `llx_c_incoterms` ENABLE KEYS */;
UNLOCK TABLES;

LOCK TABLES `llx_c_input_method` WRITE;
/*!40000 ALTER TABLE `llx_c_input_method` DISABLE KEYS */;
INSERT INTO `llx_c_input_method` VALUES (1,'OrderByMail','Courrier',1,NULL),(2,'OrderByFax','Fax',1,NULL),(3,'OrderByEMail','EMail',1,NULL),(4,'OrderByPhone','Téléphone',1,NULL),(5,'OrderByWWW','En ligne',1,NULL);
/*!40000 ALTER TABLE `llx_c_input_method` ENABLE KEYS */;
UNLOCK TABLES;

LOCK TABLES `llx_c_input_reason` WRITE;
/*!40000 ALTER TABLE `llx_c_input_reason` DISABLE KEYS */;
INSERT INTO `llx_c_input_reason` VALUES (1,'SRC_INTE','Web site',1,NULL),(2,'SRC_CAMP_MAIL','Mailing campaign',1,NULL),(3,'SRC_CAMP_PHO','Phone campaign',1,NULL),(4,'SRC_CAMP_FAX','Fax campaign',0,NULL),(5,'SRC_COMM','Commercial contact',1,NULL),(6,'SRC_SHOP','Shop contact',1,NULL),(7,'SRC_CAMP_EMAIL','EMailing campaign',1,NULL),(8,'SRC_WOM','Word of mouth',1,NULL),(9,'SRC_PARTNER','Partner',1,NULL),(10,'SRC_EMPLOYEE','Employee',1,NULL),(11,'SRC_SPONSORING','Sponsorship',1,NULL),(12,'SRC_CUSTOMER','Incoming contact of a customer',1,NULL);
/*!40000 ALTER TABLE `llx_c_input_reason` ENABLE KEYS */;
UNLOCK TABLES;

LOCK TABLES `llx_c_invoice_subtype` WRITE;
/*!40000 ALTER TABLE `llx_c_invoice_subtype` DISABLE KEYS */;
INSERT INTO `llx_c_invoice_subtype` VALUES (1,1,102,'1.1','Τιμολόγιο Πώλησης',1),(2,1,102,'1.2','Τιμολόγιο Πώλησης / Ενδοκοινοτικές Παραδόσεις',1),(3,1,102,'1.3','Τιμολόγιο Πώλησης / Παραδόσεις Τρίτων Χωρών',1),(4,1,102,'1.4','Τιμολόγιο Πώλησης / Πώληση για Λογαριασμό Τρίτων',0),(5,1,102,'1.5','Τιμολόγιο Πώλησης / Εκκαθάριση Πωλήσεων Τρίτων - Αμοιβή από Πωλήσεις Τρίτων',0),(6,1,102,'1.6','Τιμολόγιο Πώλησης / Συμπληρωματικό Παραστατικό',0),(7,1,102,'2.1','Τιμολόγιο Παροχής',1),(8,1,102,'2.2','Τιμολόγιο Παροχής / Ενδοκοινοτική Παροχή Υπηρεσιών',1),(9,1,102,'2.3','Τιμολόγιο Παροχής / Παροχή Υπηρεσιών σε λήπτη Τρίτης Χώρας',1),(10,1,102,'2.4','Τιμολόγιο Παροχής / Συμπληρωματικό Παραστατικό',0),(11,1,102,'3.1','Τίτλος Κτήσης (μη υπόχρεος Εκδότης)',0),(12,1,102,'3.2','Τίτλος Κτήσης (άρνηση έκδοσης από υπόχρεο Εκδότη)',0),(13,1,102,'6.1','Στοιχείο Αυτοπαράδοσης',0),(14,1,102,'6.2','Στοιχείο Ιδιοχρησιμοποίησης',0),(15,1,102,'7.1','Συμβόλαιο - Έσοδο',0),(16,1,102,'8.1','Ενοίκια - Έσοδο',0),(17,1,102,'8.2','Ειδικό Στοιχείο – Απόδειξης Είσπραξης Φόρου Διαμονής',0),(18,1,102,'11.1','ΑΛΠ',1),(19,1,102,'11.2','ΑΠΥ',1),(20,1,102,'11.3','Απλοποιημένο Τιμολόγιο',0),(21,1,102,'11.5','Απόδειξη Λιανικής Πώλησης για Λογ/σμό Τρίτων',0),(22,1,102,'5.1','Πιστωτικό Τιμολόγιο / Συσχετιζόμενο',0),(23,1,102,'5.2','Πιστωτικό Τιμολόγιο / Μη Συσχετιζόμενο',1),(24,1,102,'11.4','Πιστωτικό Στοιχείο Λιανικής',1);
/*!40000 ALTER TABLE `llx_c_invoice_subtype` ENABLE KEYS */;
UNLOCK TABLES;

LOCK TABLES `llx_c_lead_status` WRITE;
/*!40000 ALTER TABLE `llx_c_lead_status` DISABLE KEYS */;
INSERT INTO `llx_c_lead_status` VALUES (1,'PROSP','Prospection',10,0.00,1),(2,'QUAL','Qualification',20,20.00,1),(3,'PROPO','Proposal',30,40.00,1),(4,'NEGO','Negotiation',40,60.00,1),(5,'PENDING','Pending',50,50.00,0),(6,'WON','Won',60,100.00,1),(7,'LOST','Lost',70,0.00,1);
/*!40000 ALTER TABLE `llx_c_lead_status` ENABLE KEYS */;
UNLOCK TABLES;

LOCK TABLES `llx_c_paiement` WRITE;
/*!40000 ALTER TABLE `llx_c_paiement` DISABLE KEYS */;
INSERT INTO `llx_c_paiement` VALUES (1,1,'TIP','TIP',2,0,NULL,NULL,0),(2,1,'VIR','Credit Transfer',2,1,NULL,NULL,0),(3,1,'PRE','Direct Debit',2,1,NULL,NULL,0),(4,1,'LIQ','Cash',2,1,NULL,NULL,0),(6,1,'CB','Credit card',2,1,NULL,NULL,0),(7,1,'CHQ','Cheque',2,1,NULL,NULL,0),(50,1,'VAD','Online payment',2,0,NULL,NULL,0),(51,1,'TRA','Traite',2,0,NULL,NULL,0),(52,1,'LCR','LCR',2,0,NULL,NULL,0),(53,1,'FAC','Factor',2,0,NULL,NULL,0),(100,1,'KLA','Klarna',1,0,NULL,NULL,0),(101,1,'SOF','Sofort',1,0,NULL,NULL,0),(102,1,'BANCON','Bancontact',1,0,NULL,NULL,0),(103,1,'IDE','iDeal',1,0,NULL,NULL,0),(104,1,'GIR','Giropay',1,0,NULL,NULL,0),(105,1,'PPL','PayPal',1,0,NULL,NULL,0);
/*!40000 ALTER TABLE `llx_c_paiement` ENABLE KEYS */;
UNLOCK TABLES;

LOCK TABLES `llx_c_paper_format` WRITE;
/*!40000 ALTER TABLE `llx_c_paper_format` DISABLE KEYS */;
INSERT INTO `llx_c_paper_format` VALUES (1,'EU4A0','Format 4A0',1682.00,2378.00,'mm',1,NULL),(2,'EU2A0','Format 2A0',1189.00,1682.00,'mm',1,NULL),(3,'EUA0','Format A0',840.00,1189.00,'mm',1,NULL),(4,'EUA1','Format A1',594.00,840.00,'mm',1,NULL),(5,'EUA2','Format A2',420.00,594.00,'mm',1,NULL),(6,'EUA3','Format A3',297.00,420.00,'mm',1,NULL),(7,'EUA4','Format A4',210.00,297.00,'mm',1,NULL),(8,'EUA5','Format A5',148.00,210.00,'mm',1,NULL),(9,'EUA6','Format A6',105.00,148.00,'mm',1,NULL),(100,'USLetter','Format Letter (A)',216.00,279.00,'mm',1,NULL),(105,'USLegal','Format Legal',216.00,356.00,'mm',1,NULL),(110,'USExecutive','Format Executive',190.00,254.00,'mm',1,NULL),(115,'USLedger','Format Ledger/Tabloid (B)',279.00,432.00,'mm',1,NULL),(200,'CAP1','Format Canadian P1',560.00,860.00,'mm',1,NULL),(205,'CAP2','Format Canadian P2',430.00,560.00,'mm',1,NULL),(210,'CAP3','Format Canadian P3',280.00,430.00,'mm',1,NULL),(215,'CAP4','Format Canadian P4',215.00,280.00,'mm',1,NULL),(220,'CAP5','Format Canadian P5',140.00,215.00,'mm',1,NULL),(225,'CAP6','Format Canadian P6',107.00,140.00,'mm',1,NULL);
/*!40000 ALTER TABLE `llx_c_paper_format` ENABLE KEYS */;
UNLOCK TABLES;

LOCK TABLES `llx_c_payment_term` WRITE;
/*!40000 ALTER TABLE `llx_c_payment_term` DISABLE KEYS */;
INSERT INTO `llx_c_payment_term` VALUES (1,1,'RECEP',1,1,'Due upon receipt','Due upon receipt',0,1,NULL,NULL,NULL,0),(2,1,'30D',2,1,'30 days','Due in 30 days',0,30,NULL,NULL,NULL,0),(3,1,'30DENDMONTH',3,1,'30 days end of month','Due in 30 days, end of month',1,30,NULL,NULL,NULL,0),(4,1,'60D',4,1,'60 days','Due in 60 days, end of month',0,60,NULL,NULL,NULL,0),(5,1,'60DENDMONTH',5,1,'60 days end of month','Due in 60 days, end of month',1,60,NULL,NULL,NULL,0),(6,1,'PT_ORDER',6,1,'Due on order','Due on order',0,1,NULL,NULL,NULL,0),(7,1,'PT_DELIVERY',7,1,'Due on delivery','Due on delivery',0,1,NULL,NULL,NULL,0),(8,1,'PT_5050',8,1,'50 and 50','50% on order, 50% on delivery',0,1,NULL,NULL,NULL,0),(9,1,'10D',9,1,'10 days','Due in 10 days',0,10,NULL,NULL,NULL,0),(10,1,'10DENDMONTH',10,1,'10 days end of month','Due in 10 days, end of month',1,10,NULL,NULL,NULL,0),(11,1,'14D',11,1,'14 days','Due in 14 days',0,14,NULL,NULL,NULL,0),(12,1,'14DENDMONTH',12,1,'14 days end of month','Due in 14 days, end of month',1,14,NULL,NULL,NULL,0),(13,1,'DEP30PCTDEL',13,0,'__DEPOSIT_PERCENT__% deposit','__DEPOSIT_PERCENT__% deposit, remainder on delivery',0,1,NULL,'30',NULL,0);
/*!40000 ALTER TABLE `llx_c_payment_term` ENABLE KEYS */;
UNLOCK TABLES;

LOCK TABLES `llx_c_product_nature` WRITE;
/*!40000 ALTER TABLE `llx_c_product_nature` DISABLE KEYS */;
INSERT INTO `llx_c_product_nature` VALUES (1,0,'RowMaterial',1),(2,1,'Finished',1);
/*!40000 ALTER TABLE `llx_c_product_nature` ENABLE KEYS */;
UNLOCK TABLES;

LOCK TABLES `llx_c_product_thirdparty_relation_type` WRITE;
/*!40000 ALTER TABLE `llx_c_product_thirdparty_relation_type` DISABLE KEYS */;
/*!40000 ALTER TABLE `llx_c_product_thirdparty_relation_type` ENABLE KEYS */;
UNLOCK TABLES;

LOCK TABLES `llx_c_propalst` WRITE;
/*!40000 ALTER TABLE `llx_c_propalst` DISABLE KEYS */;
INSERT INTO `llx_c_propalst` VALUES (0,'PR_DRAFT','Brouillon',0,1),(1,'PR_OPEN','Ouverte',0,1),(2,'PR_SIGNED','Signée',0,1),(3,'PR_NOTSIGNED','Non Signée',0,1),(4,'PR_FAC','Facturée',0,1);
/*!40000 ALTER TABLE `llx_c_propalst` ENABLE KEYS */;
UNLOCK TABLES;

LOCK TABLES `llx_c_prospectcontactlevel` WRITE;
/*!40000 ALTER TABLE `llx_c_prospectcontactlevel` DISABLE KEYS */;
INSERT INTO `llx_c_prospectcontactlevel` VALUES ('PL_HIGH','High',4,1,NULL),('PL_LOW','Low',2,1,NULL),('PL_MEDIUM','Medium',3,1,NULL),('PL_NONE','None',1,1,NULL);
/*!40000 ALTER TABLE `llx_c_prospectcontactlevel` ENABLE KEYS */;
UNLOCK TABLES;

LOCK TABLES `llx_c_prospectlevel` WRITE;
/*!40000 ALTER TABLE `llx_c_prospectlevel` DISABLE KEYS */;
INSERT INTO `llx_c_prospectlevel` VALUES ('PL_HIGH','High',4,1,NULL),('PL_LOW','Low',2,1,NULL),('PL_MEDIUM','Medium',3,1,NULL),('PL_NONE','None',1,1,NULL);
/*!40000 ALTER TABLE `llx_c_prospectlevel` ENABLE KEYS */;
UNLOCK TABLES;

LOCK TABLES `llx_c_regions` WRITE;
/*!40000 ALTER TABLE `llx_c_regions` DISABLE KEYS */;
INSERT INTO `llx_c_regions` VALUES (1,0,0,'0',0,'-',1),(2,1301,13,'',0,'Algerie',1),(3,34000,34,'AD',NULL,'Andorra',1),(4,35001,35,'AO',NULL,'Angola',1),(5,2301,23,'',0,'Norte',1),(6,2302,23,'',0,'Litoral',1),(7,2303,23,'',0,'Cuyana',1),(8,2304,23,'',0,'Central',1),(9,2305,23,'',0,'Patagonia',1),(10,2801,28,'',0,'Australia',1),(11,4101,41,'',0,'Österreich',1),(12,4601,46,'',0,'Barbados',1),(13,201,2,'',1,'Flandre',1),(14,202,2,'',2,'Wallonie',1),(15,203,2,'',3,'Bruxelles-Capitale',1),(16,5201,52,'',0,'Chuquisaca',1),(17,5202,52,'',0,'La Paz',1),(18,5203,52,'',0,'Cochabamba',1),(19,5204,52,'',0,'Oruro',1),(20,5205,52,'',0,'Potosí',1),(21,5206,52,'',0,'Tarija',1),(22,5207,52,'',0,'Santa Cruz',1),(23,5208,52,'',0,'El Beni',1),(24,5209,52,'',0,'Pando',1),(25,5601,56,'',0,'Brasil',1),(26,6101,61,'',0,'Bubanza',1),(27,6102,61,'',0,'Bujumbura Mairie',1),(28,6103,61,'',0,'Bujumbura Rural',1),(29,6104,61,'',0,'Bururi',1),(30,6105,61,'',0,'Cankuzo',1),(31,6106,61,'',0,'Cibitoke',1),(32,6107,61,'',0,'Gitega',1),(33,6108,61,'',0,'Karuzi',1),(34,6109,61,'',0,'Kayanza',1),(35,6110,61,'',0,'Kirundo',1),(36,6111,61,'',0,'Makamba',1),(37,6112,61,'',0,'Muramvya',1),(38,6113,61,'',0,'Muyinga',1),(39,6114,61,'',0,'Mwaro',1),(40,6115,61,'',0,'Ngozi',1),(41,6116,61,'',0,'Rumonge',1),(42,6117,61,'',0,'Rutana',1),(43,6118,61,'',0,'Ruyigi',1),(44,1401,14,'',0,'Canada',1),(45,6701,67,NULL,NULL,'Tarapacá',1),(46,6702,67,NULL,NULL,'Antofagasta',1),(47,6703,67,NULL,NULL,'Atacama',1),(48,6704,67,NULL,NULL,'Coquimbo',1),(49,6705,67,NULL,NULL,'Valparaíso',1),(50,6706,67,NULL,NULL,'General Bernardo O Higgins',1),(51,6707,67,NULL,NULL,'Maule',1),(52,6708,67,NULL,NULL,'Biobío',1),(53,6709,67,NULL,NULL,'Raucanía',1),(54,6710,67,NULL,NULL,'Los Lagos',1),(55,6711,67,NULL,NULL,'Aysén General Carlos Ibáñez del Campo',1),(56,6712,67,NULL,NULL,'Magallanes y Antártica Chilena',1),(57,6713,67,NULL,NULL,'Metropolitana de Santiago',1),(58,6714,67,NULL,NULL,'Los Ríos',1),(59,6715,67,NULL,NULL,'Arica y Parinacota',1),(60,901,9,'京',0,'北京市',1),(61,902,9,'津',0,'天津市',1),(62,903,9,'沪',0,'上海市',1),(63,904,9,'渝',0,'重庆市',1),(64,905,9,'冀',0,'河北省',1),(65,906,9,'晋',0,'山西省',1),(66,907,9,'辽',0,'辽宁省',1),(67,908,9,'吉',0,'吉林省',1),(68,909,9,'黑',0,'黑龙江省',1),(69,910,9,'苏',0,'江苏省',1),(70,911,9,'浙',0,'浙江省',1),(71,912,9,'皖',0,'安徽省',1),(72,913,9,'闽',0,'福建省',1),(73,914,9,'赣',0,'江西省',1),(74,915,9,'鲁',0,'山东省',1),(75,916,9,'豫',0,'河南省',1),(76,917,9,'鄂',0,'湖北省',1),(77,918,9,'湘',0,'湖南省',1),(78,919,9,'粤',0,'广东省',1),(79,920,9,'琼',0,'海南省',1),(80,921,9,'川',0,'四川省',1),(81,922,9,'贵',0,'贵州省',1),(82,923,9,'云',0,'云南省',1),(83,924,9,'陕',0,'陕西省',1),(84,925,9,'甘',0,'甘肃省',1),(85,926,9,'青',0,'青海省',1),(86,927,9,'台',0,'台湾省',1),(87,928,9,'蒙',0,'内蒙古自治区',1),(88,929,9,'桂',0,'广西壮族自治区',1),(89,930,9,'藏',0,'西藏自治区',1),(90,931,9,'宁',0,'宁夏回族自治区',1),(91,932,9,'新',0,'新疆维吾尔自治区',1),(92,933,9,'港',0,'香港特别行政区',1),(93,934,9,'澳',0,'澳门特别行政区',1),(94,7001,70,'',0,'Colombie',1),(95,7601,76,'',0,'Središnja',1),(96,7602,76,'',0,'Dalmacija',1),(97,7603,76,'',0,'Slavonija',1),(98,7604,76,'',0,'Istra',1),(99,8001,80,'',0,'Nordjylland',1),(100,8002,80,'',0,'Midtjylland',1),(101,8003,80,'',0,'Syddanmark',1),(102,8004,80,'',0,'Hovedstaden',1),(103,8005,80,'',0,'Sjælland',1),(104,1,1,'97105',3,'Guadeloupe',1),(105,2,1,'97209',3,'Martinique',1),(106,3,1,'97302',3,'Guyane',1),(107,4,1,'97411',3,'Réunion',1),(108,6,1,'97601',3,'Mayotte',1),(109,11,1,'75056',1,'Île-de-France',1),(110,24,1,'45234',2,'Centre-Val de Loire',1),(111,27,1,'21231',0,'Bourgogne-Franche-Comté',1),(112,28,1,'76540',0,'Normandie',1),(113,32,1,'59350',4,'Hauts-de-France',1),(114,44,1,'67482',2,'Grand Est',1),(115,52,1,'44109',4,'Pays de la Loire',1),(116,53,1,'35238',0,'Bretagne',1),(117,75,1,'33063',0,'Nouvelle-Aquitaine',1),(118,76,1,'31355',1,'Occitanie',1),(119,84,1,'69123',1,'Auvergne-Rhône-Alpes',1),(120,93,1,'13055',0,'Provence-Alpes-Côte d\'Azur',1),(121,94,1,'2A004',0,'Corse',1),(122,501,5,'',0,'Deutschland',1),(123,10201,102,NULL,NULL,'Αττική',1),(124,10202,102,NULL,NULL,'Στερεά Ελλάδα',1),(125,10203,102,NULL,NULL,'Κεντρική Μακεδονία',1),(126,10204,102,NULL,NULL,'Κρήτη',1),(127,10205,102,NULL,NULL,'Ανατολική Μακεδονία και Θράκη',1),(128,10206,102,NULL,NULL,'Ήπειρος',1),(129,10207,102,NULL,NULL,'Ιόνια νησιά',1),(130,10208,102,NULL,NULL,'Βόρειο Αιγαίο',1),(131,10209,102,NULL,NULL,'Πελοπόννησος',1),(132,10210,102,NULL,NULL,'Νότιο Αιγαίο',1),(133,10211,102,NULL,NULL,'Δυτική Ελλάδα',1),(134,10212,102,NULL,NULL,'Θεσσαλία',1),(135,10213,102,NULL,NULL,'Δυτική Μακεδονία',1),(136,11401,114,'',0,'Honduras',1),(137,180100,18,'HU1',NULL,'Közép-Magyarország',1),(138,182100,18,'HU21',NULL,'Közép-Dunántúl',1),(139,182200,18,'HU22',NULL,'Nyugat-Dunántúl',1),(140,182300,18,'HU23',NULL,'Dél-Dunántúl',1),(141,183100,18,'HU31',NULL,'Észak-Magyarország',1),(142,183200,18,'HU32',NULL,'Észak-Alföld',1),(143,183300,18,'HU33',NULL,'Dél-Alföld',1),(144,11701,117,'',0,'India',1),(145,11801,118,'',0,'Indonesia',1),(146,301,3,NULL,1,'Abruzzo',1),(147,302,3,NULL,1,'Basilicata',1),(148,303,3,NULL,1,'Calabria',1),(149,304,3,NULL,1,'Campania',1),(150,305,3,NULL,1,'Emilia-Romagna',1),(151,306,3,NULL,1,'Friuli-Venezia Giulia',1),(152,307,3,NULL,1,'Lazio',1),(153,308,3,NULL,1,'Liguria',1),(154,309,3,NULL,1,'Lombardia',1),(155,310,3,NULL,1,'Marche',1),(156,311,3,NULL,1,'Molise',1),(157,312,3,NULL,1,'Piemonte',1),(158,313,3,NULL,1,'Puglia',1),(159,314,3,NULL,1,'Sardegna',1),(160,315,3,NULL,1,'Sicilia',1),(161,316,3,NULL,1,'Toscana',1),(162,317,3,NULL,1,'Trentino-Alto Adige',1),(163,318,3,NULL,1,'Umbria',1),(164,319,3,NULL,1,'Valle d Aosta',1),(165,320,3,NULL,1,'Veneto',1),(166,12301,123,'',0,'日本',1),(167,14001,140,'',0,'Diekirch',1),(168,14002,140,'',0,'Grevenmacher',1),(169,14003,140,'',0,'Luxembourg',1),(170,15201,152,'',0,'Rivière Noire',1),(171,15202,152,'',0,'Flacq',1),(172,15203,152,'',0,'Grand Port',1),(173,15204,152,'',0,'Moka',1),(174,15205,152,'',0,'Pamplemousses',1),(175,15206,152,'',0,'Plaines Wilhems',1),(176,15207,152,'',0,'Port-Louis',1),(177,15208,152,'',0,'Rivière du Rempart',1),(178,15209,152,'',0,'Savanne',1),(179,15210,152,'',0,'Rodrigues',1),(180,15211,152,'',0,'Les îles Agaléga',1),(181,15212,152,'',0,'Les écueils des Cargados Carajos',1),(182,15401,154,'',0,'Mexique',1),(183,1201,12,'',0,'Tanger-Tétouan',1),(184,1202,12,'',0,'Gharb-Chrarda-Beni Hssen',1),(185,1203,12,'',0,'Taza-Al Hoceima-Taounate',1),(186,1204,12,'',0,'L\'Oriental',1),(187,1205,12,'',0,'Fès-Boulemane',1),(188,1206,12,'',0,'Meknès-Tafialet',1),(189,1207,12,'',0,'Rabat-Salé-Zemour-Zaër',1),(190,1208,12,'',0,'Grand Cassablanca',1),(191,1209,12,'',0,'Chaouia-Ouardigha',1),(192,1210,12,'',0,'Doukahla-Adba',1),(193,1211,12,'',0,'Marrakech-Tensift-Al Haouz',1),(194,1212,12,'',0,'Tadla-Azilal',1),(195,1213,12,'',0,'Sous-Massa-Drâa',1),(196,1214,12,'',0,'Guelmim-Es Smara',1),(197,1215,12,'',0,'Laâyoune-Boujdour-Sakia el Hamra',1),(198,1216,12,'',0,'Oued Ed-Dahab Lagouira',1),(199,1701,17,'',0,'Provincies van Nederland ',1),(200,17801,178,'',0,'Panama',1),(201,18101,181,'',0,'Amazonas',1),(202,18102,181,'',0,'Ancash',1),(203,18103,181,'',0,'Apurimac',1),(204,18104,181,'',0,'Arequipa',1),(205,18105,181,'',0,'Ayacucho',1),(206,18106,181,'',0,'Cajamarca',1),(207,18107,181,'',0,'Callao',1),(208,18108,181,'',0,'Cuzco',1),(209,18109,181,'',0,'Huancavelica',1),(210,18110,181,'',0,'Huanuco',1),(211,18111,181,'',0,'Ica',1),(212,18112,181,'',0,'Junin',1),(213,18113,181,'',0,'La Libertad',1),(214,18114,181,'',0,'Lambayeque',1),(215,18115,181,'',0,'Lima Metropolitana',1),(216,18116,181,'',0,'Lima',1),(217,18117,181,'',0,'Loreto',1),(218,18118,181,'',0,'Madre de Dios',1),(219,18119,181,'',0,'Moquegua',1),(220,18120,181,'',0,'Pasco',1),(221,18121,181,'',0,'Piura',1),(222,18122,181,'',0,'Puno',1),(223,18123,181,'',0,'San Martín',1),(224,18124,181,'',0,'Tacna',1),(225,18125,181,'',0,'Tumbes',1),(226,18126,181,'',0,'Ucayali',1),(227,15001,25,'PT',NULL,'Portugal',1),(228,15002,25,'PT9',NULL,'Azores-Madeira',1),(229,18801,188,'',0,'Romania',1),(230,8601,86,NULL,NULL,'Central',1),(231,8602,86,NULL,NULL,'Oriental',1),(232,8603,86,NULL,NULL,'Occidental',1),(233,20101,201,'SK01',NULL,'Bratislava Region',1),(234,20102,201,'SK02',NULL,'Western Slovakia',1),(235,20103,201,'SK03',NULL,'Central Slovakia',1),(236,20104,201,'SK04',NULL,'Eastern Slovakia',1),(237,20203,202,'SI03',NULL,'East Slovenia',1),(238,20204,202,'SI04',NULL,'West Slovenia',1),(239,401,4,'',0,'Andalucia',1),(240,402,4,'',0,'Aragón',1),(241,403,4,'',0,'Castilla y León',1),(242,404,4,'',0,'Castilla la Mancha',1),(243,405,4,'',0,'Canarias',1),(244,406,4,'',0,'Cataluña',1),(245,407,4,'',0,'Comunidad de Ceuta',1),(246,408,4,'',0,'Comunidad Foral de Navarra',1),(247,409,4,'',0,'Comunidad de Melilla',1),(248,410,4,'',0,'Cantabria',1),(249,411,4,'',0,'Comunidad Valenciana',1),(250,412,4,'',0,'Extemadura',1),(251,413,4,'',0,'Galicia',1),(252,414,4,'',0,'Islas Baleares',1),(253,415,4,'',0,'La Rioja',1),(254,416,4,'',0,'Comunidad de Madrid',1),(255,417,4,'',0,'Región de Murcia',1),(256,418,4,'',0,'Principado de Asturias',1),(257,419,4,'',0,'Pais Vasco',1),(258,420,4,'',0,'Otros',1),(259,601,6,'',1,'Cantons',1),(260,21301,213,'TW',NULL,'Taiwan',1),(261,1001,10,'',0,'Ariana',1),(262,1002,10,'',0,'Béja',1),(263,1003,10,'',0,'Ben Arous',1),(264,1004,10,'',0,'Bizerte',1),(265,1005,10,'',0,'Gabès',1),(266,1006,10,'',0,'Gafsa',1),(267,1007,10,'',0,'Jendouba',1),(268,1008,10,'',0,'Kairouan',1),(269,1009,10,'',0,'Kasserine',1),(270,1010,10,'',0,'Kébili',1),(271,1011,10,'',0,'La Manouba',1),(272,1012,10,'',0,'Le Kef',1),(273,1013,10,'',0,'Mahdia',1),(274,1014,10,'',0,'Médenine',1),(275,1015,10,'',0,'Monastir',1),(276,1016,10,'',0,'Nabeul',1),(277,1017,10,'',0,'Sfax',1),(278,1018,10,'',0,'Sidi Bouzid',1),(279,1019,10,'',0,'Siliana',1),(280,1020,10,'',0,'Sousse',1),(281,1021,10,'',0,'Tataouine',1),(282,1022,10,'',0,'Tozeur',1),(283,1023,10,'',0,'Tunis',1),(284,1024,10,'',0,'Zaghouan',1),(285,22101,221,'',0,'Marmara',1),(286,22102,221,'',0,'İç Anadolu',1),(287,22103,221,'',0,'Ege',1),(288,22104,221,'',0,'Akdeniz',1),(289,22105,221,'',0,'Güneydoğu',1),(290,22106,221,'',0,'Karadeniz',1),(291,22107,221,'',0,'Doğu Anadolu',1),(292,22701,227,'',0,'United Arab Emirates',1),(293,701,7,'',0,'England',1),(294,702,7,'',0,'Wales',1),(295,703,7,'',0,'Scotland',1),(296,704,7,'',0,'Northern Ireland',1),(297,1101,11,'',0,'United-States',1),(298,23201,232,'',0,'Los Andes',1),(299,23202,232,'',0,'Capital',1),(300,23203,232,'',0,'Central',1),(301,23204,232,'',0,'Cento Occidental',1),(302,23205,232,'',0,'Guayana',1),(303,23206,232,'',0,'Insular',1),(304,23207,232,'',0,'Los Llanos',1),(305,23208,232,'',0,'Nor-Oriental',1),(306,23209,232,'',0,'Zuliana',1),(307,7700,77,'',0,'Cuba',1),(308,7701,77,'',0,'Occidente',1),(309,7702,77,'',0,'Centro',1),(310,7703,77,'',0,'Occidente',1);
/*!40000 ALTER TABLE `llx_c_regions` ENABLE KEYS */;
UNLOCK TABLES;

LOCK TABLES `llx_c_revenuestamp` WRITE;
/*!40000 ALTER TABLE `llx_c_revenuestamp` DISABLE KEYS */;
INSERT INTO `llx_c_revenuestamp` VALUES (101,10,0.4,'fixed','Revenue stamp tunisia',1,NULL,NULL),(1021,102,1.2,'percent','Συντελεστής 1,2 %',1,NULL,NULL),(1022,102,2.4,'percent','Συντελεστής 2,4 %',1,NULL,NULL),(1023,102,3.6,'percent','Συντελεστής 3,6 %',1,NULL,NULL),(1024,102,1,'fixed','Λοιπές περιπτώσεις Χαρτοσήμου',1,NULL,NULL),(1541,154,1.5,'percent','Revenue stamp mexico',1,NULL,NULL),(1542,154,3,'percent','Revenue stamp mexico',1,NULL,NULL),(22101,221,0.00948,'percent','Mukavelenameler Damga Vergisi',1,NULL,NULL),(22102,221,0.00189,'percent','Kira mukavelenameleri Damga Vergisi',1,NULL,NULL);
/*!40000 ALTER TABLE `llx_c_revenuestamp` ENABLE KEYS */;
UNLOCK TABLES;

LOCK TABLES `llx_c_shipment_mode` WRITE;
/*!40000 ALTER TABLE `llx_c_shipment_mode` DISABLE KEYS */;
INSERT INTO `llx_c_shipment_mode` VALUES (1,1,'2026-11-30 15:43:18','CATCH','In-Store Collection','In-store collection by the customer','',1,NULL),(2,1,'2026-11-30 15:43:18','TRANS','Generic transport service','Generic transport service','',1,NULL),(3,1,'2026-11-30 15:43:18','COLSUI','Colissimo Suivi','Colissimo Suivi','https://www.laposte.fr/outils/suivre-vos-envois?code={TRACKID}',0,NULL),(4,1,'2026-11-30 15:43:18','LETTREMAX','Lettre Max','Courrier Suivi et Lettre Max','https://www.laposte.fr/outils/suivre-vos-envois?code={TRACKID}',0,NULL),(5,1,'2026-11-30 15:43:18','UPS','UPS','United Parcel Service','http://wwwapps.ups.com/etracking/tracking.cgi?InquiryNumber2=&InquiryNumber3=&tracknums_displayed=3&loc=fr_FR&TypeOfInquiryNumber=T&HTMLVersion=4.0&InquiryNumber22=&InquiryNumber32=&track=Track&Suivi.x=64&Suivi.y=7&Suivi=Valider&InquiryNumber1={TRACKID}',1,NULL),(6,1,'2026-11-30 15:43:18','KIALA','KIALA','Relais Kiala','http://www.kiala.fr/tnt/delivery/{TRACKID}',0,NULL),(7,1,'2026-11-30 15:43:18','GLS','GLS','General Logistics Systems','https://gls-group.eu/FR/fr/suivi-colis?match={TRACKID}',0,NULL),(8,1,'2026-11-30 15:43:18','CHRONO','Chronopost','Chronopost','http://www.chronopost.fr/expedier/inputLTNumbersNoJahia.do?listeNumeros={TRACKID}',0,NULL),(9,1,'2026-11-30 15:43:18','INPERSON','In person at your site',NULL,NULL,0,NULL),(10,1,'2026-11-30 15:43:18','FEDEX','Fedex',NULL,'https://www.fedex.com/apps/fedextrack/index.html?tracknumbers={TRACKID}',0,NULL),(11,1,'2026-11-30 15:43:18','TNT','TNT',NULL,'https://www.tnt.com/express/fr_fr/site/outils-expedition/suivi.html?searchType=con&cons=={TRACKID}',0,NULL),(12,1,'2026-11-30 15:43:18','DHL','DHL',NULL,'https://www.dhl.com/fr-fr/home/tracking/tracking-global-forwarding.html?submit=1&tracking-id={TRACKID}',0,NULL),(13,1,'2026-11-30 15:43:18','DPD','DPD',NULL,'https://www.dpd.fr/trace/{TRACKID}',0,NULL),(14,1,'2026-11-30 15:43:18','MAINFREIGHT','Mainfreight',NULL,'https://www.mainfreight.com/track?{TRACKID}',0,NULL);
/*!40000 ALTER TABLE `llx_c_shipment_mode` ENABLE KEYS */;
UNLOCK TABLES;

LOCK TABLES `llx_c_shipment_package_type` WRITE;
/*!40000 ALTER TABLE `llx_c_shipment_package_type` DISABLE KEYS */;
/*!40000 ALTER TABLE `llx_c_shipment_package_type` ENABLE KEYS */;
UNLOCK TABLES;

LOCK TABLES `llx_c_socialnetworks` WRITE;
/*!40000 ALTER TABLE `llx_c_socialnetworks` DISABLE KEYS */;
INSERT INTO `llx_c_socialnetworks` VALUES (1,1,'500px','500px','{socialid}','fa-500px',0),(2,1,'dailymotion','Dailymotion','{socialid}','',0),(3,1,'diaspora','Diaspora','{socialid}','',0),(4,1,'discord','Discord','{socialid}','fa-discord',0),(5,1,'facebook','Facebook','https://www.facebook.com/{socialid}','fa-facebook',1),(6,1,'flickr','Flickr','{socialid}','fa-flickr',0),(7,1,'gifycat','Gificat','{socialid}','',0),(8,1,'giphy','Giphy','{socialid}','',0),(9,1,'github','GitHub','https://www.github.com/{socialid}','',0),(10,1,'instagram','Instagram','https://www.instagram.com/{socialid}','fa-instagram',1),(11,1,'linkedin','LinkedIn','https://www.linkedin.com/in/{socialid}','fa-linkedin',1),(12,1,'mastodon','Mastodon','{socialid}','fa-mastodon',0),(13,1,'meetup','Meetup','{socialid}','fa-meetup',0),(14,1,'periscope','Periscope','{socialid}','',0),(15,1,'pinterest','Pinterest','{socialid}','fa-pinterest',0),(16,1,'pixelfed','Pixelfed','{socialid}','fa-pixelfed',0),(17,1,'quora','Quora','{socialid}','',0),(18,1,'reddit','Reddit','{socialid}','fa-reddit',0),(19,1,'slack','Slack','{socialid}','fa-slack',0),(20,1,'snapchat','Snapchat','{socialid}','fa-snapchat',1),(21,1,'skype','Skype','https://www.skype.com/{socialid}','fa-skype',1),(22,1,'tripadvisor','Tripadvisor','{socialid}','',0),(23,1,'tumblr','Tumblr','https://www.tumblr.com/{socialid}','fa-tumblr',0),(24,1,'twitch','Twitch','{socialid}','',0),(25,1,'twitter','X-Twitter','https://www.x.com/{socialid}','fa-twitter',1),(26,1,'vero','Vero','https://vero.co/{socialid}','',0),(27,1,'viadeo','Viadeo','https://fr.viadeo.com/fr/{socialid}','fa-viadeo',0),(28,1,'viber','Viber','{socialid}','',0),(29,1,'vimeo','Vimeo','{socialid}','fa-vimeo',0),(30,1,'whatsapp','Whatsapp','https://web.whatsapp.com/send?phone={socialid}','fa-whatsapp',1),(31,1,'wikipedia','Wikipedia','{socialid}','fa-wikipedia-w',0),(32,1,'xing','Xing','{socialid}','fa-xing',0),(33,1,'youtube','Youtube','https://www.youtube.com/{socialid}','fa-youtube',1);
/*!40000 ALTER TABLE `llx_c_socialnetworks` ENABLE KEYS */;
UNLOCK TABLES;

LOCK TABLES `llx_c_stcomm` WRITE;
/*!40000 ALTER TABLE `llx_c_stcomm` DISABLE KEYS */;
INSERT INTO `llx_c_stcomm` VALUES (-1,'ST_NO','Do not contact',NULL,0,1),(0,'ST_NEVER','Never contacted',NULL,0,1),(1,'ST_TODO','To contact',NULL,0,1),(2,'ST_PEND','Contact in progress',NULL,0,1),(3,'ST_DONE','Contacted',NULL,0,1);
/*!40000 ALTER TABLE `llx_c_stcomm` ENABLE KEYS */;
UNLOCK TABLES;

LOCK TABLES `llx_c_stcommcontact` WRITE;
/*!40000 ALTER TABLE `llx_c_stcommcontact` DISABLE KEYS */;
INSERT INTO `llx_c_stcommcontact` VALUES (-1,'ST_NO','Do not contact',NULL,1),(0,'ST_NEVER','Never contacted',NULL,1),(1,'ST_TODO','To contact',NULL,1),(2,'ST_PEND','Contact in progress',NULL,1),(3,'ST_DONE','Contacted',NULL,1);
/*!40000 ALTER TABLE `llx_c_stcommcontact` ENABLE KEYS */;
UNLOCK TABLES;

LOCK TABLES `llx_c_ticket_category` WRITE;
/*!40000 ALTER TABLE `llx_c_ticket_category` DISABLE KEYS */;
INSERT INTO `llx_c_ticket_category` VALUES (1,1,'OTHER','Other',0,1,0,NULL,NULL,10,1);
/*!40000 ALTER TABLE `llx_c_ticket_category` ENABLE KEYS */;
UNLOCK TABLES;

LOCK TABLES `llx_c_ticket_resolution` WRITE;
/*!40000 ALTER TABLE `llx_c_ticket_resolution` DISABLE KEYS */;
INSERT INTO `llx_c_ticket_resolution` VALUES (1,1,'SOLVED','10','Solved',1,0,NULL),(2,1,'CANCELED','50','Canceled',1,0,NULL),(3,1,'OTHER','90','Other',1,0,NULL);
/*!40000 ALTER TABLE `llx_c_ticket_resolution` ENABLE KEYS */;
UNLOCK TABLES;

LOCK TABLES `llx_c_ticket_severity` WRITE;
/*!40000 ALTER TABLE `llx_c_ticket_severity` DISABLE KEYS */;
INSERT INTO `llx_c_ticket_severity` VALUES (1,1,'LOW','10','Low','',1,0,NULL),(2,1,'NORMAL','20','Normal','',1,1,NULL),(3,1,'HIGH','30','High','',1,0,NULL),(4,1,'BLOCKING','40','Critical / blocking','',1,0,NULL);
/*!40000 ALTER TABLE `llx_c_ticket_severity` ENABLE KEYS */;
UNLOCK TABLES;

LOCK TABLES `llx_c_ticket_type` WRITE;
/*!40000 ALTER TABLE `llx_c_ticket_type` DISABLE KEYS */;
INSERT INTO `llx_c_ticket_type` VALUES (1,1,'COM','10','Commercial question',1,0,NULL),(2,1,'HELP','15','Request for functionnal help',1,0,NULL),(3,1,'ISSUE','20','Issue or bug',1,0,NULL),(4,1,'PROBLEM','22','Problem',0,0,NULL),(5,1,'REQUEST','25','Change or enhancement request',1,0,NULL),(6,1,'PROJECT','30','Project',0,0,NULL),(7,1,'OTHER','40','Other',1,1,NULL);
/*!40000 ALTER TABLE `llx_c_ticket_type` ENABLE KEYS */;
UNLOCK TABLES;

LOCK TABLES `llx_c_transport_mode` WRITE;
/*!40000 ALTER TABLE `llx_c_transport_mode` DISABLE KEYS */;
INSERT INTO `llx_c_transport_mode` VALUES (1,1,'MAR','Transport maritime (y compris camions ou wagons sur bateau)',1),(2,1,'TRA','Transport par chemin de fer (y compris camions sur wagon)',1),(3,1,'ROU','Transport par route',1),(4,1,'AIR','Transport par air',1),(5,1,'POS','Envois postaux',1),(6,1,'OLE','Installations de transport fixe (oléoduc)',1),(7,1,'NAV','Transport par navigation intérieure',1),(8,1,'PRO','Propulsion propre',1);
/*!40000 ALTER TABLE `llx_c_transport_mode` ENABLE KEYS */;
UNLOCK TABLES;

LOCK TABLES `llx_c_tva` WRITE;
/*!40000 ALTER TABLE `llx_c_tva` DISABLE KEYS */;
INSERT INTO `llx_c_tva` VALUES (1,1,13,NULL,'',0,0,'0','0','0','0',0,0,'TVA 0%',1,NULL,NULL),(2,1,13,NULL,'',0,9,'0','0','0','0',0,0,'TVA 9%',1,NULL,NULL),(3,1,13,NULL,'',0,19,'0','0','0','0',0,0,'TVA 19%',1,NULL,NULL),(4,1,35,NULL,'',0,0,'0','0','0','0',0,0,'VAT rate 0',1,NULL,NULL),(5,1,35,NULL,'',0,7,'0','0','0','0',0,0,'VAT rate - reduced',1,NULL,NULL),(6,1,35,NULL,'',0,14,'0','0','0','0',0,0,'VAT rate - standard',1,NULL,NULL),(7,1,23,NULL,'',0,0,'0','0','0','0',0,0,'IVA Rate 0',1,NULL,NULL),(8,1,23,NULL,'',0,10.5,'0','0','0','0',0,0,'IVA reduced rate',1,NULL,NULL),(9,1,23,NULL,'',0,21,'0','0','0','0',0,0,'IVA standard rate',1,NULL,NULL),(10,1,28,NULL,'',0,0,'0','0','0','0',0,0,'VAT rate 0',1,NULL,NULL),(11,1,28,NULL,'',0,10,'0','0','0','0',0,0,'VAT rate - standard',1,NULL,NULL),(12,1,41,NULL,'',0,0,'0','0','0','0',0,0,'VAT rate 0',1,NULL,NULL),(13,1,41,NULL,'',0,10,'0','0','0','0',0,0,'VAT rate - reduced',1,NULL,NULL),(14,1,41,NULL,'',0,20,'0','0','0','0',0,0,'VAT rate - standard',1,NULL,NULL),(15,1,56,NULL,'',0,0,'0','0','0','0',0,0,'VAT rate - reduced',1,NULL,NULL),(16,1,59,NULL,'',0,0,'0','0','0','0',0,0,'VAT rate 0',1,NULL,NULL),(17,1,59,NULL,'',0,7,'0','0','0','0',0,0,'VAT rate - reduced',1,NULL,NULL),(18,1,59,NULL,'',0,20,'0','0','0','0',0,0,'VAT rate - standard',1,NULL,NULL),(19,1,2,NULL,'',0,0,'0','0','0','0',0,0,'VAT rate 0 ou non applicable',1,NULL,NULL),(20,1,2,NULL,'',0,6,'0','0','0','0',0,0,'VAT rate - reduced',1,NULL,NULL),(21,1,2,NULL,'',0,21,'0','0','0','0',0,0,'VAT rate - standard',1,NULL,NULL),(22,1,2,NULL,'',0,12,'0','0','0','0',0,0,'VAT rate - reduced',1,NULL,NULL),(23,1,14,NULL,'',0,0,'0','0','0','0',0,0,'VAT rate 0',1,NULL,NULL),(24,1,14,NULL,'',0,7,'0','0','0','0',0,0,'VAT rate - standard',1,NULL,NULL),(25,1,14,NULL,'',0,5,'9.975','1','0','0',0,0,'GST/TPS and PST/TVQ rate for Province',1,NULL,NULL),(26,1,24,NULL,'',0,0,'0','0','0','0',0,0,'VAT rate 0',1,NULL,NULL),(27,1,24,NULL,'',0,19.25,'0','0','0','0',0,0,'VAT rate - standard',1,NULL,NULL),(28,1,67,NULL,'',0,0,'0','0','0','0',0,0,'VAT rate 0',1,NULL,NULL),(29,1,67,NULL,'',0,19,'0','0','0','0',0,0,'VAT rate - standard',1,NULL,NULL),(30,1,9,NULL,'',0,0,'0','0','0','0',0,0,'VAT rate 0',1,NULL,NULL),(31,1,9,NULL,'',0,13,'0','0','0','0',0,0,'VAT rate - reduced 0',1,NULL,NULL),(32,1,9,NULL,'',0,3,'0','0','0','0',0,0,'VAT rate -  super-reduced 0',1,NULL,NULL),(33,1,9,NULL,'',0,17,'0','0','0','0',0,0,'VAT rate - standard',1,NULL,NULL),(34,1,72,NULL,'',0,0,'0','0','0','0',0,0,'VAT rate 0',1,NULL,NULL),(35,1,72,NULL,'',0,18,'0.9','1','0','0',0,0,'VAT rate 18+0.9',1,NULL,NULL),(36,1,76,NULL,'',0,25,'0','0','0','0',0,0,'PDV 25%',1,NULL,NULL),(37,1,76,NULL,'',0,13,'0','0','0','0',0,0,'PDV 13%',1,NULL,NULL),(38,1,76,NULL,'',0,5,'0','0','0','0',0,0,'PDV 5%',1,NULL,NULL),(39,1,76,NULL,'',0,0,'0','0','0','0',0,0,'PDV 0%',1,NULL,NULL),(40,1,78,NULL,'',0,0,'0','0','0','0',0,0,'VAT rate 0',1,NULL,NULL),(41,1,78,NULL,'',0,9,'0','0','0','0',0,0,'VAT rate 9',1,NULL,NULL),(42,1,78,NULL,'',0,5,'0','0','0','0',0,0,'VAT rate 5',1,NULL,NULL),(43,1,78,NULL,'',0,19,'0','0','0','0',0,0,'VAT rate - standard',1,NULL,NULL),(44,1,80,NULL,'',0,0,'0','0','0','0',0,0,'VAT rate 0',1,NULL,NULL),(45,1,80,NULL,'',0,25,'0','0','0','0',0,0,'VAT rate - standard',1,NULL,NULL),(46,1,1,NULL,'',0,0,'0','0','0','0',0,0,'VAT rate 0 ou non applicable',1,NULL,NULL),(47,1,1,NULL,'',0,20,'0','0','0','0',0,0,'VAT rate - standard (France hors DOM-TOM)',1,NULL,NULL),(48,1,1,NULL,'',0,10,'0','0','0','0',0,0,'VAT rate - reduced',1,NULL,NULL),(49,1,1,NULL,'',0,5.5,'0','0','0','0',0,0,'VAT rate - reduced (France hors DOM-TOM)',1,NULL,NULL),(50,1,1,NULL,'',0,2.1,'0','0','0','0',0,0,'VAT rate - super-reduced',1,NULL,NULL),(51,1,1,NULL,'85',0,8.5,'0','0','0','0',0,0,'VAT rate - standard (DOM sauf Guyane et Saint-Martin)',0,NULL,NULL),(52,1,1,NULL,'85NPR',0,8.5,'0','0','0','0',0,1,'VAT rate - standard (DOM sauf Guyane et Saint-Martin), non perçu par le vendeur mais récupérable par acheteur',0,NULL,NULL),(53,1,1,NULL,'85NPROM',0,8.5,'2','3','0','0',0,1,'VAT rate - standard (DOM sauf Guyane et Saint-Martin), NPR, Octroi de Mer',0,NULL,NULL),(54,1,1,NULL,'85NPROMOMR',0,8.5,'2','3','2.5','3',0,1,'VAT rate - standard (DOM sauf Guyane et Saint-Martin), NPR, Octroi de Mer et Octroi de Mer Regional',0,NULL,NULL),(55,1,16,NULL,'',0,0,'0','0','0','0',0,0,'VAT rate 0',1,NULL,NULL),(56,1,16,NULL,'TPS95',0,10,'0','0','0','0',0,0,'VAT 9.5',1,NULL,NULL),(57,1,16,NULL,'TPS95C',0,10,'1','1','0','0',0,0,'VAT 9.5+CSS',1,NULL,NULL),(58,1,16,NULL,'TPS10',0,10,'0','0','0','0',0,0,'VAT 10',1,NULL,NULL),(59,1,16,NULL,'TPS10C',0,10,'1','1','0','0',0,0,'VAT 10+CSS',1,NULL,NULL),(60,1,16,NULL,'TPS18',0,18,'0','0','0','0',0,0,'VAT 18',1,NULL,NULL),(61,1,16,NULL,'TPS18C',0,18,'1','1','0','0',0,0,'VAT 18+CSS',1,NULL,NULL),(62,1,5,NULL,'',0,0,'0','0','0','0',0,0,'No VAT',1,NULL,NULL),(63,1,5,NULL,'',0,7,'0','0','0','0',0,0,'ermäßigte USt.',1,NULL,NULL),(64,1,5,NULL,'',0,5.5,'0','0','0','0',0,0,'USt. Forst',0,NULL,NULL),(65,1,5,NULL,'',0,10.7,'0','0','0','0',0,0,'USt. Landwirtschaft',0,NULL,NULL),(66,1,5,NULL,'',0,19,'0','0','0','0',0,0,'allgemeine Ust.',1,NULL,NULL),(67,1,102,NULL,'',0,0,'0','0','0','0',0,0,'Μηδενικό Φ.Π.Α.',1,NULL,NULL),(68,1,102,NULL,'',0,24,'0','0','0','0',0,0,'Κανονικός Φ.Π.Α.',1,NULL,NULL),(69,1,102,NULL,'',0,13,'0','0','0','0',0,0,'Μειωμένος Φ.Π.Α.',1,NULL,NULL),(70,1,102,NULL,'',0,6,'0','0','0','0',0,0,'Υπερμειωμένος Φ.Π.Α.',1,NULL,NULL),(71,1,102,NULL,'',0,3,'0','0','0','0',0,0,'Νήσων υπερμειωμένος Φ.Π.Α.',1,NULL,NULL),(72,1,102,NULL,'',0,9,'0','0','0','0',0,0,'Νήσων μειωμένος Φ.Π.Α.',1,NULL,NULL),(73,1,102,NULL,'',0,4,'0','0','0','0',0,0,'Νήσων υπερμειωμένος Φ.Π.Α.',1,NULL,NULL),(74,1,102,NULL,'',0,17,'0','0','0','0',0,0,'Νήσων υπερμειωμένος Φ.Π.Α.',1,NULL,NULL),(75,1,116,NULL,'',0,0,'0','0','0','0',0,0,'VAT rate 0',1,NULL,NULL),(76,1,116,NULL,'',0,25.5,'0','0','0','0',0,0,'VAT rate - standard',1,NULL,NULL),(77,1,116,NULL,'',0,7,'0','0','0','0',0,0,'VAT rate - reduced',1,NULL,NULL),(78,1,117,NULL,'',0,0,'0','0','0','0',0,0,'VAT rate 0',0,NULL,NULL),(79,1,117,NULL,'C+S-5',0,0,'2.5','1','2.5','1',0,0,'CGST+SGST - Same state sales',1,NULL,NULL),(80,1,117,NULL,'I-5',0,5,'0','0','0','0',0,0,'IGST',1,NULL,NULL),(81,1,117,NULL,'C+S-12',0,0,'6','1','6','1',0,0,'CGST+SGST - Same state sales',1,NULL,NULL),(82,1,117,NULL,'I-12',0,12,'0','0','0','0',0,0,'IGST',1,NULL,NULL),(83,1,117,NULL,'C+S-18',0,0,'9','1','9','1',0,0,'CGST+SGST - Same state sales',1,NULL,NULL),(84,1,117,NULL,'I-18',0,18,'0','0','0','0',0,0,'IGST',1,NULL,NULL),(85,1,117,NULL,'C+S-28',0,0,'14','1','14','1',0,0,'CGST+SGST - Same state sales',1,NULL,NULL),(86,1,117,NULL,'I-28',0,28,'0','0','0','0',0,0,'IGST',1,NULL,NULL),(87,1,8,NULL,'',0,0,'0','0','0','0',0,0,'VAT rate 0',1,NULL,NULL),(88,1,8,NULL,'',0,23,'0','0','0','0',0,0,'VAT rate - standard',1,NULL,NULL),(89,1,8,NULL,'',0,13.5,'0','0','0','0',0,0,'VAT rate - reduced',1,NULL,NULL),(90,1,8,NULL,'',0,9,'0','0','0','0',0,0,'VAT rate - reduced',1,NULL,NULL),(91,1,8,NULL,'',0,4.8,'0','0','0','0',0,0,'VAT rate - reduced',1,NULL,NULL),(92,1,3,NULL,'',0,0,'0','0','0','0',0,0,'VAT rate 0',1,NULL,NULL),(93,1,3,NULL,'',0,10,'0','0','0','0',0,0,'VAT rate - reduced',1,NULL,NULL),(94,1,3,NULL,'',0,4,'0','0','0','0',0,0,'VAT rate - super-reduced',1,NULL,NULL),(95,1,3,NULL,'',0,22,'0','0','0','0',0,0,'VAT rate - standard',1,NULL,NULL),(96,1,21,NULL,'',0,0,'0','0','0','0',0,0,'IVA Rate 0',1,NULL,NULL),(97,1,21,NULL,'',0,18,'7.5','2','0','0',0,0,'IVA standard rate',1,NULL,NULL),(98,1,123,NULL,'',0,0,'0','0','0','0',0,0,'VAT rate 0',1,NULL,NULL),(99,1,123,NULL,'',0,5,'0','0','0','0',0,0,'VAT rate 5',1,NULL,NULL),(100,1,140,NULL,'',0,0,'0','0','0','0',0,0,'VAT rate 0',1,NULL,NULL),(101,1,140,NULL,'',0,14,'0','0','0','0',0,0,'VAT rate - intermediary',1,NULL,NULL),(102,1,140,NULL,'',0,8,'0','0','0','0',0,0,'VAT rate - reduced',1,NULL,NULL),(103,1,140,NULL,'',0,3,'0','0','0','0',0,0,'VAT rate - super-reduced',1,NULL,NULL),(104,1,140,NULL,'',0,17,'0','0','0','0',0,0,'VAT rate - standard',1,NULL,NULL),(105,1,147,NULL,'',0,0,'0','0','0','0',0,0,'VAT rate 0',1,NULL,NULL),(106,1,147,NULL,'',0,18,'0','0','0','0',0,0,'VAT rate - standard',1,NULL,NULL),(107,1,27,NULL,'',0,0,'0','0','0','0',0,0,'VAT rate 0 ou non applicable',1,NULL,NULL),(108,1,27,NULL,'',0,8.5,'0','0','0','0',0,0,'VAT rate - standard (DOM sauf Guyane et Saint-Martin)',0,NULL,NULL),(109,1,27,NULL,'',0,8.5,'0','0','0','0',0,1,'VAT rate - standard (DOM sauf Guyane et Saint-Martin), non perçu par le vendeur mais récupérable par acheteur',0,NULL,NULL),(110,1,27,NULL,'',0,5.5,'0','0','0','0',0,0,'VAT rate - reduced (France hors DOM-TOM)',0,NULL,NULL),(111,1,27,NULL,'',0,19.6,'0','0','0','0',0,0,'VAT rate - standard (France hors DOM-TOM)',1,NULL,NULL),(112,1,27,NULL,'',0,2.1,'0','0','0','0',0,0,'VAT rate - super-reduced',1,NULL,NULL),(113,1,27,NULL,'',0,7,'0','0','0','0',0,0,'VAT rate - reduced',1,NULL,NULL),(114,1,12,NULL,'',0,0,'0','0','0','0',0,0,'VAT rate 0',1,NULL,NULL),(115,1,12,NULL,'',0,14,'0','0','0','0',0,0,'VAT rate - reduced',1,NULL,NULL),(116,1,12,NULL,'',0,10,'0','0','0','0',0,0,'VAT rate - reduced',1,NULL,NULL),(117,1,12,NULL,'',0,7,'0','0','0','0',0,0,'VAT rate - super-reduced',1,NULL,NULL),(118,1,12,NULL,'',0,20,'0','0','0','0',0,0,'VAT rate - standard',1,NULL,NULL),(119,1,148,NULL,'',0,0,'0','0','0','0',0,0,'VAT rate 0',1,NULL,NULL),(120,1,148,NULL,'',0,7,'0','0','0','0',0,0,'VAT rate - reduced',1,NULL,NULL),(121,1,148,NULL,'',0,5,'0','0','0','0',0,0,'VAT rate - super-reduced',1,NULL,NULL),(122,1,148,NULL,'',0,18,'0','0','0','0',0,0,'VAT rate - standard',1,NULL,NULL),(123,1,17,NULL,'',0,0,'0','0','0','0',0,0,'0 BTW tarief',1,NULL,NULL),(124,1,17,NULL,'',0,6,'0','0','0','0',0,0,'Verlaagd BTW tarief',1,NULL,NULL),(125,1,17,NULL,'',0,19,'0','0','0','0',0,0,'Algemeen BTW tarief',1,NULL,NULL),(126,1,17,NULL,'',0,21,'0','0','0','0',0,0,'Algemeen BTW tarief (vanaf 1 oktober 2012)',0,NULL,NULL),(127,1,165,NULL,'',0,0,'0','0','0','0',0,0,'VAT rate 0',1,NULL,NULL),(128,1,165,NULL,'',0,3,'0','0','0','0',0,0,'VAT standard 3',1,NULL,NULL),(129,1,165,NULL,'',0,6,'0','0','0','0',0,0,'VAT standard 6',1,NULL,NULL),(130,1,165,NULL,'',0,11,'0','0','0','0',0,0,'VAT rate - standard',1,NULL,NULL),(131,1,165,NULL,'',0,22,'0','0','0','0',0,0,'VAT standard high',1,NULL,NULL),(132,1,166,NULL,'',0,0,'0','0','0','0',0,0,'VAT rate 0',1,NULL,NULL),(133,1,166,NULL,'',0,15,'0','0','0','0',0,0,'VAT rate - standard',1,NULL,NULL),(134,1,169,NULL,'',0,0,'0','0','0','0',0,0,'VAT rate 0',1,NULL,NULL),(135,1,169,NULL,'',0,5,'0','0','0','0',0,0,'VAT rate - standard',1,NULL,NULL),(136,1,173,NULL,'',0,0,'0','0','0','0',0,0,'VAT rate 0',1,NULL,NULL),(137,1,173,NULL,'',0,14,'0','0','0','0',0,0,'VAT rate - reduced',1,NULL,NULL),(138,1,173,NULL,'',0,8,'0','0','0','0',0,0,'VAT rate - reduced',1,NULL,NULL),(139,1,173,NULL,'',0,25,'0','0','0','0',0,0,'VAT rate - standard',1,NULL,NULL),(140,1,178,NULL,'',0,0,'0','0','0','0',0,0,'ITBMS Rate 0',1,NULL,NULL),(141,1,178,NULL,'',0,7,'0','0','0','0',0,0,'ITBMS standard rate',1,NULL,NULL),(142,1,181,NULL,'',0,0,'0','0','0','0',0,0,'VAT rate 0',1,NULL,NULL),(143,1,181,NULL,'',0,18,'0','0','0','0',0,0,'VAT rate - standard',1,NULL,NULL),(144,1,184,NULL,'',0,0,'0','0','0','0',0,0,'VAT rate 0',1,NULL,NULL),(145,1,184,NULL,'',0,8,'0','0','0','0',0,0,'VAT rate - reduced',1,NULL,NULL),(146,1,184,NULL,'',0,3,'0','0','0','0',0,0,'VAT rate - reduced',1,NULL,NULL),(147,1,184,NULL,'',0,23,'0','0','0','0',0,0,'VAT rate - standard',1,NULL,NULL),(148,1,25,NULL,'',0,0,'0','0','0','0',0,0,'VAT rate 0',1,NULL,NULL),(149,1,25,NULL,'',0,13,'0','0','0','0',0,0,'VAT rate - reduced',1,NULL,NULL),(150,1,25,NULL,'',0,23,'0','0','0','0',0,0,'VAT rate - standard',1,NULL,NULL),(151,1,25,NULL,'',0,6,'0','0','0','0',0,0,'VAT rate - reduced',1,NULL,NULL),(152,1,188,NULL,'',0,0,'0','0','0','0',0,0,'VAT rate 0',1,NULL,NULL),(153,1,188,NULL,'',0,9,'0','0','0','0',0,0,'VAT rate - reduced',1,NULL,NULL),(154,1,188,NULL,'',0,19,'0','0','0','0',0,0,'VAT rate - standard',1,NULL,NULL),(155,1,188,NULL,'',0,5,'0','0','0','0',0,0,'VAT rate - reduced',1,NULL,NULL),(156,1,26,NULL,'',0,0,'0','0','0','0',0,0,'VAT rate 0',1,NULL,NULL),(157,1,26,NULL,'',0,5,'0','0','0','0',0,0,'VAT rate 5',1,NULL,NULL),(158,1,86,NULL,'',0,0,'0','0','0','0',0,0,'SIN IVA',1,NULL,NULL),(159,1,86,NULL,'',0,13,'0','0','0','0',0,0,'IVA 13',1,NULL,NULL),(160,1,22,NULL,'',0,0,'0','0','0','0',0,0,'VAT rate 0',1,NULL,NULL),(161,1,22,NULL,'',0,10,'0','0','0','0',0,0,'VAT rate - reduced',1,NULL,NULL),(162,1,22,NULL,'',0,18,'0','0','0','0',0,0,'VAT rate - standard',1,NULL,NULL),(163,1,201,NULL,'',0,0,'0','0','0','0',0,0,'VAT rate 0',1,NULL,NULL),(164,1,201,NULL,'',0,10,'0','0','0','0',0,0,'VAT rate - reduced',1,NULL,NULL),(165,1,201,NULL,'',0,20,'0','0','0','0',0,0,'VAT rate - standard',1,NULL,NULL),(166,1,202,NULL,'',0,0,'0','0','0','0',0,0,'VAT rate 0',1,NULL,NULL),(167,1,202,NULL,'',0,9.5,'0','0','0','0',0,0,'VAT rate - reduced',1,NULL,NULL),(168,1,202,NULL,'',0,22,'0','0','0','0',0,0,'VAT rate - standard',1,NULL,NULL),(169,1,205,NULL,'',0,0,'0','0','0','0',0,0,'VAT rate 0',1,NULL,NULL),(170,1,205,NULL,'',0,15,'0','0','0','0',0,0,'VAT rate - standard',1,NULL,NULL),(171,1,4,NULL,'',0,0,'0','3','-19:-15:-9','5',0,0,'VAT rate 0',1,NULL,NULL),(172,1,4,NULL,'',0,10,'1.4','3','-19:-15:-9','5',0,0,'VAT rate - reduced',1,NULL,NULL),(173,1,4,NULL,'',0,4,'0.5','3','-19:-15:-9','5',0,0,'VAT rate - super-reduced',1,NULL,NULL),(174,1,4,NULL,'',0,21,'5.2','3','-19:-15:-9','5',0,0,'VAT rate - standard',1,NULL,NULL),(175,1,20,NULL,'',0,0,'0','0','0','0',0,0,'VAT rate 0',1,NULL,NULL),(176,1,20,NULL,'',0,12,'0','0','0','0',0,0,'VAT rate - reduced',1,NULL,NULL),(177,1,20,NULL,'',0,6,'0','0','0','0',0,0,'VAT rate - super-reduced',1,NULL,NULL),(178,1,20,NULL,'',0,25,'0','0','0','0',0,0,'VAT rate - standard',1,NULL,NULL),(179,1,6,NULL,'',0,0,'0','0','0','0',0,0,'VAT rate 0',1,NULL,NULL),(180,1,6,NULL,'',0,3.8,'0','0','0','0',0,0,'VAT rate - reduced',1,NULL,NULL),(181,1,6,NULL,'',0,2.6,'0','0','0','0',0,0,'VAT rate - super-reduced',1,NULL,NULL),(182,1,6,NULL,'',0,8.1,'0','0','0','0',0,0,'VAT rate - standard',1,NULL,NULL),(183,1,207,NULL,'',0,0,'0','0','0','0',0,0,'VAT 0',1,NULL,NULL),(184,1,207,NULL,'',0,15,'0','0','0','0',0,0,'VAT 15%',1,NULL,NULL),(185,1,213,NULL,'',0,0,'0','0','0','0',0,0,'VAT 0',1,NULL,NULL),(186,1,213,NULL,'',0,5,'0','0','0','0',0,0,'VAT 5%',1,NULL,NULL),(187,1,10,NULL,'',0,0,'0','0','0','0',0,0,'VAT rate 0',1,NULL,NULL),(188,1,10,NULL,'',0,12,'0','0','0','0',0,0,'VAT 12%',1,NULL,NULL),(189,1,10,NULL,'',0,18,'0','0','0','0',0,0,'VAT 18%',1,NULL,NULL),(190,1,10,NULL,'',0,7.5,'0','0','0','0',0,0,'VAT 6% Majoré à 25% (7.5%)',1,NULL,NULL),(191,1,10,NULL,'',0,15,'0','0','0','0',0,0,'VAT 12% Majoré à 25% (15%)',1,NULL,NULL),(192,1,10,NULL,'',0,22.5,'0','0','0','0',0,0,'VAT 18% Majoré à 25% (22.5%)',1,NULL,NULL),(193,1,10,NULL,'',0,6,'0','0','0','0',0,0,'VAT 6%',1,NULL,NULL),(194,1,10,NULL,'',0,18.18,'1','4','0','0',0,0,'VAT 18%+FODEC',1,NULL,NULL),(195,1,226,NULL,'',0,0,'0','0','0','0',0,0,'VAT rate 0',1,NULL,NULL),(196,1,226,NULL,'',0,20,'0','0','0','0',0,0,'VAT standart rate',1,NULL,NULL),(197,1,7,NULL,'',0,0,'0','0','0','0',0,0,'VAT rate 0',1,NULL,NULL),(198,1,7,NULL,'',0,17.5,'0','0','0','0',0,0,'VAT rate - standard before 2011',1,NULL,NULL),(199,1,7,NULL,'',0,5,'0','0','0','0',0,0,'VAT rate - reduced',1,NULL,NULL),(200,1,7,NULL,'',0,20,'0','0','0','0',0,0,'VAT rate - standard',1,NULL,NULL),(201,1,11,NULL,'',0,0,'0','0','0','0',0,0,'No Sales Tax',1,NULL,NULL),(202,1,11,NULL,'',0,4,'0','0','0','0',0,0,'Sales Tax 4%',1,NULL,NULL),(203,1,11,NULL,'',0,6,'0','0','0','0',0,0,'Sales Tax 6%',1,NULL,NULL),(204,1,193,NULL,'',0,0,'0','0','0','0',0,0,'No VAT in SPM',1,NULL,NULL),(205,1,246,NULL,'',0,0,'0','0','0','0',0,0,'VAT rate 0',1,NULL,NULL),(206,1,151,NULL,'',0,0,'0','0','0','0',0,0,'VAT rate 0',1,NULL,NULL),(207,1,151,NULL,'',0,14,'0','0','0','0',0,0,'VAT rate 14',1,NULL,NULL),(208,1,152,NULL,'',0,0,'0','0','0','0',0,0,'VAT rate 0',1,NULL,NULL),(209,1,152,NULL,'',0,15,'0','0','0','0',0,0,'VAT rate 15',1,NULL,NULL),(210,1,114,NULL,'',0,0,'0','0','0','0',0,0,'No ISV',1,NULL,NULL),(211,1,114,NULL,'',0,12,'0','0','0','0',0,0,'ISV 12%',1,NULL,NULL),(212,1,154,NULL,'',0,0,'0','0','0','0',0,0,'No VAT',1,NULL,NULL),(213,1,154,NULL,'',0,16,'0','0','0','0',0,0,'VAT 16%',1,NULL,NULL),(214,1,154,NULL,'',0,10,'0','0','0','0',0,0,'VAT Frontero',1,NULL,NULL),(215,1,46,NULL,'',0,0,'0','0','0','0',0,0,'No VAT',1,NULL,NULL),(216,1,46,NULL,'',0,15,'0','0','0','0',0,0,'VAT 15%',1,NULL,NULL),(217,1,46,NULL,'',0,7.5,'0','0','0','0',0,0,'VAT 7.5%',1,NULL,NULL),(218,1,232,NULL,'',0,0,'0','0','0','0',0,0,'No VAT',1,NULL,NULL),(219,1,232,NULL,'',0,12,'0','0','0','0',0,0,'VAT 12%',1,NULL,NULL),(220,1,232,NULL,'',0,8,'0','0','0','0',0,0,'VAT 8%',1,NULL,NULL),(221,1,233,NULL,'',0,0,'0','0','0','0',0,0,'Thuế GTGT đươc khấu trừ 0%',1,NULL,NULL),(222,1,233,NULL,'',0,5,'0','0','0','0',0,0,'Thuế GTGT đươc khấu trừ 5%',1,NULL,NULL),(223,1,233,NULL,'',0,8,'0','0','0','0',0,0,'Thuế GTGT đươc khấu trừ 8%',1,NULL,NULL),(224,1,233,NULL,'',0,10,'0','0','0','0',0,0,'Thuế GTGT đươc khấu trừ 10%',1,NULL,NULL),(225,1,61,NULL,'',0,0,'0','0','0','0',0,0,'No VAT',1,NULL,NULL),(226,1,61,NULL,'',0,10,'0','0','0','0',0,0,'VAT 10%',1,NULL,NULL),(227,1,61,NULL,'',0,18,'0','0','0','0',0,0,'VAT 18%',1,NULL,NULL),(228,1,221,NULL,'',0,0,'0','0','0','0',0,0,'No VAT',1,NULL,NULL),(229,1,221,NULL,'',0,1,'0','0','0','0',0,0,'VAT 1%',1,NULL,NULL),(230,1,221,NULL,'',0,8,'0','0','0','0',0,0,'VAT 8%',1,NULL,NULL),(231,1,221,NULL,'',0,18,'0','0','0','0',0,0,'VAT 18%',1,NULL,NULL);
/*!40000 ALTER TABLE `llx_c_tva` ENABLE KEYS */;
UNLOCK TABLES;

LOCK TABLES `llx_c_type_contact` WRITE;
/*!40000 ALTER TABLE `llx_c_type_contact` DISABLE KEYS */;
INSERT INTO `llx_c_type_contact` VALUES (1,'contrat','internal','SALESREPSIGN','Commercial signataire du contrat',1,NULL,0),(2,'contrat','internal','SALESREPFOLL','Commercial suivi du contrat',1,NULL,0),(3,'contrat','external','BILLING','Contact client facturation contrat',1,NULL,0),(4,'contrat','external','CUSTOMER','Contact client suivi contrat',1,NULL,0),(5,'contrat','external','SALESREPSIGN','Contact client signataire contrat',1,NULL,0),(6,'propal','internal','SALESREPFOLL','Commercial à l\'origine de la propale',1,NULL,0),(7,'propal','external','BILLING','Contact client facturation propale',1,NULL,0),(8,'propal','external','CUSTOMER','Contact client suivi propale',1,NULL,0),(9,'propal','external','SHIPPING','Contact client livraison propale',1,NULL,0),(10,'facture','internal','SALESREPFOLL','Responsable suivi du paiement',1,NULL,0),(11,'facture','external','BILLING','Contact client facturation',1,NULL,0),(12,'facture','external','SHIPPING','Contact client livraison',1,NULL,0),(13,'facture','external','SERVICE','Contact client prestation',1,NULL,0),(14,'invoice_supplier','internal','SALESREPFOLL','Responsable suivi du paiement',1,NULL,0),(15,'invoice_supplier','external','BILLING','Contact fournisseur facturation',1,NULL,0),(16,'invoice_supplier','external','SHIPPING','Contact fournisseur livraison',1,NULL,0),(17,'invoice_supplier','external','SERVICE','Contact fournisseur prestation',1,NULL,0),(18,'agenda','internal','ACTOR','Responsable',1,NULL,0),(19,'agenda','internal','GUEST','Guest',1,NULL,0),(20,'agenda','external','ACTOR','Responsable',1,NULL,0),(21,'agenda','external','GUEST','Guest',1,NULL,0),(22,'commande','internal','SALESREPFOLL','Responsable suivi de la commande',1,NULL,0),(23,'commande','external','BILLING','Contact client facturation commande',1,NULL,0),(24,'commande','external','CUSTOMER','Contact client suivi commande',1,NULL,0),(25,'commande','external','SHIPPING','Contact client livraison commande',1,NULL,0),(26,'shipping','internal','SALESREPFOLL','Representative following-up shipping',1,NULL,0),(27,'shipping','external','BILLING','Customer invoice contact',1,NULL,0),(28,'shipping','external','CUSTOMER','Customer shipping contact',1,NULL,0),(29,'shipping','external','SHIPPING','Loading facility',1,NULL,0),(30,'shipping','external','DELIVERY','Delivery facility',1,NULL,0),(31,'fichinter','internal','INTERREPFOLL','Responsable suivi de l\'intervention',1,NULL,0),(32,'fichinter','internal','INTERVENING','Intervenant',1,NULL,0),(33,'fichinter','external','BILLING','Contact client facturation intervention',1,NULL,0),(34,'fichinter','external','CUSTOMER','Contact client suivi de l\'intervention',1,NULL,0),(35,'order_supplier','internal','SALESREPFOLL','Responsable suivi de la commande',1,NULL,0),(36,'order_supplier','internal','SHIPPING','Responsable réception de la commande',1,NULL,0),(37,'order_supplier','external','BILLING','Contact fournisseur facturation commande',1,NULL,0),(38,'order_supplier','external','CUSTOMER','Contact fournisseur suivi commande',1,NULL,0),(39,'order_supplier','external','SHIPPING','Contact fournisseur livraison commande',1,NULL,0),(40,'dolresource','internal','USERINCHARGE','In charge of resource',1,NULL,0),(41,'dolresource','external','THIRDINCHARGE','In charge of resource',1,NULL,0),(42,'ticket','internal','SUPPORTTEC','Utilisateur contact support',1,NULL,0),(43,'ticket','internal','CONTRIBUTOR','Intervenant',1,NULL,0),(44,'ticket','external','SUPPORTCLI','Contact client suivi incident',1,NULL,0),(45,'ticket','external','CONTRIBUTOR','Intervenant',1,NULL,0),(46,'project','internal','PROJECTLEADER','Chef de Projet',1,NULL,0),(47,'project','internal','PROJECTCONTRIBUTOR','Intervenant',1,NULL,0),(48,'project','external','PROJECTLEADER','Chef de Projet',1,NULL,0),(49,'project','external','PROJECTCONTRIBUTOR','Intervenant',1,NULL,0),(50,'project_task','internal','TASKEXECUTIVE','Responsable',1,NULL,0),(51,'project_task','internal','TASKCONTRIBUTOR','Intervenant',1,NULL,0),(52,'project_task','external','TASKEXECUTIVE','Responsable',1,NULL,0),(53,'project_task','external','TASKCONTRIBUTOR','Intervenant',1,NULL,0),(54,'supplier_proposal','internal','SALESREPFOLL','Responsable suivi de la demande',1,NULL,0),(55,'supplier_proposal','external','BILLING','Contact fournisseur facturation',1,NULL,0),(56,'supplier_proposal','external','SHIPPING','Contact fournisseur livraison',1,NULL,0),(57,'supplier_proposal','external','SERVICE','Contact fournisseur prestation',1,NULL,0),(58,'conferenceorbooth','internal','MANAGER','Conference or Booth manager',1,NULL,0),(59,'conferenceorbooth','external','SPEAKER','Conference Speaker',1,NULL,0),(60,'conferenceorbooth','external','RESPONSIBLE','Booth responsible',1,NULL,0),(61,'societe','external','SALESREPTHIRD','Sales Representative',1,NULL,0);
/*!40000 ALTER TABLE `llx_c_type_contact` ENABLE KEYS */;
UNLOCK TABLES;

LOCK TABLES `llx_c_type_fees` WRITE;
/*!40000 ALTER TABLE `llx_c_type_fees` DISABLE KEYS */;
INSERT INTO `llx_c_type_fees` VALUES (1,'TF_OTHER','Other',0,NULL,1,NULL,0),(2,'TF_TRIP','Transportation',0,NULL,1,NULL,0),(3,'TF_LUNCH','Lunch',0,NULL,1,NULL,0),(4,'EX_KME','ExpLabelKm',0,NULL,1,NULL,0),(5,'EX_FUE','ExpLabelFuelCV',0,NULL,0,NULL,0),(6,'EX_HOT','ExpLabelHotel',0,NULL,0,NULL,0),(7,'EX_PAR','ExpLabelParkingCV',0,NULL,0,NULL,0),(8,'EX_TOL','ExpLabelTollCV',0,NULL,0,NULL,0),(9,'EX_TAX','ExpLabelVariousTaxes',0,NULL,0,NULL,0),(10,'EX_IND','ExpLabelIndemnityTransSubscrip',0,NULL,0,NULL,0),(11,'EX_SUM','ExpLabelMaintenanceSupply',0,NULL,0,NULL,0),(12,'EX_SUO','ExpLabelOfficeSupplies',0,NULL,0,NULL,0),(13,'EX_CAR','ExpLabelCarRental',0,NULL,0,NULL,0),(14,'EX_DOC','ExpLabelDocumentation',0,NULL,0,NULL,0),(15,'EX_CUR','ExpLabelCustomersReceiving',0,NULL,0,NULL,0),(16,'EX_OTR','ExpLabelOtherReceiving',0,NULL,0,NULL,0),(17,'EX_POS','ExpLabelPostage',0,NULL,0,NULL,0),(18,'EX_CAM','ExpLabelMaintenanceRepairCV',0,NULL,0,NULL,0),(19,'EX_EMM','ExpLabelEmployeesMeal',0,NULL,0,NULL,0),(20,'EX_GUM','ExpLabelGuestsMeal',0,NULL,0,NULL,0),(21,'EX_BRE','ExpLabelBreakfast',0,NULL,0,NULL,0),(22,'EX_FUE_VP','ExpLabelFuelPV',0,NULL,0,NULL,0),(23,'EX_TOL_VP','ExpLabelTollPV',0,NULL,0,NULL,0),(24,'EX_PAR_VP','ExpLabelParkingPV',0,NULL,0,NULL,0),(25,'EX_CAM_VP','ExpLabelMaintenanceRepairPV',0,NULL,0,NULL,0);
/*!40000 ALTER TABLE `llx_c_type_fees` ENABLE KEYS */;
UNLOCK TABLES;

LOCK TABLES `llx_c_type_resource` WRITE;
/*!40000 ALTER TABLE `llx_c_type_resource` DISABLE KEYS */;
INSERT INTO `llx_c_type_resource` VALUES (1,'RES_ROOMS','Rooms',1),(2,'RES_CARS','Cars',1);
/*!40000 ALTER TABLE `llx_c_type_resource` ENABLE KEYS */;
UNLOCK TABLES;

LOCK TABLES `llx_c_typent` WRITE;
/*!40000 ALTER TABLE `llx_c_typent` DISABLE KEYS */;
INSERT INTO `llx_c_typent` VALUES (1,'TE_STARTUP','Start-up',NULL,0,NULL,0),(2,'TE_GROUP','Grand groupe',NULL,1,NULL,0),(3,'TE_MEDIUM','PME/PMI',NULL,1,NULL,0),(4,'TE_SMALL','TPE',NULL,1,NULL,0),(5,'TE_ADMIN','Administration',NULL,1,NULL,0),(6,'TE_WHOLE','Grossiste',NULL,0,NULL,0),(7,'TE_RETAIL','Revendeur',NULL,0,NULL,0),(8,'TE_PRIVATE','Particulier',NULL,1,NULL,0),(100,'TE_OTHER','Autres',NULL,1,NULL,0),(231,'TE_A_RI','Responsable Inscripto (typo A)',23,0,NULL,0),(232,'TE_B_RNI','Responsable No Inscripto (typo B)',23,0,NULL,0),(233,'TE_C_FE','Consumidor Final/Exento (typo C)',23,0,NULL,0);
/*!40000 ALTER TABLE `llx_c_typent` ENABLE KEYS */;
UNLOCK TABLES;

LOCK TABLES `llx_c_units` WRITE;
/*!40000 ALTER TABLE `llx_c_units` DISABLE KEYS */;
INSERT INTO `llx_c_units` VALUES (1,'T',100,3,'WeightUnitton','T','weight',1),(2,'KG',110,0,'WeightUnitkg','kg','weight',1),(3,'G',120,-3,'WeightUnitg','g','weight',1),(4,'MG',130,-6,'WeightUnitmg','mg','weight',1),(5,'OZ',140,98,'WeightUnitounce','Oz','weight',1),(6,'LB',150,99,'WeightUnitpound','lb','weight',1),(7,'M',200,0,'SizeUnitm','m','size',1),(8,'DM',210,-1,'SizeUnitdm','dm','size',1),(9,'CM',220,-2,'SizeUnitcm','cm','size',1),(10,'MM',230,-3,'SizeUnitmm','mm','size',1),(11,'FT',240,98,'SizeUnitfoot','ft','size',1),(12,'IN',250,99,'SizeUnitinch','in','size',1),(13,'M2',300,0,'SurfaceUnitm2','m2','surface',1),(14,'DM2',310,-2,'SurfaceUnitdm2','dm2','surface',1),(15,'CM2',320,-4,'SurfaceUnitcm2','cm2','surface',1),(16,'MM2',330,-6,'SurfaceUnitmm2','mm2','surface',1),(17,'FT2',340,98,'SurfaceUnitfoot2','ft2','surface',1),(18,'IN2',350,99,'SurfaceUnitinch2','in2','surface',1),(19,'M3',400,0,'VolumeUnitm3','m3','volume',1),(20,'DM3',410,-3,'VolumeUnitdm3','dm3','volume',1),(21,'CM3',420,-6,'VolumeUnitcm3','cm3','volume',1),(22,'MM3',430,-9,'VolumeUnitmm3','mm3','volume',1),(23,'FT3',440,88,'VolumeUnitfoot3','ft3','volume',1),(24,'IN3',450,89,'VolumeUnitinch3','in3','volume',1),(25,'OZ3',460,97,'VolumeUnitounce','Oz','volume',1),(26,'L',470,98,'VolumeUnitlitre','L','volume',1),(27,'GAL',480,99,'VolumeUnitgallon','gal','volume',1),(28,'P',500,0,'Piece','p','qty',1),(29,'SET',510,0,'Set','set','qty',1),(30,'S',600,1,'second','s','time',1),(31,'MI',610,60,'minute','mn','time',1),(32,'H',620,3600,'hour','h','time',1),(33,'D',630,86400,'day','d','time',1),(34,'W',640,604800,'week','w','time',1),(35,'MO',650,2629800,'month','m','time',1),(36,'Y',660,31557600,'year','y','time',1);
/*!40000 ALTER TABLE `llx_c_units` ENABLE KEYS */;
UNLOCK TABLES;

LOCK TABLES `llx_c_ziptown` WRITE;
/*!40000 ALTER TABLE `llx_c_ziptown` DISABLE KEYS */;
/*!40000 ALTER TABLE `llx_c_ziptown` ENABLE KEYS */;
UNLOCK TABLES;

LOCK TABLES `llx_categorie` WRITE;
/*!40000 ALTER TABLE `llx_categorie` DISABLE KEYS */;
INSERT INTO `llx_categorie` VALUES (1,1,0,'Ordenadores y Portátiles',NULL,0,'','',0,NULL,0,'2026-11-30 15:02:14','2026-11-30 14:02:14',1,NULL,NULL),(2,1,1,'Portátiles Gaming',NULL,0,'','',0,NULL,0,'2026-11-30 15:02:14','2026-11-30 14:02:14',1,NULL,NULL),(3,1,1,'Ultrabooks y Trabajo',NULL,0,'','',0,NULL,0,'2026-11-30 15:02:14','2026-11-30 14:02:14',1,NULL,NULL),(4,1,1,'PC Sobremesa Workstation',NULL,0,'','',0,NULL,0,'2026-11-30 15:02:14','2026-11-30 14:02:14',1,NULL,NULL),(5,1,1,'Mini PCs Compactos',NULL,0,'','',0,NULL,0,'2026-11-30 15:02:14','2026-11-30 14:02:14',1,NULL,NULL),(6,1,1,'Estaciones All-in-One',NULL,0,'','',0,NULL,0,'2026-11-30 15:02:14','2026-11-30 14:02:14',1,NULL,NULL),(7,1,1,'Servidores Torre',NULL,0,'','',0,NULL,0,'2026-11-30 15:02:14','2026-11-30 14:02:14',1,NULL,NULL),(8,1,0,'Componentes para PC',NULL,0,'','',0,NULL,0,'2026-11-30 15:02:14','2026-11-30 14:02:14',1,NULL,NULL),(9,1,8,'Tarjetas Gráficas RTX / Radeon',NULL,0,'','',0,NULL,0,'2026-11-30 15:02:14','2026-11-30 14:02:14',1,NULL,NULL),(10,1,8,'Procesadores AMD Ryzen e Intel Core',NULL,0,'','',0,NULL,0,'2026-11-30 15:02:14','2026-11-30 14:02:14',1,NULL,NULL),(11,1,8,'Placas Base ATX y Micro-ATX',NULL,0,'','',0,NULL,0,'2026-11-30 15:02:14','2026-11-30 14:02:14',1,NULL,NULL),(12,1,8,'Memorias RAM DDR5 / DDR4',NULL,0,'','',0,NULL,0,'2026-11-30 15:02:14','2026-11-30 14:02:14',1,NULL,NULL),(13,1,8,'Fuentes de Alimentación 80+ Gold',NULL,0,'','',0,NULL,0,'2026-11-30 15:02:14','2026-11-30 14:02:14',1,NULL,NULL),(14,1,8,'Cajas ATX y Refrigeración Líquida',NULL,0,'','',0,NULL,0,'2026-11-30 15:02:14','2026-11-30 14:02:14',1,NULL,NULL),(15,1,0,'Almacenamiento SSD y HDD',NULL,0,'','',0,NULL,0,'2026-11-30 15:02:14','2026-11-30 14:02:14',1,NULL,NULL),(16,1,15,'SSD M.2 NVMe PCIe 4.0 / 5.0',NULL,0,'','',0,NULL,0,'2026-11-30 15:02:14','2026-11-30 14:02:14',1,NULL,NULL),(17,1,15,'SSD SATA 2.5\"',NULL,0,'','',0,NULL,0,'2026-11-30 15:02:14','2026-11-30 14:02:14',1,NULL,NULL),(18,1,15,'Discos Duros NAS Enterprise',NULL,0,'','',0,NULL,0,'2026-11-30 15:02:14','2026-11-30 14:02:14',1,NULL,NULL),(19,1,15,'Unidades Externas USB-C',NULL,0,'','',0,NULL,0,'2026-11-30 15:02:14','2026-11-30 14:02:14',1,NULL,NULL),(20,1,0,'Monitores y Pantallas',NULL,0,'','',0,NULL,0,'2026-11-30 15:02:14','2026-11-30 14:02:14',1,NULL,NULL),(21,1,20,'Monitores Gaming 165Hz / 240Hz',NULL,0,'','',0,NULL,0,'2026-11-30 15:02:14','2026-11-30 14:02:14',1,NULL,NULL),(22,1,20,'Monitores 4K Diseño y Edición',NULL,0,'','',0,NULL,0,'2026-11-30 15:02:14','2026-11-30 14:02:14',1,NULL,NULL),(23,1,20,'Monitores Ultrawide 34\"',NULL,0,'','',0,NULL,0,'2026-11-30 15:02:14','2026-11-30 14:02:14',1,NULL,NULL),(24,1,20,'Brazos Articulados y Soportes VESA',NULL,0,'','',0,NULL,0,'2026-11-30 15:02:14','2026-11-30 14:02:14',1,NULL,NULL),(25,1,0,'Periféricos y Oficina',NULL,0,'','',0,NULL,0,'2026-11-30 15:02:14','2026-11-30 14:02:14',1,NULL,NULL),(26,1,25,'Teclados Mecánicos TKL e Inalámbricos',NULL,0,'','',0,NULL,0,'2026-11-30 15:02:14','2026-11-30 14:02:14',1,NULL,NULL),(27,1,25,'Ratones Esports Ultraligeros',NULL,0,'','',0,NULL,0,'2026-11-30 15:02:14','2026-11-30 14:02:14',1,NULL,NULL),(28,1,25,'Auriculares y Micrófonos Studio',NULL,0,'','',0,NULL,0,'2026-11-30 15:02:14','2026-11-30 14:02:14',1,NULL,NULL),(29,1,25,'Webcams 4K y Capturadoras',NULL,0,'','',0,NULL,0,'2026-11-30 15:02:14','2026-11-30 14:02:14',1,NULL,NULL),(30,1,25,'Impresoras Láser y Multifunción',NULL,0,'','',0,NULL,0,'2026-11-30 15:02:14','2026-11-30 14:02:14',1,NULL,NULL),(31,1,0,'Redes y Conectividad',NULL,0,'','',0,NULL,0,'2026-11-30 15:02:15','2026-11-30 14:02:15',1,NULL,NULL),(32,1,31,'Routers Wi-Fi 6E y Wi-Fi 7',NULL,0,'','',0,NULL,0,'2026-11-30 15:02:15','2026-11-30 14:02:15',1,NULL,NULL),(33,1,31,'Switches Gestionables Gigabit / 2.5G',NULL,0,'','',0,NULL,0,'2026-11-30 15:02:15','2026-11-30 14:02:15',1,NULL,NULL),(34,1,31,'Sistemas Mesh para Oficina',NULL,0,'','',0,NULL,0,'2026-11-30 15:02:15','2026-11-30 14:02:15',1,NULL,NULL),(35,1,31,'Servidores NAS Synology / QNAP',NULL,0,'','',0,NULL,0,'2026-11-30 15:02:15','2026-11-30 14:02:15',1,NULL,NULL),(36,1,0,'Ofertas','',0,'Productos promocionales publicados en la tienda CoreByte.','',0,NULL,0,'2026-12-12 17:58:18','2026-12-12 18:01:22',1,1,NULL),(37,1,1,'Torres Gaming',NULL,0,'Ordenadores gaming de sobremesa montados en torre.','',0,NULL,0,'2026-12-12 18:19:04','2026-12-12 18:19:04',1,NULL,NULL),(39,1,0,'Ordenadores completos','bituno-ordenadores-completos',0,'Equipos completos. Activa la ficha ampliada de BitUno junto a la categoría comercial del producto.','006f63',0,NULL,1,'2026-12-12 20:38:55','2026-12-12 19:38:55',1,NULL,NULL);
/*!40000 ALTER TABLE `llx_categorie` ENABLE KEYS */;
UNLOCK TABLES;

LOCK TABLES `llx_categorie_product` WRITE;
/*!40000 ALTER TABLE `llx_categorie_product` DISABLE KEYS */;
INSERT INTO `llx_categorie_product` VALUES (2,1,NULL),(2,2,NULL),(2,3,NULL),(3,4,NULL),(3,5,NULL),(3,6,NULL),(4,7,NULL),(4,8,NULL),(4,9,NULL),(5,10,NULL),(5,11,NULL),(5,12,NULL),(6,13,NULL),(6,14,NULL),(6,15,NULL),(7,16,NULL),(7,17,NULL),(7,18,NULL),(9,19,NULL),(9,20,NULL),(9,21,NULL),(9,94,NULL),(9,95,NULL),(9,96,NULL),(10,22,NULL),(10,23,NULL),(10,24,NULL),(10,97,NULL),(10,98,NULL),(10,99,NULL),(10,100,NULL),(10,101,NULL),(11,25,NULL),(11,26,NULL),(11,27,NULL),(11,102,NULL),(11,103,NULL),(11,104,NULL),(12,28,NULL),(12,29,NULL),(12,30,NULL),(12,105,NULL),(12,106,NULL),(13,31,NULL),(13,32,NULL),(13,33,NULL),(13,108,NULL),(14,34,NULL),(14,35,NULL),(14,36,NULL),(14,109,NULL),(14,110,NULL),(16,37,NULL),(16,38,NULL),(16,39,NULL),(16,107,NULL),(17,40,NULL),(17,41,NULL),(17,42,NULL),(18,43,NULL),(18,44,NULL),(18,45,NULL),(19,46,NULL),(19,47,NULL),(19,48,NULL),(21,49,NULL),(21,50,NULL),(21,51,NULL),(22,52,NULL),(22,53,NULL),(22,54,NULL),(23,55,NULL),(23,56,NULL),(23,57,NULL),(24,58,NULL),(24,59,NULL),(24,60,NULL),(26,61,NULL),(26,62,NULL),(26,63,NULL),(27,64,NULL),(27,65,NULL),(27,66,NULL),(28,67,NULL),(28,68,NULL),(28,69,NULL),(29,70,NULL),(29,71,NULL),(29,72,NULL),(30,73,NULL),(30,74,NULL),(30,75,NULL),(32,76,NULL),(32,77,NULL),(32,78,NULL),(33,79,NULL),(33,80,NULL),(33,81,NULL),(34,82,NULL),(34,83,NULL),(34,84,NULL),(35,85,NULL),(35,86,NULL),(35,87,NULL),(36,1,NULL),(36,2,NULL),(36,4,NULL),(36,19,NULL),(36,37,NULL),(36,49,NULL),(36,61,NULL),(36,76,NULL),(37,88,NULL),(37,89,NULL),(37,90,NULL),(37,91,NULL),(37,92,NULL),(37,93,NULL),(39,1,NULL),(39,2,NULL),(39,3,NULL),(39,4,NULL),(39,5,NULL),(39,6,NULL),(39,7,NULL),(39,8,NULL),(39,9,NULL),(39,10,NULL),(39,11,NULL),(39,12,NULL),(39,13,NULL),(39,14,NULL),(39,15,NULL),(39,16,NULL),(39,17,NULL),(39,18,NULL),(39,88,NULL),(39,89,NULL),(39,90,NULL),(39,91,NULL),(39,92,NULL),(39,93,NULL);
/*!40000 ALTER TABLE `llx_categorie_product` ENABLE KEYS */;
UNLOCK TABLES;

LOCK TABLES `llx_document_model` WRITE;
/*!40000 ALTER TABLE `llx_document_model` DISABLE KEYS */;
INSERT INTO `llx_document_model` VALUES (1,'standard_stock',1,'stock',NULL,NULL),(2,'standard_movement_stock',1,'mouvement',NULL,NULL),(3,'sponge',1,'invoice',NULL,NULL),(4,'eratosthene',1,'order',NULL,NULL),(5,'generic_ticket_odt',1,'ticket','ODT templates','TICKET_ADDON_PDF_ODT_PATH'),(6,'corebyte',1,'invoice','Corebyte',NULL);
/*!40000 ALTER TABLE `llx_document_model` ENABLE KEYS */;
UNLOCK TABLES;

LOCK TABLES `llx_entrepot` WRITE;
/*!40000 ALTER TABLE `llx_entrepot` DISABLE KEYS */;
INSERT INTO `llx_entrepot` VALUES (1,'Catalogo DEMO','2026-11-30 15:02:14','2026-11-30 14:02:14',1,NULL,'','Catalogo de demostracion','','','',NULL,0,'','',NULL,NULL,1,1,1,NULL,NULL,NULL);
/*!40000 ALTER TABLE `llx_entrepot` ENABLE KEYS */;
UNLOCK TABLES;

LOCK TABLES `llx_extrafields` WRITE;
/*!40000 ALTER TABLE `llx_extrafields` DISABLE KEYS */;
INSERT INTO `llx_extrafields` VALUES (1,'precio_oferta',1,'product','CorebyteOfferPrice','price','',NULL,NULL,0,0,NULL,'1',NULL,120,1,'','1',0,0,'corebytegestion@corebytegestion','CorebyteOfferPriceHelp','',NULL,NULL,NULL,0,0,'2026-12-12 16:26:18','2026-12-12 16:26:18'),(5,'ficha_equipo_fuente',1,'product','Enlace a las especificaciones del fabricante','url','255',NULL,NULL,0,0,NULL,'1',NULL,230,0,'','3',0,0,NULL,'Enlace HTTPS a la ficha técnica de la familia o del modelo.','',NULL,NULL,NULL,1,1,'2026-12-12 20:38:31','2026-12-12 19:38:31'),(6,'ficha_equipo_resumen',1,'product','Resumen del equipo para la web','text','',NULL,NULL,0,0,NULL,'1',NULL,200,0,'','3',0,0,NULL,'Resumen para el catálogo y WhatsApp.','',NULL,NULL,NULL,1,1,'2026-12-12 20:38:55','2026-12-12 19:38:55'),(7,'ficha_equipo_detalle',1,'product','Especificaciones del equipo para la web','text','',NULL,NULL,0,0,NULL,'1',NULL,210,0,'','3',0,0,NULL,'Escribe [Título del grupo] y una línea por dato con formato Etiqueta: Valor. Agrega * antes de la etiqueta para destacarla.','',NULL,NULL,NULL,1,1,'2026-12-12 20:38:55','2026-12-12 19:38:55'),(8,'ficha_equipo_nota',1,'product','Nota sobre la configuración del equipo','text','',NULL,NULL,0,0,NULL,'1',NULL,220,0,'','3',0,0,NULL,'Aclara variantes, accesorios o condiciones confirmadas.','',NULL,NULL,NULL,1,1,'2026-12-12 20:38:55','2026-12-12 19:38:55'),(9,'ficha_producto_tecnica',1,'product','Características técnicas para la web','text','',NULL,NULL,0,0,NULL,'1',NULL,190,0,'','3',0,0,NULL,'Escribe una característica por línea con formato Etiqueta: Valor.','',NULL,NULL,NULL,1,1,'2026-12-12 21:01:44','2026-12-12 20:01:44');
/*!40000 ALTER TABLE `llx_extrafields` ENABLE KEYS */;
UNLOCK TABLES;

LOCK TABLES `llx_menu` WRITE;
/*!40000 ALTER TABLE `llx_menu` DISABLE KEYS */;
INSERT INTO `llx_menu` VALUES (1,'all',1,'agenda','top','agenda',NULL,0,NULL,NULL,86,'/comm/action/index.php',0,'','TMenuAgenda','<span class=\"fas fa-calendar-alt infobox-action pictofixedwidth\" style=\"\"></span>','agenda',NULL,'$user->hasRight(\"agenda\", \"myactions\", \"read\") || $user->hasRight(\"resource\", \"read\")','isModEnabled(\"agenda\") || isModEnabled(\"resource\")',2,'2026-11-30 15:43:23'),(2,'all',1,'agenda','left','agenda',NULL,1,NULL,NULL,100,'/comm/action/index.php?mainmenu=agenda&amp;leftmenu=agenda',0,'','Actions','<span class=\"fas fa-calendar-alt infobox-action paddingright pictofixedwidth\" style=\"\"></span>','agenda',NULL,'$user->hasRight(\"agenda\", \"myactions\", \"read\")','isModEnabled(\"agenda\")',2,'2026-11-30 15:43:23'),(3,'all',1,'agenda','left','agenda',NULL,2,NULL,NULL,101,'/comm/action/card.php?mainmenu=agenda&amp;leftmenu=agenda&action=create',0,'','NewAction','','commercial',NULL,'($user->hasRight(\"agenda\", \"myactions\", \"create\") || $user->hasRight(\"agenda\", \"allactions\", \"create\"))','isModEnabled(\"agenda\")',2,'2026-11-30 15:43:23'),(4,'all',1,'agenda','left','agenda',NULL,2,NULL,NULL,140,'/comm/action/index.php?mainmenu=agenda&amp;leftmenu=agenda',0,'','Calendar','','agenda',NULL,'$user->hasRight(\"agenda\", \"myactions\", \"read\")','isModEnabled(\"agenda\")',2,'2026-11-30 15:43:23'),(5,'all',1,'agenda','left','agenda',NULL,4,NULL,NULL,141,'/comm/action/index.php?mainmenu=agenda&amp;leftmenu=agenda&amp;status=todo&amp;filter=mine',0,'','MenuToDoMyActions','','agenda',NULL,'$user->hasRight(\"agenda\", \"myactions\", \"read\")','isModEnabled(\"agenda\")',2,'2026-11-30 15:43:23'),(6,'all',1,'agenda','left','agenda',NULL,4,NULL,NULL,142,'/comm/action/index.php?mainmenu=agenda&amp;leftmenu=agenda&amp;status=done&amp;filter=mine',0,'','MenuDoneMyActions','','agenda',NULL,'$user->hasRight(\"agenda\", \"myactions\", \"read\")','isModEnabled(\"agenda\")',2,'2026-11-30 15:43:23'),(7,'all',1,'agenda','left','agenda',NULL,4,NULL,NULL,143,'/comm/action/index.php?mainmenu=agenda&amp;leftmenu=agenda&amp;status=todo&amp;filtert=-1',0,'','MenuToDoActions','','agenda',NULL,'$user->hasRight(\"agenda\", \"allactions\", \"read\")','isModEnabled(\"agenda\")',2,'2026-11-30 15:43:23'),(8,'all',1,'agenda','left','agenda',NULL,4,NULL,NULL,144,'/comm/action/index.php?mainmenu=agenda&amp;leftmenu=agenda&amp;status=done&amp;filtert=-1',0,'','MenuDoneActions','','agenda',NULL,'$user->hasRight(\"agenda\", \"allactions\", \"read\")','isModEnabled(\"agenda\")',2,'2026-11-30 15:43:23'),(9,'all',1,'agenda','left','agenda',NULL,2,NULL,NULL,110,'/comm/action/list.php?mode=show_list&amp;mainmenu=agenda&amp;leftmenu=agenda',0,'','List','','agenda',NULL,'$user->hasRight(\"agenda\", \"myactions\", \"read\")','isModEnabled(\"agenda\")',2,'2026-11-30 15:43:23'),(10,'all',1,'agenda','left','agenda',NULL,9,NULL,NULL,111,'/comm/action/list.php?mode=show_list&amp;mainmenu=agenda&amp;leftmenu=agenda&amp;status=todo&amp;filter=mine',0,'','MenuToDoMyActions','','agenda',NULL,'$user->hasRight(\"agenda\", \"myactions\", \"read\")','isModEnabled(\"agenda\")',2,'2026-11-30 15:43:23'),(11,'all',1,'agenda','left','agenda',NULL,9,NULL,NULL,112,'/comm/action/list.php?mode=show_list&amp;mainmenu=agenda&amp;leftmenu=agenda&amp;status=done&amp;filter=mine',0,'','MenuDoneMyActions','','agenda',NULL,'$user->hasRight(\"agenda\", \"myactions\", \"read\")','isModEnabled(\"agenda\")',2,'2026-11-30 15:43:23'),(12,'all',1,'agenda','left','agenda',NULL,9,NULL,NULL,113,'/comm/action/list.php?mode=show_list&amp;mainmenu=agenda&amp;leftmenu=agenda&amp;status=todo&amp;filtert=-1',0,'','MenuToDoActions','','agenda',NULL,'$user->hasRight(\"agenda\", \"allactions\", \"read\")','isModEnabled(\"agenda\")',2,'2026-11-30 15:43:23'),(13,'all',1,'agenda','left','agenda',NULL,9,NULL,NULL,114,'/comm/action/list.php?mode=show_list&amp;mainmenu=agenda&amp;leftmenu=agenda&amp;status=done&amp;filtert=-1',0,'','MenuDoneActions','','agenda',NULL,'$user->hasRight(\"agenda\", \"allactions\", \"read\")','isModEnabled(\"agenda\")',2,'2026-11-30 15:43:23'),(14,'all',1,'agenda','left','agenda',NULL,2,NULL,NULL,160,'/comm/action/rapport/index.php?mainmenu=agenda&amp;leftmenu=agenda',0,'','Reportings','','agenda',NULL,'$user->hasRight(\"agenda\", \"allactions\", \"read\")','isModEnabled(\"agenda\")',2,'2026-11-30 15:43:23'),(15,'all',1,'agenda','left','agenda',NULL,2,NULL,NULL,170,'/categories/categorie_list.php?mainmenu=agenda&amp;leftmenu=agenda&type=10',0,'','Categories','','agenda',NULL,'$user->hasRight(\"agenda\", \"allactions\", \"read\")','isModEnabled(\"category\") && getDolGlobalString(\"CATEGORY_EDIT_IN_MENU_NOT_IN_POPUP\")',2,'2026-11-30 15:43:23'),(16,'all',0,'api','left','tools','devtools_api',-1,'tools',NULL,100,'/api/index.php/explorer',0,'_apiexplorer','ApiExplorer','<span class=\"fas fa-cogs  em080 paddingright pictofixedwidth\" style=\" color: #999;\"></span>','modulebuilder',NULL,'1','isModEnabled(\"api\")',0,'2026-11-30 15:43:56'),(18,'all',1,'ticket','left','ticket','ticket',-1,'ticket',NULL,101,'/ticket/index.php',0,'','Ticket','<span class=\"fas fa-ticket-alt infobox-contrat paddingright pictofixedwidth em092\" style=\"\"></span>','ticket',NULL,'$user->hasRight(\"ticket\",\"read\")','isModEnabled(\"ticket\")',2,'2026-12-08 20:04:12'),(19,'all',1,'ticket','left','ticket',NULL,-1,'ticket','ticket',102,'/ticket/card.php?action=create&mode=init',0,'','NewTicket','','ticket',NULL,'$user->rights->ticket->write','isModEnabled(\"ticket\")',2,'2026-12-08 20:04:12'),(20,'all',1,'ticket','left','ticket','ticketlist',-1,'ticket','ticket',103,'/ticket/list.php?search_fk_statut=openall',0,'','List','','ticket',NULL,'$user->hasRight(\"ticket\",\"read\")','isModEnabled(\"ticket\")',2,'2026-12-08 20:04:12'),(21,'all',1,'ticket','left','ticket','ticketmy',-1,'ticket','ticket',105,'/ticket/list.php?mode=mine&search_fk_statut=openall',0,'','MenuTicketMyAssign','','ticket',NULL,'$user->hasRight(\"ticket\",\"read\")','isModEnabled(\"ticket\")',0,'2026-12-08 20:04:12'),(22,'all',1,'ticket','left','ticket',NULL,-1,'ticket','ticket',107,'/ticket/stats/index.php',0,'','Statistics','','ticket',NULL,'$user->hasRight(\"ticket\",\"read\")','isModEnabled(\"ticket\")',0,'2026-12-08 20:04:12'),(23,'all',1,'ticket','left','ticket',NULL,-1,'ticket','ticket',107,'/categories/categorie_list.php?type=12',0,'','Categories','','ticket',NULL,'$user->hasRight(\"ticket\",\"read\")','isModEnabled(\"ticket\") && isModEnabled(\"categorie\")',0,'2026-12-08 20:04:12'),(25,'all',1,'corebytegestion','top','corebytegestion',NULL,0,NULL,NULL,85,'/corebytegestion/index.php',0,'','CorebyteManagement','<span class=\"fas fa-suitcase paddingright pictofixedwidth\" style=\"\"></span>','corebytegestion@corebytegestion',NULL,'$user->admin || $user->hasRight(\"produit\", \"lire\") || $user->hasRight(\"facture\", \"lire\") || $user->hasRight(\"commande\", \"lire\") || $user->hasRight(\"ticket\", \"read\") || $user->hasRight(\"societe\", \"lire\")','isModEnabled(\"corebytegestion\")',0,'2026-12-08 20:19:34');
/*!40000 ALTER TABLE `llx_menu` ENABLE KEYS */;
UNLOCK TABLES;

LOCK TABLES `llx_product` WRITE;
/*!40000 ALTER TABLE `llx_product` DISABLE KEYS */;
INSERT INTO `llx_product` VALUES (1,'DEMO-01-001',1,NULL,'2026-11-30 15:02:14','2026-12-12 22:48:54',0,'ASUS TUF Gaming A15','El TUF Gaming A15 combina una pantalla integrada de 15,6 pulgadas con una plataforma AMD para jugar y llevar el equipo de un lugar a otro. La resolución y la frecuencia del panel influyen en la fluidez y cambian según la edición de la familia.',NULL,'Marca: ASUS\nEstado de los datos: DEMO\nCategoría: Ordenadores y Portátiles / Portátiles Gaming\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: Nikitarama\nLicencia: CC BY-SA 4.0 https://creativecommons.org/licenses/by-sa/4.0\nFuente: https://commons.wikimedia.org/wiki/File:AVANT-P870DMG-GAMING-LAPTOP.png\nImagen original: https://upload.wikimedia.org/wikipedia/commons/e/e4/AVANT-P870DMG-GAMING-LAPTOP.png\nModelo comercial: ASUS TUF Gaming A15\nFuente del modelo: https://www.asus.com/ph/laptops/for-gaming/tuf-gaming/filter?Series=TUF-Gaming','',NULL,NULL,900.00000000,1089.00000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,11,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(2,'DEMO-01-002',1,NULL,'2026-11-30 15:02:14','2026-12-12 19:38:55',0,'ASUS TUF Gaming F15','El TUF Gaming F15 reúne un panel de 15,6 pulgadas y una plataforma Intel para jugar desde el escritorio o mover el equipo entre espacios. ASUS ofrece distintas combinaciones de pantalla y gráfica bajo el mismo nombre comercial.',NULL,'Marca: ASUS\nEstado de los datos: DEMO\nCategoría: Ordenadores y Portátiles / Portátiles Gaming\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: Nikitarama\nLicencia: CC BY-SA 4.0 https://creativecommons.org/licenses/by-sa/4.0\nFuente: https://commons.wikimedia.org/wiki/File:AVANT-P870DMG-GAMING-LAPTOP.png\nImagen original: https://upload.wikimedia.org/wikipedia/commons/e/e4/AVANT-P870DMG-GAMING-LAPTOP.png\nModelo comercial: ASUS TUF Gaming F15\nFuente del modelo: https://www.asus.com/ph/laptops/for-gaming/tuf-gaming/filter?Series=TUF-Gaming','',NULL,NULL,1350.00000000,1633.50000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,18,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(3,'DEMO-01-003',1,NULL,'2026-11-30 15:02:14','2026-12-12 19:38:55',0,'ASUS TUF Gaming A17','El TUF Gaming A17 está pensado para jugar en una pantalla integrada de mayor tamaño. Las opciones de alta frecuencia permiten escoger entre distintas resoluciones y niveles de fluidez según la generación y la configuración.',NULL,'Marca: ASUS\nEstado de los datos: DEMO\nCategoría: Ordenadores y Portátiles / Portátiles Gaming\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: Nikitarama\nLicencia: CC BY-SA 4.0 https://creativecommons.org/licenses/by-sa/4.0\nFuente: https://commons.wikimedia.org/wiki/File:AVANT-P870DMG-GAMING-LAPTOP.png\nImagen original: https://upload.wikimedia.org/wikipedia/commons/e/e4/AVANT-P870DMG-GAMING-LAPTOP.png\nModelo comercial: ASUS TUF Gaming A17\nFuente del modelo: https://www.asus.com/ph/laptops/for-gaming/tuf-gaming/filter?Series=TUF-Gaming','',NULL,NULL,1980.00000000,2395.80000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,24,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(4,'DEMO-02-001',1,NULL,'2026-11-30 15:02:14','2026-12-12 19:38:55',0,'ASUS Zenbook 14 OLED UX3402','El Zenbook 14 OLED UX3402 está orientado al trabajo móvil, la lectura y la edición ligera. Su pantalla de formato 16:10 ofrece más espacio vertical para revisar documentos, navegar y trabajar con varias ventanas.',NULL,'Marca: ASUS\nEstado de los datos: DEMO\nCategoría: Ordenadores y Portátiles / Ultrabooks y Trabajo\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: AnVuong1222004 (1)\nLicencia: CC BY-SA 4.0 https://creativecommons.org/licenses/by-sa/4.0\nFuente: https://commons.wikimedia.org/wiki/File:Asus_x21_ultrabook.png\nImagen original: https://thumb.wikimedia.org/wikipedia/commons/thumb/9/91/Asus_x21_ultrabook.png/960px-Asus_x21_ultrabook.png\nModelo comercial: ASUS Zenbook 14 OLED UX3402\nFuente del modelo: https://www.asus.com/us/support/article/1294/','',NULL,NULL,650.00000000,786.50000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,12,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(5,'DEMO-02-002',1,NULL,'2026-11-30 15:02:14','2026-12-12 19:38:55',0,'ASUS Vivobook 15 X1504','El Vivobook 15 X1504 está orientado a navegar, trabajar con documentos y seguir clases en línea. El formato de 15,6 pulgadas ofrece espacio para dividir la pantalla entre apuntes, navegador y aplicaciones de oficina.',NULL,'Marca: ASUS\nEstado de los datos: DEMO\nCategoría: Ordenadores y Portátiles / Ultrabooks y Trabajo\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: AnVuong1222004 (1)\nLicencia: CC BY-SA 4.0 https://creativecommons.org/licenses/by-sa/4.0\nFuente: https://commons.wikimedia.org/wiki/File:Asus_x21_ultrabook.png\nImagen original: https://thumb.wikimedia.org/wikipedia/commons/thumb/9/91/Asus_x21_ultrabook.png/960px-Asus_x21_ultrabook.png\nModelo comercial: ASUS Vivobook 15 X1504\nFuente del modelo: https://www.asus.com/us/support/article/1294/','',NULL,NULL,975.00000000,1179.75000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,18,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(6,'DEMO-02-003',1,NULL,'2026-11-30 15:02:14','2026-12-12 19:38:55',0,'ASUS ExpertBook B1 B1402','El ExpertBook B1 B1402 combina un formato de 14 pulgadas con una pantalla antirreflejo. Está orientado a documentos, presentaciones y reuniones, con variantes de procesador y conectividad para distintos entornos de oficina.',NULL,'Marca: ASUS\nEstado de los datos: DEMO\nCategoría: Ordenadores y Portátiles / Ultrabooks y Trabajo\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: AnVuong1222004 (1)\nLicencia: CC BY-SA 4.0 https://creativecommons.org/licenses/by-sa/4.0\nFuente: https://commons.wikimedia.org/wiki/File:Asus_x21_ultrabook.png\nImagen original: https://thumb.wikimedia.org/wikipedia/commons/thumb/9/91/Asus_x21_ultrabook.png/960px-Asus_x21_ultrabook.png\nModelo comercial: ASUS ExpertBook B1 B1402\nFuente del modelo: https://www.asus.com/us/support/article/1294/','',NULL,NULL,1430.00000000,1730.30000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,24,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(7,'DEMO-03-001',1,NULL,'2026-11-30 15:02:14','2026-12-12 19:38:55',0,'Dell Precision 3660 Tower','La Precision 3660 Tower está orientada a puestos de trabajo que requieren una gráfica dedicada o ampliación posterior. La familia admite combinaciones de almacenamiento interno y tarjetas de expansión para adaptar el equipo a distintas aplicaciones.',NULL,'Marca: Dell\nEstado de los datos: DEMO\nCategoría: Ordenadores y Portátiles / PC Sobremesa Workstation\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: Mnicolois\nLicencia: CC BY 4.0 https://creativecommons.org/licenses/by/4.0\nFuente: https://commons.wikimedia.org/wiki/File:Velocity_Micro_%22ProMagix_HD60%22_Workstation_Computer.jpg\nImagen original: https://thumb.wikimedia.org/wikipedia/commons/thumb/e/e1/Velocity_Micro_%22ProMagix_HD60%22_Workstation_Computer.jpg/960px-Velocity_Micro_%22ProMagix_HD60%22_Workstation_Computer.jpg\nModelo comercial: Dell Precision 3660 Tower\nFuente del modelo: https://www.dell.com/support/kbdoc/en-kg/000054430/dell-windows-as-a-service-waas-supported-products','',NULL,NULL,1000.00000000,1210.00000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,12,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(8,'DEMO-03-002',1,NULL,'2026-11-30 15:02:14','2026-12-12 19:38:55',0,'Dell Precision 3680 Tower','La Precision 3680 Tower ofrece una plataforma para puestos profesionales que usan aplicaciones de diseño, modelado o gráficos. La elección de procesador, memoria y gráfica determina qué cargas puede asumir cada configuración.',NULL,'Marca: Dell\nEstado de los datos: DEMO\nCategoría: Ordenadores y Portátiles / PC Sobremesa Workstation\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: Mnicolois\nLicencia: CC BY 4.0 https://creativecommons.org/licenses/by/4.0\nFuente: https://commons.wikimedia.org/wiki/File:Velocity_Micro_%22ProMagix_HD60%22_Workstation_Computer.jpg\nImagen original: https://thumb.wikimedia.org/wikipedia/commons/thumb/e/e1/Velocity_Micro_%22ProMagix_HD60%22_Workstation_Computer.jpg/960px-Velocity_Micro_%22ProMagix_HD60%22_Workstation_Computer.jpg\nModelo comercial: Dell Precision 3680 Tower\nFuente del modelo: https://www.dell.com/support/kbdoc/en-kg/000054430/dell-windows-as-a-service-waas-supported-products','',NULL,NULL,1500.00000000,1815.00000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,18,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(9,'DEMO-03-003',1,NULL,'2026-11-30 15:02:14','2026-12-12 19:38:55',0,'Dell Precision 7960 Tower','La Precision 7960 Tower es una estación de trabajo concebida para cargas como renderizado, simulación y análisis de datos. Su plataforma Xeon W y sus opciones de memoria ECC permiten configurar el equipo en función del software que se vaya a usar.',NULL,'Marca: Dell\nEstado de los datos: DEMO\nCategoría: Ordenadores y Portátiles / PC Sobremesa Workstation\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: Mnicolois\nLicencia: CC BY 4.0 https://creativecommons.org/licenses/by/4.0\nFuente: https://commons.wikimedia.org/wiki/File:Velocity_Micro_%22ProMagix_HD60%22_Workstation_Computer.jpg\nImagen original: https://thumb.wikimedia.org/wikipedia/commons/thumb/e/e1/Velocity_Micro_%22ProMagix_HD60%22_Workstation_Computer.jpg/960px-Velocity_Micro_%22ProMagix_HD60%22_Workstation_Computer.jpg\nModelo comercial: Dell Precision 7960 Tower\nFuente del modelo: https://www.dell.com/support/kbdoc/en-kg/000054430/dell-windows-as-a-service-waas-supported-products','',NULL,NULL,2200.00000000,2662.00000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,24,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(10,'DEMO-04-001',1,NULL,'2026-11-30 15:02:14','2026-12-12 19:38:55',0,'ASUS ExpertCenter PN42','El ExpertCenter PN42 está pensado para puestos con poco espacio, terminales y pantallas informativas. ASUS ofrece versiones preconfiguradas y versiones barebone, por lo que conviene confirmar qué piezas se entregan con la referencia concreta.',NULL,'Marca: ASUS\nEstado de los datos: DEMO\nCategoría: Ordenadores y Portátiles / Mini PCs Compactos\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: Project Kei\nLicencia: CC BY-SA 4.0 https://creativecommons.org/licenses/by-sa/4.0\nFuente: https://commons.wikimedia.org/wiki/File:Intel_NUC_Mini_PC.jpg\nImagen original: https://upload.wikimedia.org/wikipedia/commons/2/26/Intel_NUC_Mini_PC.jpg\nModelo comercial: ASUS ExpertCenter PN42\nFuente del modelo: https://www.asus.com/fr/displays-desktops/mini-pcs/pn-series/filter?SubSeries=PN-Series-Intel-System','',NULL,NULL,250.00000000,302.50000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,12,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(11,'DEMO-04-002',1,NULL,'2026-11-30 15:02:14','2026-12-12 19:38:55',0,'ASUS ExpertCenter PN64','El ExpertCenter PN64 ocupa poco espacio en el escritorio y resulta adecuado para puestos con aplicaciones de productividad y monitores externos. ASUS ofrece configuraciones con distinta memoria y almacenamiento, además de variantes barebone.',NULL,'Marca: ASUS\nEstado de los datos: DEMO\nCategoría: Ordenadores y Portátiles / Mini PCs Compactos\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: Project Kei\nLicencia: CC BY-SA 4.0 https://creativecommons.org/licenses/by-sa/4.0\nFuente: https://commons.wikimedia.org/wiki/File:Intel_NUC_Mini_PC.jpg\nImagen original: https://upload.wikimedia.org/wikipedia/commons/2/26/Intel_NUC_Mini_PC.jpg\nModelo comercial: ASUS ExpertCenter PN64\nFuente del modelo: https://www.asus.com/fr/displays-desktops/mini-pcs/pn-series/filter?SubSeries=PN-Series-Intel-System','',NULL,NULL,375.00000000,453.75000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,18,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(12,'DEMO-04-003',1,NULL,'2026-11-30 15:02:14','2026-12-12 19:38:55',0,'ASUS ExpertCenter PN65','El ExpertCenter PN65 está orientado a puestos de trabajo compactos y permite elegir memoria y almacenamiento según la variante. Su formato encaja en escritorios compartidos, mostradores y otros espacios donde una torre ocuparía demasiado sitio.',NULL,'Marca: ASUS\nEstado de los datos: DEMO\nCategoría: Ordenadores y Portátiles / Mini PCs Compactos\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: Project Kei\nLicencia: CC BY-SA 4.0 https://creativecommons.org/licenses/by-sa/4.0\nFuente: https://commons.wikimedia.org/wiki/File:Intel_NUC_Mini_PC.jpg\nImagen original: https://upload.wikimedia.org/wikipedia/commons/2/26/Intel_NUC_Mini_PC.jpg\nModelo comercial: ASUS ExpertCenter PN65\nFuente del modelo: https://www.asus.com/fr/displays-desktops/mini-pcs/pn-series/filter?SubSeries=PN-Series-Intel-System','',NULL,NULL,550.00000000,665.50000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,24,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(13,'DEMO-05-001',1,NULL,'2026-11-30 15:02:14','2026-12-12 19:38:55',0,'ASUS M3402WFA','El ASUS M3402WFA integra ordenador y pantalla en el mismo equipo para reducir el espacio que ocupa el puesto de trabajo. Incluye una plataforma AMD con gráfica integrada, adecuada para documentos, navegación y videollamadas.',NULL,'Marca: ASUS\nEstado de los datos: DEMO\nCategoría: Ordenadores y Portátiles / Estaciones All-in-One\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: Kskhh\nLicencia: CC BY-SA 4.0 https://creativecommons.org/licenses/by-sa/4.0\nFuente: https://commons.wikimedia.org/wiki/File:HP_All_in_One_PC.jpg\nImagen original: https://thumb.wikimedia.org/wikipedia/commons/thumb/9/90/HP_All_in_One_PC.jpg/960px-HP_All_in_One_PC.jpg\nModelo comercial: ASUS M3402WFA\nFuente del modelo: https://www.asus.com/jp/displays-desktops/all-in-one-pcs/expertcenter-aio/filter?Category=For-Home','',NULL,NULL,600.00000000,726.00000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,12,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(14,'DEMO-05-002',1,NULL,'2026-11-30 15:02:14','2026-12-12 19:38:55',0,'ASUS M3702WFA','El ASUS M3702WFA integra la plataforma AMD en la pantalla, de modo que el escritorio puede prescindir de una torre independiente. Su panel de 27 pulgadas ofrece una superficie amplia para documentos, navegación y videollamadas.',NULL,'Marca: ASUS\nEstado de los datos: DEMO\nCategoría: Ordenadores y Portátiles / Estaciones All-in-One\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: Kskhh\nLicencia: CC BY-SA 4.0 https://creativecommons.org/licenses/by-sa/4.0\nFuente: https://commons.wikimedia.org/wiki/File:HP_All_in_One_PC.jpg\nImagen original: https://thumb.wikimedia.org/wikipedia/commons/thumb/9/90/HP_All_in_One_PC.jpg/960px-HP_All_in_One_PC.jpg\nModelo comercial: ASUS M3702WFA\nFuente del modelo: https://www.asus.com/jp/displays-desktops/all-in-one-pcs/expertcenter-aio/filter?Category=For-Home','',NULL,NULL,900.00000000,1089.00000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,18,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(15,'DEMO-05-003',1,NULL,'2026-11-30 15:02:14','2026-12-12 19:38:55',0,'ASUS ExpertCenter E5 AiO 24 E5402','El ExpertCenter E5 AiO 24 E5402 está orientado a recepción, atención al público y puestos de oficina. Integra el ordenador en la pantalla y ofrece variantes de panel y conectividad para distintos despliegues.',NULL,'Marca: ASUS\nEstado de los datos: DEMO\nCategoría: Ordenadores y Portátiles / Estaciones All-in-One\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: Kskhh\nLicencia: CC BY-SA 4.0 https://creativecommons.org/licenses/by-sa/4.0\nFuente: https://commons.wikimedia.org/wiki/File:HP_All_in_One_PC.jpg\nImagen original: https://thumb.wikimedia.org/wikipedia/commons/thumb/9/90/HP_All_in_One_PC.jpg/960px-HP_All_in_One_PC.jpg\nModelo comercial: ASUS ExpertCenter E5 AiO 24 E5402\nFuente del modelo: https://www.asus.com/jp/displays-desktops/all-in-one-pcs/expertcenter-aio/filter?Category=For-Home','',NULL,NULL,1320.00000000,1597.20000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,24,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(16,'DEMO-06-001',1,NULL,'2026-11-30 15:02:14','2026-12-12 19:38:55',0,'Dell PowerEdge T150','El PowerEdge T150 está orientado a tareas como compartir archivos o centralizar aplicaciones internas. La memoria ECC y las opciones de almacenamiento del modelo permiten adaptar la configuración al volumen de datos y a las necesidades de la oficina.',NULL,'Marca: Dell\nEstado de los datos: DEMO\nCategoría: Ordenadores y Portátiles / Servidores Torre\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: Trique303\nLicencia: CC BY-SA 4.0 https://creativecommons.org/licenses/by-sa/4.0\nFuente: https://commons.wikimedia.org/wiki/File:Tower_Server_Fujitsu_Primergy.jpg\nImagen original: https://thumb.wikimedia.org/wikipedia/commons/thumb/d/db/Tower_Server_Fujitsu_Primergy.jpg/960px-Tower_Server_Fujitsu_Primergy.jpg\nModelo comercial: Dell PowerEdge T150\nFuente del modelo: https://i.dell.com/sites/csdocuments/Product_Docs/en/dell-emc-poweredge-tower-quick-reference-guide.pdf','',NULL,NULL,1400.00000000,1694.00000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,12,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(17,'DEMO-06-002',1,NULL,'2026-11-30 15:02:14','2026-12-12 19:38:55',0,'Dell PowerEdge T350','El PowerEdge T350 está orientado a servicios internos, archivos y aplicaciones de pequeñas empresas. Sus opciones de almacenamiento permiten elegir una configuración acorde con los requisitos de capacidad y mantenimiento.',NULL,'Marca: Dell\nEstado de los datos: DEMO\nCategoría: Ordenadores y Portátiles / Servidores Torre\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: Trique303\nLicencia: CC BY-SA 4.0 https://creativecommons.org/licenses/by-sa/4.0\nFuente: https://commons.wikimedia.org/wiki/File:Tower_Server_Fujitsu_Primergy.jpg\nImagen original: https://thumb.wikimedia.org/wikipedia/commons/thumb/d/db/Tower_Server_Fujitsu_Primergy.jpg/960px-Tower_Server_Fujitsu_Primergy.jpg\nModelo comercial: Dell PowerEdge T350\nFuente del modelo: https://i.dell.com/sites/csdocuments/Product_Docs/en/dell-emc-poweredge-tower-quick-reference-guide.pdf','',NULL,NULL,2100.00000000,2541.00000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,18,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(18,'DEMO-06-003',1,NULL,'2026-11-30 15:02:14','2026-12-12 19:38:55',0,'Dell PowerEdge T550','El PowerEdge T550 está orientado a virtualización, bases de datos y otras cargas de trabajo que pueden requerir más memoria o unidades. El chasis admite configuraciones con uno o dos procesadores y opciones de almacenamiento según el despliegue.',NULL,'Marca: Dell\nEstado de los datos: DEMO\nCategoría: Ordenadores y Portátiles / Servidores Torre\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: Trique303\nLicencia: CC BY-SA 4.0 https://creativecommons.org/licenses/by-sa/4.0\nFuente: https://commons.wikimedia.org/wiki/File:Tower_Server_Fujitsu_Primergy.jpg\nImagen original: https://thumb.wikimedia.org/wikipedia/commons/thumb/d/db/Tower_Server_Fujitsu_Primergy.jpg/960px-Tower_Server_Fujitsu_Primergy.jpg\nModelo comercial: Dell PowerEdge T550\nFuente del modelo: https://i.dell.com/sites/csdocuments/Product_Docs/en/dell-emc-poweredge-tower-quick-reference-guide.pdf','',NULL,NULL,3080.00000000,3726.80000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,24,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(19,'DEMO-07-001',1,NULL,'2026-11-30 15:02:14','2026-12-12 20:01:44',0,'NVIDIA GeForce RTX 4060 8 GB','Gráfica dedicada orientada a juegos en Full HD. Sus 8 GB de memoria de video encajan con ese uso con ajustes acordes a cada juego. El tamaño y la refrigeración dependen del ensamblador.\n\nProducto del catálogo de demostración. La imagen es orientativa.',NULL,'Marca: NVIDIA\nEstado de los datos: DEMO\nCategoría: Componentes para PC / Tarjetas Gráficas RTX / Radeon\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: Joydeep\nLicencia: CC BY-SA 3.0 https://creativecommons.org/licenses/by-sa/3.0\nFuente: https://commons.wikimedia.org/wiki/File:ASUS_NVIDIA_GeForce_210_silent_graphics_card_with_HDMI.JPG\nImagen original: https://thumb.wikimedia.org/wikipedia/commons/thumb/3/38/ASUS_NVIDIA_GeForce_210_silent_graphics_card_with_HDMI.JPG/960px-ASUS_NVIDIA_GeForce_210_silent_graphics_card_with_HDMI.JPG\nModelo comercial: NVIDIA GeForce RTX 4060 8 GB\nFuente del modelo: https://www.nvidia.com/en-us/geforce/graphics-cards/40-series/','',NULL,NULL,220.00000000,266.20000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,12,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(20,'DEMO-07-002',1,NULL,'2026-11-30 15:02:14','2026-12-12 20:01:44',0,'NVIDIA GeForce RTX 4070 SUPER 12 GB','Gráfica dedicada para jugar a 1440p y acelerar aplicaciones compatibles con CUDA. La memoria de 12 GB deja margen para texturas y proyectos que requieren más memoria de video.\n\nProducto del catálogo de demostración. La imagen es orientativa.',NULL,'Marca: NVIDIA\nEstado de los datos: DEMO\nCategoría: Componentes para PC / Tarjetas Gráficas RTX / Radeon\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: Joydeep\nLicencia: CC BY-SA 3.0 https://creativecommons.org/licenses/by-sa/3.0\nFuente: https://commons.wikimedia.org/wiki/File:ASUS_NVIDIA_GeForce_210_silent_graphics_card_with_HDMI.JPG\nImagen original: https://thumb.wikimedia.org/wikipedia/commons/thumb/3/38/ASUS_NVIDIA_GeForce_210_silent_graphics_card_with_HDMI.JPG/960px-ASUS_NVIDIA_GeForce_210_silent_graphics_card_with_HDMI.JPG\nModelo comercial: NVIDIA GeForce RTX 4070 SUPER 12 GB\nFuente del modelo: https://www.nvidia.com/en-us/geforce/graphics-cards/40-series/','',NULL,NULL,330.00000000,399.30000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,18,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(21,'DEMO-07-003',1,NULL,'2026-11-30 15:02:14','2026-12-12 20:01:44',0,'NVIDIA GeForce RTX 4080 SUPER 16 GB','Gráfica de sobremesa orientada a juegos en 4K y creación de contenido. Antes de montarla conviene verificar las dimensiones y la alimentación del ensamblaje concreto.\n\nProducto del catálogo de demostración. La imagen es orientativa.',NULL,'Marca: NVIDIA\nEstado de los datos: DEMO\nCategoría: Componentes para PC / Tarjetas Gráficas RTX / Radeon\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: Joydeep\nLicencia: CC BY-SA 3.0 https://creativecommons.org/licenses/by-sa/3.0\nFuente: https://commons.wikimedia.org/wiki/File:ASUS_NVIDIA_GeForce_210_silent_graphics_card_with_HDMI.JPG\nImagen original: https://thumb.wikimedia.org/wikipedia/commons/thumb/3/38/ASUS_NVIDIA_GeForce_210_silent_graphics_card_with_HDMI.JPG/960px-ASUS_NVIDIA_GeForce_210_silent_graphics_card_with_HDMI.JPG\nModelo comercial: NVIDIA GeForce RTX 4080 SUPER 16 GB\nFuente del modelo: https://www.nvidia.com/en-us/geforce/graphics-cards/40-series/','',NULL,NULL,484.00000000,585.64000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,24,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(22,'DEMO-08-001',1,NULL,'2026-11-30 15:02:14','2026-12-12 20:01:44',0,'AMD Ryzen 5 5600','Procesador de seis núcleos para actualizar un PC AM4 de juegos u ofimática. Verifica la compatibilidad de la BIOS de tu placa antes de instalarlo.\n\nProducto del catálogo de demostración. La imagen es orientativa.',NULL,'Marca: AMD\nEstado de los datos: DEMO\nCategoría: Componentes para PC / Procesadores AMD Ryzen e Intel Core\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: Michael Wolf (Webseite)\nLicencia: CC BY-SA 3.0 https://creativecommons.org/licenses/by-sa/3.0\nFuente: https://commons.wikimedia.org/wiki/File:AMD_Ryzen_7_5800X_19339.jpg\nImagen original: https://thumb.wikimedia.org/wikipedia/commons/thumb/c/c7/AMD_Ryzen_7_5800X_19339.jpg/960px-AMD_Ryzen_7_5800X_19339.jpg\nModelo comercial: AMD Ryzen 5 5600\nFuente del modelo: https://www.amd.com/content/dam/amd/en/documents/products/processors/ryzen/5000/amd-ryzen-5000-datasheet.pdf','',NULL,NULL,120.00000000,145.20000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,12,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(23,'DEMO-08-002',1,NULL,'2026-11-30 15:02:14','2026-12-12 20:01:44',0,'AMD Ryzen 7 5700X','Procesador de ocho núcleos para multitarea, juegos y trabajo creativo en placas AM4 compatibles. El montaje requiere una gráfica dedicada y un disipador compatible.\n\nProducto del catálogo de demostración. La imagen es orientativa.',NULL,'Marca: AMD\nEstado de los datos: DEMO\nCategoría: Componentes para PC / Procesadores AMD Ryzen e Intel Core\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: Michael Wolf (Webseite)\nLicencia: CC BY-SA 3.0 https://creativecommons.org/licenses/by-sa/3.0\nFuente: https://commons.wikimedia.org/wiki/File:AMD_Ryzen_7_5800X_19339.jpg\nImagen original: https://thumb.wikimedia.org/wikipedia/commons/thumb/c/c7/AMD_Ryzen_7_5800X_19339.jpg/960px-AMD_Ryzen_7_5800X_19339.jpg\nModelo comercial: AMD Ryzen 7 5700X\nFuente del modelo: https://www.amd.com/content/dam/amd/en/documents/products/processors/ryzen/5000/amd-ryzen-5000-datasheet.pdf','',NULL,NULL,180.00000000,217.80000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,18,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(24,'DEMO-08-003',1,NULL,'2026-11-30 15:02:14','2026-12-12 20:01:44',0,'AMD Ryzen 9 5900X','Procesador de doce núcleos para renderizado, edición y otras tareas paralelas en una plataforma AM4. Revisa la BIOS y el dimensionamiento de la refrigeración antes de montarlo.\n\nProducto del catálogo de demostración. La imagen es orientativa.',NULL,'Marca: AMD\nEstado de los datos: DEMO\nCategoría: Componentes para PC / Procesadores AMD Ryzen e Intel Core\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: Michael Wolf (Webseite)\nLicencia: CC BY-SA 3.0 https://creativecommons.org/licenses/by-sa/3.0\nFuente: https://commons.wikimedia.org/wiki/File:AMD_Ryzen_7_5800X_19339.jpg\nImagen original: https://thumb.wikimedia.org/wikipedia/commons/thumb/c/c7/AMD_Ryzen_7_5800X_19339.jpg/960px-AMD_Ryzen_7_5800X_19339.jpg\nModelo comercial: AMD Ryzen 9 5900X\nFuente del modelo: https://www.amd.com/content/dam/amd/en/documents/products/processors/ryzen/5000/amd-ryzen-5000-datasheet.pdf','',NULL,NULL,264.00000000,319.44000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,24,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(25,'DEMO-09-001',1,NULL,'2026-11-30 15:02:14','2026-12-12 20:01:44',0,'MSI PRO B650-P WIFI','Placa ATX para un ordenador AMD AM5 con memoria DDR5. Resulta adecuada para un montaje de escritorio con conectividad inalámbrica integrada y almacenamiento NVMe.\n\nProducto del catálogo de demostración. La imagen es orientativa.',NULL,'Marca: MSI\nEstado de los datos: DEMO\nCategoría: Componentes para PC / Placas Base ATX y Micro-ATX\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: \nLicencia: CC BY-SA 3.0 http://creativecommons.org/licenses/by-sa/3.0/\nFuente: https://commons.wikimedia.org/wiki/File:MSI_K7T266_motherboard.jpg\nImagen original: https://upload.wikimedia.org/wikipedia/commons/0/0c/MSI_K7T266_motherboard.jpg\nModelo comercial: MSI PRO B650-P WIFI\nFuente del modelo: https://es.msi.com/Landing/amd-am5-x670-b650-motherboard','',NULL,NULL,90.00000000,108.90000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,12,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(26,'DEMO-09-002',1,NULL,'2026-11-30 15:02:14','2026-12-12 20:01:44',0,'MSI MAG B650M MORTAR WIFI','Placa Micro-ATX para montar un equipo AM5 en una caja más compacta. Conserva conectividad Wi-Fi y admite memoria DDR5 y SSD M.2.\n\nProducto del catálogo de demostración. La imagen es orientativa.',NULL,'Marca: MSI\nEstado de los datos: DEMO\nCategoría: Componentes para PC / Placas Base ATX y Micro-ATX\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: \nLicencia: CC BY-SA 3.0 http://creativecommons.org/licenses/by-sa/3.0/\nFuente: https://commons.wikimedia.org/wiki/File:MSI_K7T266_motherboard.jpg\nImagen original: https://upload.wikimedia.org/wikipedia/commons/0/0c/MSI_K7T266_motherboard.jpg\nModelo comercial: MSI MAG B650M MORTAR WIFI\nFuente del modelo: https://es.msi.com/Landing/amd-am5-x670-b650-motherboard','',NULL,NULL,135.00000000,163.35000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,18,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(27,'DEMO-09-003',1,NULL,'2026-11-30 15:02:14','2026-12-12 20:01:44',0,'MSI MAG B650 TOMAHAWK WIFI','Placa ATX de la serie MAG para un montaje AM5 con memoria DDR5. Permite instalar unidades NVMe y conectar el equipo por red cableada o Wi-Fi.\n\nProducto del catálogo de demostración. La imagen es orientativa.',NULL,'Marca: MSI\nEstado de los datos: DEMO\nCategoría: Componentes para PC / Placas Base ATX y Micro-ATX\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: \nLicencia: CC BY-SA 3.0 http://creativecommons.org/licenses/by-sa/3.0/\nFuente: https://commons.wikimedia.org/wiki/File:MSI_K7T266_motherboard.jpg\nImagen original: https://upload.wikimedia.org/wikipedia/commons/0/0c/MSI_K7T266_motherboard.jpg\nModelo comercial: MSI MAG B650 TOMAHAWK WIFI\nFuente del modelo: https://es.msi.com/Landing/amd-am5-x670-b650-motherboard','',NULL,NULL,198.00000000,239.58000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,24,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(28,'DEMO-10-001',1,NULL,'2026-11-30 15:02:14','2026-12-12 20:01:44',0,'Corsair VENGEANCE LPX 16 GB DDR4','Memoria de perfil bajo para ampliar un sobremesa con ranuras DDR4. Los 16 GB encajan con ofimática, juegos y uso general. La frecuencia, latencia y cantidad de módulos dependen del kit concreto.\n\nProducto del catálogo de demostración. La imagen es orientativa.',NULL,'Marca: Corsair\nEstado de los datos: DEMO\nCategoría: Componentes para PC / Memorias RAM DDR5 / DDR4\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: PantheraLeo1359531\nLicencia: CC BY 4.0 https://creativecommons.org/licenses/by/4.0\nFuente: https://commons.wikimedia.org/wiki/File:16_GiB-DDR4-RAM-Riegel_RAM019FIX_Small_Crop_90_PCNT.png\nImagen original: https://thumb.wikimedia.org/wikipedia/commons/thumb/8/85/16_GiB-DDR4-RAM-Riegel_RAM019FIX_Small_Crop_90_PCNT.png/960px-16_GiB-DDR4-RAM-Riegel_RAM019FIX_Small_Crop_90_PCNT.png\nModelo comercial: Corsair VENGEANCE LPX 16 GB DDR4\nFuente del modelo: https://www.corsair.com/us/en/c/memory/ddr4-ram?filter-memory-series=vengeance-lpx','',NULL,NULL,35.00000000,42.35000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,12,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(29,'DEMO-10-002',1,NULL,'2026-11-30 15:02:14','2026-12-12 20:01:44',0,'Corsair VENGEANCE LPX 32 GB DDR4','Memoria de perfil bajo para ampliar un sobremesa con ranuras DDR4. Los 32 GB dejan margen para ejecutar varios programas al mismo tiempo. La frecuencia, latencia y cantidad de módulos dependen del kit concreto.\n\nProducto del catálogo de demostración. La imagen es orientativa.',NULL,'Marca: Corsair\nEstado de los datos: DEMO\nCategoría: Componentes para PC / Memorias RAM DDR5 / DDR4\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: PantheraLeo1359531\nLicencia: CC BY 4.0 https://creativecommons.org/licenses/by/4.0\nFuente: https://commons.wikimedia.org/wiki/File:16_GiB-DDR4-RAM-Riegel_RAM019FIX_Small_Crop_90_PCNT.png\nImagen original: https://thumb.wikimedia.org/wikipedia/commons/thumb/8/85/16_GiB-DDR4-RAM-Riegel_RAM019FIX_Small_Crop_90_PCNT.png/960px-16_GiB-DDR4-RAM-Riegel_RAM019FIX_Small_Crop_90_PCNT.png\nModelo comercial: Corsair VENGEANCE LPX 32 GB DDR4\nFuente del modelo: https://www.corsair.com/us/en/c/memory/ddr4-ram?filter-memory-series=vengeance-lpx','',NULL,NULL,52.50000000,63.53000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,18,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(30,'DEMO-10-003',1,NULL,'2026-11-30 15:02:14','2026-12-12 20:01:44',0,'Corsair VENGEANCE LPX 64 GB DDR4','Memoria de perfil bajo para ampliar un sobremesa con ranuras DDR4. Los 64 GB están orientados a edición o máquinas virtuales con mayor consumo de memoria. La frecuencia, latencia y cantidad de módulos dependen del kit concreto.\n\nProducto del catálogo de demostración. La imagen es orientativa.',NULL,'Marca: Corsair\nEstado de los datos: DEMO\nCategoría: Componentes para PC / Memorias RAM DDR5 / DDR4\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: PantheraLeo1359531\nLicencia: CC BY 4.0 https://creativecommons.org/licenses/by/4.0\nFuente: https://commons.wikimedia.org/wiki/File:16_GiB-DDR4-RAM-Riegel_RAM019FIX_Small_Crop_90_PCNT.png\nImagen original: https://thumb.wikimedia.org/wikipedia/commons/thumb/8/85/16_GiB-DDR4-RAM-Riegel_RAM019FIX_Small_Crop_90_PCNT.png/960px-16_GiB-DDR4-RAM-Riegel_RAM019FIX_Small_Crop_90_PCNT.png\nModelo comercial: Corsair VENGEANCE LPX 64 GB DDR4\nFuente del modelo: https://www.corsair.com/us/en/c/memory/ddr4-ram?filter-memory-series=vengeance-lpx','',NULL,NULL,77.00000000,93.17000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,24,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(31,'DEMO-11-001',1,NULL,'2026-11-30 15:02:14','2026-12-12 20:01:44',0,'Corsair RM650e','Fuente ATX para un PC cuyo consumo encaje en 650 W. El cableado modular permite conectar los cables necesarios. Revisa los conectores del modelo de gráfica antes de elegirla.\n\nProducto del catálogo de demostración. La imagen es orientativa.',NULL,'Marca: Corsair\nEstado de los datos: DEMO\nCategoría: Componentes para PC / Fuentes de Alimentación 80+ Gold\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: Dmitry Makeev\nLicencia: CC BY-SA 4.0 https://creativecommons.org/licenses/by-sa/4.0\nFuente: https://commons.wikimedia.org/wiki/File:ATX_Computer_power_supply_unit.jpg\nImagen original: https://thumb.wikimedia.org/wikipedia/commons/thumb/a/af/ATX_Computer_power_supply_unit.jpg/960px-ATX_Computer_power_supply_unit.jpg\nModelo comercial: Corsair RM650e\nFuente del modelo: https://www.corsair.com/us/en/search?q=RM650','',NULL,NULL,65.00000000,78.65000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,12,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(32,'DEMO-11-002',1,NULL,'2026-11-30 15:02:14','2026-12-12 20:01:44',0,'Corsair RM750e','Fuente de 750 W para montajes ATX con gráfica dedicada. Su cableado modular facilita el montaje y deja más espacio libre en la caja.\n\nProducto del catálogo de demostración. La imagen es orientativa.',NULL,'Marca: Corsair\nEstado de los datos: DEMO\nCategoría: Componentes para PC / Fuentes de Alimentación 80+ Gold\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: Dmitry Makeev\nLicencia: CC BY-SA 4.0 https://creativecommons.org/licenses/by-sa/4.0\nFuente: https://commons.wikimedia.org/wiki/File:ATX_Computer_power_supply_unit.jpg\nImagen original: https://thumb.wikimedia.org/wikipedia/commons/thumb/a/af/ATX_Computer_power_supply_unit.jpg/960px-ATX_Computer_power_supply_unit.jpg\nModelo comercial: Corsair RM750e\nFuente del modelo: https://www.corsair.com/us/en/search?q=RM650','',NULL,NULL,97.50000000,117.98000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,18,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(33,'DEMO-11-003',1,NULL,'2026-11-30 15:02:14','2026-12-12 20:01:44',0,'Corsair RM850e','Fuente de 850 W orientada a montajes con mayor demanda de potencia. Comprueba los requisitos de la gráfica y utiliza los cables correspondientes a la revisión de la fuente.\n\nProducto del catálogo de demostración. La imagen es orientativa.',NULL,'Marca: Corsair\nEstado de los datos: DEMO\nCategoría: Componentes para PC / Fuentes de Alimentación 80+ Gold\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: Dmitry Makeev\nLicencia: CC BY-SA 4.0 https://creativecommons.org/licenses/by-sa/4.0\nFuente: https://commons.wikimedia.org/wiki/File:ATX_Computer_power_supply_unit.jpg\nImagen original: https://thumb.wikimedia.org/wikipedia/commons/thumb/a/af/ATX_Computer_power_supply_unit.jpg/960px-ATX_Computer_power_supply_unit.jpg\nModelo comercial: Corsair RM850e\nFuente del modelo: https://www.corsair.com/us/en/search?q=RM650','',NULL,NULL,143.00000000,173.03000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,24,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(34,'DEMO-12-001',1,NULL,'2026-11-30 15:02:14','2026-12-12 20:01:44',0,'Corsair 4000D AIRFLOW','Semitorre con frontal perforado para montar un PC refrigerado por aire o con un radiador compatible. Comprueba la longitud de la gráfica y la altura del disipador.\n\nProducto del catálogo de demostración. La imagen es orientativa.',NULL,'Marca: Corsair\nEstado de los datos: DEMO\nCategoría: Componentes para PC / Cajas ATX y Refrigeración Líquida\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: Yelderberry (talk)\nLicencia: CC BY-SA 4.0 https://creativecommons.org/licenses/by-sa/4.0\nFuente: https://commons.wikimedia.org/wiki/File:Desktop_computer_case_2024-06-14_1.jpeg\nImagen original: https://thumb.wikimedia.org/wikipedia/commons/thumb/3/3d/Desktop_computer_case_2024-06-14_1.jpeg/960px-Desktop_computer_case_2024-06-14_1.jpeg\nModelo comercial: Corsair 4000D AIRFLOW\nFuente del modelo: https://www.corsair.com/uk/en/explorer/diy-builder/cases/corsair-4000-5000-and-7000-series-pc-cases/','',NULL,NULL,100.00000000,121.00000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,12,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(35,'DEMO-12-002',1,NULL,'2026-11-30 15:02:14','2026-12-12 20:01:44',0,'Corsair 5000D AIRFLOW','Semitorre con espacio adicional para organizar cables y montar varios ventiladores o radiadores. Adecuada para equipos con componentes de mayor tamaño.\n\nProducto del catálogo de demostración. La imagen es orientativa.',NULL,'Marca: Corsair\nEstado de los datos: DEMO\nCategoría: Componentes para PC / Cajas ATX y Refrigeración Líquida\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: Yelderberry (talk)\nLicencia: CC BY-SA 4.0 https://creativecommons.org/licenses/by-sa/4.0\nFuente: https://commons.wikimedia.org/wiki/File:Desktop_computer_case_2024-06-14_1.jpeg\nImagen original: https://thumb.wikimedia.org/wikipedia/commons/thumb/3/3d/Desktop_computer_case_2024-06-14_1.jpeg/960px-Desktop_computer_case_2024-06-14_1.jpeg\nModelo comercial: Corsair 5000D AIRFLOW\nFuente del modelo: https://www.corsair.com/uk/en/explorer/diy-builder/cases/corsair-4000-5000-and-7000-series-pc-cases/','',NULL,NULL,150.00000000,181.50000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,18,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(36,'DEMO-12-003',1,NULL,'2026-11-30 15:02:14','2026-12-12 20:01:44',0,'Corsair 7000D AIRFLOW','Torre completa con frontal ventilado y espacio para montajes de gran formato. Ofrece más margen para refrigeración y unidades de almacenamiento que las semitorres de la gama.\n\nProducto del catálogo de demostración. La imagen es orientativa.',NULL,'Marca: Corsair\nEstado de los datos: DEMO\nCategoría: Componentes para PC / Cajas ATX y Refrigeración Líquida\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: Yelderberry (talk)\nLicencia: CC BY-SA 4.0 https://creativecommons.org/licenses/by-sa/4.0\nFuente: https://commons.wikimedia.org/wiki/File:Desktop_computer_case_2024-06-14_1.jpeg\nImagen original: https://thumb.wikimedia.org/wikipedia/commons/thumb/3/3d/Desktop_computer_case_2024-06-14_1.jpeg/960px-Desktop_computer_case_2024-06-14_1.jpeg\nModelo comercial: Corsair 7000D AIRFLOW\nFuente del modelo: https://www.corsair.com/uk/en/explorer/diy-builder/cases/corsair-4000-5000-and-7000-series-pc-cases/','',NULL,NULL,220.00000000,266.20000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,24,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(37,'DEMO-13-001',1,NULL,'2026-11-30 15:02:14','2026-12-12 20:01:44',0,'Samsung 980 PRO 500 GB','SSD interno de 500 GB para instalar el sistema operativo y aplicaciones. Utiliza una ranura M.2 que admita PCIe para aprovechar la unidad.\n\nProducto del catálogo de demostración. La imagen es orientativa.',NULL,'Marca: Samsung\nEstado de los datos: DEMO\nCategoría: Almacenamiento SSD y HDD / SSD M.2 NVMe PCIe 4.0 / 5.0\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: User5515\nLicencia: CC0 http://creativecommons.org/publicdomain/zero/1.0/deed.en\nFuente: https://commons.wikimedia.org/wiki/File:1TB_2280_NVME_SSD.jpg\nImagen original: https://upload.wikimedia.org/wikipedia/commons/e/ed/1TB_2280_NVME_SSD.jpg\nModelo comercial: Samsung 980 PRO 500 GB\nFuente del modelo: https://www.samsung.com/us/memory-storage/ssd/','',NULL,NULL,40.00000000,48.40000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,12,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(38,'DEMO-13-002',1,NULL,'2026-11-30 15:02:14','2026-12-12 20:01:44',0,'Samsung 990 PRO 1 TB','SSD NVMe de 1 TB para juegos o aplicaciones que realizan lecturas y escrituras frecuentes. El rendimiento máximo requiere una ranura PCIe 4.0 x4.\n\nProducto del catálogo de demostración. La imagen es orientativa.',NULL,'Marca: Samsung\nEstado de los datos: DEMO\nCategoría: Almacenamiento SSD y HDD / SSD M.2 NVMe PCIe 4.0 / 5.0\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: User5515\nLicencia: CC0 http://creativecommons.org/publicdomain/zero/1.0/deed.en\nFuente: https://commons.wikimedia.org/wiki/File:1TB_2280_NVME_SSD.jpg\nImagen original: https://upload.wikimedia.org/wikipedia/commons/e/ed/1TB_2280_NVME_SSD.jpg\nModelo comercial: Samsung 990 PRO 1 TB\nFuente del modelo: https://www.samsung.com/us/memory-storage/ssd/','',NULL,NULL,60.00000000,72.60000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,18,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(39,'DEMO-13-003',1,NULL,'2026-11-30 15:02:14','2026-12-12 20:01:44',0,'Samsung 990 PRO 2 TB','SSD NVMe de 2 TB orientado a juegos, edición y bibliotecas de datos que requieren espacio y transferencias rápidas. Verifica la ranura M.2 y el espacio disponible.\n\nProducto del catálogo de demostración. La imagen es orientativa.',NULL,'Marca: Samsung\nEstado de los datos: DEMO\nCategoría: Almacenamiento SSD y HDD / SSD M.2 NVMe PCIe 4.0 / 5.0\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: User5515\nLicencia: CC0 http://creativecommons.org/publicdomain/zero/1.0/deed.en\nFuente: https://commons.wikimedia.org/wiki/File:1TB_2280_NVME_SSD.jpg\nImagen original: https://upload.wikimedia.org/wikipedia/commons/e/ed/1TB_2280_NVME_SSD.jpg\nModelo comercial: Samsung 990 PRO 2 TB\nFuente del modelo: https://www.samsung.com/us/memory-storage/ssd/','',NULL,NULL,88.00000000,106.48000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,24,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(40,'DEMO-14-001',1,NULL,'2026-11-30 15:02:14','2026-12-12 20:01:44',0,'Samsung 870 EVO 500 GB','SSD interno SATA pensado para actualizar un ordenador compatible con unidades de 2,5 pulgadas. Los 500 GB encajan con un sistema operativo y aplicaciones. Requiere conexión SATA de datos y alimentación.\n\nProducto del catálogo de demostración. La imagen es orientativa.',NULL,'Marca: Samsung\nEstado de los datos: DEMO\nCategoría: Almacenamiento SSD y HDD / SSD SATA 2.5\"\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: Dinkun Chen\nLicencia: CC BY-SA 4.0 https://creativecommons.org/licenses/by-sa/4.0\nFuente: https://commons.wikimedia.org/wiki/File:SAMSUNG_SATA_SSD_870_QVO_1TB_FRONT.jpg\nImagen original: https://thumb.wikimedia.org/wikipedia/commons/thumb/0/0f/SAMSUNG_SATA_SSD_870_QVO_1TB_FRONT.jpg/960px-SAMSUNG_SATA_SSD_870_QVO_1TB_FRONT.jpg\nModelo comercial: Samsung 870 EVO 500 GB\nFuente del modelo: https://www.samsung.com/us/memory-storage/ssd/','',NULL,NULL,30.00000000,36.30000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,12,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(41,'DEMO-14-002',1,NULL,'2026-11-30 15:02:14','2026-12-12 20:01:44',0,'Samsung 870 EVO 1 TB','SSD interno SATA pensado para actualizar un ordenador compatible con unidades de 2,5 pulgadas. El espacio de 1 TB permite combinar aplicaciones con archivos de trabajo. Requiere conexión SATA de datos y alimentación.\n\nProducto del catálogo de demostración. La imagen es orientativa.',NULL,'Marca: Samsung\nEstado de los datos: DEMO\nCategoría: Almacenamiento SSD y HDD / SSD SATA 2.5\"\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: Dinkun Chen\nLicencia: CC BY-SA 4.0 https://creativecommons.org/licenses/by-sa/4.0\nFuente: https://commons.wikimedia.org/wiki/File:SAMSUNG_SATA_SSD_870_QVO_1TB_FRONT.jpg\nImagen original: https://thumb.wikimedia.org/wikipedia/commons/thumb/0/0f/SAMSUNG_SATA_SSD_870_QVO_1TB_FRONT.jpg/960px-SAMSUNG_SATA_SSD_870_QVO_1TB_FRONT.jpg\nModelo comercial: Samsung 870 EVO 1 TB\nFuente del modelo: https://www.samsung.com/us/memory-storage/ssd/','',NULL,NULL,45.00000000,54.45000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,18,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(42,'DEMO-14-003',1,NULL,'2026-11-30 15:02:14','2026-12-12 20:01:44',0,'Samsung 870 EVO 2 TB','SSD interno SATA pensado para actualizar un ordenador compatible con unidades de 2,5 pulgadas. Los 2 TB ofrecen espacio para bibliotecas locales y archivos de mayor tamaño. Requiere conexión SATA de datos y alimentación.\n\nProducto del catálogo de demostración. La imagen es orientativa.',NULL,'Marca: Samsung\nEstado de los datos: DEMO\nCategoría: Almacenamiento SSD y HDD / SSD SATA 2.5\"\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: Dinkun Chen\nLicencia: CC BY-SA 4.0 https://creativecommons.org/licenses/by-sa/4.0\nFuente: https://commons.wikimedia.org/wiki/File:SAMSUNG_SATA_SSD_870_QVO_1TB_FRONT.jpg\nImagen original: https://thumb.wikimedia.org/wikipedia/commons/thumb/0/0f/SAMSUNG_SATA_SSD_870_QVO_1TB_FRONT.jpg/960px-SAMSUNG_SATA_SSD_870_QVO_1TB_FRONT.jpg\nModelo comercial: Samsung 870 EVO 2 TB\nFuente del modelo: https://www.samsung.com/us/memory-storage/ssd/','',NULL,NULL,66.00000000,79.86000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,24,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(43,'DEMO-15-001',1,NULL,'2026-11-30 15:02:14','2026-12-12 20:01:44',0,'WD Red Plus 4 TB','Disco mecánico WD Red Plus de 4 TB orientado a un NAS doméstico o de oficina. Permite montar almacenamiento compartido básico o ampliar un NAS con bahías libres. Verifica que el NAS admita el modelo exacto.\n\nProducto del catálogo de demostración. La imagen es orientativa.',NULL,'Marca: Western Digital\nEstado de los datos: DEMO\nCategoría: Almacenamiento SSD y HDD / Discos Duros NAS Enterprise\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: Richard Wheeler\nLicencia: CC BY-SA 3.0 http://creativecommons.org/licenses/by-sa/3.0/\nFuente: https://commons.wikimedia.org/wiki/File:Seagate_Hard_Disk.jpg\nImagen original: https://upload.wikimedia.org/wikipedia/commons/e/eb/Seagate_Hard_Disk.jpg\nModelo comercial: WD Red Plus 4 TB\nFuente del modelo: https://studio.westerndigital.com/content/dam/doc-library/en_us/assets/public/western-digital/product/internal-drives/wd-red-plus-hdd/data-sheet-western-digital-wd-red-plus-hdd.pdf','',NULL,NULL,85.00000000,102.85000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,12,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(44,'DEMO-15-002',1,NULL,'2026-11-30 15:02:14','2026-12-12 20:01:44',0,'WD Red Plus 8 TB','Disco mecánico WD Red Plus de 8 TB orientado a un NAS doméstico o de oficina. Ofrece espacio para copias, archivos compartidos y bibliotecas multimedia. Verifica que el NAS admita el modelo exacto.\n\nProducto del catálogo de demostración. La imagen es orientativa.',NULL,'Marca: Western Digital\nEstado de los datos: DEMO\nCategoría: Almacenamiento SSD y HDD / Discos Duros NAS Enterprise\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: Richard Wheeler\nLicencia: CC BY-SA 3.0 http://creativecommons.org/licenses/by-sa/3.0/\nFuente: https://commons.wikimedia.org/wiki/File:Seagate_Hard_Disk.jpg\nImagen original: https://upload.wikimedia.org/wikipedia/commons/e/eb/Seagate_Hard_Disk.jpg\nModelo comercial: WD Red Plus 8 TB\nFuente del modelo: https://studio.westerndigital.com/content/dam/doc-library/en_us/assets/public/western-digital/product/internal-drives/wd-red-plus-hdd/data-sheet-western-digital-wd-red-plus-hdd.pdf','',NULL,NULL,127.50000000,154.28000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,18,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(45,'DEMO-15-003',1,NULL,'2026-11-30 15:02:14','2026-12-12 20:01:44',0,'WD Red Plus 12 TB','Disco mecánico WD Red Plus de 12 TB orientado a un NAS doméstico o de oficina. Su capacidad está pensada para archivos voluminosos y copias centralizadas. Verifica que el NAS admita el modelo exacto.\n\nProducto del catálogo de demostración. La imagen es orientativa.',NULL,'Marca: Western Digital\nEstado de los datos: DEMO\nCategoría: Almacenamiento SSD y HDD / Discos Duros NAS Enterprise\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: Richard Wheeler\nLicencia: CC BY-SA 3.0 http://creativecommons.org/licenses/by-sa/3.0/\nFuente: https://commons.wikimedia.org/wiki/File:Seagate_Hard_Disk.jpg\nImagen original: https://upload.wikimedia.org/wikipedia/commons/e/eb/Seagate_Hard_Disk.jpg\nModelo comercial: WD Red Plus 12 TB\nFuente del modelo: https://studio.westerndigital.com/content/dam/doc-library/en_us/assets/public/western-digital/product/internal-drives/wd-red-plus-hdd/data-sheet-western-digital-wd-red-plus-hdd.pdf','',NULL,NULL,187.00000000,226.27000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,24,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(46,'DEMO-16-001',1,NULL,'2026-11-30 15:02:14','2026-12-12 20:01:44',0,'Samsung Portable SSD T7 1 TB','SSD de bolsillo para mover archivos y respaldos entre equipos. Para alcanzar las velocidades anunciadas se necesita un puerto y un cable compatibles con USB a 10 Gb/s.\n\nProducto del catálogo de demostración. La imagen es orientativa.',NULL,'Marca: Samsung\nEstado de los datos: DEMO\nCategoría: Almacenamiento SSD y HDD / Unidades Externas USB-C\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: Tony Webster from Minneapolis, Minnesota, United States\nLicencia: CC BY 2.0 https://creativecommons.org/licenses/by/2.0\nFuente: https://commons.wikimedia.org/wiki/File:Samsung_T5_Portable_External_SSD_(Solid_State_Drive)_(43544308485).jpg\nImagen original: https://thumb.wikimedia.org/wikipedia/commons/thumb/7/7d/Samsung_T5_Portable_External_SSD_%28Solid_State_Drive%29_%2843544308485%29.jpg/960px-Samsung_T5_Portable_External_SSD_%28Solid_State_Drive%29_%2843544308485%29.jpg\nModelo comercial: Samsung Portable SSD T7 1 TB\nFuente del modelo: https://www.samsung.com/us/support/answer/ANS10002047/','',NULL,NULL,55.00000000,66.55000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,12,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(47,'DEMO-16-002',1,NULL,'2026-11-30 15:02:14','2026-12-12 20:01:44',0,'Samsung Portable SSD T7 Shield 1 TB','SSD externo con carcasa reforzada para transportar material de trabajo o fotografía. La protección IP65 se refiere a pruebas controladas de polvo y chorros de agua.\n\nProducto del catálogo de demostración. La imagen es orientativa.',NULL,'Marca: Samsung\nEstado de los datos: DEMO\nCategoría: Almacenamiento SSD y HDD / Unidades Externas USB-C\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: Tony Webster from Minneapolis, Minnesota, United States\nLicencia: CC BY 2.0 https://creativecommons.org/licenses/by/2.0\nFuente: https://commons.wikimedia.org/wiki/File:Samsung_T5_Portable_External_SSD_(Solid_State_Drive)_(43544308485).jpg\nImagen original: https://thumb.wikimedia.org/wikipedia/commons/thumb/7/7d/Samsung_T5_Portable_External_SSD_%28Solid_State_Drive%29_%2843544308485%29.jpg/960px-Samsung_T5_Portable_External_SSD_%28Solid_State_Drive%29_%2843544308485%29.jpg\nModelo comercial: Samsung Portable SSD T7 Shield 1 TB\nFuente del modelo: https://www.samsung.com/us/support/answer/ANS10002047/','',NULL,NULL,82.50000000,99.83000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,18,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(48,'DEMO-16-003',1,NULL,'2026-11-30 15:02:14','2026-12-12 20:01:44',0,'Samsung Portable SSD T9 2 TB','SSD portátil de 2 TB para proyectos grandes y transferencias frecuentes. La velocidad anunciada requiere un puerto USB 3.2 Gen 2x2 de 20 Gb/s.\n\nProducto del catálogo de demostración. La imagen es orientativa.',NULL,'Marca: Samsung\nEstado de los datos: DEMO\nCategoría: Almacenamiento SSD y HDD / Unidades Externas USB-C\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: Tony Webster from Minneapolis, Minnesota, United States\nLicencia: CC BY 2.0 https://creativecommons.org/licenses/by/2.0\nFuente: https://commons.wikimedia.org/wiki/File:Samsung_T5_Portable_External_SSD_(Solid_State_Drive)_(43544308485).jpg\nImagen original: https://thumb.wikimedia.org/wikipedia/commons/thumb/7/7d/Samsung_T5_Portable_External_SSD_%28Solid_State_Drive%29_%2843544308485%29.jpg/960px-Samsung_T5_Portable_External_SSD_%28Solid_State_Drive%29_%2843544308485%29.jpg\nModelo comercial: Samsung Portable SSD T9 2 TB\nFuente del modelo: https://www.samsung.com/us/support/answer/ANS10002047/','',NULL,NULL,121.00000000,146.41000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,24,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(49,'DEMO-17-001',1,NULL,'2026-11-30 15:02:14','2026-12-12 20:01:44',0,'ASUS TUF Gaming VG249Q1A','Monitor Full HD compacto para juegos de ritmo rápido. El panel IPS de 23,8 pulgadas equilibra tamaño de escritorio y ángulos de visión. Su frecuencia máxima depende de la conexión utilizada.\n\nProducto del catálogo de demostración. La imagen es orientativa.',NULL,'Marca: ASUS\nEstado de los datos: DEMO\nCategoría: Monitores y Pantallas / Monitores Gaming 165Hz / 240Hz\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: PantheraLeo1359531\nLicencia: CC BY 4.0 https://creativecommons.org/licenses/by/4.0\nFuente: https://commons.wikimedia.org/wiki/File:Gaming-Monitor_ausgestellt_20190202_185511_Kopie.jpg\nImagen original: https://thumb.wikimedia.org/wikipedia/commons/thumb/0/08/Gaming-Monitor_ausgestellt_20190202_185511_Kopie.jpg/960px-Gaming-Monitor_ausgestellt_20190202_185511_Kopie.jpg\nModelo comercial: ASUS TUF Gaming VG249Q1A\nFuente del modelo: https://www.asus.com/ro/displays-desktops/monitors/tuf-gaming/tuf-gaming-vg27aq1a/techspec/','',NULL,NULL,140.00000000,169.40000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,12,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(50,'DEMO-17-002',1,NULL,'2026-11-30 15:02:14','2026-12-12 20:01:44',0,'ASUS TUF Gaming VG27AQ1A','Monitor IPS de 27 pulgadas para jugar y trabajar a 1440p. El panel WQHD ofrece más espacio para ventanas y texto que una pantalla Full HD del mismo tamaño.\n\nProducto del catálogo de demostración. La imagen es orientativa.',NULL,'Marca: ASUS\nEstado de los datos: DEMO\nCategoría: Monitores y Pantallas / Monitores Gaming 165Hz / 240Hz\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: PantheraLeo1359531\nLicencia: CC BY 4.0 https://creativecommons.org/licenses/by/4.0\nFuente: https://commons.wikimedia.org/wiki/File:Gaming-Monitor_ausgestellt_20190202_185511_Kopie.jpg\nImagen original: https://thumb.wikimedia.org/wikipedia/commons/thumb/0/08/Gaming-Monitor_ausgestellt_20190202_185511_Kopie.jpg/960px-Gaming-Monitor_ausgestellt_20190202_185511_Kopie.jpg\nModelo comercial: ASUS TUF Gaming VG27AQ1A\nFuente del modelo: https://www.asus.com/ro/displays-desktops/monitors/tuf-gaming/tuf-gaming-vg27aq1a/techspec/','',NULL,NULL,210.00000000,254.10000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,18,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(51,'DEMO-17-003',1,NULL,'2026-11-30 15:02:14','2026-12-12 20:01:44',0,'ASUS TUF Gaming VG259QM','Monitor Full HD de 24,5 pulgadas orientado a juegos competitivos. Para utilizar su frecuencia máxima, activa el modo de sobreaceleración y comprueba la conexión y la configuración de video.\n\nProducto del catálogo de demostración. La imagen es orientativa.',NULL,'Marca: ASUS\nEstado de los datos: DEMO\nCategoría: Monitores y Pantallas / Monitores Gaming 165Hz / 240Hz\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: PantheraLeo1359531\nLicencia: CC BY 4.0 https://creativecommons.org/licenses/by/4.0\nFuente: https://commons.wikimedia.org/wiki/File:Gaming-Monitor_ausgestellt_20190202_185511_Kopie.jpg\nImagen original: https://thumb.wikimedia.org/wikipedia/commons/thumb/0/08/Gaming-Monitor_ausgestellt_20190202_185511_Kopie.jpg/960px-Gaming-Monitor_ausgestellt_20190202_185511_Kopie.jpg\nModelo comercial: ASUS TUF Gaming VG259QM\nFuente del modelo: https://www.asus.com/ro/displays-desktops/monitors/tuf-gaming/tuf-gaming-vg27aq1a/techspec/','',NULL,NULL,308.00000000,372.68000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,24,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(52,'DEMO-18-001',1,NULL,'2026-11-30 15:02:14','2026-12-12 20:01:44',0,'LG 27UL500-W','Monitor IPS de 27 pulgadas para ofimática, fotografía y reproducción 4K. La resolución UHD ofrece espacio para ventanas y detalle en imágenes. Puede conectarse por HDMI o DisplayPort.\n\nProducto del catálogo de demostración. La imagen es orientativa.',NULL,'Marca: LG\nEstado de los datos: DEMO\nCategoría: Monitores y Pantallas / Monitores 4K Diseño y Edición\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: \nLicencia: CC BY-SA 3.0 http://creativecommons.org/licenses/by-sa/3.0/\nFuente: https://commons.wikimedia.org/wiki/File:Computer_monitor_screen_image_simulated.jpg\nImagen original: https://thumb.wikimedia.org/wikipedia/commons/thumb/f/f3/Computer_monitor_screen_image_simulated.jpg/960px-Computer_monitor_screen_image_simulated.jpg\nModelo comercial: LG 27UL500-W\nFuente del modelo: https://www.lg.com/us/monitors/lg-27ul500-w-4k-uhd-led-monitor','',NULL,NULL,250.00000000,302.50000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,12,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(53,'DEMO-18-002',1,NULL,'2026-11-30 15:02:14','2026-12-12 20:01:44',0,'LG 27UP850-W','Monitor IPS 4K de 27 pulgadas para edición, productividad y conexión a portátiles compatibles con video por USB-C. La base permite ajustar la posición de la pantalla.\n\nProducto del catálogo de demostración. La imagen es orientativa.',NULL,'Marca: LG\nEstado de los datos: DEMO\nCategoría: Monitores y Pantallas / Monitores 4K Diseño y Edición\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: \nLicencia: CC BY-SA 3.0 http://creativecommons.org/licenses/by-sa/3.0/\nFuente: https://commons.wikimedia.org/wiki/File:Computer_monitor_screen_image_simulated.jpg\nImagen original: https://thumb.wikimedia.org/wikipedia/commons/thumb/f/f3/Computer_monitor_screen_image_simulated.jpg/960px-Computer_monitor_screen_image_simulated.jpg\nModelo comercial: LG 27UP850-W\nFuente del modelo: https://www.lg.com/us/monitors/lg-27ul500-w-4k-uhd-led-monitor','',NULL,NULL,375.00000000,453.75000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,18,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(54,'DEMO-18-003',1,NULL,'2026-11-30 15:02:14','2026-12-12 20:01:44',0,'LG 32UN650-W','Monitor IPS 4K de 31,5 pulgadas para disponer de un área de trabajo amplia. Resulta adecuado para organizar documentos y líneas de tiempo o revisar contenido de alta resolución.\n\nProducto del catálogo de demostración. La imagen es orientativa.',NULL,'Marca: LG\nEstado de los datos: DEMO\nCategoría: Monitores y Pantallas / Monitores 4K Diseño y Edición\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: \nLicencia: CC BY-SA 3.0 http://creativecommons.org/licenses/by-sa/3.0/\nFuente: https://commons.wikimedia.org/wiki/File:Computer_monitor_screen_image_simulated.jpg\nImagen original: https://thumb.wikimedia.org/wikipedia/commons/thumb/f/f3/Computer_monitor_screen_image_simulated.jpg/960px-Computer_monitor_screen_image_simulated.jpg\nModelo comercial: LG 32UN650-W\nFuente del modelo: https://www.lg.com/us/monitors/lg-27ul500-w-4k-uhd-led-monitor','',NULL,NULL,550.00000000,665.50000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,24,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(55,'DEMO-19-001',1,NULL,'2026-11-30 15:02:14','2026-12-12 20:01:44',0,'LG UltraWide 34WP65C-B','Monitor curvo ultrapanorámico para organizar ventanas y jugar con un campo de visión amplio en títulos compatibles. Su panel VA está orientado a quien prioriza el contraste.\n\nProducto del catálogo de demostración. La imagen es orientativa.',NULL,'Marca: LG\nEstado de los datos: DEMO\nCategoría: Monitores y Pantallas / Monitores Ultrawide 34\"\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: Lipsbaterando\nLicencia: CC BY-SA 4.0 https://creativecommons.org/licenses/by-sa/4.0\nFuente: https://commons.wikimedia.org/wiki/File:Monitor_ultrawide_21_9.jpg\nImagen original: https://thumb.wikimedia.org/wikipedia/commons/thumb/e/e4/Monitor_ultrawide_21_9.jpg/960px-Monitor_ultrawide_21_9.jpg\nModelo comercial: LG UltraWide 34WP65C-B\nFuente del modelo: https://www.lg.com/us/monitors/lg-34gn850-b-gaming-monitor','',NULL,NULL,280.00000000,338.80000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,12,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(56,'DEMO-19-002',1,NULL,'2026-11-30 15:02:14','2026-12-12 20:01:44',0,'LG UltraGear 34GN850-B','Monitor curvo Nano IPS para juegos y trabajo con una superficie ultrapanorámica. Permite alcanzar una frecuencia superior a la estándar al habilitar la sobreaceleración en una conexión compatible.\n\nProducto del catálogo de demostración. La imagen es orientativa.',NULL,'Marca: LG\nEstado de los datos: DEMO\nCategoría: Monitores y Pantallas / Monitores Ultrawide 34\"\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: Lipsbaterando\nLicencia: CC BY-SA 4.0 https://creativecommons.org/licenses/by-sa/4.0\nFuente: https://commons.wikimedia.org/wiki/File:Monitor_ultrawide_21_9.jpg\nImagen original: https://thumb.wikimedia.org/wikipedia/commons/thumb/e/e4/Monitor_ultrawide_21_9.jpg/960px-Monitor_ultrawide_21_9.jpg\nModelo comercial: LG UltraGear 34GN850-B\nFuente del modelo: https://www.lg.com/us/monitors/lg-34gn850-b-gaming-monitor','',NULL,NULL,420.00000000,508.20000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,18,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(57,'DEMO-19-003',1,NULL,'2026-11-30 15:02:14','2026-12-12 20:01:44',0,'LG UltraGear 34GP63A-B','Monitor UltraGear ultrapanorámico con panel VA curvo para juegos y multimedia. Su base ajustable ayuda a adaptar la altura de una pantalla ancha al puesto de trabajo.\n\nProducto del catálogo de demostración. La imagen es orientativa.',NULL,'Marca: LG\nEstado de los datos: DEMO\nCategoría: Monitores y Pantallas / Monitores Ultrawide 34\"\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: Lipsbaterando\nLicencia: CC BY-SA 4.0 https://creativecommons.org/licenses/by-sa/4.0\nFuente: https://commons.wikimedia.org/wiki/File:Monitor_ultrawide_21_9.jpg\nImagen original: https://thumb.wikimedia.org/wikipedia/commons/thumb/e/e4/Monitor_ultrawide_21_9.jpg/960px-Monitor_ultrawide_21_9.jpg\nModelo comercial: LG UltraGear 34GP63A-B\nFuente del modelo: https://www.lg.com/us/monitors/lg-34gn850-b-gaming-monitor','',NULL,NULL,616.00000000,745.36000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,24,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(58,'DEMO-20-001',1,NULL,'2026-11-30 15:02:14','2026-12-12 20:01:44',0,'Ergotron LX Desk Monitor Arm','Brazo ajustable para liberar espacio en el escritorio y acercar o elevar una pantalla. Comprueba el patrón VESA, el peso sin base y el grosor del tablero antes de montarlo.\n\nProducto del catálogo de demostración. La imagen es orientativa.',NULL,'Marca: Ergotron\nEstado de los datos: DEMO\nCategoría: Monitores y Pantallas / Brazos Articulados y Soportes VESA\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: Ben Scholzen\nLicencia: CC BY 2.0 https://creativecommons.org/licenses/by/2.0\nFuente: https://commons.wikimedia.org/wiki/File:Monitor_arm_stand_(1).jpg\nImagen original: https://thumb.wikimedia.org/wikipedia/commons/thumb/2/24/Monitor_arm_stand_%281%29.jpg/960px-Monitor_arm_stand_%281%29.jpg\nModelo comercial: Ergotron LX Desk Monitor Arm\nFuente del modelo: https://www.ergotron.com/en-us/products/mounts/desk-mounts','',NULL,NULL,25.00000000,30.25000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,12,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(59,'DEMO-20-002',1,NULL,'2026-11-30 15:02:14','2026-12-12 20:01:44',0,'Ergotron LX Dual Side-by-Side Arm','Soporte articulado que permite alinear dos monitores lado a lado y ajustar su posición. Verifica por separado el peso sin base y el ancho de cada pantalla.\n\nProducto del catálogo de demostración. La imagen es orientativa.',NULL,'Marca: Ergotron\nEstado de los datos: DEMO\nCategoría: Monitores y Pantallas / Brazos Articulados y Soportes VESA\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: Ben Scholzen\nLicencia: CC BY 2.0 https://creativecommons.org/licenses/by/2.0\nFuente: https://commons.wikimedia.org/wiki/File:Monitor_arm_stand_(1).jpg\nImagen original: https://thumb.wikimedia.org/wikipedia/commons/thumb/2/24/Monitor_arm_stand_%281%29.jpg/960px-Monitor_arm_stand_%281%29.jpg\nModelo comercial: Ergotron LX Dual Side-by-Side Arm\nFuente del modelo: https://www.ergotron.com/en-us/products/mounts/desk-mounts','',NULL,NULL,37.50000000,45.38000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,18,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(60,'DEMO-20-003',1,NULL,'2026-11-30 15:02:14','2026-12-12 20:01:44',0,'Ergotron HX Desk Monitor Arm','Brazo de escritorio para una pantalla de gran formato. Comprueba el peso sin base, la profundidad del monitor y el anclaje VESA, especialmente si el panel es curvo.\n\nProducto del catálogo de demostración. La imagen es orientativa.',NULL,'Marca: Ergotron\nEstado de los datos: DEMO\nCategoría: Monitores y Pantallas / Brazos Articulados y Soportes VESA\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: Ben Scholzen\nLicencia: CC BY 2.0 https://creativecommons.org/licenses/by/2.0\nFuente: https://commons.wikimedia.org/wiki/File:Monitor_arm_stand_(1).jpg\nImagen original: https://thumb.wikimedia.org/wikipedia/commons/thumb/2/24/Monitor_arm_stand_%281%29.jpg/960px-Monitor_arm_stand_%281%29.jpg\nModelo comercial: Ergotron HX Desk Monitor Arm\nFuente del modelo: https://www.ergotron.com/en-us/products/mounts/desk-mounts','',NULL,NULL,55.00000000,66.55000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,24,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(61,'DEMO-21-001',1,NULL,'2026-11-30 15:02:14','2026-12-12 20:01:44',0,'Logitech G413 TKL SE','Teclado mecánico compacto con conexión por cable. El formato TKL deja libre más superficie para el ratón y conserva las teclas de función y el bloque de navegación.\n\nProducto del catálogo de demostración. La imagen es orientativa.',NULL,'Marca: Logitech\nEstado de los datos: DEMO\nCategoría: Periféricos y Oficina / Teclados Mecánicos TKL e Inalámbricos\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: AzureSaturn\nLicencia: CC0 http://creativecommons.org/publicdomain/zero/1.0/deed.en\nFuente: https://commons.wikimedia.org/wiki/File:Logitech_G_PRO_TKL_gaming_keyboard_-_English_(United_States)_layout.jpg\nImagen original: https://thumb.wikimedia.org/wikipedia/commons/thumb/5/50/Logitech_G_PRO_TKL_gaming_keyboard_-_English_%28United_States%29_layout.jpg/960px-Logitech_G_PRO_TKL_gaming_keyboard_-_English_%28United_States%29_layout.jpg\nModelo comercial: Logitech G413 TKL SE\nFuente del modelo: https://www.logitechg.com/es-es/shop/c/gaming-keyboards','',NULL,NULL,40.00000000,48.40000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,12,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(62,'DEMO-21-002',1,NULL,'2026-11-30 15:02:14','2026-12-12 20:01:44',0,'Logitech G515 LIGHTSPEED TKL','Teclado mecánico inalámbrico de perfil bajo para jugar o trabajar con menos volumen en el escritorio. Permite alternar entre el receptor de juego y Bluetooth.\n\nProducto del catálogo de demostración. La imagen es orientativa.',NULL,'Marca: Logitech\nEstado de los datos: DEMO\nCategoría: Periféricos y Oficina / Teclados Mecánicos TKL e Inalámbricos\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: AzureSaturn\nLicencia: CC0 http://creativecommons.org/publicdomain/zero/1.0/deed.en\nFuente: https://commons.wikimedia.org/wiki/File:Logitech_G_PRO_TKL_gaming_keyboard_-_English_(United_States)_layout.jpg\nImagen original: https://thumb.wikimedia.org/wikipedia/commons/thumb/5/50/Logitech_G_PRO_TKL_gaming_keyboard_-_English_%28United_States%29_layout.jpg/960px-Logitech_G_PRO_TKL_gaming_keyboard_-_English_%28United_States%29_layout.jpg\nModelo comercial: Logitech G515 LIGHTSPEED TKL\nFuente del modelo: https://www.logitechg.com/es-es/shop/c/gaming-keyboards','',NULL,NULL,60.00000000,72.60000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,18,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(63,'DEMO-21-003',1,NULL,'2026-11-30 15:02:14','2026-12-12 20:01:44',0,'Logitech G915 TKL','Teclado mecánico compacto de perfil bajo con conectividad inalámbrica para varios dispositivos. El diseño TKL conserva las teclas de función sin ocupar el espacio del teclado numérico.\n\nProducto del catálogo de demostración. La imagen es orientativa.',NULL,'Marca: Logitech\nEstado de los datos: DEMO\nCategoría: Periféricos y Oficina / Teclados Mecánicos TKL e Inalámbricos\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: AzureSaturn\nLicencia: CC0 http://creativecommons.org/publicdomain/zero/1.0/deed.en\nFuente: https://commons.wikimedia.org/wiki/File:Logitech_G_PRO_TKL_gaming_keyboard_-_English_(United_States)_layout.jpg\nImagen original: https://thumb.wikimedia.org/wikipedia/commons/thumb/5/50/Logitech_G_PRO_TKL_gaming_keyboard_-_English_%28United_States%29_layout.jpg/960px-Logitech_G_PRO_TKL_gaming_keyboard_-_English_%28United_States%29_layout.jpg\nModelo comercial: Logitech G915 TKL\nFuente del modelo: https://www.logitechg.com/es-es/shop/c/gaming-keyboards','',NULL,NULL,88.00000000,106.48000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,24,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(64,'DEMO-22-001',1,NULL,'2026-11-30 15:02:14','2026-12-12 20:01:44',0,'Logitech G PRO Wireless','Ratón inalámbrico de diseño ambidiestro para juego competitivo. Sus botones laterales extraíbles permiten adaptar la configuración a la mano con la que se utiliza.\n\nProducto del catálogo de demostración. La imagen es orientativa.',NULL,'Marca: Logitech\nEstado de los datos: DEMO\nCategoría: Periféricos y Oficina / Ratones Esports Ultraligeros\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: gcg2009\nLicencia: CC BY 2.0 https://creativecommons.org/licenses/by/2.0\nFuente: https://commons.wikimedia.org/wiki/File:Logitech_MX518_Gaming_Mouse_(4777334208).jpg\nImagen original: https://upload.wikimedia.org/wikipedia/commons/5/5a/Logitech_MX518_Gaming_Mouse_%284777334208%29.jpg\nModelo comercial: Logitech G PRO Wireless\nFuente del modelo: https://www.logitechg.com/en-us/shop/c/gaming-mice','',NULL,NULL,20.00000000,24.20000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,12,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(65,'DEMO-22-002',1,NULL,'2026-11-30 15:02:14','2026-12-12 20:01:44',0,'Logitech G PRO X SUPERLIGHT','Ratón inalámbrico ultraligero para juegos que requieren mover el cursor con frecuencia. Su peso reducido favorece los desplazamientos rápidos sobre la alfombrilla.\n\nProducto del catálogo de demostración. La imagen es orientativa.',NULL,'Marca: Logitech\nEstado de los datos: DEMO\nCategoría: Periféricos y Oficina / Ratones Esports Ultraligeros\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: gcg2009\nLicencia: CC BY 2.0 https://creativecommons.org/licenses/by/2.0\nFuente: https://commons.wikimedia.org/wiki/File:Logitech_MX518_Gaming_Mouse_(4777334208).jpg\nImagen original: https://upload.wikimedia.org/wikipedia/commons/5/5a/Logitech_MX518_Gaming_Mouse_%284777334208%29.jpg\nModelo comercial: Logitech G PRO X SUPERLIGHT\nFuente del modelo: https://www.logitechg.com/en-us/shop/c/gaming-mice','',NULL,NULL,30.00000000,36.30000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,18,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(66,'DEMO-22-003',1,NULL,'2026-11-30 15:02:14','2026-12-12 20:01:44',0,'Logitech G PRO X SUPERLIGHT 2','Ratón inalámbrico de segunda generación para juego competitivo. Mantiene una carcasa ligera y añade carga USB-C e interruptores híbridos LIGHTFORCE.\n\nProducto del catálogo de demostración. La imagen es orientativa.',NULL,'Marca: Logitech\nEstado de los datos: DEMO\nCategoría: Periféricos y Oficina / Ratones Esports Ultraligeros\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: gcg2009\nLicencia: CC BY 2.0 https://creativecommons.org/licenses/by/2.0\nFuente: https://commons.wikimedia.org/wiki/File:Logitech_MX518_Gaming_Mouse_(4777334208).jpg\nImagen original: https://upload.wikimedia.org/wikipedia/commons/5/5a/Logitech_MX518_Gaming_Mouse_%284777334208%29.jpg\nModelo comercial: Logitech G PRO X SUPERLIGHT 2\nFuente del modelo: https://www.logitechg.com/en-us/shop/c/gaming-mice','',NULL,NULL,44.00000000,53.24000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,24,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(67,'DEMO-23-001',1,NULL,'2026-11-30 15:02:14','2026-12-12 20:01:44',0,'Logitech G PRO X','Auriculares circumaurales con cable para jugar y hablar por voz. El micrófono se puede desmontar y la tarjeta USB permite funciones de audio en equipos compatibles.\n\nProducto del catálogo de demostración. La imagen es orientativa.',NULL,'Marca: Logitech\nEstado de los datos: DEMO\nCategoría: Periféricos y Oficina / Auriculares y Micrófonos Studio\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: P0lykey\nLicencia: CC0 http://creativecommons.org/publicdomain/zero/1.0/deed.en\nFuente: https://commons.wikimedia.org/wiki/File:Audio-Technica_Headphones_(Custom_Earpads).jpg\nImagen original: https://thumb.wikimedia.org/wikipedia/commons/thumb/5/5a/Audio-Technica_Headphones_%28Custom_Earpads%29.jpg/960px-Audio-Technica_Headphones_%28Custom_Earpads%29.jpg\nModelo comercial: Logitech G PRO X\nFuente del modelo: https://www.logitechg.com/en-us/shop/c/gaming-headsets-audio','',NULL,NULL,45.00000000,54.45000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,12,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(68,'DEMO-23-002',1,NULL,'2026-11-30 15:02:14','2026-12-12 20:01:44',0,'Logitech G733 LIGHTSPEED','Auriculares inalámbricos con receptor USB para juego y chat de voz. La diadema de suspensión reparte el peso y el micrófono se desmonta para escuchar sin el brazo delante.\n\nProducto del catálogo de demostración. La imagen es orientativa.',NULL,'Marca: Logitech\nEstado de los datos: DEMO\nCategoría: Periféricos y Oficina / Auriculares y Micrófonos Studio\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: P0lykey\nLicencia: CC0 http://creativecommons.org/publicdomain/zero/1.0/deed.en\nFuente: https://commons.wikimedia.org/wiki/File:Audio-Technica_Headphones_(Custom_Earpads).jpg\nImagen original: https://thumb.wikimedia.org/wikipedia/commons/thumb/5/5a/Audio-Technica_Headphones_%28Custom_Earpads%29.jpg/960px-Audio-Technica_Headphones_%28Custom_Earpads%29.jpg\nModelo comercial: Logitech G733 LIGHTSPEED\nFuente del modelo: https://www.logitechg.com/en-us/shop/c/gaming-headsets-audio','',NULL,NULL,67.50000000,81.68000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,18,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(69,'DEMO-23-003',1,NULL,'2026-11-30 15:02:14','2026-12-12 20:01:44',0,'Logitech G435 LIGHTSPEED','Auriculares inalámbricos ligeros para jugar y escuchar audio. Puedes usar el receptor LIGHTSPEED o una conexión Bluetooth, según el dispositivo al que los conectes.\n\nProducto del catálogo de demostración. La imagen es orientativa.',NULL,'Marca: Logitech\nEstado de los datos: DEMO\nCategoría: Periféricos y Oficina / Auriculares y Micrófonos Studio\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: P0lykey\nLicencia: CC0 http://creativecommons.org/publicdomain/zero/1.0/deed.en\nFuente: https://commons.wikimedia.org/wiki/File:Audio-Technica_Headphones_(Custom_Earpads).jpg\nImagen original: https://thumb.wikimedia.org/wikipedia/commons/thumb/5/5a/Audio-Technica_Headphones_%28Custom_Earpads%29.jpg/960px-Audio-Technica_Headphones_%28Custom_Earpads%29.jpg\nModelo comercial: Logitech G435 LIGHTSPEED\nFuente del modelo: https://www.logitechg.com/en-us/shop/c/gaming-headsets-audio','',NULL,NULL,99.00000000,119.79000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,24,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(70,'DEMO-24-001',1,NULL,'2026-11-30 15:02:14','2026-12-12 20:01:44',0,'Logitech BRIO 4K','Cámara web para videollamadas y grabación con opción 4K. Permite seleccionar una resolución menor para obtener más cuadros por segundo cuando la plataforma y el puerto son compatibles.\n\nProducto del catálogo de demostración. La imagen es orientativa.',NULL,'Marca: Logitech\nEstado de los datos: DEMO\nCategoría: Periféricos y Oficina / Webcams 4K y Capturadoras\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: Zsinytwiki\nLicencia: CC0 http://creativecommons.org/publicdomain/zero/1.0/deed.en\nFuente: https://commons.wikimedia.org/wiki/File:Webcam_(Logitech_c922).jpg\nImagen original: https://thumb.wikimedia.org/wikipedia/commons/thumb/7/79/Webcam_%28Logitech_c922%29.jpg/960px-Webcam_%28Logitech_c922%29.jpg\nModelo comercial: Logitech BRIO 4K\nFuente del modelo: https://secure.logitech.com/en-gb/discover/a/setup-webcams-and-headsets','',NULL,NULL,75.00000000,90.75000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,12,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(71,'DEMO-24-002',1,NULL,'2026-11-30 15:02:14','2026-12-12 20:01:44',0,'Logitech StreamCam','Cámara web orientada a streaming y creación de contenido. Admite Full HD a 60 fps y montaje en orientación horizontal o vertical. Requiere un puerto USB-C compatible.\n\nProducto del catálogo de demostración. La imagen es orientativa.',NULL,'Marca: Logitech\nEstado de los datos: DEMO\nCategoría: Periféricos y Oficina / Webcams 4K y Capturadoras\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: Zsinytwiki\nLicencia: CC0 http://creativecommons.org/publicdomain/zero/1.0/deed.en\nFuente: https://commons.wikimedia.org/wiki/File:Webcam_(Logitech_c922).jpg\nImagen original: https://thumb.wikimedia.org/wikipedia/commons/thumb/7/79/Webcam_%28Logitech_c922%29.jpg/960px-Webcam_%28Logitech_c922%29.jpg\nModelo comercial: Logitech StreamCam\nFuente del modelo: https://secure.logitech.com/en-gb/discover/a/setup-webcams-and-headsets','',NULL,NULL,112.50000000,136.13000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,18,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(72,'DEMO-24-003',1,NULL,'2026-11-30 15:02:14','2026-12-12 20:01:44',0,'Logitech C922 Pro Stream','Cámara web para videollamadas y directos. El modo Full HD aporta detalle y el modo a 60 fps prioriza la fluidez con resolución HD.\n\nProducto del catálogo de demostración. La imagen es orientativa.',NULL,'Marca: Logitech\nEstado de los datos: DEMO\nCategoría: Periféricos y Oficina / Webcams 4K y Capturadoras\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: Zsinytwiki\nLicencia: CC0 http://creativecommons.org/publicdomain/zero/1.0/deed.en\nFuente: https://commons.wikimedia.org/wiki/File:Webcam_(Logitech_c922).jpg\nImagen original: https://thumb.wikimedia.org/wikipedia/commons/thumb/7/79/Webcam_%28Logitech_c922%29.jpg/960px-Webcam_%28Logitech_c922%29.jpg\nModelo comercial: Logitech C922 Pro Stream\nFuente del modelo: https://secure.logitech.com/en-gb/discover/a/setup-webcams-and-headsets','',NULL,NULL,165.00000000,199.65000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,24,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(73,'DEMO-25-001',1,NULL,'2026-11-30 15:02:14','2026-12-12 20:01:44',0,'Brother DCP-L2530DW','Multifunción monocromo para impresión, copia y escaneo en una oficina pequeña. Puede conectarse por Wi-Fi o USB y permite imprimir documentos a doble cara.\n\nProducto del catálogo de demostración. La imagen es orientativa.',NULL,'Marca: Brother\nEstado de los datos: DEMO\nCategoría: Periféricos y Oficina / Impresoras Láser y Multifunción\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: Titoxx69\nLicencia: CC BY 3.0 https://creativecommons.org/licenses/by/3.0\nFuente: https://commons.wikimedia.org/wiki/File:Samsung_ML-2010_(monochrome_laser_printer).jpg\nImagen original: https://thumb.wikimedia.org/wikipedia/commons/thumb/2/2b/Samsung_ML-2010_%28monochrome_laser_printer%29.jpg/960px-Samsung_ML-2010_%28monochrome_laser_printer%29.jpg\nModelo comercial: Brother DCP-L2530DW\nFuente del modelo: https://www.brother.es/-/media/product-downloads/devices/printers/hl/hll2310d/es/folleto-l2000-mono.pdf','',NULL,NULL,130.00000000,157.30000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,12,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(74,'DEMO-25-002',1,NULL,'2026-11-30 15:02:14','2026-12-12 20:01:44',0,'Brother DCP-L2550DN','Multifunción monocromo para compartir por red cableada. El alimentador automático facilita escanear o copiar varios originales consecutivos.\n\nProducto del catálogo de demostración. La imagen es orientativa.',NULL,'Marca: Brother\nEstado de los datos: DEMO\nCategoría: Periféricos y Oficina / Impresoras Láser y Multifunción\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: Titoxx69\nLicencia: CC BY 3.0 https://creativecommons.org/licenses/by/3.0\nFuente: https://commons.wikimedia.org/wiki/File:Samsung_ML-2010_(monochrome_laser_printer).jpg\nImagen original: https://thumb.wikimedia.org/wikipedia/commons/thumb/2/2b/Samsung_ML-2010_%28monochrome_laser_printer%29.jpg/960px-Samsung_ML-2010_%28monochrome_laser_printer%29.jpg\nModelo comercial: Brother DCP-L2550DN\nFuente del modelo: https://www.brother.es/-/media/product-downloads/devices/printers/hl/hll2310d/es/folleto-l2000-mono.pdf','',NULL,NULL,195.00000000,235.95000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,18,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(75,'DEMO-25-003',1,NULL,'2026-11-30 15:02:14','2026-12-12 20:01:44',0,'Brother MFC-L2710DW','Multifunción láser monocromo para un puesto de oficina con impresión, escaneo, copia y fax. El Wi-Fi facilita compartir la impresora sin cable de red.\n\nProducto del catálogo de demostración. La imagen es orientativa.',NULL,'Marca: Brother\nEstado de los datos: DEMO\nCategoría: Periféricos y Oficina / Impresoras Láser y Multifunción\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: Titoxx69\nLicencia: CC BY 3.0 https://creativecommons.org/licenses/by/3.0\nFuente: https://commons.wikimedia.org/wiki/File:Samsung_ML-2010_(monochrome_laser_printer).jpg\nImagen original: https://thumb.wikimedia.org/wikipedia/commons/thumb/2/2b/Samsung_ML-2010_%28monochrome_laser_printer%29.jpg/960px-Samsung_ML-2010_%28monochrome_laser_printer%29.jpg\nModelo comercial: Brother MFC-L2710DW\nFuente del modelo: https://www.brother.es/-/media/product-downloads/devices/printers/hl/hll2310d/es/folleto-l2000-mono.pdf','',NULL,NULL,286.00000000,346.06000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,24,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(76,'DEMO-26-001',1,NULL,'2026-11-30 15:02:15','2026-12-12 20:01:44',0,'TP-Link Archer AXE75','Router tribanda para redes con equipos Wi-Fi 6E y dispositivos de generaciones anteriores. La banda de 6 GHz se utiliza con clientes compatibles y donde esté habilitada.\n\nProducto del catálogo de demostración. La imagen es orientativa.',NULL,'Marca: TP-Link\nEstado de los datos: DEMO\nCategoría: Redes y Conectividad / Routers Wi-Fi 6E y Wi-Fi 7\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: 최광모\nLicencia: CC BY-SA 4.0 https://creativecommons.org/licenses/by-sa/4.0\nFuente: https://commons.wikimedia.org/wiki/File:20150208ipTIME_A2004NS_Wireless_router.jpg\nImagen original: https://thumb.wikimedia.org/wikipedia/commons/thumb/3/38/20150208ipTIME_A2004NS_Wireless_router.jpg/960px-20150208ipTIME_A2004NS_Wireless_router.jpg\nModelo comercial: TP-Link Archer AXE75\nFuente del modelo: https://www.tp-link.com/sg/support/faq/3182/','',NULL,NULL,80.00000000,96.80000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,12,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(77,'DEMO-26-002',1,NULL,'2026-11-30 15:02:15','2026-12-12 20:01:44',0,'TP-Link Archer BE550','Router Wi-Fi 7 tribanda para una red doméstica o de oficina con dispositivos multigigabit. Incorpora puertos de 2,5 Gb/s para conexiones cableadas compatibles.\n\nProducto del catálogo de demostración. La imagen es orientativa.',NULL,'Marca: TP-Link\nEstado de los datos: DEMO\nCategoría: Redes y Conectividad / Routers Wi-Fi 6E y Wi-Fi 7\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: 최광모\nLicencia: CC BY-SA 4.0 https://creativecommons.org/licenses/by-sa/4.0\nFuente: https://commons.wikimedia.org/wiki/File:20150208ipTIME_A2004NS_Wireless_router.jpg\nImagen original: https://thumb.wikimedia.org/wikipedia/commons/thumb/3/38/20150208ipTIME_A2004NS_Wireless_router.jpg/960px-20150208ipTIME_A2004NS_Wireless_router.jpg\nModelo comercial: TP-Link Archer BE550\nFuente del modelo: https://www.tp-link.com/sg/support/faq/3182/','',NULL,NULL,120.00000000,145.20000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,18,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(78,'DEMO-26-003',1,NULL,'2026-11-30 15:02:15','2026-12-12 20:01:44',0,'TP-Link Archer BE800','Router Wi-Fi 7 tribanda para redes con enlaces de alta velocidad. Sus puertos multigigabit permiten conectar un NAS, un equipo de escritorio o el acceso de Internet que admitan esas velocidades.\n\nProducto del catálogo de demostración. La imagen es orientativa.',NULL,'Marca: TP-Link\nEstado de los datos: DEMO\nCategoría: Redes y Conectividad / Routers Wi-Fi 6E y Wi-Fi 7\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: 최광모\nLicencia: CC BY-SA 4.0 https://creativecommons.org/licenses/by-sa/4.0\nFuente: https://commons.wikimedia.org/wiki/File:20150208ipTIME_A2004NS_Wireless_router.jpg\nImagen original: https://thumb.wikimedia.org/wikipedia/commons/thumb/3/38/20150208ipTIME_A2004NS_Wireless_router.jpg/960px-20150208ipTIME_A2004NS_Wireless_router.jpg\nModelo comercial: TP-Link Archer BE800\nFuente del modelo: https://www.tp-link.com/sg/support/faq/3182/','',NULL,NULL,176.00000000,212.96000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,24,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(79,'DEMO-27-001',1,NULL,'2026-11-30 15:02:15','2026-12-12 20:01:44',0,'TP-Link TL-SG108E','Switch Gigabit para ampliar la cantidad de conexiones cableadas. Sus funciones de administración permiten segmentar dispositivos con VLAN y priorizar tráfico con QoS.\n\nProducto del catálogo de demostración. La imagen es orientativa.',NULL,'Marca: TP-Link\nEstado de los datos: DEMO\nCategoría: Redes y Conectividad / Switches Gestionables Gigabit / 2.5G\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: Creative Tools from Halmstad, Sweden\nLicencia: CC BY 2.0 https://creativecommons.org/licenses/by/2.0\nFuente: https://commons.wikimedia.org/wiki/File:CreativeTools.se_-_PackshotCreator_-_CreativeTools.se_-_PackshotCreator_-_D-Link_DES-1024D_network_switch_(4353175969).jpg\nImagen original: https://thumb.wikimedia.org/wikipedia/commons/thumb/d/dc/CreativeTools.se_-_PackshotCreator_-_CreativeTools.se_-_PackshotCreator_-_D-Link_DES-1024D_network_switch_%284353175969%29.jpg/960px-CreativeTools.se_-_PackshotCreator_-_CreativeTools.se_-_PackshotCreator_-_D-Link_DES-1024D_network_switch_%284353175969%29.jpg\nModelo comercial: TP-Link TL-SG108E\nFuente del modelo: https://static.tp-link.com/upload/psti/Statements%20of%20PSTI%20Compliance_TP_Link%28TL-SG2008P%29.pdf','',NULL,NULL,50.00000000,60.50000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,12,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(80,'DEMO-27-002',1,NULL,'2026-11-30 15:02:15','2026-12-12 20:01:44',0,'TP-Link TL-SG108PE','Switch Gigabit para conectar y alimentar por el mismo cable puntos de acceso, teléfonos o cámaras PoE compatibles. Verifica el presupuesto de potencia para la revisión exacta.\n\nProducto del catálogo de demostración. La imagen es orientativa.',NULL,'Marca: TP-Link\nEstado de los datos: DEMO\nCategoría: Redes y Conectividad / Switches Gestionables Gigabit / 2.5G\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: Creative Tools from Halmstad, Sweden\nLicencia: CC BY 2.0 https://creativecommons.org/licenses/by/2.0\nFuente: https://commons.wikimedia.org/wiki/File:CreativeTools.se_-_PackshotCreator_-_CreativeTools.se_-_PackshotCreator_-_D-Link_DES-1024D_network_switch_(4353175969).jpg\nImagen original: https://thumb.wikimedia.org/wikipedia/commons/thumb/d/dc/CreativeTools.se_-_PackshotCreator_-_CreativeTools.se_-_PackshotCreator_-_D-Link_DES-1024D_network_switch_%284353175969%29.jpg/960px-CreativeTools.se_-_PackshotCreator_-_CreativeTools.se_-_PackshotCreator_-_D-Link_DES-1024D_network_switch_%284353175969%29.jpg\nModelo comercial: TP-Link TL-SG108PE\nFuente del modelo: https://static.tp-link.com/upload/psti/Statements%20of%20PSTI%20Compliance_TP_Link%28TL-SG2008P%29.pdf','',NULL,NULL,75.00000000,90.75000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,18,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(81,'DEMO-27-003',1,NULL,'2026-11-30 15:02:15','2026-12-12 20:01:44',0,'TP-Link TL-SG2008P','Switch gestionable para redes pequeñas con puntos de acceso u otros equipos PoE. Puede integrarse en Omada para administrar los dispositivos de red desde un controlador compatible.\n\nProducto del catálogo de demostración. La imagen es orientativa.',NULL,'Marca: TP-Link\nEstado de los datos: DEMO\nCategoría: Redes y Conectividad / Switches Gestionables Gigabit / 2.5G\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: Creative Tools from Halmstad, Sweden\nLicencia: CC BY 2.0 https://creativecommons.org/licenses/by/2.0\nFuente: https://commons.wikimedia.org/wiki/File:CreativeTools.se_-_PackshotCreator_-_CreativeTools.se_-_PackshotCreator_-_D-Link_DES-1024D_network_switch_(4353175969).jpg\nImagen original: https://thumb.wikimedia.org/wikipedia/commons/thumb/d/dc/CreativeTools.se_-_PackshotCreator_-_CreativeTools.se_-_PackshotCreator_-_D-Link_DES-1024D_network_switch_%284353175969%29.jpg/960px-CreativeTools.se_-_PackshotCreator_-_CreativeTools.se_-_PackshotCreator_-_D-Link_DES-1024D_network_switch_%284353175969%29.jpg\nModelo comercial: TP-Link TL-SG2008P\nFuente del modelo: https://static.tp-link.com/upload/psti/Statements%20of%20PSTI%20Compliance_TP_Link%28TL-SG2008P%29.pdf','',NULL,NULL,110.00000000,133.10000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,24,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(82,'DEMO-28-001',1,NULL,'2026-11-30 15:02:15','2026-12-12 20:01:44',0,'TP-Link Deco X20','Sistema Wi-Fi 6 Mesh para repartir la conexión entre varias habitaciones. Cada unidad Deco forma parte de una misma red. Confirma la cantidad de unidades de la presentación.\n\nProducto del catálogo de demostración. La imagen es orientativa.',NULL,'Marca: TP-Link\nEstado de los datos: DEMO\nCategoría: Redes y Conectividad / Sistemas Mesh para Oficina\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: Haydn Blackey from Cardiff, Wales\nLicencia: CC BY-SA 2.0 https://creativecommons.org/licenses/by-sa/2.0\nFuente: https://commons.wikimedia.org/wiki/File:Mesh_WiFi_System_Router_(50551414866).jpg\nImagen original: https://thumb.wikimedia.org/wikipedia/commons/thumb/c/cf/Mesh_WiFi_System_Router_%2850551414866%29.jpg/960px-Mesh_WiFi_System_Router_%2850551414866%29.jpg\nModelo comercial: TP-Link Deco X20\nFuente del modelo: https://static.tp-link.com/upload/manual/2024/202406/20240627/1910013097_Deco%20XE75%201.0_User%20Guide.pdf','',NULL,NULL,100.00000000,121.00000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,12,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(83,'DEMO-28-002',1,NULL,'2026-11-30 15:02:15','2026-12-12 20:01:44',0,'TP-Link Deco X50','Sistema Wi-Fi 6 Mesh para ampliar la cobertura con varios nodos y conectarlos por cable cuando sea posible. El número de unidades necesario depende de la distribución y construcción del espacio.\n\nProducto del catálogo de demostración. La imagen es orientativa.',NULL,'Marca: TP-Link\nEstado de los datos: DEMO\nCategoría: Redes y Conectividad / Sistemas Mesh para Oficina\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: Haydn Blackey from Cardiff, Wales\nLicencia: CC BY-SA 2.0 https://creativecommons.org/licenses/by-sa/2.0\nFuente: https://commons.wikimedia.org/wiki/File:Mesh_WiFi_System_Router_(50551414866).jpg\nImagen original: https://thumb.wikimedia.org/wikipedia/commons/thumb/c/cf/Mesh_WiFi_System_Router_%2850551414866%29.jpg/960px-Mesh_WiFi_System_Router_%2850551414866%29.jpg\nModelo comercial: TP-Link Deco X50\nFuente del modelo: https://static.tp-link.com/upload/manual/2024/202406/20240627/1910013097_Deco%20XE75%201.0_User%20Guide.pdf','',NULL,NULL,150.00000000,181.50000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,18,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(84,'DEMO-28-003',1,NULL,'2026-11-30 15:02:15','2026-12-12 20:01:44',0,'TP-Link Deco XE75','Sistema Wi-Fi 6E Mesh tribanda con banda de 6 GHz. Puede utilizar esa banda para el enlace entre nodos o para dispositivos compatibles, según la configuración.\n\nProducto del catálogo de demostración. La imagen es orientativa.',NULL,'Marca: TP-Link\nEstado de los datos: DEMO\nCategoría: Redes y Conectividad / Sistemas Mesh para Oficina\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: Haydn Blackey from Cardiff, Wales\nLicencia: CC BY-SA 2.0 https://creativecommons.org/licenses/by-sa/2.0\nFuente: https://commons.wikimedia.org/wiki/File:Mesh_WiFi_System_Router_(50551414866).jpg\nImagen original: https://thumb.wikimedia.org/wikipedia/commons/thumb/c/cf/Mesh_WiFi_System_Router_%2850551414866%29.jpg/960px-Mesh_WiFi_System_Router_%2850551414866%29.jpg\nModelo comercial: TP-Link Deco XE75\nFuente del modelo: https://static.tp-link.com/upload/manual/2024/202406/20240627/1910013097_Deco%20XE75%201.0_User%20Guide.pdf','',NULL,NULL,220.00000000,266.20000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,24,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(85,'DEMO-29-001',1,NULL,'2026-11-30 15:02:15','2026-12-12 20:01:44',0,'Synology DiskStation DS223j','NAS de dos bahías para centralizar documentos, fotos y copias de seguridad en casa o en una oficina pequeña. Se administra desde DiskStation Manager y requiere instalar unidades compatibles.\n\nProducto del catálogo de demostración. La imagen es orientativa.',NULL,'Marca: Synology\nEstado de los datos: DEMO\nCategoría: Redes y Conectividad / Servidores NAS Synology / QNAP\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: DYVER\nLicencia: CC BY-SA 4.0 https://creativecommons.org/licenses/by-sa/4.0\nFuente: https://commons.wikimedia.org/wiki/File:Synology_Disk_Station_DS223J_-_NAS-Server.jpg\nImagen original: https://thumb.wikimedia.org/wikipedia/commons/thumb/f/fb/Synology_Disk_Station_DS223J_-_NAS-Server.jpg/960px-Synology_Disk_Station_DS223J_-_NAS-Server.jpg\nModelo comercial: Synology DiskStation DS223j\nFuente del modelo: https://www.synology.com/en-global/products/status?status=all&amp;tab=software','',NULL,NULL,200.00000000,242.00000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,12,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(86,'DEMO-29-002',1,NULL,'2026-11-30 15:02:15','2026-12-12 20:01:44',0,'Synology DiskStation DS224+','NAS de dos bahías para compartir archivos y automatizar copias en una red local. Su plataforma Intel y sus dos conexiones de red están orientadas a un uso doméstico o de oficina más exigente.\n\nProducto del catálogo de demostración. La imagen es orientativa.',NULL,'Marca: Synology\nEstado de los datos: DEMO\nCategoría: Redes y Conectividad / Servidores NAS Synology / QNAP\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: DYVER\nLicencia: CC BY-SA 4.0 https://creativecommons.org/licenses/by-sa/4.0\nFuente: https://commons.wikimedia.org/wiki/File:Synology_Disk_Station_DS223J_-_NAS-Server.jpg\nImagen original: https://thumb.wikimedia.org/wikipedia/commons/thumb/f/fb/Synology_Disk_Station_DS223J_-_NAS-Server.jpg/960px-Synology_Disk_Station_DS223J_-_NAS-Server.jpg\nModelo comercial: Synology DiskStation DS224+\nFuente del modelo: https://www.synology.com/en-global/products/status?status=all&amp;tab=software','',NULL,NULL,300.00000000,363.00000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,18,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(87,'DEMO-29-003',1,NULL,'2026-11-30 15:02:15','2026-12-12 20:01:44',0,'Synology DiskStation DS423+','NAS de cuatro bahías para organizar almacenamiento compartido y copias de varios equipos. Las bahías adicionales permiten elegir una configuración de discos acorde a los requisitos de capacidad y redundancia.\n\nProducto del catálogo de demostración. La imagen es orientativa.',NULL,'Marca: Synology\nEstado de los datos: DEMO\nCategoría: Redes y Conectividad / Servidores NAS Synology / QNAP\nFoto: Foto representativa de la categoría; producto ficticio de demostración.\nAutoría: DYVER\nLicencia: CC BY-SA 4.0 https://creativecommons.org/licenses/by-sa/4.0\nFuente: https://commons.wikimedia.org/wiki/File:Synology_Disk_Station_DS223J_-_NAS-Server.jpg\nImagen original: https://thumb.wikimedia.org/wikipedia/commons/thumb/f/fb/Synology_Disk_Station_DS223J_-_NAS-Server.jpg/960px-Synology_Disk_Station_DS223J_-_NAS-Server.jpg\nModelo comercial: Synology DiskStation DS423+\nFuente del modelo: https://www.synology.com/en-global/products/status?status=all&amp;tab=software','',NULL,NULL,440.00000000,532.40000000,0.00000000,0.00000000,'HT',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'0',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,NULL,0,1,24,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(88,'GAM-BAJO-01',1,NULL,'2026-12-12 18:19:04','2026-12-12 19:38:55',0,'BitUno Gamer Esencial Negro','El BitUno Gamer Esencial Negro combina un Core i5 con una RTX 3060 de 12 GB en un chasis micro‑ATX. El SSD NVMe de 1 TB deja espacio para instalar el sistema, aplicaciones y varios juegos en la misma unidad.',NULL,NULL,'',NULL,NULL,536.36000000,649.00000000,0.00000000,0.00000000,'TTC',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,45,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(89,'GAM-BAJO-02',1,NULL,'2026-12-12 18:19:04','2026-12-12 19:38:56',0,'BitUno Gamer Esencial Blanco','El BitUno Gamer Esencial Blanco está pensado para jugar en Full HD en un escritorio con espacio limitado. Su configuración combina el Ryzen 5 5600 con una Radeon RX 7600, 16 GB de RAM y un SSD NVMe de 1 TB.',NULL,NULL,'',NULL,NULL,619.01000000,749.00000000,0.00000000,0.00000000,'TTC',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,34,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(90,'GAM-MEDIO-01',1,NULL,'2026-12-12 18:19:05','2026-12-12 19:38:56',0,'BitUno Gamer Rendimiento Negro','El BitUno Gamer Rendimiento Negro combina un Core i5-14400F y una RTX 5060 en una semitorre ATX. Los 32 GB DDR5 permiten combinar el juego con aplicaciones en segundo plano, y el SSD de 1 TB concentra el almacenamiento en una unidad rápida.',NULL,NULL,'',NULL,NULL,825.62000000,999.00000000,0.00000000,0.00000000,'TTC',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,41,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(91,'GAM-MEDIO-02',1,NULL,'2026-12-12 18:19:05','2026-12-12 19:38:56',0,'BitUno Gamer Rendimiento Blanco','El BitUno Gamer Rendimiento Blanco combina un Ryzen 5 7600 y una GeForce RTX 5060 Ti de 16 GB. El SSD NVMe de 2 TB ofrece espacio para guardar juegos y proyectos, y los 32 GB DDR5 dan margen para alternar entre el juego y otras aplicaciones.',NULL,NULL,'',NULL,NULL,1032.23000000,1249.00000000,0.00000000,0.00000000,'TTC',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,22,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(92,'GAM-ALTO-01',1,NULL,'2026-12-12 18:19:05','2026-12-12 19:38:56',0,'BitUno Gamer Élite Negro','El BitUno Gamer Élite Negro une un Ryzen 7 9800X3D con una RTX 5070 Ti de 16 GB. Está orientado a jugadores que quieren una torre ATX para un monitor de alta resolución y espacio para una biblioteca de juegos en el SSD de 2 TB.',NULL,NULL,'',NULL,NULL,1569.42000000,1899.00000000,0.00000000,0.00000000,'TTC',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,17,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(93,'GAM-ALTO-02',1,NULL,'2026-12-12 18:19:05','2026-12-12 19:38:56',0,'BitUno Gamer Élite Blanco','El BitUno Gamer Élite Blanco combina una RTX 5080 de 16 GB con el Ryzen 7 9800X3D. Sus 64 GB de RAM aportan margen para alternar juegos y proyectos exigentes, y el chasis ATX incorpora refrigeración líquida.',NULL,NULL,'',NULL,NULL,2065.29000000,2499.00000000,0.00000000,0.00000000,'TTC',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,35,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(94,'GPU-MSI-3060-V2X',1,NULL,'2026-12-12 18:19:05','2026-12-12 20:01:44',0,'MSI GeForce RTX 3060 Ventus 2X 12G OC','Gráfica MSI con doble ventilador para juegos en Full HD y aplicaciones aceleradas por GPU. Cuenta con 12 GB de memoria de video y se instala en una ranura PCIe de sobremesa.\n\nPrecio de demostración.',NULL,NULL,'',NULL,NULL,205.79000000,249.00000000,0.00000000,0.00000000,'TTC',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,30,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(95,'GPU-MSI-4060-V2X',1,NULL,'2026-12-12 18:19:05','2026-12-12 20:01:44',0,'MSI GeForce RTX 4060 Ventus 2X Black 8G OC','Gráfica MSI Ada Lovelace de doble ventilador orientada a Full HD. Permite usar DLSS 3 en juegos compatibles. Revisa el espacio de la caja y los conectores de la fuente.\n\nPrecio de demostración.',NULL,NULL,'',NULL,NULL,238.84000000,289.00000000,0.00000000,0.00000000,'TTC',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,23,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(96,'GPU-MSI-5060-V2X',1,NULL,'2026-12-12 18:19:05','2026-12-12 20:01:44',0,'MSI GeForce RTX 5060 8G Ventus 2X OC','Gráfica MSI Blackwell de 8 GB con refrigeración de doble ventilador. Está orientada a montajes de juego en Full HD con tecnologías RTX compatibles.\n\nPrecio de demostración.',NULL,NULL,'',NULL,NULL,263.64000000,319.00000000,0.00000000,0.00000000,'TTC',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,39,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(97,'CPU-INT-I5-12400F',1,NULL,'2026-12-12 18:19:05','2026-12-12 20:01:44',0,'Intel Core i5-12400F Box','Procesador Intel de 12.ª generación para montar un sobremesa LGA1700. Admite DDR4 o DDR5 según la placa elegida y necesita una tarjeta gráfica dedicada.\n\nPrecio de demostración.',NULL,NULL,'',NULL,NULL,98.35000000,119.00000000,0.00000000,0.00000000,'TTC',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,43,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(98,'CPU-INT-I5-14400F',1,NULL,'2026-12-12 18:19:05','2026-12-12 20:01:44',0,'Intel Core i5-14400F Box','Procesador Intel de 14.ª generación con núcleos de rendimiento y eficiencia para jugar y ejecutar tareas en segundo plano. Verifica la BIOS de la placa LGA1700 y conecta el monitor a una gráfica dedicada.\n\nPrecio de demostración.',NULL,NULL,'',NULL,NULL,131.40000000,159.00000000,0.00000000,0.00000000,'TTC',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,'',0,'',0,NULL,NULL,NULL,'','','','','','',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,33,0.00000000,NULL,NULL,NULL,NULL,NULL,'',NULL,NULL,NULL,0,NULL,NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(99,'CPU-AMD-R5-5600',1,NULL,'2026-12-12 20:07:56','2026-12-12 20:01:44',0,'AMD Ryzen 5 5600 Box','Procesador AM4 de seis núcleos para montar o actualizar un PC con DDR4. Esta presentación Box incluye un disipador Wraith Stealth y puede combinarse con una MSI B550M PRO-VDH WIFI con BIOS compatible.\n\nPrecio de demostración.',NULL,NULL,NULL,NULL,NULL,90.08000000,109.00000000,0.00000000,0.00000000,'TTC',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,NULL,0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,18,0.00000000,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,'CBPC261212',NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(100,'CPU-AMD-R5-7600',1,NULL,'2026-12-12 20:07:56','2026-12-12 20:01:44',0,'AMD Ryzen 5 7600 Box','Procesador de seis núcleos para una plataforma AM5 con DDR5. Su gráfica integrada permite obtener imagen en una placa compatible y la presentación Box incluye disipador.\n\nPrecio de demostración.',NULL,NULL,NULL,NULL,NULL,156.20000000,189.00000000,0.00000000,0.00000000,'TTC',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,NULL,0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,21,0.00000000,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,'CBPC261212',NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(101,'CPU-AMD-R5-9600X',1,NULL,'2026-12-12 20:07:56','2026-12-12 20:01:44',0,'AMD Ryzen 5 9600X Box','Procesador AM5 de seis núcleos para equipos con DDR5. En una placa B650, verifica la versión de BIOS para Ryzen 9000. Necesita un disipador AM5 adquirido por separado.\n\nPrecio de demostración.',NULL,NULL,NULL,NULL,NULL,197.52000000,239.00000000,0.00000000,0.00000000,'TTC',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,NULL,0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,14,0.00000000,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,'CBPC261212',NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(102,'MB-MSI-B550M-VDH-WIFI',1,NULL,'2026-12-12 20:07:56','2026-12-12 20:01:44',0,'MSI B550M PRO-VDH WIFI AM4 DDR4','Placa Micro-ATX para montar un sobremesa AM4 con DDR4 y Wi-Fi integrado. Si se usa un Ryzen 5 5600, verifica la BIOS y utiliza una tarjeta gráfica dedicada.\n\nPrecio de demostración.',NULL,NULL,NULL,NULL,NULL,90.08000000,109.00000000,0.00000000,0.00000000,'TTC',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,NULL,0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,18,0.00000000,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,'CBPC261212',NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(103,'MB-MSI-B650M-P',1,NULL,'2026-12-12 20:07:57','2026-12-12 20:01:44',0,'MSI PRO B650M-P AM5 DDR5','Placa Micro-ATX para montar un sobremesa AM5 compacto con DDR5 y almacenamiento NVMe. Verifica la versión de BIOS si se combina con un Ryzen 9000.\n\nPrecio de demostración.',NULL,NULL,NULL,NULL,NULL,106.61000000,129.00000000,0.00000000,0.00000000,'TTC',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,NULL,0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,35,0.00000000,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,'CBPC261212',NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(104,'MB-MSI-B760M-P-D4',1,NULL,'2026-12-12 20:07:57','2026-12-12 20:01:44',0,'MSI PRO B760M-P DDR4 LGA1700','Placa Micro-ATX para procesadores Intel LGA1700 con memoria DDR4. Comprueba la BIOS para Intel Core de 14.ª generación y usa gráfica dedicada con los modelos F.\n\nPrecio de demostración.',NULL,NULL,NULL,NULL,NULL,94.21000000,114.00000000,0.00000000,0.00000000,'TTC',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,NULL,0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,26,0.00000000,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,'CBPC261212',NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(105,'RAM-KF-D4-16-3200',1,NULL,'2026-12-12 20:07:57','2026-12-12 20:01:44',0,'Kingston FURY Beast 16 GB DDR4-3200 (2 x 8 GB)','Kit de dos módulos DIMM para un sobremesa con DDR4. Instala los módulos en las ranuras recomendadas por la placa y revisa el perfil de memoria para alcanzar la velocidad anunciada.\n\nPrecio de demostración.',NULL,NULL,NULL,NULL,NULL,40.50000000,49.00000000,0.00000000,0.00000000,'TTC',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,NULL,0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,44,0.00000000,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,'CBPC261212',NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(106,'RAM-KF-D5-32-5200',1,NULL,'2026-12-12 20:07:57','2026-12-12 20:01:44',0,'Kingston FURY Beast 32 GB DDR5-5200 (2 x 16 GB)','Kit DDR5 de dos módulos para juegos, trabajo y multitarea. La velocidad efectiva depende del procesador, la BIOS y el perfil compatible con el código exacto del kit.\n\nPrecio de demostración.',NULL,NULL,NULL,NULL,NULL,81.82000000,99.00000000,0.00000000,0.00000000,'TTC',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,NULL,0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,36,0.00000000,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,'CBPC261212',NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(107,'SSD-KIN-NV3-1TB',1,NULL,'2026-12-12 20:07:57','2026-12-12 20:01:44',0,'Kingston NV3 1 TB M.2 NVMe PCIe 4.0','SSD NVMe de 1 TB para el sistema, aplicaciones y juegos. Para aprovechar el rendimiento anunciado debe instalarse en una ranura M.2 compatible con PCIe 4.0 x4.\n\nPrecio de demostración.',NULL,NULL,NULL,NULL,NULL,57.02000000,69.00000000,0.00000000,0.00000000,'TTC',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,NULL,0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,55,0.00000000,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,'CBPC261212',NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(108,'PSU-COR-RM750E',1,NULL,'2026-12-12 20:07:58','2026-12-12 20:01:44',0,'Corsair RM750e 750 W 80 PLUS Gold','Fuente ATX modular de 750 W para equipos con gráfica dedicada. Usa los cables que correspondan a esta unidad y revisa los conectores disponibles para tu tarjeta gráfica.\n\nPrecio de demostración.',NULL,NULL,NULL,NULL,NULL,98.35000000,119.00000000,0.00000000,0.00000000,'TTC',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,NULL,0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,42,0.00000000,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,'CBPC261212',NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(109,'CASE-COR-4000D-BK',1,NULL,'2026-12-12 20:07:58','2026-12-12 20:01:44',0,'Corsair 4000D Airflow Negra','Semitorre negra con frontal ventilado para un montaje ATX o Micro-ATX. Comprueba la longitud de la gráfica si instalas un radiador frontal y la altura del disipador de aire.\n\nPrecio de demostración.',NULL,NULL,NULL,NULL,NULL,81.82000000,99.00000000,0.00000000,0.00000000,'TTC',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,NULL,0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,38,0.00000000,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,'CBPC261212',NULL,NULL,0,NULL,0,NULL,0,NULL,NULL),(110,'COOL-TR-AX120-RSE',1,NULL,'2026-12-12 20:07:58','2026-12-12 20:01:44',0,'Thermalright Assassin X 120 Refined SE','Disipador por aire de torre para refrigerar un procesador en una caja compatible. La altura de 148 mm permite comprobar la holgura antes del montaje. Utiliza el anclaje correspondiente al socket.\n\nPrecio de demostración.',NULL,NULL,NULL,NULL,NULL,20.66000000,25.00000000,0.00000000,0.00000000,'TTC',NULL,NULL,NULL,21.0000,0,0.0000,'0',0.0000,'0',1,1,1,1,0,0,NULL,0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,30,0.00000000,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,'CBPC261212',NULL,NULL,0,NULL,0,NULL,0,NULL,NULL);
/*!40000 ALTER TABLE `llx_product` ENABLE KEYS */;
UNLOCK TABLES;

LOCK TABLES `llx_product_extrafields` WRITE;
/*!40000 ALTER TABLE `llx_product_extrafields` DISABLE KEYS */;
INSERT INTO `llx_product_extrafields` VALUES (1,'2026-12-12 19:42:27',1,NULL,1001.88000000,'Portátil gaming de 15,6 pulgadas con plataforma AMD Ryzen.','[Pantalla y formato]\n* Pantalla: 15,6 pulgadas\nPaneles de la edición 2023: Full HD a 144 Hz o QHD a 165 Hz, según variante\n\n[Rendimiento]\nProcesador: AMD Ryzen, según generación y variante\nGráfica: NVIDIA GeForce para portátiles, según variante\nMemoria RAM y almacenamiento: Opciones DDR5 y SSD PCIe en la edición 2023\n\n[Conectividad]\nEdición 2023: HDMI, USB-A, USB-C y Ethernet RJ-45\n\n[Batería y movilidad]\nBatería y peso de referencia: 90 Wh y 2,2 kg en la edición 2023\nCargador: Potencia y accesorios según variante','Referencia de demostración. Las especificaciones corresponden a la familia. Confirma la variante, el equipamiento y el sistema operativo con la tienda. La imagen es orientativa.','https://press.asus.com/news/press-releases/3329/',NULL),(2,'2026-12-12 19:42:27',2,NULL,1437.48000000,'Portátil gaming de 15,6 pulgadas con plataforma Intel Core.','[Pantalla y formato]\n* Pantalla: 15,6 pulgadas\nPanel y frecuencia: Dependen de la edición\n\n[Rendimiento]\nProcesador: Intel Core, según generación y variante\nGráfica: NVIDIA GeForce para portátiles, según variante\nAlmacenamiento: Opciones SSD PCIe según edición\n\n[Conectividad]\nEdición 2023: HDMI, USB-A, USB-C y Ethernet RJ-45\n\n[Batería y movilidad]\nBatería y peso de referencia: 90 Wh y 2,2 kg en la edición 2023\nCargador: Potencia y accesorios según variante','Referencia de demostración. Las especificaciones corresponden a la familia. Confirma la variante, el equipamiento y el sistema operativo con la tienda. La imagen es orientativa.','https://press.asus.com/news/press-releases/3329/',NULL),(3,'2026-12-12 19:42:27',4,NULL,707.85000000,'Ultraportátil con pantalla OLED de 14 pulgadas para productividad y movilidad.','[Pantalla y formato]\n* Pantalla: OLED de 14 pulgadas\nRelación de aspecto: 16:10\nOpción de panel: OLED 2,8K a 90 Hz, según variante\n\n[Rendimiento]\nProcesador: Intel Core, según variante\nMemoria RAM: LPDDR5 integrada, según variante\nAlmacenamiento: SSD M.2 NVMe, capacidad según variante\n\n[Conectividad]\nPuertos de la familia: USB-A, Thunderbolt 4 por USB-C, HDMI y lector microSD\n\n[Batería y movilidad]\nBatería y peso de referencia: 75 Wh y 1,39 kg en las variantes documentadas\nCargador compatible: USB-C de 65 W, inclusión según región y variante','Referencia de demostración. Las especificaciones corresponden a la familia. Confirma la variante, el equipamiento y el sistema operativo con la tienda. La imagen es orientativa.','https://www.asus.com/uk/laptops/for-home/zenbook/zenbook-14-oled-ux3402/techspec/',NULL),(4,'2026-12-12 20:01:44',19,NULL,247.57000000,NULL,NULL,NULL,NULL,'Memoria de video: 8 GB GDDR6\nNúcleos CUDA: 3072\nArquitectura: NVIDIA Ada Lovelace\nTecnologías: DLSS 3 y trazado de rayos'),(5,'2026-12-12 20:01:44',37,NULL,39.69000000,NULL,NULL,NULL,NULL,'Capacidad: 500 GB\nFormato: M.2 2280\nInterfaz: PCIe 4.0 x4, NVMe\nLectura / escritura secuencial: Hasta 6900 / 5000 MB/s, según condiciones'),(6,'2026-12-12 20:01:44',49,NULL,143.99000000,NULL,NULL,NULL,NULL,'Pantalla: IPS de 23,8 pulgadas\nResolución: 1920 × 1080\nFrecuencia máxima: 165 Hz\nEntradas de video: HDMI y DisplayPort'),(7,'2026-12-12 20:01:44',61,NULL,38.72000000,NULL,NULL,NULL,NULL,'Formato: TKL sin teclado numérico\nConexión: USB por cable\nInterruptores: Mecánicos táctiles\nRetroiluminación: Blanca'),(8,'2026-12-12 20:01:44',76,NULL,91.96000000,NULL,NULL,NULL,NULL,'Wi-Fi: Wi-Fi 6E tribanda AXE5400\nBandas: 2,4, 5 y 6 GHz\nEthernet: Puertos WAN y LAN Gigabit\nFormato: Router independiente'),(9,'2026-12-12 19:42:27',3,NULL,NULL,'Portátil gaming con pantalla amplia de 17,3 pulgadas y plataforma AMD Ryzen.','[Pantalla y formato]\n* Pantalla: 17,3 pulgadas\nPaneles de la edición 2023: Full HD a 144 Hz o QHD a 240 Hz, según variante\n\n[Rendimiento]\nProcesador: AMD Ryzen, según generación y variante\nGráfica: NVIDIA GeForce para portátiles, según variante\nMemoria RAM y almacenamiento: Opciones DDR5 y SSD PCIe en la edición 2023\n\n[Conectividad]\nEdición 2023: HDMI, USB-A, USB-C y Ethernet RJ-45\n\n[Batería y movilidad]\nBatería y peso de referencia: 90 Wh y 2,6 kg en la edición 2023\nCargador: Potencia y accesorios según variante','Referencia de demostración. Las especificaciones corresponden a la familia. Confirma la variante, el equipamiento y el sistema operativo con la tienda. La imagen es orientativa.','https://press.asus.com/news/press-releases/3329/',NULL),(10,'2026-12-12 19:42:27',5,NULL,NULL,'Portátil de 15,6 pulgadas para estudio, videollamadas y tareas cotidianas.','[Pantalla y formato]\n* Pantalla: 15,6 pulgadas Full HD\nPanel: 60 Hz en las configuraciones documentadas\n\n[Rendimiento]\nProcesador: Intel Core, según variante\nMemoria RAM: DDR4, capacidad según variante\nAlmacenamiento: SSD M.2 NVMe, capacidad según variante\n\n[Conectividad]\nVideo: HDMI 1.4\nDatos y audio: USB-A, USB-C para datos y conector combinado de 3,5 mm\n\n[Batería y movilidad]\nBatería y peso de referencia: 42 Wh y 1,70 kg en las variantes documentadas\nCargador compatible: 45 W, conector e inclusión según variante','Referencia de demostración. Las especificaciones corresponden a la familia. Confirma la variante, el equipamiento y el sistema operativo con la tienda. La imagen es orientativa.','https://www.asus.com/laptops/for-home/vivobook/asus-vivobook-15-x1504/techspec/',NULL),(11,'2026-12-12 19:42:27',6,NULL,NULL,'Portátil profesional de 14 pulgadas para ofimática y trabajo híbrido.','[Pantalla y formato]\n* Pantalla: 14 pulgadas con acabado antirreflejo\nResolución: Depende de la variante\n\n[Rendimiento]\nProcesador: Intel Core, según revisión\nMemoria RAM: DDR4 con ranura SO-DIMM, capacidad según variante\nAlmacenamiento: SSD M.2 NVMe, capacidad según variante\n\n[Conectividad]\nPuertos de la familia: USB-C, USB-A y HDMI\n\n[Batería y movilidad]\nBatería de referencia: 42 Wh en la edición Intel de 13.ª generación\nPeso de referencia: Desde 1,46 kg en esa edición\nCargador compatible: USB-C de 65 W en esa edición','Referencia de demostración. Las especificaciones corresponden a la familia. Confirma la variante, el equipamiento y el sistema operativo con la tienda. La imagen es orientativa.','https://www.asus.com/laptops/for-work/expertbook/expertbook-b1-b1402-13th-gen-intel/techspec/',NULL),(12,'2026-12-12 19:38:55',7,NULL,NULL,'Estación Dell en torre para diseño, ingeniería y creación de contenido.','[Rendimiento]\nProcesador: Intel Core, según variante\nMemoria RAM: DDR5 con opciones ECC y no ECC según procesador y configuración\nGráfica: Opciones integradas o dedicadas según configuración\n\n[Formato y expansión]\n* Formato: Torre de estación de trabajo\nAlmacenamiento: Opciones SSD y unidades SATA según configuración\nAmpliación: Ranuras PCIe para tarjetas compatibles','Referencia de demostración. Las especificaciones corresponden a la familia. Confirma la variante, el equipamiento y el sistema operativo con la tienda. La imagen es orientativa.','https://www.dell.com/en-us/shop/desktop-computers/precision-3660-tower/spd/precision-3660-workstation',NULL),(13,'2026-12-12 19:38:55',8,NULL,NULL,'Estación de trabajo Dell para CAD, edición y producción gráfica.','[Rendimiento]\nProcesador: Opciones Intel Core de 14.ª generación\nMemoria RAM: DDR5, según variante\nGráfica: Opciones de gráfica profesional, según variante\n\n[Formato y expansión]\n* Formato: Torre de estación de trabajo\nAlmacenamiento: Opciones SSD M.2 y unidades SATA\nAmpliación: PCIe, según configuración','Referencia de demostración. Las especificaciones corresponden a la familia. Confirma la variante, el equipamiento y el sistema operativo con la tienda. La imagen es orientativa.','https://www.dell.com/support/kbdoc/en-mu/000223227/dell-precision-3680-tower-workstation-system-guide',NULL),(14,'2026-12-12 19:38:55',9,NULL,NULL,'Estación Dell de alto rendimiento ampliable para simulación y renderizado.','[Rendimiento]\nProcesador: Intel Xeon W, según configuración\nMemoria RAM: DDR5 RDIMM ECC, capacidad según configuración\nGráfica: Opciones de tarjetas profesionales según variante\n\n[Formato y expansión]\n* Formato: Torre de estación de trabajo\nAlmacenamiento: Opciones SSD NVMe, según configuración\nAmpliación: Ranuras PCIe para tarjetas compatibles','Referencia de demostración. Las especificaciones corresponden a la familia. Confirma la variante, el equipamiento y el sistema operativo con la tienda. La imagen es orientativa.','https://www.dell.com/en-us/shop/dell-desktop-computers/spd/precision7960tower',NULL),(15,'2026-12-12 19:38:55',10,NULL,NULL,'Mini PC compacto para señalización, terminales y ofimática básica.','[Formato y conectividad]\n* Formato: Mini PC\nGráfica: Intel UHD integrada\n\n[Rendimiento y ampliación]\nProcesador: Opciones Intel N100, N200 o Celeron N4500\nMemoria RAM: DDR4 SO-DIMM, hasta 16 GB según variante\nAlmacenamiento: Compatible con SSD M.2 NVMe','Referencia de demostración. Las especificaciones corresponden a la familia. Confirma la variante, el equipamiento y el sistema operativo con la tienda. La imagen es orientativa.','https://www.asus.com/displays-desktops/mini-pcs/expertcenter/asus-expertcenter-pn42/techspec/',NULL),(16,'2026-12-12 19:38:55',11,NULL,NULL,'Mini PC con plataforma Intel Core para escritorios y espacios reducidos.','[Formato y conectividad]\n* Formato: Mini PC\nConexión de red: Ethernet de 2,5 Gb/s en las configuraciones documentadas\n\n[Rendimiento y ampliación]\nProcesador: Intel Core, según variante\nMemoria RAM: DDR5 SO-DIMM, capacidad según generación\nAlmacenamiento: Ranura M.2 para SSD NVMe PCIe 4.0','Referencia de demostración. Las especificaciones corresponden a la familia. Confirma la variante, el equipamiento y el sistema operativo con la tienda. La imagen es orientativa.','https://www.asus.com/uk/displays-desktops/mini-pcs/pn-series/asus-expertcenter-pn64/techspec/',NULL),(17,'2026-12-12 19:38:55',12,NULL,NULL,'Mini PC con plataforma Intel Core Ultra para productividad en espacios reducidos.','[Formato y conectividad]\n* Formato: Mini PC\nVideo: Salidas para pantallas externas, según configuración\n\n[Rendimiento y ampliación]\nProcesador: Intel Core Ultra, según variante\nMemoria RAM: DDR5 SO-DIMM, capacidad según variante\nAlmacenamiento: Opciones SSD M.2 NVMe','Referencia de demostración. Las especificaciones corresponden a la familia. Confirma la variante, el equipamiento y el sistema operativo con la tienda. La imagen es orientativa.','https://www.asus.com/ca-en/displays-desktops/mini-pcs/pn-series/asus-expertcenter-pn65/techspec/',NULL),(18,'2026-12-12 19:38:55',13,NULL,NULL,'PC todo en uno con pantalla Full HD de 23,8 pulgadas para el hogar o la oficina.','[Pantalla y formato]\n* Pantalla: 23,8 pulgadas Full HD\nFormato: Todo en uno, con opciones táctiles o no táctiles\n\n[Rendimiento]\nProcesador: AMD Ryzen 3 7320U o Ryzen 5 7520U, según variante\nGráfica: AMD Radeon integrada\nMemoria RAM: LPDDR5 integrada, 8 o 16 GB según variante\nAlmacenamiento: Opciones SSD M.2 NVMe\n\n[Conectividad]\nVideo: Entrada y salida HDMI según ficha de la familia\nRed: Ethernet Gigabit y opciones Wi‑Fi según variante','Referencia de demostración. Las especificaciones corresponden a la familia. Confirma la variante, el equipamiento y el sistema operativo con la tienda. La imagen es orientativa.','https://www.asus.com/displays-desktops/all-in-one-pcs/asus-aio/asus-m3402wfa/techspec/',NULL),(19,'2026-12-12 19:38:55',14,NULL,NULL,'PC todo en uno con pantalla Full HD de 27 pulgadas para trabajar con varias ventanas.','[Pantalla y formato]\n* Pantalla: 27 pulgadas Full HD\nFormato: Todo en uno, con opciones táctiles o no táctiles\n\n[Rendimiento]\nProcesador: AMD Ryzen 3 7320U o Ryzen 5 7520U, según variante\nGráfica: AMD Radeon integrada\nMemoria RAM: LPDDR5, capacidad según variante\nAlmacenamiento: Opciones SSD M.2 PCIe\n\n[Conectividad]\nVideo: Entrada y salida HDMI según manual\nRed: Ethernet RJ-45 y opciones Wi‑Fi según variante','Referencia de demostración. Las especificaciones corresponden a la familia. Confirma la variante, el equipamiento y el sistema operativo con la tienda. La imagen es orientativa.','https://dlcdnets.asus.com/pub/ASUS/All-In-One/M3402WFA/041F_TR25262_M3402_M3702_F3402_F3702WF_V3_A.pdf?model=M3402WFA#page=68',NULL),(20,'2026-12-12 19:38:55',15,NULL,NULL,'PC profesional todo en uno con pantalla de 23,8 pulgadas.','[Pantalla y formato]\n* Pantalla: 23,8 pulgadas Full HD\nFormato: Todo en uno, con opciones de panel táctil\n\n[Rendimiento]\nProcesador: Intel Core, según variante\nMemoria RAM: DDR4, capacidad según variante\nAlmacenamiento: Opciones SSD, capacidad según variante\n\n[Conectividad]\nPuertos de la familia: USB-A, USB-C, salida HDMI y red RJ-45, según variante','Referencia de demostración. Las especificaciones corresponden a la familia. Confirma la variante, el equipamiento y el sistema operativo con la tienda. La imagen es orientativa.','https://www.asus.com/es/displays-desktops/all-in-one-pcs/expertcenter-aio/expertcenter-e5-aio-24-e5402/techspec/',NULL),(21,'2026-12-12 19:38:55',16,NULL,NULL,'Servidor en torre para pequeñas oficinas y aplicaciones empresariales básicas.','[Plataforma]\n* Formato: Servidor en torre\nProcesador: Un Intel Xeon E-2300 o Intel Pentium, según variante\nMemoria RAM: Cuatro ranuras DDR4 ECC UDIMM, hasta 128 GB de plataforma\n\n[Almacenamiento y gestión]\nBahías: Hasta cuatro unidades de 3,5 pulgadas cableadas, según configuración\nGestión: Dell iDRAC9, funciones según licencia','Referencia de demostración. Las especificaciones corresponden a la familia. Confirma la variante, el equipamiento y el sistema operativo con la tienda. La imagen es orientativa.','https://i.dell.com/sites/csdocuments/Product_Docs/en/dell-emc-poweredge-t150-spec-sheet.pdf#page=2',NULL),(22,'2026-12-12 19:38:55',17,NULL,NULL,'Servidor en torre para oficina con opciones de discos intercambiables.','[Plataforma]\n* Formato: Servidor en torre\nProcesador: Un Intel Xeon E-2300 o Intel Pentium, según variante\nMemoria RAM: Cuatro ranuras DDR4 ECC UDIMM, hasta 128 GB de plataforma\n\n[Almacenamiento y gestión]\nBahías: Hasta ocho unidades de 3,5 pulgadas de intercambio en caliente, según configuración\nGestión: Dell iDRAC9, funciones según licencia','Referencia de demostración. Las especificaciones corresponden a la familia. Confirma la variante, el equipamiento y el sistema operativo con la tienda. La imagen es orientativa.','https://i.dell.com/sites/csdocuments/Product_Docs/en/poweredge-t350-spec-sheet.pdf#page=2',NULL),(23,'2026-12-12 19:38:55',18,NULL,NULL,'Servidor en torre con plataforma de dos sockets y opciones de ampliación.','[Plataforma]\n* Formato: Servidor en torre de dos sockets\nProcesador: Hasta dos Intel Xeon Scalable de 3.ª generación\nMemoria RAM: DDR4, hasta 16 ranuras DIMM\n\n[Almacenamiento y gestión]\nBahías: Configuraciones con hasta 24 unidades de 2,5 pulgadas según chasis\nGestión: Dell iDRAC9, funciones según licencia','Referencia de demostración. Las especificaciones corresponden a la familia. Confirma la variante, el equipamiento y el sistema operativo con la tienda. La imagen es orientativa.','https://i.dell.com/sites/csdocuments/product_docs/en/dell-emc-poweredge-t550-spec-sheet.pdf#page=2',NULL),(24,'2026-12-12 19:38:55',88,NULL,NULL,'Torre negra compacta para jugar a 1080p y realizar tareas diarias.','[Rendimiento]\n* Procesador: Intel Core i5-12400F\n* Gráfica: NVIDIA GeForce RTX 3060 · 12 GB\n* Memoria RAM: 16 GB DDR4\n* Almacenamiento: SSD NVMe de 1 TB\n\n[Caja y alimentación]\nCaja: Torre micro-ATX negra\nPlaca base: Plataforma B760M DDR4\nFuente de alimentación: 550 W\n\n[Qué incluye]\nEquipo: PC de sobremesa montado\nSistema operativo: Sin sistema operativo ni licencia incluida\nPeriféricos: Se adquieren por separado','Precio de demostración. La imagen es un render del montaje. Los modelos exactos de la caja, la placa y la fuente, y el detalle de puertos están pendientes de confirmación.','',NULL),(25,'2026-12-12 19:38:56',89,NULL,NULL,'Torre blanca compacta con gráfica Radeon, orientada a juegos en 1080p.','[Rendimiento]\n* Procesador: AMD Ryzen 5 5600\n* Gráfica: AMD Radeon RX 7600 · 8 GB\n* Memoria RAM: 16 GB DDR4\n* Almacenamiento: SSD NVMe de 1 TB\n\n[Caja y alimentación]\nCaja: Torre micro-ATX blanca\nPlaca base: Plataforma B550M\nFuente de alimentación: 550 W\n\n[Qué incluye]\nEquipo: PC de sobremesa montado\nSistema operativo: Sin sistema operativo ni licencia incluida\nPeriféricos: Se adquieren por separado','Precio de demostración. La imagen es un render del montaje. Los modelos exactos de la caja, la placa y la fuente, y el detalle de puertos están pendientes de confirmación.','',NULL),(26,'2026-12-12 19:38:56',90,NULL,NULL,'Semitorre negra con gráfica RTX y 32 GB DDR5 para jugar a 1080p y hacer multitarea.','[Rendimiento]\n* Procesador: Intel Core i5-14400F\n* Gráfica: NVIDIA GeForce RTX 5060 · 8 GB\n* Memoria RAM: 32 GB DDR5\n* Almacenamiento: SSD NVMe de 1 TB\n\n[Caja y alimentación]\nCaja: Semitorre ATX negra\nPlaca base: Plataforma B760\nFuente de alimentación: 650 W\n\n[Qué incluye]\nEquipo: PC de sobremesa montado\nSistema operativo: Sin sistema operativo ni licencia incluida\nPeriféricos: Se adquieren por separado','Precio de demostración. La imagen es un render del montaje. Los modelos exactos de la caja, la placa y la fuente, y el detalle de puertos están pendientes de confirmación.','',NULL),(27,'2026-12-12 19:38:56',91,NULL,NULL,'Semitorre blanca orientada a juegos en 1440p, con gráfica de 16 GB y SSD de 2 TB.','[Rendimiento]\n* Procesador: AMD Ryzen 5 7600\n* Gráfica: NVIDIA GeForce RTX 5060 Ti · 16 GB\n* Memoria RAM: 32 GB DDR5\n* Almacenamiento: SSD NVMe de 2 TB\n\n[Caja y alimentación]\nCaja: Semitorre ATX blanca\nPlaca base: Plataforma B650\nFuente de alimentación: 650 W\n\n[Qué incluye]\nEquipo: PC de sobremesa montado\nSistema operativo: Sin sistema operativo ni licencia incluida\nPeriféricos: Se adquieren por separado','Precio de demostración. La imagen es un render del montaje. Los modelos exactos de la caja, la placa y la fuente, y el detalle de puertos están pendientes de confirmación.','',NULL),(28,'2026-12-12 19:38:56',92,NULL,NULL,'Torre panorámica negra para juegos en 1440p y 4K, con refrigeración líquida.','[Rendimiento]\n* Procesador: AMD Ryzen 7 9800X3D\n* Gráfica: NVIDIA GeForce RTX 5070 Ti · 16 GB\n* Memoria RAM: 32 GB DDR5\n* Almacenamiento: SSD NVMe de 2 TB\n\n[Caja y alimentación]\nCaja: Torre ATX panorámica negra\nPlaca base: Plataforma B850\nFuente de alimentación: 850 W\nRefrigeración: Líquida\n\n[Qué incluye]\nEquipo: PC de sobremesa montado\nSistema operativo: Sin sistema operativo ni licencia incluida\nPeriféricos: Se adquieren por separado','Precio de demostración. La imagen es un render del montaje. Los modelos exactos de la caja, la placa y la fuente, y el detalle de puertos están pendientes de confirmación.','',NULL),(29,'2026-12-12 19:38:56',93,NULL,NULL,'Torre panorámica blanca orientada a 4K, con RTX 5080 y 64 GB DDR5.','[Rendimiento]\n* Procesador: AMD Ryzen 7 9800X3D\n* Gráfica: NVIDIA GeForce RTX 5080 · 16 GB\n* Memoria RAM: 64 GB DDR5\n* Almacenamiento: SSD NVMe de 2 TB\n\n[Caja y alimentación]\nCaja: Torre ATX panorámica blanca\nPlaca base: Plataforma B850\nFuente de alimentación: 1000 W\nRefrigeración: Líquida\n\n[Qué incluye]\nEquipo: PC de sobremesa montado\nSistema operativo: Sin sistema operativo ni licencia incluida\nPeriféricos: Se adquieren por separado','Precio de demostración. La imagen es un render del montaje. Los modelos exactos de la caja, la placa y la fuente, y el detalle de puertos están pendientes de confirmación.','',NULL),(30,'2026-12-12 20:01:44',109,NULL,NULL,NULL,NULL,NULL,NULL,'Formato: Semitorre ATX\nPanel frontal: Perforado para flujo de aire\nLongitud máxima de gráfica: 360 mm, verificar con radiador instalado\nAltura máxima del disipador: 170 mm\nRefrigeración líquida: No incluida\nColor: Negro\nPlacas compatibles: Mini-ITX, Micro-ATX y ATX\nFuente compatible: ATX'),(31,'2026-12-12 20:01:44',110,NULL,NULL,NULL,NULL,NULL,NULL,'Tipo: Disipador de torre por aire\nVentilador: 120 mm\nAltura: 148 mm\nCompatibilidad del catálogo: AM4, AM5 y LGA1700 con su anclaje'),(32,'2026-12-12 20:01:44',99,NULL,NULL,NULL,NULL,NULL,NULL,'Socket: AM4\nArquitectura: Zen 3\nMemoria compatible: DDR4\nGráfica integrada: No, requiere tarjeta gráfica\nNúcleos e hilos: 6 / 12\nFrecuencia máxima: 4,4 GHz\nTDP nominal: 65 W\nDisipador incluido: AMD Wraith Stealth'),(33,'2026-12-12 20:01:44',100,NULL,NULL,NULL,NULL,NULL,NULL,'Socket: AM5\nArquitectura: Zen 4\nNúcleos e hilos: 6 / 12\nMemoria compatible: DDR5\nGráfica integrada: AMD Radeon\nDisipador incluido: AMD Wraith Stealth\nCombinación del catálogo: MSI PRO B650M-P y DDR5-5200'),(34,'2026-12-12 20:01:44',101,NULL,NULL,NULL,NULL,NULL,NULL,'Socket: AM5\nArquitectura: Zen 5\nNúcleos e hilos: 6 / 12\nMemoria compatible: DDR5\nGráfica integrada: AMD Radeon\nDisipador: No incluido\nDisipador compatible del catálogo: Thermalright Assassin X 120 Refined SE'),(35,'2026-12-12 20:01:44',97,NULL,NULL,NULL,NULL,NULL,NULL,'Socket: LGA1700\nNúcleos e hilos: 6 / 12\nFrecuencia turbo máxima: 4,40 GHz\nCaché Intel Smart Cache: 18 MB\nGráfica integrada: No\nCódigo del fabricante: BX8071512400F'),(36,'2026-12-12 20:01:44',98,NULL,NULL,NULL,NULL,NULL,NULL,'Socket: LGA1700\nNúcleos e hilos: 10 (6 P + 4 E) / 16\nFrecuencia turbo máxima: 4,70 GHz\nCaché Intel Smart Cache: 20 MB\nGráfica integrada: No\nCódigo del fabricante: BX8071514400F'),(37,'2026-12-12 20:01:44',20,NULL,NULL,NULL,NULL,NULL,NULL,'Memoria de video: 12 GB GDDR6X\nNúcleos CUDA: 7168\nArquitectura: NVIDIA Ada Lovelace\nTecnologías: DLSS 3 y trazado de rayos'),(38,'2026-12-12 20:01:44',21,NULL,NULL,NULL,NULL,NULL,NULL,'Memoria de video: 16 GB GDDR6X\nNúcleos CUDA: 10240\nArquitectura: NVIDIA Ada Lovelace\nTecnologías: DLSS 3 y trazado de rayos'),(39,'2026-12-12 20:01:44',22,NULL,NULL,NULL,NULL,NULL,NULL,'Socket: AM4\nArquitectura: Zen 3\nMemoria compatible: DDR4\nGráfica integrada: No, requiere tarjeta gráfica\nNúcleos e hilos: 6 / 12\nFrecuencia máxima: 4,4 GHz\nTDP nominal: 65 W'),(40,'2026-12-12 20:01:44',23,NULL,NULL,NULL,NULL,NULL,NULL,'Socket: AM4\nArquitectura: Zen 3\nMemoria compatible: DDR4\nGráfica integrada: No, requiere tarjeta gráfica\nNúcleos e hilos: 8 / 16\nFrecuencia máxima: 4,6 GHz\nTDP nominal: 65 W'),(41,'2026-12-12 20:01:44',24,NULL,NULL,NULL,NULL,NULL,NULL,'Socket: AM4\nArquitectura: Zen 3\nMemoria compatible: DDR4\nGráfica integrada: No, requiere tarjeta gráfica\nNúcleos e hilos: 12 / 24\nFrecuencia máxima: 4,8 GHz\nTDP nominal: 105 W'),(42,'2026-12-12 20:01:44',25,NULL,NULL,NULL,NULL,NULL,NULL,'Formato: ATX\nSocket y chipset: AMD AM5 / B650\nMemoria: DDR5 DIMM\nAlmacenamiento: Ranuras M.2 para SSD NVMe\nConectividad: Wi-Fi integrado y Ethernet'),(43,'2026-12-12 20:01:44',26,NULL,NULL,NULL,NULL,NULL,NULL,'Formato: Micro-ATX\nSocket y chipset: AMD AM5 / B650\nMemoria: DDR5 DIMM\nAlmacenamiento: Ranuras M.2 para SSD NVMe\nConectividad: Wi-Fi integrado y Ethernet'),(44,'2026-12-12 20:01:44',27,NULL,NULL,NULL,NULL,NULL,NULL,'Formato: ATX\nSocket y chipset: AMD AM5 / B650\nMemoria: DDR5 DIMM\nAlmacenamiento: Ranuras M.2 para SSD NVMe\nConectividad: Wi-Fi integrado y Ethernet'),(45,'2026-12-12 20:01:44',28,NULL,NULL,NULL,NULL,NULL,NULL,'Capacidad total: 16 GB\nTipo: DDR4\nFormato: DIMM de sobremesa\nDisipador: VENGEANCE LPX de perfil bajo\nFrecuencia y módulos: Según código de kit'),(46,'2026-12-12 20:01:44',29,NULL,NULL,NULL,NULL,NULL,NULL,'Capacidad total: 32 GB\nTipo: DDR4\nFormato: DIMM de sobremesa\nDisipador: VENGEANCE LPX de perfil bajo\nFrecuencia y módulos: Según código de kit'),(47,'2026-12-12 20:01:44',30,NULL,NULL,NULL,NULL,NULL,NULL,'Capacidad total: 64 GB\nTipo: DDR4\nFormato: DIMM de sobremesa\nDisipador: VENGEANCE LPX de perfil bajo\nFrecuencia y módulos: Según código de kit'),(48,'2026-12-12 20:01:44',31,NULL,NULL,NULL,NULL,NULL,NULL,'Potencia nominal: 650 W\nFormato: ATX\nCableado: Totalmente modular\nConectores de GPU y certificación: Consultar revisión'),(49,'2026-12-12 20:01:44',32,NULL,NULL,NULL,NULL,NULL,NULL,'Potencia nominal: 750 W\nFormato: ATX\nCableado: Totalmente modular\nConectores de GPU y certificación: Consultar revisión'),(50,'2026-12-12 20:01:44',33,NULL,NULL,NULL,NULL,NULL,NULL,'Potencia nominal: 850 W\nFormato: ATX\nCableado: Totalmente modular\nConectores de GPU y certificación: Consultar revisión'),(51,'2026-12-12 20:01:44',34,NULL,NULL,NULL,NULL,NULL,NULL,'Formato: Semitorre ATX\nPanel frontal: Perforado para flujo de aire\nLongitud máxima de gráfica: 360 mm, verificar con radiador instalado\nAltura máxima del disipador: 170 mm\nRefrigeración líquida: No incluida'),(52,'2026-12-12 20:01:44',35,NULL,NULL,NULL,NULL,NULL,NULL,'Formato: Semitorre ATX\nPanel frontal: Perforado\nLongitud máxima de gráfica: 420 mm, según montaje\nAltura máxima del disipador: 170 mm\nRefrigeración líquida: No incluida'),(53,'2026-12-12 20:01:44',36,NULL,NULL,NULL,NULL,NULL,NULL,'Formato: Torre completa\nPanel frontal: Perforado\nPlacas compatibles: Mini-ITX, Micro-ATX, ATX y E-ATX según dimensiones\nAltura máxima del disipador: 190 mm\nRefrigeración líquida: No incluida'),(54,'2026-12-12 20:01:44',38,NULL,NULL,NULL,NULL,NULL,NULL,'Capacidad: 1 TB\nFormato: M.2 2280\nInterfaz: PCIe 4.0 x4, NVMe\nLectura / escritura secuencial: Hasta 7450 / 6900 MB/s, según condiciones'),(55,'2026-12-12 20:01:44',39,NULL,NULL,NULL,NULL,NULL,NULL,'Capacidad: 2 TB\nFormato: M.2 2280\nInterfaz: PCIe 4.0 x4, NVMe\nLectura / escritura secuencial: Hasta 7450 / 6900 MB/s, según condiciones'),(56,'2026-12-12 20:01:44',40,NULL,NULL,NULL,NULL,NULL,NULL,'Capacidad: 500 GB\nFormato: 2,5 pulgadas\nInterfaz: SATA 6 Gb/s\nLectura / escritura secuencial: Hasta 560 / 530 MB/s, según condiciones'),(57,'2026-12-12 20:01:44',41,NULL,NULL,NULL,NULL,NULL,NULL,'Capacidad: 1 TB\nFormato: 2,5 pulgadas\nInterfaz: SATA 6 Gb/s\nLectura / escritura secuencial: Hasta 560 / 530 MB/s, según condiciones'),(58,'2026-12-12 20:01:44',42,NULL,NULL,NULL,NULL,NULL,NULL,'Capacidad: 2 TB\nFormato: 2,5 pulgadas\nInterfaz: SATA 6 Gb/s\nLectura / escritura secuencial: Hasta 560 / 530 MB/s, según condiciones'),(59,'2026-12-12 20:01:44',43,NULL,NULL,NULL,NULL,NULL,NULL,'Capacidad: 4 TB\nFormato: 3,5 pulgadas\nInterfaz: SATA 6 Gb/s\nGrabación: CMR\nUso previsto: NAS compatible'),(60,'2026-12-12 20:01:44',44,NULL,NULL,NULL,NULL,NULL,NULL,'Capacidad: 8 TB\nFormato: 3,5 pulgadas\nInterfaz: SATA 6 Gb/s\nGrabación: CMR\nUso previsto: NAS compatible'),(61,'2026-12-12 20:01:44',45,NULL,NULL,NULL,NULL,NULL,NULL,'Capacidad: 12 TB\nFormato: 3,5 pulgadas\nInterfaz: SATA 6 Gb/s\nGrabación: CMR\nUso previsto: NAS compatible'),(62,'2026-12-12 20:01:44',46,NULL,NULL,NULL,NULL,NULL,NULL,'Capacidad: 1 TB\nConector: USB-C\nInterfaz: USB 3.2 Gen 2, 10 Gb/s\nLectura / escritura secuencial: Hasta 1050 / 1000 MB/s'),(63,'2026-12-12 20:01:44',47,NULL,NULL,NULL,NULL,NULL,NULL,'Capacidad: 1 TB\nConector: USB-C\nInterfaz: USB 3.2 Gen 2, 10 Gb/s\nLectura / escritura secuencial: Hasta 1050 / 1000 MB/s\nProtección: IP65'),(64,'2026-12-12 20:01:44',48,NULL,NULL,NULL,NULL,NULL,NULL,'Capacidad: 2 TB\nConector: USB-C\nInterfaz: USB 3.2 Gen 2x2, 20 Gb/s\nLectura / escritura secuencial: Hasta 2000 / 1950 MB/s en 2 TB'),(65,'2026-12-12 20:01:44',50,NULL,NULL,NULL,NULL,NULL,NULL,'Pantalla: IPS de 27 pulgadas\nResolución: 2560 × 1440\nFrecuencia máxima: 170 Hz por DisplayPort en modo de sobreaceleración\nEntradas de video: HDMI y DisplayPort'),(66,'2026-12-12 20:01:44',51,NULL,NULL,NULL,NULL,NULL,NULL,'Pantalla: IPS de 24,5 pulgadas\nResolución: 1920 × 1080\nFrecuencia máxima: 280 Hz por DisplayPort en modo de sobreaceleración\nEntradas de video: HDMI y DisplayPort'),(67,'2026-12-12 20:01:44',52,NULL,NULL,NULL,NULL,NULL,NULL,'Pantalla: IPS de 27 pulgadas\nResolución: 3840 × 2160 (4K UHD)\nFrecuencia: 60 Hz\nEntradas de video: HDMI y DisplayPort\nHDR: HDR10'),(68,'2026-12-12 20:01:44',53,NULL,NULL,NULL,NULL,NULL,NULL,'Pantalla: IPS de 27 pulgadas\nResolución: 3840 × 2160 (4K UHD)\nFrecuencia: 60 Hz\nEntradas de video: HDMI, DisplayPort y USB-C\nHDR: VESA DisplayHDR 400'),(69,'2026-12-12 20:01:44',54,NULL,NULL,NULL,NULL,NULL,NULL,'Pantalla: IPS de 31,5 pulgadas\nResolución: 3840 × 2160 (4K UHD)\nFrecuencia: 60 Hz\nEntradas de video: HDMI y DisplayPort\nHDR: HDR10'),(70,'2026-12-12 20:01:44',55,NULL,NULL,NULL,NULL,NULL,NULL,'Pantalla: VA curva de 34 pulgadas\nResolución: 3440 × 1440\nRelación de aspecto: 21:9\nFrecuencia máxima: 160 Hz por DisplayPort\nEntradas de video: HDMI y DisplayPort'),(71,'2026-12-12 20:01:44',56,NULL,NULL,NULL,NULL,NULL,NULL,'Pantalla: Nano IPS curva de 34 pulgadas\nResolución: 3440 × 1440\nRelación de aspecto: 21:9\nFrecuencia: 144 Hz, hasta 160 Hz en modo de sobreaceleración\nEntradas de video: HDMI y DisplayPort'),(72,'2026-12-12 20:01:44',57,NULL,NULL,NULL,NULL,NULL,NULL,'Pantalla: VA curva de 34 pulgadas\nResolución: 3440 × 1440\nRelación de aspecto: 21:9\nFrecuencia máxima: 160 Hz por DisplayPort\nEntradas de video: HDMI y DisplayPort\nSincronización: AMD FreeSync Premium'),(73,'2026-12-12 20:01:44',58,NULL,NULL,NULL,NULL,NULL,NULL,'Montaje: Escritorio\nPantallas: 1\nPatrones VESA: 75 × 75 y 100 × 100 mm\nAjustes: Altura, giro e inclinación'),(74,'2026-12-12 20:01:44',59,NULL,NULL,NULL,NULL,NULL,NULL,'Montaje: Escritorio\nPantallas: 2 en paralelo\nPatrones VESA: 75 × 75 y 100 × 100 mm\nAjustes: Brazos articulados'),(75,'2026-12-12 20:01:44',60,NULL,NULL,NULL,NULL,NULL,NULL,'Montaje: Escritorio\nPantallas: 1\nTipo de soporte: Brazo HX de alta capacidad\nAjustes: Altura, giro e inclinación\nCompatibilidad: Verificar peso, profundidad y patrón VESA'),(76,'2026-12-12 20:01:44',62,NULL,NULL,NULL,NULL,NULL,NULL,'Formato: TKL de perfil bajo\nConexión: LIGHTSPEED, Bluetooth o USB por cable\nInterruptores: Mecánicos de perfil bajo, según variante\nRetroiluminación: LIGHTSYNC RGB'),(77,'2026-12-12 20:01:44',63,NULL,NULL,NULL,NULL,NULL,NULL,'Formato: TKL de perfil bajo\nConexión inalámbrica: LIGHTSPEED y Bluetooth\nInterruptores: Logitech GL, según variante\nRetroiluminación: LIGHTSYNC RGB'),(78,'2026-12-12 20:01:44',64,NULL,NULL,NULL,NULL,NULL,NULL,'Conexión: LIGHTSPEED por receptor USB\nSensor: HERO\nPeso anunciado: 80 g\nDiseño: Ambidiestro con botones laterales extraíbles'),(79,'2026-12-12 20:01:44',65,NULL,NULL,NULL,NULL,NULL,NULL,'Conexión: LIGHTSPEED por receptor USB\nSensor: HERO 25K\nPeso anunciado: Menos de 63 g\nCarga: Micro-USB'),(80,'2026-12-12 20:01:44',66,NULL,NULL,NULL,NULL,NULL,NULL,'Conexión: LIGHTSPEED por receptor USB\nSensor: HERO 2\nPeso anunciado: 60 g\nCarga: USB-C\nInterruptores: LIGHTFORCE'),(81,'2026-12-12 20:01:44',67,NULL,NULL,NULL,NULL,NULL,NULL,'Conexión: Cable de 3,5 mm y tarjeta USB\nTransductores: PRO-G de 50 mm\nMicrófono: De brazo desmontable\nFormato: Circumaural'),(82,'2026-12-12 20:01:44',68,NULL,NULL,NULL,NULL,NULL,NULL,'Conexión: LIGHTSPEED por receptor USB\nTransductores: PRO-G de 40 mm\nMicrófono: De brazo desmontable\nIluminación: LIGHTSYNC RGB'),(83,'2026-12-12 20:01:44',69,NULL,NULL,NULL,NULL,NULL,NULL,'Conexión: LIGHTSPEED y Bluetooth\nTransductores: 40 mm\nMicrófonos: Doble micrófono integrado con formación de haz\nPeso anunciado: 165 g'),(84,'2026-12-12 20:01:44',70,NULL,NULL,NULL,NULL,NULL,NULL,'Video máximo: 4K a 30 fps\nModo alternativo: Full HD a 60 fps\nConexión: USB\nEnfoque: Automático'),(85,'2026-12-12 20:01:44',71,NULL,NULL,NULL,NULL,NULL,NULL,'Video máximo: Full HD a 60 fps\nConexión: USB-C\nEnfoque: Automático\nOrientación: Horizontal o vertical'),(86,'2026-12-12 20:01:44',72,NULL,NULL,NULL,NULL,NULL,NULL,'Modos de video: 1080p a 30 fps o 720p a 60 fps\nConexión: USB-A\nEnfoque: Automático\nAudio: Dos micrófonos integrados'),(87,'2026-12-12 20:01:44',73,NULL,NULL,NULL,NULL,NULL,NULL,'Funciones: Impresión, copia y escaneo\nTecnología: Láser monocromo\nFormato de papel: A4\nImpresión a doble cara: Automática\nConectividad: Wi-Fi y USB'),(88,'2026-12-12 20:01:44',74,NULL,NULL,NULL,NULL,NULL,NULL,'Funciones: Impresión, copia y escaneo\nTecnología: Láser monocromo\nFormato de papel: A4\nImpresión a doble cara: Automática\nConectividad: Ethernet y USB\nAlimentador automático: Sí'),(89,'2026-12-12 20:01:44',75,NULL,NULL,NULL,NULL,NULL,NULL,'Funciones: Impresión, copia, escaneo y fax\nTecnología: Láser monocromo\nFormato de papel: A4\nImpresión a doble cara: Automática\nConectividad: Wi-Fi, Ethernet y USB\nAlimentador automático: Sí'),(90,'2026-12-12 20:01:44',77,NULL,NULL,NULL,NULL,NULL,NULL,'Wi-Fi: Wi-Fi 7 tribanda BE9300\nBandas: 2,4, 5 y 6 GHz\nEthernet: 1 WAN y 4 LAN de 2,5 Gb/s\nFormato: Router independiente'),(91,'2026-12-12 20:01:44',78,NULL,NULL,NULL,NULL,NULL,NULL,'Wi-Fi: Wi-Fi 7 tribanda BE19000\nBandas: 2,4, 5 y 6 GHz\nEthernet: 10 Gb/s y 2,5 Gb/s según puerto\nFormato: Router independiente'),(92,'2026-12-12 20:01:44',79,NULL,NULL,NULL,NULL,NULL,NULL,'Puertos: 8 RJ45 Gigabit\nGestión: Easy Smart\nFunciones: VLAN y QoS\nAlimentación PoE: No'),(93,'2026-12-12 20:01:44',80,NULL,NULL,NULL,NULL,NULL,NULL,'Puertos: 8 RJ45 Gigabit\nPuertos PoE: 4\nGestión: Easy Smart\nFunciones: VLAN y QoS'),(94,'2026-12-12 20:01:44',81,NULL,NULL,NULL,NULL,NULL,NULL,'Puertos: 8 RJ45 Gigabit\nPuertos PoE+: 4\nGestión: Omada SDN o local\nFunciones: VLAN y QoS'),(95,'2026-12-12 20:01:44',82,NULL,NULL,NULL,NULL,NULL,NULL,'Wi-Fi: Wi-Fi 6 AX1800\nBandas: 2,4 y 5 GHz\nRed: TP-Link Deco Mesh\nPresentación: Cantidad de unidades según paquete'),(96,'2026-12-12 20:01:44',83,NULL,NULL,NULL,NULL,NULL,NULL,'Wi-Fi: Wi-Fi 6 AX3000\nBandas: 2,4 y 5 GHz\nRed: TP-Link Deco Mesh\nPresentación: Cantidad de unidades según paquete'),(97,'2026-12-12 20:01:44',84,NULL,NULL,NULL,NULL,NULL,NULL,'Wi-Fi: Wi-Fi 6E AXE5400\nBandas: 2,4, 5 y 6 GHz\nRed: TP-Link Deco Mesh\nPresentación: Cantidad de unidades según paquete'),(98,'2026-12-12 20:01:44',85,NULL,NULL,NULL,NULL,NULL,NULL,'Bahías: 2 SATA\nMemoria RAM: 1 GB\nRed: 1 puerto Gigabit Ethernet\nSistema: Synology DSM\nDiscos incluidos: No'),(99,'2026-12-12 20:01:44',86,NULL,NULL,NULL,NULL,NULL,NULL,'Bahías: 2 SATA\nProcesador: Intel Celeron J4125\nMemoria RAM de fábrica: 2 GB\nRed: 2 puertos Gigabit Ethernet\nSistema: Synology DSM\nDiscos incluidos: No'),(100,'2026-12-12 20:01:44',87,NULL,NULL,NULL,NULL,NULL,NULL,'Bahías: 4 SATA\nProcesador: Intel Celeron J4125\nMemoria RAM de fábrica: 2 GB\nRed: 2 puertos Gigabit Ethernet\nSistema: Synology DSM\nDiscos incluidos: No'),(101,'2026-12-12 20:01:44',94,NULL,NULL,NULL,NULL,NULL,NULL,'Memoria de video: 12 GB GDDR6\nArquitectura: NVIDIA Ampere\nRefrigeración: Dos ventiladores\nModelo: VENTUS 2X 12G OC'),(102,'2026-12-12 20:01:44',95,NULL,NULL,NULL,NULL,NULL,NULL,'Memoria de video: 8 GB GDDR6\nArquitectura: NVIDIA Ada Lovelace\nRefrigeración: Dos ventiladores\nModelo: VENTUS 2X BLACK 8G OC'),(103,'2026-12-12 20:01:44',96,NULL,NULL,NULL,NULL,NULL,NULL,'Memoria de video: 8 GB GDDR7\nArquitectura: NVIDIA Blackwell\nRefrigeración: Dos ventiladores\nModelo: VENTUS 2X OC'),(104,'2026-12-12 20:01:44',102,NULL,NULL,NULL,NULL,NULL,NULL,'Formato: Micro-ATX\nSocket y chipset: AM4 / AMD B550\nMemoria: DDR4 DIMM\nAlmacenamiento: M.2 y SATA\nConectividad: Wi-Fi integrado'),(105,'2026-12-12 20:01:44',103,NULL,NULL,NULL,NULL,NULL,NULL,'Formato: Micro-ATX\nSocket y chipset: AM5 / AMD B650\nMemoria: DDR5 DIMM\nAlmacenamiento: M.2 y SATA'),(106,'2026-12-12 20:01:44',104,NULL,NULL,NULL,NULL,NULL,NULL,'Formato: Micro-ATX\nSocket y chipset: LGA1700 / Intel B760\nMemoria: DDR4 DIMM\nAlmacenamiento: M.2 y SATA'),(107,'2026-12-12 20:01:44',108,NULL,NULL,NULL,NULL,NULL,NULL,'Potencia nominal: 750 W\nFormato: ATX\nCableado: Totalmente modular\nEficiencia anunciada: 80 PLUS Gold\nConectores de GPU: Según revisión\nFormatos de caja: Compatible con la semitorre Corsair 4000D Airflow'),(108,'2026-12-12 20:01:44',105,NULL,NULL,NULL,NULL,NULL,NULL,'Capacidad: 16 GB (2 × 8 GB)\nTipo y formato: DDR4 DIMM de sobremesa\nVelocidad nominal: 3200 MT/s\nCompatibilidad: Placas DDR4\nInstalación: Ranuras A2 y B2 en las placas MSI B550M PRO-VDH WIFI y PRO B760M-P DDR4'),(109,'2026-12-12 20:01:44',106,NULL,NULL,NULL,NULL,NULL,NULL,'Capacidad: 32 GB (2 × 16 GB)\nTipo y formato: DDR5 DIMM de sobremesa\nVelocidad nominal: 5200 MT/s\nCompatibilidad: Placas DDR5\nInstalación: Ranuras A2 y B2 en MSI PRO B650M-P'),(110,'2026-12-12 20:01:44',107,NULL,NULL,NULL,NULL,NULL,NULL,'Capacidad: 1 TB\nFormato: M.2 2280\nInterfaz: PCIe 4.0 x4, NVMe\nLectura / escritura secuencial: Hasta 6000 / 4000 MB/s, según condiciones\nInstalación recomendada: Ranura M.2 principal de las placas MSI compatibles del catálogo');
/*!40000 ALTER TABLE `llx_product_extrafields` ENABLE KEYS */;
UNLOCK TABLES;

LOCK TABLES `llx_product_price` WRITE;
/*!40000 ALTER TABLE `llx_product_price` DISABLE KEYS */;
INSERT INTO `llx_product_price` VALUES (1,1,'2026-11-30 14:02:14',1,'2026-11-30 15:02:14',1,900.00000000,1089.00000000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(2,1,'2026-11-30 14:02:14',2,'2026-11-30 15:02:14',1,1350.00000000,1633.50000000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(3,1,'2026-11-30 14:02:14',3,'2026-11-30 15:02:14',1,1980.00000000,2395.80000000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(4,1,'2026-11-30 14:02:14',4,'2026-11-30 15:02:14',1,650.00000000,786.50000000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(5,1,'2026-11-30 14:02:14',5,'2026-11-30 15:02:14',1,975.00000000,1179.75000000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(6,1,'2026-11-30 14:02:14',6,'2026-11-30 15:02:14',1,1430.00000000,1730.30000000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(7,1,'2026-11-30 14:02:14',7,'2026-11-30 15:02:14',1,1000.00000000,1210.00000000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(8,1,'2026-11-30 14:02:14',8,'2026-11-30 15:02:14',1,1500.00000000,1815.00000000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(9,1,'2026-11-30 14:02:14',9,'2026-11-30 15:02:14',1,2200.00000000,2662.00000000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(10,1,'2026-11-30 14:02:14',10,'2026-11-30 15:02:14',1,250.00000000,302.50000000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(11,1,'2026-11-30 14:02:14',11,'2026-11-30 15:02:14',1,375.00000000,453.75000000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(12,1,'2026-11-30 14:02:14',12,'2026-11-30 15:02:14',1,550.00000000,665.50000000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(13,1,'2026-11-30 14:02:14',13,'2026-11-30 15:02:14',1,600.00000000,726.00000000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(14,1,'2026-11-30 14:02:14',14,'2026-11-30 15:02:14',1,900.00000000,1089.00000000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(15,1,'2026-11-30 14:02:14',15,'2026-11-30 15:02:14',1,1320.00000000,1597.20000000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(16,1,'2026-11-30 14:02:14',16,'2026-11-30 15:02:14',1,1400.00000000,1694.00000000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(17,1,'2026-11-30 14:02:14',17,'2026-11-30 15:02:14',1,2100.00000000,2541.00000000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(18,1,'2026-11-30 14:02:14',18,'2026-11-30 15:02:14',1,3080.00000000,3726.80000000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(19,1,'2026-11-30 14:02:14',19,'2026-11-30 15:02:14',1,220.00000000,266.20000000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(20,1,'2026-11-30 14:02:14',20,'2026-11-30 15:02:14',1,330.00000000,399.30000000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(21,1,'2026-11-30 14:02:14',21,'2026-11-30 15:02:14',1,484.00000000,585.64000000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(22,1,'2026-11-30 14:02:14',22,'2026-11-30 15:02:14',1,120.00000000,145.20000000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(23,1,'2026-11-30 14:02:14',23,'2026-11-30 15:02:14',1,180.00000000,217.80000000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(24,1,'2026-11-30 14:02:14',24,'2026-11-30 15:02:14',1,264.00000000,319.44000000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(25,1,'2026-11-30 14:02:14',25,'2026-11-30 15:02:14',1,90.00000000,108.90000000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(26,1,'2026-11-30 14:02:14',26,'2026-11-30 15:02:14',1,135.00000000,163.35000000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(27,1,'2026-11-30 14:02:14',27,'2026-11-30 15:02:14',1,198.00000000,239.58000000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(28,1,'2026-11-30 14:02:14',28,'2026-11-30 15:02:14',1,35.00000000,42.35000000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(29,1,'2026-11-30 14:02:14',29,'2026-11-30 15:02:14',1,52.50000000,63.52500000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(30,1,'2026-11-30 14:02:14',30,'2026-11-30 15:02:14',1,77.00000000,93.17000000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(31,1,'2026-11-30 14:02:14',31,'2026-11-30 15:02:14',1,65.00000000,78.65000000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(32,1,'2026-11-30 14:02:14',32,'2026-11-30 15:02:14',1,97.50000000,117.97500000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(33,1,'2026-11-30 14:02:14',33,'2026-11-30 15:02:14',1,143.00000000,173.03000000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(34,1,'2026-11-30 14:02:14',34,'2026-11-30 15:02:14',1,100.00000000,121.00000000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(35,1,'2026-11-30 14:02:14',35,'2026-11-30 15:02:14',1,150.00000000,181.50000000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(36,1,'2026-11-30 14:02:14',36,'2026-11-30 15:02:14',1,220.00000000,266.20000000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(37,1,'2026-11-30 14:02:14',37,'2026-11-30 15:02:14',1,40.00000000,48.40000000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(38,1,'2026-11-30 14:02:14',38,'2026-11-30 15:02:14',1,60.00000000,72.60000000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(39,1,'2026-11-30 14:02:14',39,'2026-11-30 15:02:14',1,88.00000000,106.48000000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(40,1,'2026-11-30 14:02:14',40,'2026-11-30 15:02:14',1,30.00000000,36.30000000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(41,1,'2026-11-30 14:02:14',41,'2026-11-30 15:02:14',1,45.00000000,54.45000000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(42,1,'2026-11-30 14:02:14',42,'2026-11-30 15:02:14',1,66.00000000,79.86000000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(43,1,'2026-11-30 14:02:14',43,'2026-11-30 15:02:14',1,85.00000000,102.85000000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(44,1,'2026-11-30 14:02:14',44,'2026-11-30 15:02:14',1,127.50000000,154.27500000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(45,1,'2026-11-30 14:02:14',45,'2026-11-30 15:02:14',1,187.00000000,226.27000000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(46,1,'2026-11-30 14:02:14',46,'2026-11-30 15:02:14',1,55.00000000,66.55000000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(47,1,'2026-11-30 14:02:14',47,'2026-11-30 15:02:14',1,82.50000000,99.82500000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(48,1,'2026-11-30 14:02:14',48,'2026-11-30 15:02:14',1,121.00000000,146.41000000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(49,1,'2026-11-30 14:02:14',49,'2026-11-30 15:02:14',1,140.00000000,169.40000000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(50,1,'2026-11-30 14:02:14',50,'2026-11-30 15:02:14',1,210.00000000,254.10000000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(51,1,'2026-11-30 14:02:14',51,'2026-11-30 15:02:14',1,308.00000000,372.68000000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(52,1,'2026-11-30 14:02:14',52,'2026-11-30 15:02:14',1,250.00000000,302.50000000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(53,1,'2026-11-30 14:02:14',53,'2026-11-30 15:02:14',1,375.00000000,453.75000000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(54,1,'2026-11-30 14:02:14',54,'2026-11-30 15:02:14',1,550.00000000,665.50000000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(55,1,'2026-11-30 14:02:14',55,'2026-11-30 15:02:14',1,280.00000000,338.80000000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(56,1,'2026-11-30 14:02:14',56,'2026-11-30 15:02:14',1,420.00000000,508.20000000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(57,1,'2026-11-30 14:02:14',57,'2026-11-30 15:02:14',1,616.00000000,745.36000000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(58,1,'2026-11-30 14:02:14',58,'2026-11-30 15:02:14',1,25.00000000,30.25000000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(59,1,'2026-11-30 14:02:14',59,'2026-11-30 15:02:14',1,37.50000000,45.37500000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(60,1,'2026-11-30 14:02:14',60,'2026-11-30 15:02:14',1,55.00000000,66.55000000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(61,1,'2026-11-30 14:02:14',61,'2026-11-30 15:02:14',1,40.00000000,48.40000000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(62,1,'2026-11-30 14:02:14',62,'2026-11-30 15:02:14',1,60.00000000,72.60000000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(63,1,'2026-11-30 14:02:14',63,'2026-11-30 15:02:14',1,88.00000000,106.48000000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(64,1,'2026-11-30 14:02:14',64,'2026-11-30 15:02:14',1,20.00000000,24.20000000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(65,1,'2026-11-30 14:02:14',65,'2026-11-30 15:02:14',1,30.00000000,36.30000000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(66,1,'2026-11-30 14:02:14',66,'2026-11-30 15:02:14',1,44.00000000,53.24000000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(67,1,'2026-11-30 14:02:14',67,'2026-11-30 15:02:14',1,45.00000000,54.45000000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(68,1,'2026-11-30 14:02:14',68,'2026-11-30 15:02:14',1,67.50000000,81.67500000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(69,1,'2026-11-30 14:02:14',69,'2026-11-30 15:02:14',1,99.00000000,119.79000000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(70,1,'2026-11-30 14:02:14',70,'2026-11-30 15:02:14',1,75.00000000,90.75000000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(71,1,'2026-11-30 14:02:14',71,'2026-11-30 15:02:14',1,112.50000000,136.12500000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(72,1,'2026-11-30 14:02:14',72,'2026-11-30 15:02:14',1,165.00000000,199.65000000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(73,1,'2026-11-30 14:02:14',73,'2026-11-30 15:02:14',1,130.00000000,157.30000000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(74,1,'2026-11-30 14:02:14',74,'2026-11-30 15:02:14',1,195.00000000,235.95000000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(75,1,'2026-11-30 14:02:14',75,'2026-11-30 15:02:14',1,286.00000000,346.06000000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(76,1,'2026-11-30 14:02:15',76,'2026-11-30 15:02:15',1,80.00000000,96.80000000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(77,1,'2026-11-30 14:02:15',77,'2026-11-30 15:02:15',1,120.00000000,145.20000000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(78,1,'2026-11-30 14:02:15',78,'2026-11-30 15:02:15',1,176.00000000,212.96000000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(79,1,'2026-11-30 14:02:15',79,'2026-11-30 15:02:15',1,50.00000000,60.50000000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(80,1,'2026-11-30 14:02:15',80,'2026-11-30 15:02:15',1,75.00000000,90.75000000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(81,1,'2026-11-30 14:02:15',81,'2026-11-30 15:02:15',1,110.00000000,133.10000000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(82,1,'2026-11-30 14:02:15',82,'2026-11-30 15:02:15',1,100.00000000,121.00000000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(83,1,'2026-11-30 14:02:15',83,'2026-11-30 15:02:15',1,150.00000000,181.50000000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(84,1,'2026-11-30 14:02:15',84,'2026-11-30 15:02:15',1,220.00000000,266.20000000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(85,1,'2026-11-30 14:02:15',85,'2026-11-30 15:02:15',1,200.00000000,242.00000000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(86,1,'2026-11-30 14:02:15',86,'2026-11-30 15:02:15',1,300.00000000,363.00000000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(87,1,'2026-11-30 14:02:15',87,'2026-11-30 15:02:15',1,440.00000000,532.40000000,0.00000000,0.00000000,'HT',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(88,1,'2026-12-12 18:19:04',88,'2026-12-12 18:19:04',1,536.36364000,649.00000000,0.00000000,0.00000000,'TTC',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(89,1,'2026-12-12 18:19:04',89,'2026-12-12 18:19:04',1,619.00826000,749.00000000,0.00000000,0.00000000,'TTC',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(90,1,'2026-12-12 18:19:05',90,'2026-12-12 18:19:05',1,825.61983000,999.00000000,0.00000000,0.00000000,'TTC',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(91,1,'2026-12-12 18:19:05',91,'2026-12-12 18:19:05',1,1032.23140000,1249.00000000,0.00000000,0.00000000,'TTC',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(92,1,'2026-12-12 18:19:05',92,'2026-12-12 18:19:05',1,1569.42149000,1899.00000000,0.00000000,0.00000000,'TTC',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(93,1,'2026-12-12 18:19:05',93,'2026-12-12 18:19:05',1,2065.28926000,2499.00000000,0.00000000,0.00000000,'TTC',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(94,1,'2026-12-12 18:19:05',94,'2026-12-12 18:19:05',1,205.78512000,249.00000000,0.00000000,0.00000000,'TTC',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(95,1,'2026-12-12 18:19:05',95,'2026-12-12 18:19:05',1,238.84298000,289.00000000,0.00000000,0.00000000,'TTC',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(96,1,'2026-12-12 18:19:05',96,'2026-12-12 18:19:05',1,263.63636000,319.00000000,0.00000000,0.00000000,'TTC',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(97,1,'2026-12-12 18:19:05',97,'2026-12-12 18:19:05',1,98.34711000,119.00000000,0.00000000,0.00000000,'TTC',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(98,1,'2026-12-12 18:19:05',98,'2026-12-12 18:19:05',1,131.40496000,159.00000000,0.00000000,0.00000000,'TTC',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(99,1,'2026-12-12 19:07:56',99,'2026-12-12 20:07:56',1,90.08260000,109.00000000,0.00000000,0.00000000,'TTC',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(100,1,'2026-12-12 19:07:56',100,'2026-12-12 20:07:56',1,156.19830000,189.00000000,0.00000000,0.00000000,'TTC',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(101,1,'2026-12-12 19:07:56',101,'2026-12-12 20:07:56',1,197.52070000,239.00000000,0.00000000,0.00000000,'TTC',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(102,1,'2026-12-12 19:07:56',102,'2026-12-12 20:07:56',1,90.08260000,109.00000000,0.00000000,0.00000000,'TTC',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(103,1,'2026-12-12 19:07:57',103,'2026-12-12 20:07:57',1,106.61160000,129.00000000,0.00000000,0.00000000,'TTC',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(104,1,'2026-12-12 19:07:57',104,'2026-12-12 20:07:57',1,94.21490000,114.00000000,0.00000000,0.00000000,'TTC',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(105,1,'2026-12-12 19:07:57',105,'2026-12-12 20:07:57',1,40.49590000,49.00000000,0.00000000,0.00000000,'TTC',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(106,1,'2026-12-12 19:07:57',106,'2026-12-12 20:07:57',1,81.81820000,99.00000000,0.00000000,0.00000000,'TTC',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(107,1,'2026-12-12 19:07:57',107,'2026-12-12 20:07:57',1,57.02480000,69.00000000,0.00000000,0.00000000,'TTC',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(108,1,'2026-12-12 19:07:58',108,'2026-12-12 20:07:58',1,98.34710000,119.00000000,0.00000000,0.00000000,'TTC',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(109,1,'2026-12-12 19:07:58',109,'2026-12-12 20:07:58',1,81.81820000,99.00000000,0.00000000,0.00000000,'TTC',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL),(110,1,'2026-12-12 19:07:58',110,'2026-12-12 20:07:58',1,20.66120000,25.00000000,0.00000000,0.00000000,'TTC',NULL,21.0000,0,0.0000,'0',0.0000,'0',1,NULL,1,0,NULL,NULL,NULL,NULL,1.00000000,NULL,NULL);
/*!40000 ALTER TABLE `llx_product_price` ENABLE KEYS */;
UNLOCK TABLES;

LOCK TABLES `llx_product_stock` WRITE;
/*!40000 ALTER TABLE `llx_product_stock` DISABLE KEYS */;
INSERT INTO `llx_product_stock` VALUES (1,'2026-12-12 22:48:54',1,1,11,NULL),(2,'2026-11-30 14:02:14',2,1,18,NULL),(3,'2026-11-30 14:02:14',3,1,24,NULL),(4,'2026-11-30 14:02:14',4,1,12,NULL),(5,'2026-11-30 14:02:14',5,1,18,NULL),(6,'2026-11-30 14:02:14',6,1,24,NULL),(7,'2026-11-30 14:02:14',7,1,12,NULL),(8,'2026-11-30 14:02:14',8,1,18,NULL),(9,'2026-11-30 14:02:14',9,1,24,NULL),(10,'2026-11-30 14:02:14',10,1,12,NULL),(11,'2026-11-30 14:02:14',11,1,18,NULL),(12,'2026-11-30 14:02:14',12,1,24,NULL),(13,'2026-11-30 14:02:14',13,1,12,NULL),(14,'2026-11-30 14:02:14',14,1,18,NULL),(15,'2026-11-30 14:02:14',15,1,24,NULL),(16,'2026-11-30 14:02:14',16,1,12,NULL),(17,'2026-11-30 14:02:14',17,1,18,NULL),(18,'2026-11-30 14:02:14',18,1,24,NULL),(19,'2026-11-30 14:02:14',19,1,12,NULL),(20,'2026-11-30 14:02:14',20,1,18,NULL),(21,'2026-11-30 14:02:14',21,1,24,NULL),(22,'2026-11-30 14:02:14',22,1,12,NULL),(23,'2026-11-30 14:02:14',23,1,18,NULL),(24,'2026-11-30 14:02:14',24,1,24,NULL),(25,'2026-11-30 14:02:14',25,1,12,NULL),(26,'2026-11-30 14:02:14',26,1,18,NULL),(27,'2026-11-30 14:02:14',27,1,24,NULL),(28,'2026-11-30 14:02:14',28,1,12,NULL),(29,'2026-11-30 14:02:14',29,1,18,NULL),(30,'2026-11-30 14:02:14',30,1,24,NULL),(31,'2026-11-30 14:02:14',31,1,12,NULL),(32,'2026-11-30 14:02:14',32,1,18,NULL),(33,'2026-11-30 14:02:14',33,1,24,NULL),(34,'2026-11-30 14:02:14',34,1,12,NULL),(35,'2026-11-30 14:02:14',35,1,18,NULL),(36,'2026-11-30 14:02:14',36,1,24,NULL),(37,'2026-11-30 14:02:14',37,1,12,NULL),(38,'2026-11-30 14:02:14',38,1,18,NULL),(39,'2026-11-30 14:02:14',39,1,24,NULL),(40,'2026-11-30 14:02:14',40,1,12,NULL),(41,'2026-11-30 14:02:14',41,1,18,NULL),(42,'2026-11-30 14:02:14',42,1,24,NULL),(43,'2026-11-30 14:02:14',43,1,12,NULL),(44,'2026-11-30 14:02:14',44,1,18,NULL),(45,'2026-11-30 14:02:14',45,1,24,NULL),(46,'2026-11-30 14:02:14',46,1,12,NULL),(47,'2026-11-30 14:02:14',47,1,18,NULL),(48,'2026-11-30 14:02:14',48,1,24,NULL),(49,'2026-11-30 14:02:14',49,1,12,NULL),(50,'2026-11-30 14:02:14',50,1,18,NULL),(51,'2026-11-30 14:02:14',51,1,24,NULL),(52,'2026-11-30 14:02:14',52,1,12,NULL),(53,'2026-11-30 14:02:14',53,1,18,NULL),(54,'2026-11-30 14:02:14',54,1,24,NULL),(55,'2026-11-30 14:02:14',55,1,12,NULL),(56,'2026-11-30 14:02:14',56,1,18,NULL),(57,'2026-11-30 14:02:14',57,1,24,NULL),(58,'2026-11-30 14:02:14',58,1,12,NULL),(59,'2026-11-30 14:02:14',59,1,18,NULL),(60,'2026-11-30 14:02:14',60,1,24,NULL),(61,'2026-11-30 14:02:14',61,1,12,NULL),(62,'2026-11-30 14:02:14',62,1,18,NULL),(63,'2026-11-30 14:02:14',63,1,24,NULL),(64,'2026-11-30 14:02:14',64,1,12,NULL),(65,'2026-11-30 14:02:14',65,1,18,NULL),(66,'2026-11-30 14:02:14',66,1,24,NULL),(67,'2026-11-30 14:02:14',67,1,12,NULL),(68,'2026-11-30 14:02:14',68,1,18,NULL),(69,'2026-11-30 14:02:14',69,1,24,NULL),(70,'2026-11-30 14:02:14',70,1,12,NULL),(71,'2026-11-30 14:02:14',71,1,18,NULL),(72,'2026-11-30 14:02:14',72,1,24,NULL),(73,'2026-11-30 14:02:14',73,1,12,NULL),(74,'2026-11-30 14:02:14',74,1,18,NULL),(75,'2026-11-30 14:02:15',75,1,24,NULL),(76,'2026-11-30 14:02:15',76,1,12,NULL),(77,'2026-11-30 14:02:15',77,1,18,NULL),(78,'2026-11-30 14:02:15',78,1,24,NULL),(79,'2026-11-30 14:02:15',79,1,12,NULL),(80,'2026-11-30 14:02:15',80,1,18,NULL),(81,'2026-11-30 14:02:15',81,1,24,NULL),(82,'2026-11-30 14:02:15',82,1,12,NULL),(83,'2026-11-30 14:02:15',83,1,18,NULL),(84,'2026-11-30 14:02:15',84,1,24,NULL),(85,'2026-11-30 14:02:15',85,1,12,NULL),(86,'2026-11-30 14:02:15',86,1,18,NULL),(87,'2026-11-30 14:02:15',87,1,24,NULL),(88,'2026-12-12 18:20:48',88,1,45,NULL),(89,'2026-12-12 18:20:48',89,1,34,NULL),(90,'2026-12-12 18:20:48',90,1,41,NULL),(91,'2026-12-12 18:20:48',91,1,22,NULL),(92,'2026-12-12 18:20:48',92,1,17,NULL),(93,'2026-12-12 18:20:48',93,1,35,NULL),(94,'2026-12-12 18:20:48',94,1,30,NULL),(95,'2026-12-12 18:20:48',95,1,23,NULL),(96,'2026-12-12 18:20:48',96,1,39,NULL),(97,'2026-12-12 18:20:48',97,1,43,NULL),(98,'2026-12-12 18:20:48',98,1,33,NULL),(99,'2026-12-12 19:07:56',99,1,18,NULL),(100,'2026-12-12 19:07:56',100,1,21,NULL),(101,'2026-12-12 19:07:56',101,1,14,NULL),(102,'2026-12-12 19:07:56',102,1,18,NULL),(103,'2026-12-12 19:07:57',103,1,35,NULL),(104,'2026-12-12 19:07:57',104,1,26,NULL),(105,'2026-12-12 19:07:57',105,1,44,NULL),(106,'2026-12-12 19:07:57',106,1,36,NULL),(107,'2026-12-12 19:07:57',107,1,55,NULL),(108,'2026-12-12 19:07:58',108,1,42,NULL),(109,'2026-12-12 19:07:58',109,1,38,NULL),(110,'2026-12-12 19:07:58',110,1,30,NULL);
/*!40000 ALTER TABLE `llx_product_stock` ENABLE KEYS */;
UNLOCK TABLES;

LOCK TABLES `llx_rights_def` WRITE;
/*!40000 ALTER TABLE `llx_rights_def` DISABLE KEYS */;
INSERT INTO `llx_rights_def` VALUES (11,1,'Read invoices','facture','',0,0,'lire','','a',0,'1'),(12,1,'Create and update invoices','facture','',0,0,'creer','','a',0,'1'),(13,1,'Devalidate invoices','facture','',0,0,'invoice_advance','unvalidate','a',0,'1'),(14,1,'Validate invoices','facture','',0,0,'invoice_advance','validate','a',0,'1'),(15,1,'Send invoices by email','facture','',0,0,'invoice_advance','send','a',0,'1'),(16,1,'Issue payments on invoices','facture','',0,0,'paiement','','a',0,'1'),(19,1,'Delete invoices','facture','',0,0,'supprimer','','a',0,'1'),(31,1,'Read products','produit','',0,0,'lire','','r',0,'1'),(32,1,'Create/modify products','produit','',0,0,'creer','','w',0,'1'),(33,1,'Read prices products','produit','',0,0,'product_advance','read_prices','w',0,'1'),(34,1,'Delete products','produit','',0,0,'supprimer','','d',0,'1'),(35,1,'Read supplier prices','produit','',0,0,'product_advance','read_supplier_prices','w',0,'1'),(38,1,'Export products','produit','',0,0,'export','','r',0,'1'),(39,1,'Ignore minimum price','produit','',0,0,'ignore_price_min_advance','','r',0,'1'),(81,1,'Read sales orders','commande','',0,0,'lire','','r',0,'1'),(82,1,'Creeat/modify sales orders','commande','',0,0,'creer','','w',0,'1'),(84,1,'Validate sales orders','commande','',0,0,'order_advance','validate','d',0,'1'),(85,1,'Generate the documents sales orders','commande','',0,0,'order_advance','generetedoc','d',0,'1'),(86,1,'Send sales orders by email','commande','',0,0,'order_advance','send','d',0,'1'),(87,1,'Close sale orders','commande','',0,0,'order_advance','close','d',0,'1'),(88,1,'Cancel sale orders','commande','',0,0,'order_advance','annuler','d',0,'1'),(89,1,'Delete sales orders','commande','',0,0,'supprimer','','d',0,'1'),(121,1,'Read third parties','societe','',0,0,'lire','','r',0,'1'),(122,1,'Create and update third parties','societe','',0,0,'creer','','w',0,'1'),(125,1,'Delete third parties','societe','',0,0,'supprimer','','d',0,'1'),(126,1,'Export third parties','societe','',0,0,'export','','r',0,'1'),(130,1,'Modify thirdparty information payment','societe','',0,0,'thirdparty_paymentinformation','write','w',0,'1'),(241,1,'Lire les categories','categorie','',0,0,'lire','','r',0,'1'),(242,1,'Creer/modifier les categories','categorie','',0,0,'creer','','w',0,'1'),(243,1,'Supprimer les categories','categorie','',0,0,'supprimer','','d',0,'1'),(251,1,'Read information of other users, groups and permissions','user','',0,0,'user','lire','w',0,'1'),(252,1,'Read permissions of other users','user','',0,0,'user_advance','readperms','w',0,'1'),(253,1,'Create/modify internal and external users, groups and permissions','user','',0,0,'user','creer','w',0,'1'),(254,1,'Create/modify external users only','user','',0,0,'user_advance','write','w',0,'1'),(255,1,'Modify the password of other users','user','',0,0,'user','password','w',0,'1'),(256,1,'Delete or disable other users','user','',0,0,'user','supprimer','w',0,'1'),(262,1,'Read all third parties (and their objects) by internal users (otherwise only if commercial contact). Not effective for external users (limited to themselves).','societe','',0,0,'client','voir','r',0,'1'),(281,1,'Read contacts','societe','',0,0,'contact','lire','r',0,'1'),(282,1,'Create and update contact','societe','',0,0,'contact','creer','w',0,'1'),(283,1,'Delete contacts','societe','',0,0,'contact','supprimer','d',0,'1'),(286,1,'Export contacts','societe','',0,0,'contact','export','d',0,'1'),(341,1,'Read its own permissions','user','',0,0,'self_advance','readperms','w',0,'1'),(342,1,'Create/modify of its own user','user','',0,0,'self','creer','w',0,'1'),(343,1,'Modify its own password','user','',0,0,'self','password','w',0,'1'),(344,1,'Modify its own permissions','user','',0,0,'self_advance','writeperms','w',0,'1'),(351,1,'Read groups','user','',0,0,'group_advance','read','w',0,'1'),(352,1,'Read permissions of groups','user','',0,0,'group_advance','readperms','w',0,'1'),(353,1,'Create/modify groups and permissions','user','',0,0,'group_advance','write','w',0,'1'),(354,1,'Delete groups','user','',0,0,'group_advance','delete','w',0,'1'),(358,1,'Export all users','user','',0,0,'user','export','w',0,'1'),(1001,1,'Read stocks','stock','',0,0,'lire','','r',0,'1'),(1002,1,'Create/Modify stocks','stock','',0,0,'creer','','w',0,'1'),(1003,1,'Delete stock','stock','',0,0,'supprimer','','d',0,'1'),(1004,1,'Read stock movements','stock','',0,0,'mouvement','lire','r',0,'1'),(1005,1,'Create/modify stock movements','stock','',0,0,'mouvement','creer','w',0,'1'),(1011,1,'inventoryReadPermission','stock','',0,0,'inventory_advance','read','w',0,'1'),(1012,1,'inventoryCreatePermission','stock','',0,0,'inventory_advance','write','w',0,'1'),(1013,1,'inventoryDeletePermission','stock','',0,0,'inventory_advance','delete','w',0,'1'),(1201,1,'Read exports','export','',0,0,'lire','','r',0,'1'),(1202,1,'Creeate/modify export','export','',0,0,'creer','','w',0,'1'),(1251,1,'Run mass imports of external data (data load)','import','',0,0,'run','','r',0,'1'),(1321,1,'Export customer invoices, attributes and payments','facture','',0,0,'facture','export','r',0,'1'),(1322,1,'Re-open a fully paid invoice','facture','',0,0,'invoice_advance','reopen','r',0,'1'),(1421,1,'Export sales orders and attributes','commande','',0,0,'commande','export','r',0,'1'),(2401,1,'Read actions/tasks linked to his account','agenda','',0,0,'myactions','read','r',0,'1'),(2402,1,'Create/modify actions/tasks linked to his account','agenda','',0,0,'myactions','create','w',0,'1'),(2403,1,'Delete actions/tasks linked to his account','agenda','',0,0,'myactions','delete','w',0,'1'),(2411,1,'Read actions/tasks of others','agenda','',0,0,'allactions','read','r',0,'1'),(2412,1,'Create/modify actions/tasks of others','agenda','',0,0,'allactions','create','w',0,'1'),(2413,1,'Delete actions/tasks of others','agenda','',0,0,'allactions','delete','w',0,'1'),(2414,1,'Export actions/tasks of others','agenda','',0,0,'export','','w',0,'1'),(2610,1,'Generate/modify users API key','api','',0,0,'apikey','generate','w',0,'1'),(56001,1,'Read ticket','ticket','',0,0,'read','','r',0,'1'),(56002,1,'Create les tickets','ticket','',0,0,'write','','w',0,'1'),(56003,1,'Delete les tickets','ticket','',0,0,'delete','','d',0,'1'),(56004,1,'Manage tickets','ticket','',0,0,'manage','','w',0,'1'),(56006,1,'Export ticket','ticket','',0,0,'export','','w',0,'1');
/*!40000 ALTER TABLE `llx_rights_def` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

LOCK TABLES `llx_const` WRITE;
/*!40000 ALTER TABLE `llx_const` DISABLE KEYS */;
INSERT INTO `llx_const` VALUES (40,'MAIN_MODULE_USER',0,'1','string',0,'{\"authorid\":0,\"ip\":\"\",\"lastactivationversion\":\"dolibarr\"}','2026-11-30 15:43:19'),(44,'MAIN_VERSION_FIRST_INSTALL',0,'22.0.5','chaine',0,'Dolibarr version when first install','2026-11-30 15:43:19'),(45,'MAIN_VERSION_LAST_INSTALL',0,'22.0.5','chaine',0,'Dolibarr version when last install','2026-11-30 15:43:19'),(46,'MAIN_MODULE_AGENDA',1,'1','string',0,'{\"authorid\":0,\"ip\":\"\",\"lastactivationversion\":\"dolibarr\"}','2026-11-30 15:43:23'),(200,'MAIN_MODULE_EXPORT',1,'1','string',0,'{\"authorid\":0,\"ip\":\"\",\"lastactivationversion\":\"dolibarr\"}','2026-11-30 15:43:23'),(201,'MAIN_MODULE_FCKEDITOR',1,'1','string',0,'{\"authorid\":0,\"ip\":\"\",\"lastactivationversion\":\"dolibarr\"}','2026-11-30 15:43:23'),(207,'MAIN_MODULE_IMPORT',1,'1','string',0,'{\"authorid\":0,\"ip\":\"\",\"lastactivationversion\":\"dolibarr\"}','2026-11-30 15:43:23'),(209,'MAIN_MODULE_PRODUCT',1,'1','string',0,'{\"authorid\":\"1\",\"ip\":\"\",\"lastactivationversion\":\"dolibarr\"}','2026-11-30 15:43:55'),(212,'MAIN_MODULE_STOCK',1,'1','string',0,'{\"authorid\":\"1\",\"ip\":\"\",\"lastactivationversion\":\"dolibarr\"}','2026-11-30 15:43:56'),(218,'MAIN_MODULE_CATEGORIE',1,'1','string',0,'{\"authorid\":\"1\",\"ip\":\"\",\"lastactivationversion\":\"dolibarr\"}','2026-11-30 15:43:56'),(220,'MAIN_MODULE_API',0,'1','string',0,'{\"authorid\":\"1\",\"ip\":\"\",\"lastactivationversion\":\"dolibarr\"}','2026-11-30 15:43:56'),(225,'MAIN_MODULE_COREBYTESMTP',1,'1','string',0,'{\"authorid\":\"1\",\"ip\":\"\",\"lastactivationversion\":\"1.0.0\"}','2026-11-30 16:27:49'),(272,'MAIN_MODULE_COREBYTEGESTION',1,'1','string',0,'{\"authorid\":\"1\",\"ip\":\"\",\"lastactivationversion\":\"1.0.0\"}','2026-12-08 20:04:10'),(279,'MAIN_MODULE_FACTURE',1,'1','string',0,'{\"authorid\":\"1\",\"ip\":\"\",\"lastactivationversion\":\"dolibarr\"}','2026-12-08 20:04:10'),(284,'MAIN_MODULE_COMMANDE',1,'1','string',0,'{\"authorid\":\"1\",\"ip\":\"\",\"lastactivationversion\":\"dolibarr\"}','2026-12-08 20:04:11'),(288,'MAIN_MODULE_SOCIETE',1,'1','string',0,'{\"authorid\":\"1\",\"ip\":\"\",\"lastactivationversion\":\"dolibarr\"}','2026-12-08 20:04:11'),(289,'MAIN_MODULE_TICKET',1,'1','string',0,'{\"authorid\":\"1\",\"ip\":\"\",\"lastactivationversion\":\"dolibarr\"}','2026-12-08 20:04:12'),(290,'MAIN_MODULE_TICKET_TRIGGERS',1,'1','chaine',0,NULL,'2026-12-08 20:04:12'),(306,'MAIN_MODULE_SETUP_ON_LIST_BY_DEFAULT',1,'commonkanban','chaine',0,'','2026-12-08 20:05:34'),(311,'MAIN_MODULE_COREBYTEGESTION_MODELS',1,'1','chaine',0,'','2026-12-12 22:17:21');
/*!40000 ALTER TABLE `llx_const` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

