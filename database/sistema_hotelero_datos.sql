-- ============================================================
-- Hotel Solaris - Datos de prueba
-- Base de datos: sistema_hotelero
-- Ejecutar DESPUES de sistema_hotelero.sql
-- ============================================================

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";
SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

USE `sistema_hotelero`;

-- ============================================================
-- USUARIOS (contrasena: admin123 para todos, hash BCrypt)
-- ============================================================

INSERT INTO `usuarios` (`id_usuario`, `nombre_usuario`, `contrasena_hash`, `primer_nombre`, `segundo_nombre`, `primer_apellido`, `segundo_apellido`, `correo_electronico`, `id_rol`, `activo`, `fecha_creacion`, `ultimo_acceso`) VALUES
(1, 'admin', '$2a$11$RW4lKwC3ynhwDdu8OUpKzOgsbrrNnsuNERGYM4R9Z0ve2GTgJlM4.', 'Administrador', NULL, 'General', NULL, 'admin@hotelsolaris.com', 1, 1, '2026-08-29 21:03:44', '2026-09-02 18:31:30'),
(2, 'recep', '$2a$11$RW4lKwC3ynhwDdu8OUpKzOgsbrrNnsuNERGYM4R9Z0ve2GTgJlM4.', 'Recepcion', NULL, 'Principal', NULL, 'recep@hotelsolaris.com', 2, 1, '2026-08-29 21:03:44', '2026-09-02 10:27:55'),
(3, 'super', '$2a$11$RW4lKwC3ynhwDdu8OUpKzOgsbrrNnsuNERGYM4R9Z0ve2GTgJlM4.', 'Supervisor', NULL, 'General', NULL, 'super@hotelsolaris.com', 3, 1, '2026-08-29 21:03:44', '2026-09-02 10:28:19');

-- ============================================================
-- CLIENTES
-- ============================================================

INSERT INTO `clientes` (`id_cliente`, `nombre`, `apellido`, `documento_identidad`, `id_pais`, `nacionalidad`, `telefono`, `correo_electronico`, `direccion`, `fecha_registro`, `activo`) VALUES
(1, 'Carlos', 'Mendez', '8-123-456', 139, 'Panamena', '6000-1111', 'carlos.mendez@gmail.com', 'Ciudad de Panama', '2026-08-29 21:03:44', 1),
(2, 'Ana', 'Rodriguez', '8-234-567', 139, 'Panamena', '6000-2222', 'ana.rodriguez@gmail.com', 'San Miguelito', '2026-08-29 21:03:44', 1),
(3, 'Laura', 'Perez', '6-345-678', 139, 'Panamena', '6000-3333', 'laura.perez@gmail.com', 'Ocu', '2026-08-29 21:03:44', 1),
(4, 'Diana', 'Pinilla', '8-213-5343', 139, 'Panamena', '6463-3233', 'diana@gmail.com', 'Nuevo Arraijan', '2026-09-01 19:17:22', 1),
(5, 'Andrea', 'Yanes', '5-312-545', 139, 'Panamena', '6000-8845', 'andrea@gmail.com', 'Vacamonte', '2026-09-01 19:20:04', 0);

-- ============================================================
-- HABITACIONES
-- ============================================================

INSERT INTO `habitaciones` (`id_habitacion`, `numero_habitacion`, `id_tipo_habitacion`, `capacidad`, `precio_noche`, `id_estado_habitacion`, `descripcion`) VALUES
(1, '101', 1, 1, 45.00, 1, 'Habitacion sencilla en primer piso'),
(2, '102', 2, 2, 65.00, 1, 'Habitacion doble con vista interna'),
(3, '201', 3, 4, 120.00, 1, 'Suite con sala privada'),
(4, '202', 4, 6, 150.00, 1, 'Habitacion familiar amplia'),
(5, '301', 2, 2, 65.00, 4, 'Habitacion doble en mantenimiento');

-- ============================================================
-- RESERVAS (ejemplo: 1 reserva finalizada con check-in/out)
-- ============================================================

