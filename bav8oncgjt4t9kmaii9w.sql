-- phpMyAdmin SQL Dump
-- version 5.2.2
-- https://www.phpmyadmin.net/
--
-- Servidor: bav8oncgjt4t9kmaii9w-mysql.services.clever-cloud.com:3306
-- Tiempo de generación: 24-04-2026 a las 00:52:50
-- Versión del servidor: 8.0.22-13
-- Versión de PHP: 8.2.30

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Base de datos: `bav8oncgjt4t9kmaii9w`
--

DELIMITER $$
--
-- Procedimientos
--
CREATE DEFINER=`uvise10revdysgcu`@`%` PROCEDURE `sp_generar_numero_pedido` (OUT `nuevo_numero` VARCHAR(50))   BEGIN
    DECLARE contador INT;
    SELECT CAST(valor AS UNSIGNED) INTO contador FROM configuracion WHERE clave = 'contador_pedido';
    SET contador = contador + 1;
    UPDATE configuracion SET valor = contador WHERE clave = 'contador_pedido';
    SET nuevo_numero = CONCAT('BUC-', YEAR(CURDATE()), '-', LPAD(contador, 4, '0'));
END$$

CREATE DEFINER=`uvise10revdysgcu`@`%` PROCEDURE `sp_stats_admin` ()   BEGIN
  SELECT
    COUNT(*) AS total_pedidos,
    SUM(CASE WHEN estado_actual = 'pendiente'                                THEN 1 ELSE 0 END) AS pendientes,
    SUM(CASE WHEN estado_actual IN ('recibido','en_proceso','facturado')      THEN 1 ELSE 0 END) AS en_proceso,
    SUM(CASE WHEN estado_actual IN ('entregado_transportadora','en_transito') THEN 1 ELSE 0 END) AS en_camino,
    SUM(CASE WHEN estado_actual = 'entregado_cliente'                        THEN 1 ELSE 0 END) AS entregados,
    SUM(CASE WHEN pedido_entregado = 1                                       THEN 1 ELSE 0 END) AS confirmados_cliente
  FROM pedidos;
END$$

DELIMITER ;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `configuracion`
--

