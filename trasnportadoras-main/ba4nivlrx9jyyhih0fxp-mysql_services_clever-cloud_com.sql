-- phpMyAdmin SQL Dump
-- version 5.2.2
-- https://www.phpmyadmin.net/
--
-- Servidor: ba4nivlrx9jyyhih0fxp-mysql.services.clever-cloud.com:3306
-- Tiempo de generación: 18-11-2025 a las 15:29:39
-- Versión del servidor: 8.0.22-13
-- Versión de PHP: 8.2.29

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Base de datos: `ba4nivlrx9jyyhih0fxp`
--
CREATE DATABASE IF NOT EXISTS `ba4nivlrx9jyyhih0fxp` DEFAULT CHARACTER SET utf8 COLLATE utf8_general_ci;
USE `ba4nivlrx9jyyhih0fxp`;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `codigos_qr`
--

CREATE TABLE `codigos_qr` (
  `id` int NOT NULL,
  `pedido_id` int NOT NULL,
  `codigo` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `imagen_path` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `usado` tinyint(1) DEFAULT '0',
  `fecha_generacion` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `fecha_escaneo` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `codigos_qr`
--

INSERT INTO `codigos_qr` (`id`, `pedido_id`, `codigo`, `imagen_path`, `usado`, `fecha_generacion`, `fecha_escaneo`) VALUES
(1, 1, 'bucaclinicos_QR_0001', NULL, 1, '2025-01-16 16:00:00', '2025-01-17 19:35:00'),
(2, 2, 'bucaclinicos_QR_0002', NULL, 0, '2025-01-19 17:00:00', NULL);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `configuracion`
--

CREATE TABLE `configuracion` (
  `id` int NOT NULL,
  `clave` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `valor` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `descripcion` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `fecha_actualizacion` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `configuracion`
--

INSERT INTO `configuracion` (`id`, `clave`, `valor`, `descripcion`, `fecha_actualizacion`) VALUES
(1, 'contador_qr', '2', 'Contador para generar códigos QR únicos', '2025-11-16 22:16:16'),
(2, 'contador_pedido', '5', 'Contador para generar números de pedido internos', '2025-11-16 22:16:16'),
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
  `estado` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `descripcion` text COLLATE utf8mb4_unicode_ci,
  `ubicacion` varchar(200) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `es_subpaso_transportadora` tinyint(1) DEFAULT '0',
  `usuario_id` int DEFAULT NULL,
  `origen` enum('manual','automatico','transportadora') COLLATE utf8mb4_unicode_ci DEFAULT 'manual',
  `fecha_registro` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `estados_pedido`
--

INSERT INTO `estados_pedido` (`id`, `pedido_id`, `estado`, `descripcion`, `ubicacion`, `es_subpaso_transportadora`, `usuario_id`, `origen`, `fecha_registro`) VALUES
(1, 1, 'Pendiente', 'Pedido creado por vendedor', NULL, 0, 1, 'manual', '2025-01-15 14:00:00'),
(2, 1, 'Recibido', 'Pedido confirmado por administrador', 'Bodega Bucaramanga', 0, 3, 'manual', '2025-01-15 15:30:00'),
(3, 1, 'En Proceso', 'Preparando mercancía', 'Bodega Bucaramanga', 0, 3, 'manual', '2025-01-15 19:00:00'),
(4, 1, 'Facturado', 'Factura generada y adjuntada', 'Bodega Bucaramanga', 0, 3, 'manual', '2025-01-16 13:00:00'),
(5, 1, 'Entregado a Transportadora', 'Entregado a Copetran - Guía #9999', 'Terminal Bucaramanga', 0, 3, 'manual', '2025-01-16 16:00:00'),
(6, 1, 'En Centro de Distribución Origen', 'Paquete en bodega de origen', 'Terminal Bucaramanga', 1, NULL, 'transportadora', '2025-01-16 17:00:00'),
(7, 1, 'En Camino', 'En tránsito hacia destino', 'Carretera Bucaramanga-Bogotá', 1, NULL, 'transportadora', '2025-01-16 23:00:00'),
(8, 1, 'En Bodega Destino', 'Llegó a bodega de destino', 'Terminal Bogotá', 1, NULL, 'transportadora', '2025-01-17 11:00:00'),
(9, 1, 'En Ruta de Entrega', 'En ruta de entrega final', 'Bogotá - Zona Norte', 1, NULL, 'transportadora', '2025-01-17 15:00:00'),
(10, 1, 'Entregado', 'Entregado al cliente', 'Calle 100 #15-20', 1, NULL, 'transportadora', '2025-01-17 19:30:00'),
(11, 1, 'Confirmado por Cliente (QR)', 'Cliente confirmó recepción escaneando QR', NULL, 0, 4, 'manual', '2025-01-17 19:35:00'),
(12, 2, 'Pendiente', 'Pedido creado por vendedor', NULL, 0, 1, 'manual', '2025-01-18 15:00:00'),
(13, 2, 'Recibido', 'Pedido confirmado', 'Bodega Bucaramanga', 0, 3, 'manual', '2025-01-18 16:00:00'),
(14, 2, 'En Proceso', 'Preparando envío', 'Bodega Bucaramanga', 0, 3, 'manual', '2025-01-18 20:00:00'),
(15, 2, 'Facturado', 'Factura generada', 'Bodega Bucaramanga', 0, 3, 'manual', '2025-01-19 14:00:00'),
(16, 2, 'Entregado a Transportadora', 'Entregado a Copetran - Guía #6666', 'Terminal Bucaramanga', 0, 3, 'manual', '2025-01-19 17:00:00'),
(17, 2, 'En Centro de Distribución Origen', 'Recibido en terminal', 'Terminal Bucaramanga', 1, NULL, 'transportadora', '2025-01-19 18:00:00'),
(18, 2, 'En Camino', 'En tránsito hacia Cali', 'Carretera Nacional', 1, NULL, 'transportadora', '2025-01-20 01:00:00'),
(19, 3, 'Pendiente', 'Pedido creado', NULL, 0, 2, 'manual', '2025-01-20 13:00:00'),
(20, 3, 'Recibido', 'Confirmado por admin', 'Bodega Bucaramanga', 0, 3, 'manual', '2025-01-20 14:00:00'),
(21, 3, 'En Proceso', 'En preparación', 'Bodega Bucaramanga', 0, 3, 'manual', '2025-01-20 19:00:00'),
(22, 3, 'Facturado', 'Factura lista', 'Bodega Bucaramanga', 0, 3, 'manual', '2025-01-21 15:00:00'),
(23, 4, 'Pendiente', 'Pedido recién creado, esperando confirmación de admin', NULL, 0, 1, 'manual', '2025-01-22 16:00:00'),
(24, 5, 'Pendiente', 'Pedido creado', NULL, 0, 1, 'manual', '2025-01-21 18:00:00'),
(25, 5, 'Recibido', 'Confirmado', 'Bodega Bucaramanga', 0, 3, 'manual', '2025-01-21 19:00:00'),
(26, 5, 'En Proceso', 'Preparando paquete', 'Bodega Bucaramanga', 0, 3, 'manual', '2025-01-22 14:00:00');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `notificaciones`
--

CREATE TABLE `notificaciones` (
  `id` int NOT NULL,
  `usuario_id` int NOT NULL,
  `pedido_id` int DEFAULT NULL,
  `tipo` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `titulo` varchar(200) COLLATE utf8mb4_unicode_ci NOT NULL,
  `mensaje` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `leida` tinyint(1) DEFAULT '0',
  `enviada_push` tinyint(1) DEFAULT '0',
  `fecha_envio` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `fecha_lectura` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `notificaciones`
--

INSERT INTO `notificaciones` (`id`, `usuario_id`, `pedido_id`, `tipo`, `titulo`, `mensaje`, `leida`, `enviada_push`, `fecha_envio`, `fecha_lectura`) VALUES
(1, 4, 1, 'pedido_creado', 'Nuevo Pedido', 'Tu pedido BUC-2025-0001 ha sido creado', 1, 1, '2025-01-15 14:00:00', NULL),
(2, 4, 1, 'cambio_estado', 'Pedido Recibido', 'Tu pedido BUC-2025-0001 ha sido recibido', 1, 1, '2025-01-15 15:30:00', NULL),
(3, 4, 1, 'cambio_estado', 'Pedido en Proceso', 'Tu pedido está siendo preparado', 1, 1, '2025-01-15 19:00:00', NULL),
(4, 4, 1, 'cambio_estado', 'Factura Generada', 'La factura de tu pedido está lista', 1, 1, '2025-01-16 13:00:00', NULL),
(5, 4, 1, 'entrega_transportadora', 'Entregado a Copetran', 'Tu pedido fue entregado a la transportadora. Guía: 9999', 1, 1, '2025-01-16 16:00:00', NULL),
(6, 4, 1, 'cambio_estado', 'En Camino', 'Tu pedido está en tránsito', 1, 1, '2025-01-16 23:00:00', NULL),
(7, 4, 1, 'cambio_estado', 'Llegó a Destino', 'Tu pedido llegó a la bodega de Bogotá', 1, 1, '2025-01-17 11:00:00', NULL),
(8, 4, 1, 'entregado', 'Pedido Entregado', 'Tu pedido fue entregado. Escanea el QR para confirmar', 1, 1, '2025-01-17 19:30:00', NULL),
(9, 5, 2, 'pedido_creado', 'Nuevo Pedido', 'Tu pedido BUC-2025-0002 ha sido creado', 1, 1, '2025-01-18 15:00:00', NULL),
(10, 5, 2, 'cambio_estado', 'Pedido en Camino', 'Tu pedido está en tránsito hacia Cali', 0, 1, '2025-01-20 01:00:00', NULL),
(11, 6, 3, 'pedido_creado', 'Nuevo Pedido', 'Tu pedido BUC-2025-0003 ha sido creado', 1, 1, '2025-01-20 13:00:00', NULL),
(12, 6, 3, 'cambio_estado', 'Pedido Facturado', 'Tu pedido ha sido facturado', 0, 1, '2025-01-21 15:00:00', NULL),
(13, 3, 4, 'pedido_pendiente', 'Nuevo Pedido Pendiente', 'Pedido BUC-2025-0004 requiere aprobación', 0, 1, '2025-01-22 16:00:00', NULL),
(14, 3, 1, 'qr_confirmado', 'Entrega Confirmada', 'Cliente confirmó recepción del pedido BUC-2025-0001', 1, 1, '2025-01-17 19:35:00', NULL);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `pedidos`
--

CREATE TABLE `pedidos` (
  `id` int NOT NULL,
  `numero_pedido` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `cliente_id` int NOT NULL,
  `vendedor_id` int NOT NULL,
  `numero_guia` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `transportadora_id` int DEFAULT NULL,
  `ciudad_origen` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT 'Bucaramanga',
  `ciudad_destino` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `direccion_entrega` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `link_pedido` varchar(500) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `link_factura` varchar(500) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `estado_actual` enum('pendiente','recibido','en_proceso','facturado','entregado_transportadora','en_transito','entregado_cliente','confirmado_qr') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'pendiente',
  `codigo_qr` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `confirmado_qr` tinyint(1) DEFAULT '0',
  `fecha_confirmacion_qr` timestamp NULL DEFAULT NULL,
  `observaciones` text COLLATE utf8mb4_unicode_ci,
  `fecha_creacion` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `fecha_actualizacion` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `pedidos`
--

INSERT INTO `pedidos` (`id`, `numero_pedido`, `cliente_id`, `vendedor_id`, `numero_guia`, `transportadora_id`, `ciudad_origen`, `ciudad_destino`, `direccion_entrega`, `link_pedido`, `link_factura`, `estado_actual`, `codigo_qr`, `confirmado_qr`, `fecha_confirmacion_qr`, `observaciones`, `fecha_creacion`, `fecha_actualizacion`) VALUES
(1, 'BUC-2025-0001', 4, 1, '9999', 1, 'Bucaramanga', 'Bogotá', 'Calle 100 #15-20, Edificio Torres del Parque, Apto 501', 'https://drive.google.com/file/d/ejemplo1/view', 'https://drive.google.com/file/d/factura1/view', 'confirmado_qr', 'bucaclinicos_QR_0001', 1, '2025-01-17 19:35:00', 'Pedido de prueba completado', '2025-11-16 22:16:16', '2025-11-16 22:16:16'),
(2, 'BUC-2025-0002', 5, 1, '6666', 1, 'Bucaramanga', 'Cali', 'Avenida 6 Norte #25-30, Barrio Granada', 'https://drive.google.com/file/d/ejemplo2/view', 'https://drive.google.com/file/d/factura2/view', 'en_transito', 'bucaclinicos_QR_0002', 0, NULL, 'En camino a destino', '2025-11-16 22:16:16', '2025-11-16 22:16:16'),
(3, 'BUC-2025-0003', 6, 2, NULL, NULL, 'Bucaramanga', 'Medellín', 'Carrera 43A #1-50, El Poblado', 'https://drive.google.com/file/d/ejemplo3/view', 'https://drive.google.com/file/d/factura3/view', 'facturado', NULL, 0, NULL, 'Esperando entrega a transportadora', '2025-11-16 22:16:16', '2025-11-16 22:16:16'),
(4, 'BUC-2025-0004', 4, 1, NULL, NULL, 'Bucaramanga', 'Barranquilla', 'Calle 72 #56-45, Barrio El Prado', 'https://drive.google.com/file/d/ejemplo4/view', NULL, 'recibido', NULL, 0, NULL, 'Pedido recién creado', '2025-11-16 22:16:16', '2025-11-16 22:16:16'),
(5, 'BUC-2025-0005', 5, 1, NULL, NULL, 'Bucaramanga', 'Cartagena', 'Bocagrande, Edificio Palmeras del Mar, Torre B, Piso 10', 'https://drive.google.com/file/d/ejemplo5/view', NULL, 'en_proceso', NULL, 0, NULL, 'Preparando mercancía', '2025-11-16 22:16:16', '2025-11-16 22:16:16');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `transportadoras`
--

CREATE TABLE `transportadoras` (
  `id` int NOT NULL,
  `nombre` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `url_rastreo` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `tipo_scraping` enum('html','iframe','api') COLLATE utf8mb4_unicode_ci DEFAULT 'html',
  `activa` tinyint(1) DEFAULT '1',
  `fecha_creacion` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `transportadoras`
--

INSERT INTO `transportadoras` (`id`, `nombre`, `url_rastreo`, `tipo_scraping`, `activa`, `fecha_creacion`) VALUES
(1, 'Copetran', 'https://autogestion.copetran.com.co/rastrearcarga.aspx?codigo={guia}', 'html', 1, '2025-11-16 22:16:16');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `usuarios`
--

CREATE TABLE `usuarios` (
  `id` int NOT NULL,
  `nombre` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `email` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `username` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `password` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `rol` enum('cliente','vendedor','admin') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'cliente',
  `telefono` varchar(20) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `direccion` text COLLATE utf8mb4_unicode_ci,
  `ciudad` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `vendedor_asignado_id` int DEFAULT NULL,
  `activo` tinyint(1) DEFAULT '1',
  `token_fcm` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `fecha_registro` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `fecha_actualizacion` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `usuarios`
--

INSERT INTO `usuarios` (`id`, `nombre`, `email`, `username`, `password`, `rol`, `telefono`, `direccion`, `ciudad`, `vendedor_asignado_id`, `activo`, `token_fcm`, `fecha_registro`, `fecha_actualizacion`) VALUES
(1, 'Ana Martínez', 'ana.martinez@bucaclinicos.com', 'anamartinez', '123456', 'vendedor', '3101112222', NULL, 'Bucaramanga', NULL, 1, NULL, '2025-11-16 22:16:16', '2025-11-16 22:16:16'),
(2, 'Luis Ramírez', 'luis.ramirez@bucaclinicos.com', 'luisramirez', '123456', 'vendedor', '3203334444', NULL, 'Bucaramanga', NULL, 1, NULL, '2025-11-16 22:16:16', '2025-11-16 22:16:16'),
(3, 'Admin Sistema', 'admin@bucaclinicos.com', 'admin', '123456', 'admin', '3005556666', NULL, 'Bucaramanga', NULL, 1, NULL, '2025-11-16 22:16:16', '2025-11-16 22:16:16'),
(4, 'Juan Pérez', 'juan.perez@mail.com', 'juanperez', '123456', 'cliente', '3001234567', NULL, 'Bucaramanga', 1, 1, NULL, '2025-11-16 22:16:16', '2025-11-16 22:16:16'),
(5, 'María González', 'maria.gonzalez@mail.com', 'mariagonzalez', '123456', 'cliente', '3007654321', NULL, 'Bogotá', 1, 1, NULL, '2025-11-16 22:16:16', '2025-11-16 22:16:16'),
(6, 'Carlos Rodríguez', 'carlos.rodriguez@mail.com', 'carlosrodriguez', '123456', 'cliente', '3009876543', NULL, 'Medellín', 2, 1, NULL, '2025-11-16 22:16:16', '2025-11-16 22:16:16');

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
`ciudad_destino` varchar(100)
,`ciudad_origen` varchar(100)
,`cliente_email` varchar(150)
,`cliente_id` int
,`cliente_nombre` varchar(100)
,`cliente_telefono` varchar(20)
,`codigo_qr` varchar(50)
,`confirmado_qr` tinyint(1)
,`direccion_entrega` text
,`estado_actual` enum('pendiente','recibido','en_proceso','facturado','entregado_transportadora','en_transito','entregado_cliente','confirmado_qr')
,`fecha_actualizacion` timestamp
,`fecha_confirmacion_qr` timestamp
,`fecha_creacion` timestamp
,`id` int
,`link_factura` varchar(500)
,`link_pedido` varchar(500)
,`numero_guia` varchar(100)
,`numero_pedido` varchar(50)
,`observaciones` text
,`transportadora_id` int
,`transportadora_nombre` varchar(100)
,`vendedor_email` varchar(150)
,`vendedor_id` int
,`vendedor_nombre` varchar(100)
);

-- --------------------------------------------------------

--
-- Estructura Stand-in para la vista `vista_stats_vendedor`
-- (Véase abajo para la vista actual)
--
CREATE TABLE `vista_stats_vendedor` (
`pedidos_confirmados_qr` decimal(23,0)
,`pedidos_en_camino` decimal(23,0)
,`pedidos_en_proceso` decimal(23,0)
,`pedidos_entregados` decimal(23,0)
,`pedidos_pendientes` decimal(23,0)
,`total_pedidos` bigint
,`vendedor_id` int
,`vendedor_nombre` varchar(100)
);

--
-- Índices para tablas volcadas
--

--
-- Indices de la tabla `codigos_qr`
--
ALTER TABLE `codigos_qr`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `pedido_id` (`pedido_id`),
  ADD UNIQUE KEY `codigo` (`codigo`),
  ADD KEY `idx_codigo` (`codigo`),
  ADD KEY `idx_usado` (`usado`);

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
  ADD UNIQUE KEY `codigo_qr` (`codigo_qr`),
  ADD KEY `idx_cliente` (`cliente_id`),
  ADD KEY `idx_vendedor` (`vendedor_id`),
  ADD KEY `idx_estado` (`estado_actual`),
  ADD KEY `idx_numero_guia` (`numero_guia`),
  ADD KEY `idx_transportadora` (`transportadora_id`),
  ADD KEY `idx_fecha_creacion` (`fecha_creacion`),
  ADD KEY `idx_pedidos_fecha_creacion_estado` (`fecha_creacion`,`estado_actual`);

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
  ADD KEY `idx_vendedor_asignado` (`vendedor_asignado_id`);

--
-- AUTO_INCREMENT de las tablas volcadas
--

--
-- AUTO_INCREMENT de la tabla `codigos_qr`
--
ALTER TABLE `codigos_qr`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT de la tabla `configuracion`
--
ALTER TABLE `configuracion`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT de la tabla `estados_pedido`
--
ALTER TABLE `estados_pedido`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=27;

--
-- AUTO_INCREMENT de la tabla `notificaciones`
--
ALTER TABLE `notificaciones`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=15;

--
-- AUTO_INCREMENT de la tabla `pedidos`
--
ALTER TABLE `pedidos`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT de la tabla `transportadoras`
--
ALTER TABLE `transportadoras`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT de la tabla `usuarios`
--
ALTER TABLE `usuarios`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

-- --------------------------------------------------------

--
-- Estructura para la vista `vista_notificaciones_no_leidas`
--
DROP TABLE IF EXISTS `vista_notificaciones_no_leidas`;

CREATE ALGORITHM=UNDEFINED DEFINER=`umt7dkja9kucodwm`@`%` SQL SECURITY DEFINER VIEW `vista_notificaciones_no_leidas`  AS SELECT `u`.`id` AS `usuario_id`, `u`.`nombre` AS `usuario_nombre`, count(`n`.`id`) AS `notificaciones_no_leidas` FROM (`usuarios` `u` left join `notificaciones` `n` on(((`u`.`id` = `n`.`usuario_id`) and (`n`.`leida` = 0)))) GROUP BY `u`.`id`, `u`.`nombre` ;

-- --------------------------------------------------------

--
-- Estructura para la vista `vista_pedidos_completos`
--
DROP TABLE IF EXISTS `vista_pedidos_completos`;

CREATE ALGORITHM=UNDEFINED DEFINER=`umt7dkja9kucodwm`@`%` SQL SECURITY DEFINER VIEW `vista_pedidos_completos`  AS SELECT `p`.`id` AS `id`, `p`.`numero_pedido` AS `numero_pedido`, `p`.`numero_guia` AS `numero_guia`, `c`.`id` AS `cliente_id`, `c`.`nombre` AS `cliente_nombre`, `c`.`email` AS `cliente_email`, `c`.`telefono` AS `cliente_telefono`, `v`.`id` AS `vendedor_id`, `v`.`nombre` AS `vendedor_nombre`, `v`.`email` AS `vendedor_email`, `t`.`id` AS `transportadora_id`, `t`.`nombre` AS `transportadora_nombre`, `p`.`ciudad_origen` AS `ciudad_origen`, `p`.`ciudad_destino` AS `ciudad_destino`, `p`.`direccion_entrega` AS `direccion_entrega`, `p`.`link_pedido` AS `link_pedido`, `p`.`link_factura` AS `link_factura`, `p`.`estado_actual` AS `estado_actual`, `p`.`codigo_qr` AS `codigo_qr`, `p`.`confirmado_qr` AS `confirmado_qr`, `p`.`fecha_confirmacion_qr` AS `fecha_confirmacion_qr`, `p`.`observaciones` AS `observaciones`, `p`.`fecha_creacion` AS `fecha_creacion`, `p`.`fecha_actualizacion` AS `fecha_actualizacion` FROM (((`pedidos` `p` join `usuarios` `c` on((`p`.`cliente_id` = `c`.`id`))) join `usuarios` `v` on((`p`.`vendedor_id` = `v`.`id`))) left join `transportadoras` `t` on((`p`.`transportadora_id` = `t`.`id`))) ;

-- --------------------------------------------------------

--
-- Estructura para la vista `vista_stats_vendedor`
--
DROP TABLE IF EXISTS `vista_stats_vendedor`;

CREATE ALGORITHM=UNDEFINED DEFINER=`umt7dkja9kucodwm`@`%` SQL SECURITY DEFINER VIEW `vista_stats_vendedor`  AS SELECT `v`.`id` AS `vendedor_id`, `v`.`nombre` AS `vendedor_nombre`, count(`p`.`id`) AS `total_pedidos`, sum((case when (`p`.`estado_actual` = 'pendiente') then 1 else 0 end)) AS `pedidos_pendientes`, sum((case when (`p`.`estado_actual` in ('recibido','en_proceso','facturado')) then 1 else 0 end)) AS `pedidos_en_proceso`, sum((case when (`p`.`estado_actual` in ('entregado_transportadora','en_transito')) then 1 else 0 end)) AS `pedidos_en_camino`, sum((case when (`p`.`estado_actual` in ('entregado_cliente','confirmado_qr')) then 1 else 0 end)) AS `pedidos_entregados`, sum((case when (`p`.`confirmado_qr` = 1) then 1 else 0 end)) AS `pedidos_confirmados_qr` FROM (`usuarios` `v` left join `pedidos` `p` on((`v`.`id` = `p`.`vendedor_id`))) WHERE (`v`.`rol` = 'vendedor') GROUP BY `v`.`id`, `v`.`nombre` ;

--
-- Restricciones para tablas volcadas
--

--
-- Filtros para la tabla `codigos_qr`
--
ALTER TABLE `codigos_qr`
  ADD CONSTRAINT `codigos_qr_ibfk_1` FOREIGN KEY (`pedido_id`) REFERENCES `pedidos` (`id`) ON DELETE CASCADE;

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
  ADD CONSTRAINT `pedidos_ibfk_2` FOREIGN KEY (`vendedor_id`) REFERENCES `usuarios` (`id`),
  ADD CONSTRAINT `pedidos_ibfk_3` FOREIGN KEY (`transportadora_id`) REFERENCES `transportadoras` (`id`) ON DELETE SET NULL;

--
-- Filtros para la tabla `usuarios`
--
ALTER TABLE `usuarios`
  ADD CONSTRAINT `usuarios_ibfk_1` FOREIGN KEY (`vendedor_asignado_id`) REFERENCES `usuarios` (`id`) ON DELETE SET NULL;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
