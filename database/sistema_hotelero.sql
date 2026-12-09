-- ============================================================
-- Hotel Solaris - Esquema completo de la base de datos
-- Base de datos: sistema_hotelero
-- Motor: MySQL/MariaDB 10.4+
-- ============================================================

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";
SET NAMES utf8mb4;

-- Crear base de datos si no existe
CREATE DATABASE IF NOT EXISTS `sistema_hotelero` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE `sistema_hotelero`;

-- ============================================================
-- 1. CREACION DE TABLAS (en orden de dependencias)
-- ============================================================

CREATE TABLE `roles` (
  `id_rol` int(11) NOT NULL AUTO_INCREMENT,
  `nombre_rol` varchar(50) NOT NULL,
  `descripcion` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id_rol`),
  UNIQUE KEY `nombre_rol` (`nombre_rol`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Roles del sistema: Administrador, Recepcionista, Supervisor';

CREATE TABLE `usuarios` (
  `id_usuario` int(11) NOT NULL AUTO_INCREMENT,
  `nombre_usuario` varchar(50) NOT NULL,
  `contrasena_hash` varchar(255) NOT NULL,
  `primer_nombre` varchar(50) NOT NULL,
  `segundo_nombre` varchar(50) DEFAULT NULL,
  `primer_apellido` varchar(50) NOT NULL,
  `segundo_apellido` varchar(50) DEFAULT NULL,
  `correo_electronico` varchar(100) DEFAULT NULL,
  `id_rol` int(11) NOT NULL,
  `activo` tinyint(1) NOT NULL DEFAULT 1,
  `fecha_creacion` datetime NOT NULL DEFAULT current_timestamp(),
  `ultimo_acceso` datetime DEFAULT NULL,
  PRIMARY KEY (`id_usuario`),
  UNIQUE KEY `nombre_usuario` (`nombre_usuario`),
  UNIQUE KEY `correo_electronico` (`correo_electronico`),
  KEY `fk_usuarios_rol` (`id_rol`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Usuarios internos del sistema (login, roles y permisos)';

CREATE TABLE `estados_habitacion` (
  `id_estado_habitacion` int(11) NOT NULL AUTO_INCREMENT,
  `nombre_estado` varchar(30) NOT NULL,
  PRIMARY KEY (`id_estado_habitacion`),
  UNIQUE KEY `nombre_estado` (`nombre_estado`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Catálogo: Disponible, Reservada, Ocupada, En mantenimiento';

CREATE TABLE `estados_reserva` (
  `id_estado_reserva` int(11) NOT NULL AUTO_INCREMENT,
  `nombre_estado` varchar(30) NOT NULL,
  PRIMARY KEY (`id_estado_reserva`),
  UNIQUE KEY `nombre_estado` (`nombre_estado`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Catálogo: Pendiente, Confirmada, Cancelada, En curso, Finalizada';

CREATE TABLE `tipos_habitacion` (
  `id_tipo_habitacion` int(11) NOT NULL AUTO_INCREMENT,
  `nombre_tipo` varchar(50) NOT NULL,
  `descripcion` varchar(255) DEFAULT NULL,
  `capacidad_maxima` int(11) NOT NULL,
  `precio_base` decimal(10,2) NOT NULL,
  PRIMARY KEY (`id_tipo_habitacion`),
  UNIQUE KEY `nombre_tipo` (`nombre_tipo`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

CREATE TABLE `metodos_pago` (
  `id_metodo_pago` int(11) NOT NULL AUTO_INCREMENT,
  `nombre_metodo` varchar(30) NOT NULL,
  PRIMARY KEY (`id_metodo_pago`),
  UNIQUE KEY `nombre_metodo` (`nombre_metodo`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Catálogo: Efectivo, Tarjeta de crédito, Tarjeta de débito, Transferencia bancaria';

CREATE TABLE `pais` (
  `id_pais` int(11) NOT NULL AUTO_INCREMENT,
  `codigo_iso` char(2) NOT NULL,
  `nombre` varchar(100) NOT NULL,
  PRIMARY KEY (`id_pais`),
  UNIQUE KEY `codigo_iso` (`codigo_iso`),
  UNIQUE KEY `nombre` (`nombre`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `clientes` (
  `id_cliente` int(11) NOT NULL AUTO_INCREMENT,
  `nombre` varchar(50) NOT NULL,
  `apellido` varchar(50) NOT NULL,
  `documento_identidad` varchar(30) NOT NULL,
  `id_pais` int(11) DEFAULT NULL,
  `nacionalidad` varchar(50) DEFAULT NULL,
  `telefono` varchar(20) DEFAULT NULL,
  `correo_electronico` varchar(100) DEFAULT NULL,
  `direccion` varchar(200) DEFAULT NULL,
  `fecha_registro` datetime NOT NULL DEFAULT current_timestamp(),
  `activo` tinyint(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (`id_cliente`),
  UNIQUE KEY `documento_identidad` (`documento_identidad`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Huéspedes registrados en el hotel';

CREATE TABLE `habitaciones` (
  `id_habitacion` int(11) NOT NULL AUTO_INCREMENT,
  `numero_habitacion` varchar(10) NOT NULL,
  `id_tipo_habitacion` int(11) NOT NULL,
  `capacidad` int(11) NOT NULL,
  `precio_noche` decimal(10,2) NOT NULL,
  `id_estado_habitacion` int(11) NOT NULL DEFAULT 1,
  `activo` tinyint(1) NOT NULL DEFAULT 1,
  `descripcion` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id_habitacion`),
  UNIQUE KEY `numero_habitacion` (`numero_habitacion`),
  KEY `fk_habitaciones_tipo` (`id_tipo_habitacion`),
  KEY `fk_habitaciones_estado` (`id_estado_habitacion`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

CREATE TABLE `servicios` (
  `id_servicio` int(11) NOT NULL AUTO_INCREMENT,
  `nombre_servicio` varchar(50) NOT NULL,
  `descripcion` varchar(255) DEFAULT NULL,
  `precio` decimal(10,2) NOT NULL,
  `activo` tinyint(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (`id_servicio`),
  UNIQUE KEY `nombre_servicio` (`nombre_servicio`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

CREATE TABLE `reservas` (
  `id_reserva` int(11) NOT NULL AUTO_INCREMENT,
  `id_cliente` int(11) NOT NULL,
  `fecha_entrada` date NOT NULL,
  `fecha_salida` date NOT NULL,
  `cantidad_huespedes` int(11) NOT NULL,
  `descuento` decimal(10,2) NOT NULL DEFAULT 0.00,
  `impuestos` decimal(10,2) NOT NULL DEFAULT 0.00,
  `subtotal` decimal(10,2) NOT NULL DEFAULT 0.00,
  `total` decimal(10,2) NOT NULL DEFAULT 0.00,
  `id_estado_reserva` int(11) NOT NULL DEFAULT 1,
  `observaciones` varchar(500) DEFAULT NULL,
  `fecha_creacion` datetime NOT NULL DEFAULT current_timestamp(),
  `id_usuario_registro` int(11) DEFAULT NULL,
  `fecha_hora_checkin` datetime DEFAULT NULL,
  `id_usuario_checkin` int(11) DEFAULT NULL,
  `fecha_hora_checkout` datetime DEFAULT NULL,
  `id_usuario_checkout` int(11) DEFAULT NULL,
  PRIMARY KEY (`id_reserva`),
  KEY `fk_reservas_cliente` (`id_cliente`),
  KEY `fk_reservas_estado` (`id_estado_reserva`),
  KEY `fk_reservas_usu_reg` (`id_usuario_registro`),
  KEY `fk_reservas_usu_ci` (`id_usuario_checkin`),
  KEY `fk_reservas_usu_co` (`id_usuario_checkout`),
  KEY `idx_reservas_fechas` (`fecha_entrada`,`fecha_salida`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

CREATE TABLE `detalle_reserva` (
  `id_detalle_reserva` int(11) NOT NULL AUTO_INCREMENT,
  `id_reserva` int(11) NOT NULL,
  `id_habitacion` int(11) NOT NULL,
  `tarifa_noche` decimal(10,2) NOT NULL,
  `cantidad_noches` int(11) NOT NULL,
  `subtotal_habitacion` decimal(10,2) NOT NULL,
  PRIMARY KEY (`id_detalle_reserva`),
  UNIQUE KEY `uq_reserva_habitacion` (`id_reserva`,`id_habitacion`),
  KEY `idx_detres_habitacion` (`id_habitacion`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

CREATE TABLE `detalle_servicios` (
  `id_detalle_servicio` int(11) NOT NULL AUTO_INCREMENT,
  `id_reserva` int(11) NOT NULL,
  `id_servicio` int(11) NOT NULL,
  `cantidad` int(11) NOT NULL DEFAULT 1,
  `precio_unitario` decimal(10,2) NOT NULL,
  `subtotal` decimal(10,2) NOT NULL,
  `fecha_registro` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id_detalle_servicio`),
  KEY `fk_detserv_reserva` (`id_reserva`),
  KEY `fk_detserv_servicio` (`id_servicio`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

CREATE TABLE `pagos` (
  `id_pago` int(11) NOT NULL AUTO_INCREMENT,
  `id_reserva` int(11) NOT NULL,
  `fecha_pago` datetime NOT NULL DEFAULT current_timestamp(),
  `monto` decimal(10,2) NOT NULL,
  `id_metodo_pago` int(11) NOT NULL,
  `id_usuario_registro` int(11) DEFAULT NULL,
  `justificacion_excedente` varchar(255) DEFAULT NULL COMMENT 'Obligatorio solo si el pago supera el saldo pendiente de la reserva',
  PRIMARY KEY (`id_pago`),
  KEY `fk_pagos_reserva` (`id_reserva`),
  KEY `fk_pagos_metodo` (`id_metodo_pago`),
  KEY `fk_pagos_usuario` (`id_usuario_registro`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

CREATE TABLE `auditoria` (
  `id_auditoria` int(11) NOT NULL AUTO_INCREMENT,
  `id_usuario` int(11) DEFAULT NULL,
  `accion` varchar(100) NOT NULL,
  `tabla_afectada` varchar(50) DEFAULT NULL,
  `id_registro_afectado` int(11) DEFAULT NULL,
  `detalle` varchar(500) DEFAULT NULL,
  `fecha_hora` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id_auditoria`),
  KEY `fk_auditoria_usuario` (`id_usuario`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Bitácora de operaciones importantes realizadas por los usuarios';

-- ============================================================
-- 2. DATOS INICIALES - CATALOGOS
-- ============================================================

INSERT INTO `roles` (`id_rol`, `nombre_rol`, `descripcion`) VALUES
(1, 'Administrador', 'Acceso total al sistema'),
(2, 'Recepcionista', 'Clientes, habitaciones, reservas, check-in/out, pagos y consultas'),
(3, 'Supervisor', 'Consultas, reportes y estadisticas');

INSERT INTO `estados_habitacion` (`id_estado_habitacion`, `nombre_estado`) VALUES
(1, 'Disponible'),
(2, 'Reservada'),
(3, 'Ocupada'),
(4, 'En mantenimiento');

INSERT INTO `estados_reserva` (`id_estado_reserva`, `nombre_estado`) VALUES
(1, 'Pendiente'),
(2, 'Confirmada'),
(3, 'Cancelada'),
(4, 'En curso'),
(5, 'Finalizada');

INSERT INTO `tipos_habitacion` (`id_tipo_habitacion`, `nombre_tipo`, `descripcion`, `capacidad_maxima`, `precio_base`) VALUES
(1, 'Sencilla', 'Habitación individual con una cama', 1, 45.00),
(2, 'Doble', 'Habitación con dos camas o cama matrimonial', 2, 65.00),
(3, 'Suite', 'Habitación amplia con sala privada', 4, 120.00),
(4, 'Familiar', 'Habitación para grupos familiares', 6, 150.00);

INSERT INTO `metodos_pago` (`id_metodo_pago`, `nombre_metodo`) VALUES
(1, 'Efectivo'),
(2, 'Tarjeta de crédito'),
(3, 'Tarjeta de débito'),
(4, 'Transferencia bancaria');

INSERT INTO `servicios` (`id_servicio`, `nombre_servicio`, `descripcion`, `precio`, `activo`) VALUES
(1, 'Desayuno', 'Desayuno buffet incluido por día', 8.00, 1),
(2, 'Estacionamiento', 'Espacio de parqueo por día', 5.00, 1),
(3, 'Servicio de lavandería', 'Lavado y planchado de ropa', 12.00, 1),
(4, 'Servicio a la habitación', 'Entrega de alimentos en la habitación', 10.00, 1),
(5, 'Transporte', 'Traslado desde/hacia el aeropuerto', 25.00, 1),
(6, 'Minibar', 'Consumo de minibar', 15.00, 1);

-- Catalogo mundial de paises
INSERT INTO `pais` (`codigo_iso`, `nombre`) VALUES
('AF','Afganistán'),('AL','Albania'),('DE','Alemania'),('AD','Andorra'),('AO','Angola'),('AG','Antigua y Barbuda'),('SA','Arabia Saudita'),('DZ','Argelia'),('AR','Argentina'),('AM','Armenia'),('AU','Australia'),('AT','Austria'),('AZ','Azerbaiyán'),('BS','Bahamas'),('BH','Baréin'),('BD','Bangladés'),('BB','Barbados'),('BE','Bélgica'),('BZ','Belice'),('BJ','Benín'),('BY','Bielorrusia'),('MM','Birmania'),('BO','Bolivia'),('BA','Bosnia y Herzegovina'),('BW','Botsuana'),('BR','Brasil'),('BN','Brunéi'),('BG','Bulgaria'),('BF','Burkina Faso'),('BI','Burundi'),('BT','Bután'),('CV','Cabo Verde'),('KH','Camboya'),('CM','Camerún'),('CA','Canadá'),('QA','Catar'),('TD','Chad'),('CL','Chile'),('CN','China'),('CY','Chipre'),('CO','Colombia'),('KM','Comoras'),('CG','Congo'),('CD','Congo Democrático'),('KP','Corea del Norte'),('KR','Corea del Sur'),('CI','Costa de Marfil'),('CR','Costa Rica'),('HR','Croacia'),('CU','Cuba'),('DK','Dinamarca'),('DM','Dominica'),('EC','Ecuador'),('EG','Egipto'),('SV','El Salvador'),('AE','Emiratos Árabes Unidos'),('ER','Eritrea'),('SK','Eslovaquia'),('SI','Eslovenia'),('ES','España'),('US','Estados Unidos'),('EE','Estonia'),('SZ','Esuatini'),('ET','Etiopía'),('PH','Filipinas'),('FI','Finlandia'),('FJ','Fiyi'),('FR','Francia'),('GA','Gabón'),('GM','Gambia'),('GE','Georgia'),('GH','Ghana'),('GD','Granada'),('GR','Grecia'),('GT','Guatemala'),('GY','Guyana'),('GN','Guinea'),('GW','Guinea-Bisáu'),('GQ','Guinea Ecuatorial'),('HT','Haití'),('HN','Honduras'),('HU','Hungría'),('IN','India'),('ID','Indonesia'),('IQ','Irak'),('IR','Irán'),('IE','Irlanda'),('IS','Islandia'),('MH','Islas Marshall'),('SB','Islas Salomón'),('IL','Israel'),('IT','Italia'),('JM','Jamaica'),('JP','Japón'),('JO','Jordania'),('KZ','Kazajistán'),('KE','Kenia'),('KG','Kirguistán'),('KI','Kiribati'),('KW','Kuwait'),('LA','Laos'),('LS','Lesoto'),('LV','Letonia'),('LB','Líbano'),('LR','Liberia'),('LY','Libia'),('LI','Liechtenstein'),('LT','Lituania'),('LU','Luxemburgo'),('MK','Macedonia del Norte'),('MG','Madagascar'),('MY','Malasia'),('MW','Malaui'),('MV','Maldivas'),('ML','Mali'),('MT','Malta'),('MA','Marruecos'),('MU','Mauricio'),('MR','Mauritania'),('MX','México'),('FM','Micronesia'),('MD','Moldavia'),('MC','Mónaco'),('MN','Mongolia'),('ME','Montenegro'),('MZ','Mozambique'),('NA','Namibia'),('NR','Nauru'),('NP','Nepal'),('NI','Nicaragua'),('NE','Níger'),('NG','Nigeria'),('NO','Noruega'),('NZ','Nueva Zelanda'),('OM','Omán'),('NL','Países Bajos'),('PK','Pakistán'),('PW','Palaos'),('PA','Panamá'),('PG','Papúa Nueva Guinea'),('PY','Paraguay'),('PE','Perú'),('PL','Polonia'),('PT','Portugal'),('GB','Reino Unido'),('CF','República Centroafricana'),('CZ','República Checa'),('DO','República Dominicana'),('RW','Ruanda'),('RO','Rumanía'),('RU','Rusia'),('WS','Samoa'),('KN','San Cristóbal y Nieves'),('SM','San Marino'),('VC','San Vicente y las Granadinas'),('LC','Santa Lucía'),('ST','Santo Tomé y Príncipe'),('SN','Senegal'),('RS','Serbia'),('SC','Seychelles'),('SL','Sierra Leona'),('SG','Singapur'),('SY','Siria'),('SO','Somalia'),('LK','Sri Lanka'),('ZA','Sudáfrica'),('SD','Sudán'),('SS','Sudán del Sur'),('SE','Suecia'),('CH','Suiza'),('SR','Surinam'),('TH','Tailandia'),('TW','Taiwán'),('TJ','Tayikistán'),('TZ','Tanzanía'),('TL','Timor Oriental'),('TG','Togo'),('TO','Tonga'),('TT','Trinidad y Tobago'),('TN','Túnez'),('TM','Turkmenistán'),('TR','Turquía'),('TV','Tuvalu'),('UA','Ucrania'),('UG','Uganda'),('UY','Uruguay'),('UZ','Uzbekistán'),('VU','Vanuatu'),('VA','Vaticano'),('VE','Venezuela'),('VN','Vietnam'),('YE','Yemen'),('DJ','Yibuti'),('ZM','Zambia'),('ZW','Zimbabue')
ON DUPLICATE KEY UPDATE nombre = VALUES(nombre);

-- ============================================================
-- 3. VISTAS
-- ============================================================

DROP TABLE IF EXISTS `vista_disponibilidad_habitaciones`;
CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `vista_disponibilidad_habitaciones` AS
SELECT `h`.`id_habitacion` AS `id_habitacion`,
       `h`.`numero_habitacion` AS `numero_habitacion`,
       `th`.`nombre_tipo` AS `nombre_tipo`,
       `h`.`capacidad` AS `capacidad`,
       `h`.`precio_noche` AS `precio_noche`,
       `eh`.`nombre_estado` AS `estado_actual`
FROM ((`habitaciones` `h`
  JOIN `tipos_habitacion` `th` ON(`th`.`id_tipo_habitacion` = `h`.`id_tipo_habitacion`))
  JOIN `estados_habitacion` `eh` ON(`eh`.`id_estado_habitacion` = `h`.`id_estado_habitacion`));

DROP TABLE IF EXISTS `vista_resumen_habitaciones`;
CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `vista_resumen_habitaciones` AS
SELECT `eh`.`nombre_estado` AS `nombre_estado`,
       count(0) AS `cantidad`
FROM (`habitaciones` `h`
  JOIN `estados_habitacion` `eh` ON(`eh`.`id_estado_habitacion` = `h`.`id_estado_habitacion`))
GROUP BY `eh`.`nombre_estado`;

DROP TABLE IF EXISTS `vista_saldo_reservas`;
CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `vista_saldo_reservas` AS
SELECT `r`.`id_reserva` AS `id_reserva`,
       `c`.`nombre` AS `nombre`,
       `c`.`apellido` AS `apellido`,
       `r`.`total` AS `total`,
       ifnull(sum(`p`.`monto`),0) AS `total_pagado`,
       `r`.`total` - ifnull(sum(`p`.`monto`),0) AS `saldo_pendiente`,
       `er`.`nombre_estado` AS `estado_reserva`
FROM (((`reservas` `r`
  JOIN `clientes` `c` ON(`c`.`id_cliente` = `r`.`id_cliente`))
  JOIN `estados_reserva` `er` ON(`er`.`id_estado_reserva` = `r`.`id_estado_reserva`))
  LEFT JOIN `pagos` `p` ON(`p`.`id_reserva` = `r`.`id_reserva`))
GROUP BY `r`.`id_reserva`, `c`.`nombre`, `c`.`apellido`, `r`.`total`, `er`.`nombre_estado`;

-- ============================================================
-- 4. TRIGGERS
-- ============================================================

-- --- Triggers sobre detalle_reserva ---

DELIMITER $$
CREATE TRIGGER `trg_detres_after_insert` AFTER INSERT ON `detalle_reserva` FOR EACH ROW BEGIN
    UPDATE reservas r
       SET subtotal = IFNULL((SELECT SUM(subtotal_habitacion) FROM detalle_reserva WHERE id_reserva = NEW.id_reserva), 0.00) + IFNULL((SELECT SUM(subtotal) FROM detalle_servicios WHERE id_reserva = NEW.id_reserva), 0.00),
           impuestos = ROUND((IFNULL((SELECT SUM(subtotal_habitacion) FROM detalle_reserva WHERE id_reserva = NEW.id_reserva), 0.00) + IFNULL((SELECT SUM(subtotal) FROM detalle_servicios WHERE id_reserva = NEW.id_reserva), 0.00)) * 0.07, 2),
           total = GREATEST(0.00, (IFNULL((SELECT SUM(subtotal_habitacion) FROM detalle_reserva WHERE id_reserva = NEW.id_reserva), 0.00) + IFNULL((SELECT SUM(subtotal) FROM detalle_servicios WHERE id_reserva = NEW.id_reserva), 0.00)) + ROUND((IFNULL((SELECT SUM(subtotal_habitacion) FROM detalle_reserva WHERE id_reserva = NEW.id_reserva), 0.00) + IFNULL((SELECT SUM(subtotal) FROM detalle_servicios WHERE id_reserva = NEW.id_reserva), 0.00)) * 0.07, 2) - IFNULL(r.descuento, 0.00))
     WHERE r.id_reserva = NEW.id_reserva;
END
$$
DELIMITER ;

DELIMITER $$
CREATE TRIGGER `trg_detres_after_update` AFTER UPDATE ON `detalle_reserva` FOR EACH ROW BEGIN
    UPDATE reservas r
       SET subtotal = IFNULL((SELECT SUM(subtotal_habitacion) FROM detalle_reserva WHERE id_reserva = NEW.id_reserva), 0.00) + IFNULL((SELECT SUM(subtotal) FROM detalle_servicios WHERE id_reserva = NEW.id_reserva), 0.00),
           impuestos = ROUND((IFNULL((SELECT SUM(subtotal_habitacion) FROM detalle_reserva WHERE id_reserva = NEW.id_reserva), 0.00) + IFNULL((SELECT SUM(subtotal) FROM detalle_servicios WHERE id_reserva = NEW.id_reserva), 0.00)) * 0.07, 2),
           total = GREATEST(0.00, (IFNULL((SELECT SUM(subtotal_habitacion) FROM detalle_reserva WHERE id_reserva = NEW.id_reserva), 0.00) + IFNULL((SELECT SUM(subtotal) FROM detalle_servicios WHERE id_reserva = NEW.id_reserva), 0.00)) + ROUND((IFNULL((SELECT SUM(subtotal_habitacion) FROM detalle_reserva WHERE id_reserva = NEW.id_reserva), 0.00) + IFNULL((SELECT SUM(subtotal) FROM detalle_servicios WHERE id_reserva = NEW.id_reserva), 0.00)) * 0.07, 2) - IFNULL(r.descuento, 0.00))
     WHERE r.id_reserva = NEW.id_reserva;
END
$$
DELIMITER ;

DELIMITER $$
CREATE TRIGGER `trg_detres_after_delete` AFTER DELETE ON `detalle_reserva` FOR EACH ROW BEGIN
    UPDATE reservas r
       SET subtotal = IFNULL((SELECT SUM(subtotal_habitacion) FROM detalle_reserva WHERE id_reserva = OLD.id_reserva), 0.00) + IFNULL((SELECT SUM(subtotal) FROM detalle_servicios WHERE id_reserva = OLD.id_reserva), 0.00),
           impuestos = ROUND((IFNULL((SELECT SUM(subtotal_habitacion) FROM detalle_reserva WHERE id_reserva = OLD.id_reserva), 0.00) + IFNULL((SELECT SUM(subtotal) FROM detalle_servicios WHERE id_reserva = OLD.id_reserva), 0.00)) * 0.07, 2),
           total = GREATEST(0.00, (IFNULL((SELECT SUM(subtotal_habitacion) FROM detalle_reserva WHERE id_reserva = OLD.id_reserva), 0.00) + IFNULL((SELECT SUM(subtotal) FROM detalle_servicios WHERE id_reserva = OLD.id_reserva), 0.00)) + ROUND((IFNULL((SELECT SUM(subtotal_habitacion) FROM detalle_reserva WHERE id_reserva = OLD.id_reserva), 0.00) + IFNULL((SELECT SUM(subtotal) FROM detalle_servicios WHERE id_reserva = OLD.id_reserva), 0.00)) * 0.07, 2) - IFNULL(r.descuento, 0.00))
     WHERE r.id_reserva = OLD.id_reserva;
END
$$
DELIMITER ;

DELIMITER $$
CREATE TRIGGER `trg_detres_valida_antes_insertar` BEFORE INSERT ON `detalle_reserva` FOR EACH ROW BEGIN
    DECLARE v_fecha_entrada DATE;
    DECLARE v_fecha_salida DATE;
    DECLARE v_id_estado_hab INT;
    DECLARE v_id_mantenimiento INT;
    DECLARE v_conflictos INT DEFAULT 0;

    SELECT fecha_entrada, fecha_salida
      INTO v_fecha_entrada, v_fecha_salida
      FROM reservas WHERE id_reserva = NEW.id_reserva;

    SELECT id_estado_habitacion INTO v_id_estado_hab
      FROM habitaciones WHERE id_habitacion = NEW.id_habitacion;

    SELECT id_estado_habitacion INTO v_id_mantenimiento
      FROM estados_habitacion WHERE nombre_estado = 'En mantenimiento';

    IF v_id_estado_hab = v_id_mantenimiento THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No se puede reservar una habitacion en mantenimiento.';
    END IF;

    SELECT COUNT(*) INTO v_conflictos
      FROM detalle_reserva dr
      INNER JOIN reservas r ON r.id_reserva = dr.id_reserva
      INNER JOIN estados_reserva er ON er.id_estado_reserva = r.id_estado_reserva
      WHERE dr.id_habitacion = NEW.id_habitacion
        AND er.nombre_estado IN ('Pendiente', 'Confirmada', 'En curso')
        AND r.fecha_entrada < v_fecha_salida
        AND r.fecha_salida   > v_fecha_entrada;

    IF v_conflictos > 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'La habitacion ya tiene una reserva activa en ese rango de fechas.';
    END IF;

    IF NEW.cantidad_noches IS NULL OR NEW.cantidad_noches = 0 THEN
        SET NEW.cantidad_noches = DATEDIFF(v_fecha_salida, v_fecha_entrada);
    END IF;
    IF NEW.subtotal_habitacion IS NULL OR NEW.subtotal_habitacion = 0 THEN
        SET NEW.subtotal_habitacion = NEW.tarifa_noche * NEW.cantidad_noches;
    END IF;
END
$$
DELIMITER ;

DELIMITER $$
CREATE TRIGGER `trg_detres_valida_antes_actualizar` BEFORE UPDATE ON `detalle_reserva` FOR EACH ROW BEGIN
    DECLARE v_fecha_entrada DATE;
    DECLARE v_fecha_salida DATE;
    DECLARE v_conflictos INT DEFAULT 0;

    SELECT fecha_entrada, fecha_salida
      INTO v_fecha_entrada, v_fecha_salida
      FROM reservas WHERE id_reserva = NEW.id_reserva;

    SELECT COUNT(*) INTO v_conflictos
      FROM detalle_reserva dr
      INNER JOIN reservas r ON r.id_reserva = dr.id_reserva
      INNER JOIN estados_reserva er ON er.id_estado_reserva = r.id_estado_reserva
      WHERE dr.id_habitacion = NEW.id_habitacion
        AND dr.id_detalle_reserva <> NEW.id_detalle_reserva
        AND er.nombre_estado IN ('Pendiente', 'Confirmada', 'En curso')
        AND r.fecha_entrada < v_fecha_salida
        AND r.fecha_salida   > v_fecha_entrada;

    IF v_conflictos > 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'La habitacion ya tiene una reserva activa en ese rango de fechas.';
    END IF;
END
$$
DELIMITER ;

-- --- Triggers sobre detalle_servicios ---

DELIMITER $$
CREATE TRIGGER `trg_detserv_after_insert` AFTER INSERT ON `detalle_servicios` FOR EACH ROW BEGIN
    UPDATE reservas r
       SET subtotal = IFNULL((SELECT SUM(subtotal_habitacion) FROM detalle_reserva WHERE id_reserva = NEW.id_reserva), 0.00) + IFNULL((SELECT SUM(subtotal) FROM detalle_servicios WHERE id_reserva = NEW.id_reserva), 0.00),
           impuestos = ROUND((IFNULL((SELECT SUM(subtotal_habitacion) FROM detalle_reserva WHERE id_reserva = NEW.id_reserva), 0.00) + IFNULL((SELECT SUM(subtotal) FROM detalle_servicios WHERE id_reserva = NEW.id_reserva), 0.00)) * 0.07, 2),
           total = GREATEST(0.00, (IFNULL((SELECT SUM(subtotal_habitacion) FROM detalle_reserva WHERE id_reserva = NEW.id_reserva), 0.00) + IFNULL((SELECT SUM(subtotal) FROM detalle_servicios WHERE id_reserva = NEW.id_reserva), 0.00)) + ROUND((IFNULL((SELECT SUM(subtotal_habitacion) FROM detalle_reserva WHERE id_reserva = NEW.id_reserva), 0.00) + IFNULL((SELECT SUM(subtotal) FROM detalle_servicios WHERE id_reserva = NEW.id_reserva), 0.00)) * 0.07, 2) - IFNULL(r.descuento, 0.00))
     WHERE r.id_reserva = NEW.id_reserva;
END
$$
DELIMITER ;

DELIMITER $$
CREATE TRIGGER `trg_detserv_after_update` AFTER UPDATE ON `detalle_servicios` FOR EACH ROW BEGIN
    UPDATE reservas r
       SET subtotal = IFNULL((SELECT SUM(subtotal_habitacion) FROM detalle_reserva WHERE id_reserva = NEW.id_reserva), 0.00) + IFNULL((SELECT SUM(subtotal) FROM detalle_servicios WHERE id_reserva = NEW.id_reserva), 0.00),
           impuestos = ROUND((IFNULL((SELECT SUM(subtotal_habitacion) FROM detalle_reserva WHERE id_reserva = NEW.id_reserva), 0.00) + IFNULL((SELECT SUM(subtotal) FROM detalle_servicios WHERE id_reserva = NEW.id_reserva), 0.00)) * 0.07, 2),
           total = GREATEST(0.00, (IFNULL((SELECT SUM(subtotal_habitacion) FROM detalle_reserva WHERE id_reserva = NEW.id_reserva), 0.00) + IFNULL((SELECT SUM(subtotal) FROM detalle_servicios WHERE id_reserva = NEW.id_reserva), 0.00)) + ROUND((IFNULL((SELECT SUM(subtotal_habitacion) FROM detalle_reserva WHERE id_reserva = NEW.id_reserva), 0.00) + IFNULL((SELECT SUM(subtotal) FROM detalle_servicios WHERE id_reserva = NEW.id_reserva), 0.00)) * 0.07, 2) - IFNULL(r.descuento, 0.00))
     WHERE r.id_reserva = NEW.id_reserva;
END
$$
DELIMITER ;

DELIMITER $$
CREATE TRIGGER `trg_detserv_after_delete` AFTER DELETE ON `detalle_servicios` FOR EACH ROW BEGIN
    UPDATE reservas r
       SET subtotal = IFNULL((SELECT SUM(subtotal_habitacion) FROM detalle_reserva WHERE id_reserva = OLD.id_reserva), 0.00) + IFNULL((SELECT SUM(subtotal) FROM detalle_servicios WHERE id_reserva = OLD.id_reserva), 0.00),
           impuestos = ROUND((IFNULL((SELECT SUM(subtotal_habitacion) FROM detalle_reserva WHERE id_reserva = OLD.id_reserva), 0.00) + IFNULL((SELECT SUM(subtotal) FROM detalle_servicios WHERE id_reserva = OLD.id_reserva), 0.00)) * 0.07, 2),
           total = GREATEST(0.00, (IFNULL((SELECT SUM(subtotal_habitacion) FROM detalle_reserva WHERE id_reserva = OLD.id_reserva), 0.00) + IFNULL((SELECT SUM(subtotal) FROM detalle_servicios WHERE id_reserva = OLD.id_reserva), 0.00)) + ROUND((IFNULL((SELECT SUM(subtotal_habitacion) FROM detalle_reserva WHERE id_reserva = OLD.id_reserva), 0.00) + IFNULL((SELECT SUM(subtotal) FROM detalle_servicios WHERE id_reserva = OLD.id_reserva), 0.00)) * 0.07, 2) - IFNULL(r.descuento, 0.00))
     WHERE r.id_reserva = OLD.id_reserva;
END
$$
DELIMITER ;

-- --- Trigger sobre pagos ---

DELIMITER $$
CREATE TRIGGER `trg_pagos_valida_saldo` BEFORE INSERT ON `pagos` FOR EACH ROW BEGIN
    DECLARE v_total DECIMAL(10,2);
    DECLARE v_pagado DECIMAL(10,2);
    DECLARE v_saldo DECIMAL(10,2);

    SELECT total INTO v_total FROM reservas WHERE id_reserva = NEW.id_reserva;
    SELECT IFNULL(SUM(monto), 0) INTO v_pagado FROM pagos WHERE id_reserva = NEW.id_reserva;
    SET v_saldo = v_total - v_pagado;

    IF NEW.monto > v_saldo AND (NEW.justificacion_excedente IS NULL OR NEW.justificacion_excedente = '') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'El pago supera el saldo pendiente y no tiene justificacion.';
    END IF;
END
$$
DELIMITER ;

-- ============================================================
-- 5. AUTO_INCREMENT
-- ============================================================

ALTER TABLE `roles`
  MODIFY `id_rol` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

ALTER TABLE `usuarios`
  MODIFY `id_usuario` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

ALTER TABLE `estados_habitacion`
  MODIFY `id_estado_habitacion` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

ALTER TABLE `estados_reserva`
  MODIFY `id_estado_reserva` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

ALTER TABLE `tipos_habitacion`
  MODIFY `id_tipo_habitacion` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

ALTER TABLE `metodos_pago`
  MODIFY `id_metodo_pago` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

ALTER TABLE `pais`
  MODIFY `id_pais` int(11) NOT NULL AUTO_INCREMENT;

ALTER TABLE `clientes`
  MODIFY `id_cliente` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

ALTER TABLE `habitaciones`
  MODIFY `id_habitacion` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

ALTER TABLE `servicios`
  MODIFY `id_servicio` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

ALTER TABLE `reservas`
  MODIFY `id_reserva` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

ALTER TABLE `detalle_reserva`
  MODIFY `id_detalle_reserva` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

ALTER TABLE `detalle_servicios`
  MODIFY `id_detalle_servicio` int(11) NOT NULL AUTO_INCREMENT;

ALTER TABLE `pagos`
  MODIFY `id_pago` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

ALTER TABLE `auditoria`
  MODIFY `id_auditoria` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=15;

-- ============================================================
-- 6. FOREIGN KEYS
-- ============================================================

ALTER TABLE `usuarios`
  ADD CONSTRAINT `fk_usuarios_rol` FOREIGN KEY (`id_rol`) REFERENCES `roles` (`id_rol`) ON UPDATE CASCADE;

ALTER TABLE `clientes`
  ADD CONSTRAINT `fk_clientes_pais` FOREIGN KEY (`id_pais`) REFERENCES `pais` (`id_pais`) ON DELETE SET NULL ON UPDATE CASCADE;

ALTER TABLE `habitaciones`
  ADD CONSTRAINT `fk_habitaciones_tipo` FOREIGN KEY (`id_tipo_habitacion`) REFERENCES `tipos_habitacion` (`id_tipo_habitacion`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_habitaciones_estado` FOREIGN KEY (`id_estado_habitacion`) REFERENCES `estados_habitacion` (`id_estado_habitacion`) ON UPDATE CASCADE;

ALTER TABLE `reservas`
  ADD CONSTRAINT `fk_reservas_cliente` FOREIGN KEY (`id_cliente`) REFERENCES `clientes` (`id_cliente`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_reservas_estado` FOREIGN KEY (`id_estado_reserva`) REFERENCES `estados_reserva` (`id_estado_reserva`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_reservas_usu_reg` FOREIGN KEY (`id_usuario_registro`) REFERENCES `usuarios` (`id_usuario`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_reservas_usu_ci` FOREIGN KEY (`id_usuario_checkin`) REFERENCES `usuarios` (`id_usuario`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_reservas_usu_co` FOREIGN KEY (`id_usuario_checkout`) REFERENCES `usuarios` (`id_usuario`) ON DELETE SET NULL ON UPDATE CASCADE;

ALTER TABLE `detalle_reserva`
  ADD CONSTRAINT `fk_detres_reserva` FOREIGN KEY (`id_reserva`) REFERENCES `reservas` (`id_reserva`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_detres_habitacion` FOREIGN KEY (`id_habitacion`) REFERENCES `habitaciones` (`id_habitacion`) ON UPDATE CASCADE;

ALTER TABLE `detalle_servicios`
  ADD CONSTRAINT `fk_detserv_reserva` FOREIGN KEY (`id_reserva`) REFERENCES `reservas` (`id_reserva`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_detserv_servicio` FOREIGN KEY (`id_servicio`) REFERENCES `servicios` (`id_servicio`) ON UPDATE CASCADE;

ALTER TABLE `pagos`
  ADD CONSTRAINT `fk_pagos_reserva` FOREIGN KEY (`id_reserva`) REFERENCES `reservas` (`id_reserva`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_pagos_metodo` FOREIGN KEY (`id_metodo_pago`) REFERENCES `metodos_pago` (`id_metodo_pago`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_pagos_usuario` FOREIGN KEY (`id_usuario_registro`) REFERENCES `usuarios` (`id_usuario`) ON DELETE SET NULL ON UPDATE CASCADE;

ALTER TABLE `auditoria`
  ADD CONSTRAINT `fk_auditoria_usuario` FOREIGN KEY (`id_usuario`) REFERENCES `usuarios` (`id_usuario`) ON DELETE SET NULL ON UPDATE CASCADE;

COMMIT;