CREATE TABLE `configuracion` (
  `id` int NOT NULL,
  `clave` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `valor` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `descripcion` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `fecha_actualizacion` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `configuracion`
--

INSERT INTO `configuracion` (`id`, `clave`, `valor`, `descripcion`, `fecha_actualizacion`) VALUES
(2, 'contador_pedido', '23', 'Contador para generar números de pedido internos', '2026-04-21 20:23:10'),
(3, 'tiempo_actualizacion_estados', '3600', 'Tiempo en segundos entre actualizaciones de estados', '2025-11-16 22:16:16'),
(4, 'empresa_nombre', 'Bucaclínicos En Ruta', 'Nombre de la empresa', '2025-11-16 22:16:16'),
(5, 'empresa_ciudad', 'Bucaramanga', 'Ciudad principal de operación', '2025-11-16 22:16:16');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `estados_pedido`
--

CREATE TABLE `estados_pedido` (
  `id` int NOT NULL,
  `pedido_id` int NOT NULL,
  `estado` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `descripcion` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `ubicacion` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `es_subpaso_transportadora` tinyint(1) DEFAULT '0',
  `usuario_id` int DEFAULT NULL,
  `origen` enum('manual','automatico','transportadora') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT 'manual',
  `fecha_registro` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `estados_pedido`
--

INSERT INTO `estados_pedido` (`id`, `pedido_id`, `estado`, `descripcion`, `ubicacion`, `es_subpaso_transportadora`, `usuario_id`, `origen`, `fecha_registro`) VALUES
(12, 2, 'Pendiente', 'Pedido creado por vendedor', NULL, 0, 1, 'manual', '2025-01-18 15:00:00'),
(13, 2, 'Recibido', 'Pedido confirmado', 'Bodega Bucaramanga', 0, 3, 'manual', '2025-01-18 16:00:00'),
(14, 2, 'En Proceso', 'Preparando envío', 'Bodega Bucaramanga', 0, 3, 'manual', '2025-01-18 20:00:00'),
(15, 2, 'Facturado', 'Factura generada', 'Bodega Bucaramanga', 0, 3, 'manual', '2025-01-19 14:00:00'),
(16, 2, 'Entregado a Transportadora', 'Entregado a Copetran - Guía #6666', 'Terminal Bucaramanga', 0, 3, 'manual', '2025-01-19 17:00:00'),
(17, 2, 'En Centro de Distribución Origen', 'Recibido en terminal', 'Terminal Bucaramanga', 1, NULL, 'transportadora', '2025-01-19 18:00:00'),
(18, 2, 'En Camino', 'En tránsito hacia Cali', 'Carretera Nacional', 1, NULL, 'transportadora', '2025-01-20 01:00:00'),
(23, 4, 'Pendiente', 'Pedido recién creado, esperando confirmación de admin', NULL, 0, 1, 'manual', '2025-01-22 16:00:00'),
(24, 5, 'Pendiente', 'Pedido creado', NULL, 0, 1, 'manual', '2025-01-21 18:00:00'),
(25, 5, 'Recibido', 'Confirmado', 'Bodega Bucaramanga', 0, 3, 'manual', '2025-01-21 19:00:00'),
(26, 5, 'En Proceso', 'Preparando paquete', 'Bodega Bucaramanga', 0, 3, 'manual', '2025-01-22 14:00:00'),
(27, 6, 'recibido', '', '', 0, 3, 'manual', '2025-11-19 04:45:55'),
(28, 7, 'recibido', '', '', 0, 3, 'manual', '2025-11-19 04:49:05'),
(29, 7, 'en_proceso', '', '', 0, 3, 'manual', '2025-11-19 04:51:44'),
(30, 6, 'en_proceso', '', '', 0, 3, 'manual', '2025-11-19 11:12:45'),
(40, 22, 'en_proceso', '', '', 0, 3, 'manual', '2026-03-31 22:27:05'),
(41, 22, 'facturado', '', '', 0, 3, 'manual', '2026-03-31 22:27:44'),
(44, 22, 'entregado_transportadora', '', '', 0, 3, 'manual', '2026-04-01 00:01:52'),
(45, 16, 'recibido', '', '', 0, 3, 'manual', '2026-04-01 00:14:39'),
(46, 4, 'en_proceso', '', '', 0, 3, 'manual', '2026-04-01 00:18:46'),
(47, 20, 'recibido', '', '', 0, 3, 'manual', '2026-04-09 22:50:05'),
(50, 24, 'entregado_transportadora', '', '', 0, 3, 'manual', '2026-04-16 01:32:15'),
(51, 5, 'entregado_transportadora', '', '', 0, 1, 'manual', '2026-04-17 03:44:04'),
(52, 5, 'en_transito', 'Guía verificada automáticamente en transportadora', '', 0, NULL, 'automatico', '2026-04-17 03:44:07'),
(53, 4, 'entregado_transportadora', '', '', 0, 1, 'manual', '2026-04-17 03:49:18'),
(54, 24, 'en_transito', '', '', 0, 3, 'manual', '2026-04-17 03:58:59'),
(55, 25, 'recibido', 'Pedido creado y recibido por administrador', '', 0, 3, 'manual', '2026-04-17 04:00:00'),
(56, 25, 'en_proceso', '', '', 0, 2, 'manual', '2026-04-17 04:02:49'),
(57, 25, 'entregado_transportadora', '', '', 0, 2, 'manual', '2026-04-17 04:03:17'),
(58, 25, 'en_transito', '', '', 0, 3, 'manual', '2026-04-18 00:05:55'),
(59, 24, 'entregado_cliente', 'Cliente confirmó recepción del pedido', '', 0, 6, 'manual', '2026-04-18 04:54:30'),
(60, 4, 'en_transito', '', '', 0, 1, 'manual', '2026-04-18 04:59:51'),
(61, 26, 'recibido', 'Pedido creado y recibido por administrador', '', 0, 3, 'manual', '2026-04-19 20:12:02'),
(62, 26, 'en_proceso', '', '', 0, 1, 'manual', '2026-04-19 20:13:08'),
(63, 26, 'entregado_transportadora', '', '', 0, 1, 'manual', '2026-04-19 20:13:42'),
(64, 26, 'en_transito', '', '', 0, 1, 'manual', '2026-04-19 20:16:06'),
(65, 26, 'entregado_cliente', 'Cliente confirmó recepción del pedido', '', 0, 12, 'manual', '2026-04-19 20:17:22'),
(66, 27, 'recibido', 'Pedido creado y recibido por administrador', '', 0, 3, 'manual', '2026-04-19 22:14:24'),
(67, 27, 'en_proceso', '', '', 0, 1, 'manual', '2026-04-19 22:15:37'),
(68, 27, 'entregado_transportadora', '', '', 0, 1, 'manual', '2026-04-19 22:15:54'),
(69, 27, 'en_transito', '', '', 0, 1, 'manual', '2026-04-19 22:15:59'),
(70, 28, 'recibido', 'Pedido creado y recibido por administrador', '', 0, 3, 'manual', '2026-04-20 21:30:04'),
(71, 29, 'recibido', 'Pedido creado y recibido por administrador', '', 0, 3, 'manual', '2026-04-21 20:23:11');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `notificaciones`
--

CREATE TABLE `notificaciones` (
  `id` int NOT NULL,
  `usuario_id` int NOT NULL,
  `pedido_id` int DEFAULT NULL,
  `tipo` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `titulo` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `mensaje` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `leida` tinyint(1) DEFAULT '0',
  `enviada_push` tinyint(1) DEFAULT '0',
  `fecha_envio` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `fecha_lectura` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `notificaciones`
--

INSERT INTO `notificaciones` (`id`, `usuario_id`, `pedido_id`, `tipo`, `titulo`, `mensaje`, `leida`, `enviada_push`, `fecha_envio`, `fecha_lectura`) VALUES
(9, 5, 2, 'pedido_creado', 'Nuevo Pedido', 'Tu pedido BUC-2025-0002 ha sido creado', 1, 1, '2025-01-18 15:00:00', NULL),
(10, 5, 2, 'cambio_estado', 'Pedido en Camino', 'Tu pedido está en tránsito hacia Cali', 0, 1, '2025-01-20 01:00:00', NULL),
(13, 3, 4, 'pedido_pendiente', 'Nuevo Pedido Pendiente', 'Pedido BUC-2025-0004 requiere aprobación', 0, 1, '2025-01-22 16:00:00', NULL),
(15, 4, 6, 'pedido_creado', 'Nuevo Pedido', 'Tu pedido BUC-2025-0006 ha sido creado', 0, 0, '2025-11-19 03:39:19', NULL),
(16, 3, 6, 'pedido_pendiente', 'Nuevo Pedido Pendiente', 'Pedido BUC-2025-0006 requiere aprobación', 0, 0, '2025-11-19 03:39:21', NULL),
(17, 4, 7, 'pedido_creado', 'Nuevo Pedido', 'Tu pedido BUC-2025-0007 ha sido creado', 0, 0, '2025-11-19 03:40:13', NULL),
(18, 3, 7, 'pedido_pendiente', 'Nuevo Pedido Pendiente', 'Pedido BUC-2025-0007 requiere aprobación', 0, 0, '2025-11-19 03:42:48', NULL),
(19, 4, 6, 'cambio_estado', 'Actualización de Pedido', 'Tu pedido BUC-2025-0006 cambió a: recibido', 0, 0, '2025-11-19 04:45:55', NULL),
(20, 4, 7, 'cambio_estado', 'Actualización de Pedido', 'Tu pedido BUC-2025-0007 cambió a: recibido', 0, 0, '2025-11-19 04:49:06', NULL),
(21, 4, 7, 'cambio_estado', 'Actualización de Pedido', 'Tu pedido BUC-2025-0007 cambió a: en_proceso', 0, 0, '2025-11-19 04:51:45', NULL),
(22, 4, 6, 'cambio_estado', 'Actualización de Pedido', 'Tu pedido BUC-2025-0006 cambió a: en_proceso', 0, 0, '2025-11-19 11:12:45', NULL),
(26, 5, 15, 'pedido_creado', 'Nuevo Pedido', 'Tu pedido BUC-2025-0009 ha sido creado', 0, 0, '2025-11-19 14:51:45', NULL),
(27, 3, 15, 'pedido_pendiente', 'Nuevo Pedido Pendiente', 'Pedido BUC-2025-0009 requiere aprobación', 0, 0, '2025-11-19 14:51:46', NULL),
(28, 6, 16, 'pedido_creado', 'Nuevo Pedido', 'Tu pedido BUC-2025-0010 ha sido creado', 0, 0, '2025-11-19 15:06:02', NULL),
(29, 3, 16, 'pedido_pendiente', 'Nuevo Pedido Pendiente', 'Pedido BUC-2025-0010 requiere aprobación', 0, 0, '2025-11-19 15:06:03', NULL),
(30, 6, 17, 'pedido_creado', 'Nuevo Pedido', 'Tu pedido BUC-2025-0011 ha sido creado', 0, 0, '2025-11-19 15:15:29', NULL),
(31, 3, 17, 'pedido_pendiente', 'Nuevo Pedido Pendiente', 'Pedido BUC-2025-0011 requiere aprobación', 0, 0, '2025-11-19 15:15:30', NULL),
(39, 5, 20, 'pedido_creado', 'Nuevo Pedido', 'Tu pedido BUC-2025-0014 ha sido creado', 0, 0, '2025-11-20 04:03:53', NULL),
(40, 3, 20, 'pedido_pendiente', 'Nuevo Pedido Pendiente', 'Pedido BUC-2025-0014 requiere aprobación', 0, 0, '2025-11-20 04:03:54', NULL),
(48, 9, 22, 'pedido_creado', 'Nuevo Pedido', 'Tu pedido BUC-2026-0016 ha sido creado', 0, 0, '2026-03-31 22:24:25', NULL),
(49, 3, 22, 'pedido_pendiente', 'Nuevo Pedido Pendiente', 'Pedido BUC-2026-0016 requiere aprobación', 0, 0, '2026-03-31 22:24:26', NULL),
(50, 9, 22, 'cambio_estado', 'Actualización de Pedido', 'Tu pedido BUC-2026-0016 cambió a: en_proceso', 0, 0, '2026-03-31 22:27:05', NULL),
(51, 9, 22, 'cambio_estado', 'Actualización de Pedido', 'Tu pedido BUC-2026-0016 cambió a: facturado', 0, 0, '2026-03-31 22:27:44', NULL),
(54, 9, 22, 'cambio_estado', 'Actualización de Pedido', 'Tu pedido BUC-2026-0016 cambió a: entregado_transportadora - Guía: 155669 - QR: bucaclinicos_QR_0009', 0, 0, '2026-04-01 00:01:52', NULL),
(55, 6, 16, 'cambio_estado', 'Actualización de Pedido', 'Tu pedido BUC-2025-0010 cambió a: recibido', 0, 0, '2026-04-01 00:14:40', NULL),
(56, 4, 4, 'cambio_estado', 'Actualización de Pedido', 'Tu pedido BUC-2025-0004 cambió a: en_proceso', 0, 0, '2026-04-01 00:18:46', NULL),
(57, 5, 20, 'cambio_estado', 'Actualización de Pedido', 'Tu pedido BUC-2025-0014 cambió a: recibido', 0, 0, '2026-04-09 22:50:05', NULL),
(58, 5, 5, 'cambio_estado', 'Guía Asignada', 'Tu pedido BUC-2025-0005 tiene número de guía asignado: 458678', 0, 0, '2026-04-15 23:28:37', NULL),
(61, 6, 24, 'pedido_creado', 'Nuevo Pedido', 'Tu pedido BUC-2026-0018 ha sido creado', 0, 0, '2026-04-16 01:01:08', NULL),
(62, 3, 24, 'pedido_pendiente', 'Nuevo Pedido Pendiente', 'Pedido BUC-2026-0018 requiere aprobación', 0, 0, '2026-04-16 01:01:09', NULL),
(66, 6, 24, 'cambio_estado', 'Actualización de Pedido', 'Tu pedido BUC-2026-0018 cambió a: entregado_transportadora - Guía: 8252422', 0, 0, '2026-04-16 01:32:16', NULL),
(67, 5, 5, 'cambio_estado', 'Actualización de Pedido', 'Tu pedido BUC-2025-0005 cambió a: entregado_transportadora - Guía: 458678', 0, 0, '2026-04-17 03:44:05', NULL),
(68, 4, 4, 'cambio_estado', 'Actualización de Pedido', 'Tu pedido BUC-2025-0004 cambió a: entregado_transportadora - Guía: 345663', 0, 0, '2026-04-17 03:49:18', NULL),
(69, 6, 24, 'cambio_estado', 'Actualización de Pedido', 'Tu pedido BUC-2026-0018 cambió a: en_transito', 0, 0, '2026-04-17 03:59:00', NULL),
(70, 10, 25, 'pedido_creado', 'Pedido Recibido', 'Tu pedido BUC-2026-0019 ha sido recibido y será gestionado pronto', 0, 0, '2026-04-17 04:00:00', NULL),
(71, 2, 25, 'pedido_creado', 'Nuevo Pedido Asignado', 'Se te asignó el pedido BUC-2026-0019 para gestionar', 0, 0, '2026-04-17 04:00:00', NULL),
(72, 10, 25, 'cambio_estado', 'Actualización de Pedido', 'Tu pedido BUC-2026-0019 cambió a: en_proceso', 0, 0, '2026-04-17 04:02:49', NULL),
(73, 10, 25, 'cambio_estado', 'Actualización de Pedido', 'Tu pedido BUC-2026-0019 cambió a: entregado_transportadora - Guía: 2345644', 0, 0, '2026-04-17 04:03:17', NULL),
(74, 10, 25, 'cambio_estado', 'Actualización de Pedido', 'Tu pedido BUC-2026-0019 cambió a: en_transito', 0, 0, '2026-04-18 00:05:55', NULL),
(75, 3, 24, 'pedido_confirmado', 'Entrega Confirmada', 'Cliente confirmó recepción del pedido BUC-2026-0018', 0, 0, '2026-04-18 04:54:30', NULL),
(76, 3, 24, 'pedido_confirmado', 'Entrega Confirmada', 'Cliente confirmó recepción del pedido BUC-2026-0018', 0, 0, '2026-04-18 04:54:32', NULL),
(77, 4, 4, 'cambio_estado', 'Actualización de Pedido', 'Tu pedido BUC-2025-0004 cambió a: en_transito', 0, 0, '2026-04-18 04:59:51', NULL),
(78, 12, 26, 'pedido_creado', 'Pedido Recibido', 'Tu pedido BUC-2026-0020 ha sido recibido y será gestionado pronto', 0, 0, '2026-04-19 20:12:03', NULL),
(79, 1, 26, 'pedido_creado', 'Nuevo Pedido Asignado', 'Se te asignó el pedido BUC-2026-0020 para gestionar', 0, 0, '2026-04-19 20:12:03', NULL),
(80, 12, 26, 'cambio_estado', 'Actualización de Pedido', 'Tu pedido BUC-2026-0020 cambió a: en_proceso', 0, 0, '2026-04-19 20:13:08', NULL),
(81, 12, 26, 'cambio_estado', 'Actualización de Pedido', 'Tu pedido BUC-2026-0020 cambió a: entregado_transportadora - Guía: 7345672', 0, 0, '2026-04-19 20:13:43', NULL),
(82, 12, 26, 'cambio_estado', 'Actualización de Pedido', 'Tu pedido BUC-2026-0020 cambió a: en_transito', 0, 0, '2026-04-19 20:16:06', NULL),
(83, 1, 26, 'pedido_confirmado', 'Entrega Confirmada', 'Cliente confirmó recepción del pedido BUC-2026-0020', 0, 0, '2026-04-19 20:17:23', NULL),
(84, 3, 26, 'pedido_confirmado', 'Entrega Confirmada', 'Cliente confirmó recepción del pedido BUC-2026-0020', 0, 0, '2026-04-19 20:17:23', NULL),
(85, 12, 27, 'pedido_creado', 'Pedido Recibido', 'Tu pedido BUC-2026-0021 ha sido recibido y será gestionado pronto', 0, 0, '2026-04-19 22:14:24', NULL),
(86, 1, 27, 'pedido_creado', 'Nuevo Pedido Asignado', 'Se te asignó el pedido BUC-2026-0021 para gestionar', 0, 0, '2026-04-19 22:14:24', NULL),
(87, 12, 27, 'cambio_estado', 'Actualización de Pedido', 'Tu pedido BUC-2026-0021 cambió a: en_proceso', 0, 0, '2026-04-19 22:15:38', NULL),
(88, 12, 27, 'cambio_estado', 'Actualización de Pedido', 'Tu pedido BUC-2026-0021 cambió a: entregado_transportadora - Guía: 17292872', 0, 0, '2026-04-19 22:15:54', NULL),
(89, 12, 27, 'cambio_estado', 'Actualización de Pedido', 'Tu pedido BUC-2026-0021 cambió a: en_transito', 0, 0, '2026-04-19 22:16:00', NULL),
(90, 11, 28, 'pedido_creado', 'Pedido Recibido', 'Tu pedido BUC-2026-0022 ha sido recibido y será gestionado pronto', 0, 0, '2026-04-20 21:30:04', NULL),
(91, 13, 28, 'pedido_creado', 'Nuevo Pedido Asignado', 'Se te asignó el pedido BUC-2026-0022 para gestionar', 0, 0, '2026-04-20 21:30:05', NULL),
(92, 12, 29, 'pedido_creado', 'Pedido Recibido', 'Tu pedido BUC-2026-0023 ha sido recibido y será gestionado pronto', 0, 0, '2026-04-21 20:23:11', NULL),
(93, 13, 29, 'pedido_creado', 'Nuevo Pedido Asignado', 'Se te asignó el pedido BUC-2026-0023 para gestionar', 0, 0, '2026-04-21 20:23:11', NULL);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `pedidos`
--

CREATE TABLE `pedidos` (
  `id` int NOT NULL,
  `numero_pedido` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `cliente_id` int NOT NULL,
  `bodeguero_id` int NOT NULL,
  `numero_guia` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `transportadora_id` int DEFAULT NULL,
  `ciudad_origen` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT 'Bucaramanga',
  `ciudad_destino` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `direccion_entrega` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `link_pedido` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `link_factura` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `estado_actual` enum('pendiente','recibido','en_proceso','facturado','entregado_transportadora','en_transito','entregado_cliente','confirmado_qr') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'pendiente',
  `pedido_entregado` tinyint(1) NOT NULL DEFAULT '0',
  `fecha_confirmacion_entrega` timestamp NULL DEFAULT NULL,
  `observaciones` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `fecha_creacion` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `fecha_actualizacion` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `pedidos`
--

INSERT INTO `pedidos` (`id`, `numero_pedido`, `cliente_id`, `bodeguero_id`, `numero_guia`, `transportadora_id`, `ciudad_origen`, `ciudad_destino`, `direccion_entrega`, `link_pedido`, `link_factura`, `estado_actual`, `pedido_entregado`, `fecha_confirmacion_entrega`, `observaciones`, `fecha_creacion`, `fecha_actualizacion`) VALUES
(2, 'BUC-2025-0002', 5, 1, '6666', 1, 'Bucaramanga', 'Cali', 'Avenida 6 Norte #25-30, Barrio Granada', 'https://drive.google.com/file/d/ejemplo2/view', 'https://drive.google.com/file/d/factura2/view', 'en_transito', 0, NULL, 'En camino a destino', '2025-11-16 22:16:16', '2025-11-16 22:16:16'),
(4, 'BUC-2025-0004', 4, 1, '345663', 3, 'Bucaramanga', 'Barranquilla', 'Calle 72 #56-45, Barrio El Prado', 'https://drive.google.com/file/d/ejemplo4/view', NULL, 'en_transito', 0, NULL, 'Pedido recién creado', '2025-11-16 22:16:16', '2026-04-18 04:59:51'),
(5, 'BUC-2025-0005', 5, 1, '458678', 1, 'Bucaramanga', 'Cartagena', 'Bocagrande, Edificio Palmeras del Mar, Torre B, Piso 10', 'https://drive.google.com/file/d/ejemplo5/view', NULL, 'en_transito', 0, NULL, 'Preparando mercancía', '2025-11-16 22:16:16', '2026-04-17 03:44:07'),
(6, 'BUC-2025-0006', 4, 3, NULL, NULL, 'Bucaramanga', 'Bucaramanga', 'cr 14', 'htsndbjwbsjsbsj', NULL, 'en_proceso', 0, NULL, NULL, '2025-11-19 03:39:19', '2025-11-19 11:12:45'),
(7, 'BUC-2025-0007', 4, 3, NULL, NULL, 'Bucaramanga', 'Bucaramanga', 'cr 14', 'htsndbjwbsjsbsj', NULL, 'en_proceso', 0, NULL, NULL, '2025-11-19 03:40:13', '2025-11-19 04:51:44'),
(15, 'BUC-2025-0009', 5, 3, NULL, NULL, 'Bucaramanga', 'Bogotá', 'crr 50', 'https://drive.google.com/file/d/1xm4Jl26xtqg7wgyh1oiISm_Osk_fvjiU/view?usp=drivesdk', NULL, 'pendiente', 0, NULL, NULL, '2025-11-19 14:51:45', '2025-11-19 14:51:45'),
(16, 'BUC-2025-0010', 6, 3, NULL, NULL, 'Bucaramanga', 'Medellín', 'cra 12 #15-03', 'https://drive.google.com/file/d/1xm4Jl26xtqg7wgyh1oiISm_Osk_fvjiU/view?usp=drivesdk', NULL, 'recibido', 0, NULL, NULL, '2025-11-19 15:06:02', '2026-04-01 00:14:39'),
(17, 'BUC-2025-0011', 6, 3, NULL, NULL, 'Bucaramanga', 'Medellín', 'fafafs', 'https://drive.google.com/file/d/1xm4Jl26xtqg7wgyh1oiISm_Osk_fvjiU/view?usp=drivesdk', NULL, 'pendiente', 0, NULL, NULL, '2025-11-19 15:15:29', '2025-11-19 15:15:29'),
(20, 'BUC-2025-0014', 5, 3, NULL, NULL, 'Bucaramanga', 'Bogotá', 'Villamil', NULL, NULL, 'recibido', 0, NULL, NULL, '2025-11-20 04:03:53', '2026-04-09 22:50:05'),
(22, 'BUC-2026-0016', 9, 3, '155669', 1, 'Bucaramanga', 'Bucaramanga', 'Calle 56', NULL, NULL, 'entregado_transportadora', 0, NULL, NULL, '2026-03-31 22:24:24', '2026-04-01 00:01:51'),
(24, 'BUC-2026-0018', 6, 3, '8252422', 1, 'Bucaramanga', 'Medellín', 'CLL 32 #67-90', NULL, NULL, 'entregado_cliente', 1, '2026-04-18 04:54:30', NULL, '2026-04-16 01:01:08', '2026-04-18 04:54:30'),
(25, 'BUC-2026-0019', 10, 2, '2345644', 1, 'Bucaramanga', 'Bucaramanga', 'Bucaramanga 23', NULL, NULL, 'en_transito', 0, NULL, NULL, '2026-04-17 03:59:59', '2026-04-18 00:05:55'),
(26, 'BUC-2026-0020', 12, 1, '7345672', 2, 'Bucaramanga', 'Bucaramanga', 'CRA 10 occ #34-78', NULL, NULL, 'entregado_cliente', 1, '2026-04-19 20:17:22', NULL, '2026-04-19 20:12:02', '2026-04-19 20:17:22'),
(27, 'BUC-2026-0021', 12, 1, '17292872', 1, 'Bucaramanga', 'Venezuela', 'Uts', NULL, NULL, 'en_transito', 0, NULL, NULL, '2026-04-19 22:14:24', '2026-04-19 22:15:59'),
(28, 'BUC-2026-0022', 11, 13, NULL, NULL, 'Bucaramanga', 'Barranquilla', 'Calle 23 #34-12 Saravena', NULL, NULL, 'recibido', 0, NULL, NULL, '2026-04-20 21:30:04', '2026-04-20 21:30:04'),
(29, 'BUC-2026-0023', 12, 13, NULL, NULL, 'Bucaramanga', 'Cali', 'Calle 55 #23-65 Medellín', NULL, NULL, 'recibido', 0, NULL, NULL, '2026-04-21 20:23:10', '2026-04-21 20:23:10');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `transportadoras`
--

CREATE TABLE `transportadoras` (
  `id` int NOT NULL,
  `nombre` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `url_rastreo` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `tipo_scraping` enum('html','iframe','api') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT 'html',
  `activa` tinyint(1) DEFAULT '1',
  `fecha_creacion` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `transportadoras`
--

INSERT INTO `transportadoras` (`id`, `nombre`, `url_rastreo`, `tipo_scraping`, `activa`, `fecha_creacion`) VALUES
(1, 'Copetran', 'https://autogestion.copetran.com.co/rastrearcarga.aspx?codigo={guia}', 'html', 1, '2025-11-16 22:16:16'),
(2, 'Trasmoralar', 'https://transmoralar.softwareparati.com/assets/trace.html?nombre={nombre_prefijo}&P_PEDIDO={guia}', 'html', 1, '2025-11-19 13:32:00'),
(3, 'Cootransmagdalena', 'https://silogcootransmagdalenaerp.serviciosproductivos.com.co/operacion_transporte/rep.guia_web.php?txtPrefijoGuia={prefijo}&txtNroGuia={guia}', 'html', 1, '2025-11-19 13:32:00');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `usuarios`
--

CREATE TABLE `usuarios` (
  `id` int NOT NULL,
  `nombre` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `numero_documento` varchar(20) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `email` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `username` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `password` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `rol` enum('cliente','bodeguero','admin') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'cliente',
  `telefono` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `direccion` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `ciudad` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `bodeguero_asignado_id` int DEFAULT NULL,
  `activo` tinyint(1) DEFAULT '1',
  `token_fcm` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `fecha_registro` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `fecha_actualizacion` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `usuarios`
--

INSERT INTO `usuarios` (`id`, `nombre`, `numero_documento`, `email`, `username`, `password`, `rol`, `telefono`, `direccion`, `ciudad`, `bodeguero_asignado_id`, `activo`, `token_fcm`, `fecha_registro`, `fecha_actualizacion`) VALUES
(1, 'Ana Martínez', '68247432', 'ana_martinez@bucaclinicos.com', 'anamartinez', '123456', 'bodeguero', '3101112222', NULL, 'Bucaramanga', NULL, 1, NULL, '2025-11-16 22:16:16', '2026-04-21 20:19:03'),
(2, 'Luis Ramírez', NULL, 'luis.ramirez@bucaclinicos.com', 'luisramirez', '123456', 'bodeguero', '3203334444', NULL, 'Bucaramanga', NULL, 1, NULL, '2025-11-16 22:16:16', '2026-04-14 20:41:12'),
(3, 'Admin Sistema', '1112356415', 'admin@bucaclinicos.co', 'admin', 'Admin123', 'admin', '3114805365', NULL, 'Bucaramanga', NULL, 1, NULL, '2025-11-16 22:16:16', '2026-04-21 21:02:24'),
(4, 'Juan Pérez', NULL, 'juan.perez@mail.com', 'juanperez', '123456', 'cliente', '3001234567', NULL, 'Bucaramanga', 1, 1, NULL, '2025-11-16 22:16:16', '2025-11-16 22:16:16'),
(5, 'María González', NULL, 'maria.gonzalez@mail.com', 'mariagonzalez', '123456', 'cliente', '3007654321', NULL, 'Bogotá', 1, 1, NULL, '2025-11-16 22:16:16', '2025-11-16 22:16:16'),
(6, 'Carlos Rodríguez', NULL, 'carlos.rodriguez@mail.com', 'carlosrodriguez', '123456', 'cliente', '3009876543', NULL, 'Medellín', 2, 1, NULL, '2025-11-16 22:16:16', '2025-11-16 22:16:16'),
(7, 'Ivan', NULL, 'ivvh2505@gmail.com', 'ivvh2505', '123456', 'cliente', '3203350186', NULL, 'Bucaramanga', NULL, 1, NULL, '2025-11-20 02:17:49', '2025-11-20 02:17:49'),
(8, 'angel', NULL, 'angelvargas07@gmail.com', 'angelvargas07', '123456', 'cliente', '3203350184', NULL, 'Bucaramanga', NULL, 1, NULL, '2025-11-20 02:45:58', '2025-11-20 02:45:58'),
(9, 'yeison', '1115723238', 'yeison3@gmail.com', 'yeison3', '123456', 'cliente', '313252527', NULL, 'Bucaramanga', NULL, 1, NULL, '2025-11-20 15:37:20', '2026-04-20 21:21:27'),
(10, 'Yeison Segura', '1115724432', 'yeisonrinconcr@gmail.com', 'yeisonrinconcr7', '1234567', 'cliente', '3235827482', NULL, 'Cali', NULL, 1, NULL, '2026-02-06 03:35:38', '2026-04-21 20:16:50'),
(11, 'Cristian', '65842123', 'cristian@gmail.com', 'cristian', '123456', 'cliente', '3124563215', 'Calle 55 #12-45', 'Barranquilla', NULL, 1, NULL, '2026-04-18 04:53:11', '2026-04-24 00:06:37'),
(12, 'Gabrielita', '1117456230', 'Gabriela@gmail.co', 'Gabriela', 'Sa123456', 'cliente', '3132087769', 'CRA xx #45-67', 'Cali', NULL, 1, NULL, '2026-04-19 20:10:56', '2026-04-21 02:31:35'),
(13, 'Yeison Segura', '68123456', 'yeisonseguracr@gmail.com', 'yeisonseguracr7', '1234567', 'bodeguero', '3146568052', 'Calle 55 #13-05', 'Medellín', NULL, 1, NULL, '2026-04-20 21:26:42', '2026-04-21 02:19:47');

-- --------------------------------------------------------

--
-- Estructura Stand-in para la vista `vista_notificaciones_no_leidas`
-- (Véase abajo para la vista actual)
--
CREATE TABLE `vista_notificaciones_no_leidas` (
`notificaciones_no_leidas` bigint
,`usuario_id` int
,`usuario_nombre` varchar(100)
);

-- --------------------------------------------------------

--
-- Estructura Stand-in para la vista `vista_pedidos_completos`
-- (Véase abajo para la vista actual)
--
CREATE TABLE `vista_pedidos_completos` (
`bodeguero_email` varchar(150)
,`bodeguero_id` int
,`bodeguero_nombre` varchar(100)
,`ciudad_destino` varchar(100)
,`ciudad_origen` varchar(100)
,`cliente_email` varchar(150)
,`cliente_id` int
,`cliente_nombre` varchar(100)
,`cliente_telefono` varchar(20)
,`direccion_entrega` text
,`estado_actual` enum('pendiente','recibido','en_proceso','facturado','entregado_transportadora','en_transito','entregado_cliente','confirmado_qr')
,`fecha_actualizacion` timestamp
,`fecha_confirmacion_entrega` timestamp
,`fecha_creacion` timestamp
,`id` int
,`link_factura` varchar(500)
,`link_pedido` varchar(500)
,`numero_guia` varchar(100)
,`numero_pedido` varchar(50)
,`observaciones` text
,`pedido_entregado` tinyint(1)
,`transportadora_id` int
,`transportadora_nombre` varchar(100)
);

-- --------------------------------------------------------

--
-- Estructura Stand-in para la vista `vista_stats_bodeguero`
-- (Véase abajo para la vista actual)
--
CREATE TABLE `vista_stats_bodeguero` (
`bodeguero_id` int
,`bodeguero_nombre` varchar(100)
,`pedidos_confirmados_cliente` decimal(23,0)
,`pedidos_en_camino` decimal(23,0)
,`pedidos_en_proceso` decimal(23,0)
,`pedidos_entregados` decimal(23,0)
,`pedidos_pendientes` decimal(23,0)
,`total_pedidos` bigint
);

--
-- Índices para tablas volcadas
--

--
-- Indices de la tabla `configuracion`
--
ALTER TABLE `configuracion`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `clave` (`clave`);

--
-- Indices de la tabla `estados_pedido`
--
ALTER TABLE `estados_pedido`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_pedido` (`pedido_id`),
  ADD KEY `idx_fecha` (`fecha_registro`),
  ADD KEY `idx_origen` (`origen`),
  ADD KEY `usuario_id` (`usuario_id`),
  ADD KEY `idx_estados_pedido_fecha` (`pedido_id`,`fecha_registro`);

--
-- Indices de la tabla `notificaciones`
--
ALTER TABLE `notificaciones`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_usuario` (`usuario_id`),
  ADD KEY `idx_pedido` (`pedido_id`),
  ADD KEY `idx_leida` (`leida`),
  ADD KEY `idx_tipo` (`tipo`),
  ADD KEY `idx_fecha` (`fecha_envio`),
  ADD KEY `idx_notificaciones_usuario_leida` (`usuario_id`,`leida`);

--
-- Indices de la tabla `pedidos`
--
ALTER TABLE `pedidos`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `numero_pedido` (`numero_pedido`),
  ADD KEY `idx_cliente` (`cliente_id`),
  ADD KEY `idx_estado` (`estado_actual`),
  ADD KEY `idx_numero_guia` (`numero_guia`),
  ADD KEY `idx_transportadora` (`transportadora_id`),
  ADD KEY `idx_fecha_creacion` (`fecha_creacion`),
  ADD KEY `idx_pedidos_fecha_creacion_estado` (`fecha_creacion`,`estado_actual`),
  ADD KEY `idx_bodeguero` (`bodeguero_id`);

--
-- Indices de la tabla `transportadoras`
--
ALTER TABLE `transportadoras`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `nombre` (`nombre`),
  ADD KEY `idx_activa` (`activa`);

--
-- Indices de la tabla `usuarios`
--
ALTER TABLE `usuarios`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `email` (`email`),
  ADD UNIQUE KEY `username` (`username`),
  ADD KEY `idx_rol` (`rol`),
  ADD KEY `idx_bodeguero_asignado` (`bodeguero_asignado_id`);

--
-- AUTO_INCREMENT de las tablas volcadas
--

--
-- AUTO_INCREMENT de la tabla `configuracion`
--
ALTER TABLE `configuracion`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT de la tabla `estados_pedido`
--
ALTER TABLE `estados_pedido`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=72;

--
-- AUTO_INCREMENT de la tabla `notificaciones`
--
ALTER TABLE `notificaciones`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=94;

--
-- AUTO_INCREMENT de la tabla `pedidos`
--
ALTER TABLE `pedidos`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=30;

--
-- AUTO_INCREMENT de la tabla `transportadoras`
--
ALTER TABLE `transportadoras`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT de la tabla `usuarios`
--
ALTER TABLE `usuarios`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=14;

-- --------------------------------------------------------

--
-- Estructura para la vista `vista_notificaciones_no_leidas`
--
DROP TABLE IF EXISTS `vista_notificaciones_no_leidas`;

CREATE ALGORITHM=UNDEFINED DEFINER=`uvise10revdysgcu`@`%` SQL SECURITY DEFINER VIEW `vista_notificaciones_no_leidas`  AS SELECT `u`.`id` AS `usuario_id`, `u`.`nombre` AS `usuario_nombre`, count(`n`.`id`) AS `notificaciones_no_leidas` FROM (`usuarios` `u` left join `notificaciones` `n` on(((`u`.`id` = `n`.`usuario_id`) and (`n`.`leida` = 0)))) GROUP BY `u`.`id`, `u`.`nombre` ;

-- --------------------------------------------------------

--
-- Estructura para la vista `vista_pedidos_completos`
--
DROP TABLE IF EXISTS `vista_pedidos_completos`;

CREATE ALGORITHM=UNDEFINED DEFINER=`uvise10revdysgcu`@`%` SQL SECURITY DEFINER VIEW `vista_pedidos_completos`  AS SELECT `p`.`id` AS `id`, `p`.`numero_pedido` AS `numero_pedido`, `p`.`numero_guia` AS `numero_guia`, `c`.`id` AS `cliente_id`, `c`.`nombre` AS `cliente_nombre`, `c`.`email` AS `cliente_email`, `c`.`telefono` AS `cliente_telefono`, `b`.`id` AS `bodeguero_id`, `b`.`nombre` AS `bodeguero_nombre`, `b`.`email` AS `bodeguero_email`, `t`.`id` AS `transportadora_id`, `t`.`nombre` AS `transportadora_nombre`, `p`.`ciudad_origen` AS `ciudad_origen`, `p`.`ciudad_destino` AS `ciudad_destino`, `p`.`direccion_entrega` AS `direccion_entrega`, `p`.`link_pedido` AS `link_pedido`, `p`.`link_factura` AS `link_factura`, `p`.`estado_actual` AS `estado_actual`, `p`.`pedido_entregado` AS `pedido_entregado`, `p`.`fecha_confirmacion_entrega` AS `fecha_confirmacion_entrega`, `p`.`observaciones` AS `observaciones`, `p`.`fecha_creacion` AS `fecha_creacion`, `p`.`fecha_actualizacion` AS `fecha_actualizacion` FROM (((`pedidos` `p` join `usuarios` `c` on((`p`.`cliente_id` = `c`.`id`))) join `usuarios` `b` on((`p`.`bodeguero_id` = `b`.`id`))) left join `transportadoras` `t` on((`p`.`transportadora_id` = `t`.`id`))) ;

-- --------------------------------------------------------

--
-- Estructura para la vista `vista_stats_bodeguero`
--
DROP TABLE IF EXISTS `vista_stats_bodeguero`;

CREATE ALGORITHM=UNDEFINED DEFINER=`uvise10revdysgcu`@`%` SQL SECURITY DEFINER VIEW `vista_stats_bodeguero`  AS SELECT `b`.`id` AS `bodeguero_id`, `b`.`nombre` AS `bodeguero_nombre`, count(`p`.`id`) AS `total_pedidos`, sum((case when (`p`.`estado_actual` = 'pendiente') then 1 else 0 end)) AS `pedidos_pendientes`, sum((case when (`p`.`estado_actual` in ('recibido','en_proceso','facturado')) then 1 else 0 end)) AS `pedidos_en_proceso`, sum((case when (`p`.`estado_actual` in ('entregado_transportadora','en_transito')) then 1 else 0 end)) AS `pedidos_en_camino`, sum((case when (`p`.`estado_actual` = 'entregado_cliente') then 1 else 0 end)) AS `pedidos_entregados`, sum((case when (`p`.`pedido_entregado` = 1) then 1 else 0 end)) AS `pedidos_confirmados_cliente` FROM (`usuarios` `b` left join `pedidos` `p` on((`b`.`id` = `p`.`bodeguero_id`))) WHERE (`b`.`rol` = 'bodeguero') GROUP BY `b`.`id`, `b`.`nombre` ;

--
-- Restricciones para tablas volcadas
--

--
-- Filtros para la tabla `estados_pedido`
--
ALTER TABLE `estados_pedido`
  ADD CONSTRAINT `estados_pedido_ibfk_1` FOREIGN KEY (`pedido_id`) REFERENCES `pedidos` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `estados_pedido_ibfk_2` FOREIGN KEY (`usuario_id`) REFERENCES `usuarios` (`id`) ON DELETE SET NULL;

--
-- Filtros para la tabla `notificaciones`
--
ALTER TABLE `notificaciones`
  ADD CONSTRAINT `notificaciones_ibfk_1` FOREIGN KEY (`usuario_id`) REFERENCES `usuarios` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `notificaciones_ibfk_2` FOREIGN KEY (`pedido_id`) REFERENCES `pedidos` (`id`) ON DELETE CASCADE;

--
-- Filtros para la tabla `pedidos`
--
ALTER TABLE `pedidos`
  ADD CONSTRAINT `pedidos_ibfk_1` FOREIGN KEY (`cliente_id`) REFERENCES `usuarios` (`id`),
  ADD CONSTRAINT `pedidos_ibfk_3` FOREIGN KEY (`transportadora_id`) REFERENCES `transportadoras` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `pedidos_ibfk_bodeguero` FOREIGN KEY (`bodeguero_id`) REFERENCES `usuarios` (`id`);

--
-- Filtros para la tabla `usuarios`
--
ALTER TABLE `usuarios`
  ADD CONSTRAINT `usuarios_ibfk_bodeguero_asignado` FOREIGN KEY (`bodeguero_asignado_id`) REFERENCES `usuarios` (`id`) ON DELETE SET NULL;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