INSERT INTO `reservas` (`id_reserva`, `id_cliente`, `fecha_entrada`, `fecha_salida`, `cantidad_huespedes`, `descuento`, `impuestos`, `subtotal`, `total`, `id_estado_reserva`, `observaciones`, `fecha_creacion`, `id_usuario_registro`, `fecha_hora_checkin`, `id_usuario_checkin`, `fecha_hora_checkout`, `id_usuario_checkout`) VALUES
(2, 4, '2026-09-01', '2026-09-02', 1, 0.00, 3.15, 45.00, 48.15, 5, 'Ninguna', '2026-09-01 19:31:01', 1, '2026-09-01 19:39:29', 1, '2026-09-01 19:41:41', 1);

-- ============================================================
-- DETALLE RESERVA
-- ============================================================

INSERT INTO `detalle_reserva` (`id_detalle_reserva`, `id_reserva`, `id_habitacion`, `tarifa_noche`, `cantidad_noches`, `subtotal_habitacion`) VALUES
(3, 2, 1, 45.00, 1, 45.00);

-- ============================================================
-- PAGOS
-- ============================================================

INSERT INTO `pagos` (`id_pago`, `id_reserva`, `fecha_pago`, `monto`, `id_metodo_pago`, `id_usuario_registro`, `justificacion_excedente`) VALUES
(1, 2, '2026-09-01 19:40:49', 48.15, 3, 1, NULL);

-- ============================================================
-- AUDITORIA
-- ============================================================

INSERT INTO `auditoria` (`id_auditoria`, `id_usuario`, `accion`, `tabla_afectada`, `id_registro_afectado`, `detalle`, `fecha_hora`) VALUES
(1, 1, 'Registrar cliente', 'clientes', 4, 'Cliente creado: Diana Pinilla.', '2026-09-01 19:17:22'),
(2, 1, 'Actualizar cliente', 'clientes', 4, 'Cliente actualizado: Diana Pinilla.', '2026-09-01 19:17:54'),
(3, 1, 'Actualizar cliente', 'clientes', 4, 'Cliente actualizado: Diana Pinilla.', '2026-09-01 19:18:18'),
(4, 1, 'Registrar cliente', 'clientes', 5, 'Cliente creado: Andrea Yanes.', '2026-09-01 19:20:04'),
(5, 1, 'Eliminar cliente', 'clientes', 5, 'Cliente marcado como inactivo.', '2026-09-01 19:20:25'),
(6, 1, 'Actualizar habitacion', 'habitaciones', 1, 'Habitacion actualizada: 101.', '2026-09-01 19:21:05'),
(7, 1, 'Actualizar habitacion', 'habitaciones', 1, 'Habitacion actualizada: 101.', '2026-09-01 19:21:43'),
(8, 1, 'Registrar habitacion', 'habitaciones', 6, 'Habitacion creada: 400.', '2026-09-01 19:23:38'),
(9, 1, 'Eliminar habitacion', 'habitaciones', 6, 'Habitacion marcada como inactiva.', '2026-09-01 19:24:06'),
(10, 1, 'Registrar reserva', 'reservas', 2, 'Reserva creada desde el modulo de reservas.', '2026-09-01 19:31:01'),
(11, 1, 'Actualizar reserva', 'reservas', 2, 'Reserva actualizada desde el modulo de reservas.', '2026-09-01 19:39:06'),
(12, 1, 'Registrar check-in', 'reservas', 2, 'Check-in registrado y habitacion marcada como ocupada.', '2026-09-01 19:39:29'),
(13, 1, 'Registrar pago', 'pagos', 1, 'Pago registrado para la reserva #2.', '2026-09-01 19:40:49'),
(14, 1, 'Registrar check-out', 'reservas', 2, 'Check-out registrado y habitacion marcada como disponible.', '2026-09-01 19:41:41');

SET FOREIGN_KEY_CHECKS = 1;
COMMIT;
