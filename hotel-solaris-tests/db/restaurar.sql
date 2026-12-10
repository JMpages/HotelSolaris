-- Datos semilla compartidos por las pruebas de CU-02 Crear reserva y CU-03 Registrar pago.
--
-- PRECAUCIÓN: ejecutar únicamente sobre una base local y desechable de pruebas.
-- La fixture bd_limpia exige DB_ALLOW_RESET=true antes de ejecutar este archivo.
-- La conexión selecciona el esquema mediante DB_NAME; no agregar aquí un USE fijo,
-- porque podría redirigir la restauración a otra base distinta a la configurada.
-- Este script elimina todas las reservas, pagos y detalles de la base seleccionada.

SET FOREIGN_KEY_CHECKS = 0;
START TRANSACTION;

-- Limpiar datos dependientes de reservas para garantizar un estado reproducible.
DELETE FROM pagos;
DELETE FROM detalle_servicios;
DELETE FROM detalle_reserva;
DELETE FROM reservas;

-- Restaurar los catálogos y datos de prueba conocidos.
UPDATE usuarios
SET activo = 1
WHERE nombre_usuario = 'recep';

UPDATE clientes
SET activo = 1
WHERE id_cliente IN (1, 2, 3, 4);

UPDATE habitaciones
SET activo = 1,
	id_estado_habitacion = 1
WHERE id_habitacion IN (1, 2, 3, 4, 5);

-- Habitación 4: ocupada. Habitación 5: en mantenimiento.
UPDATE habitaciones
SET id_estado_habitacion = 3
WHERE id_habitacion = 4;

UPDATE habitaciones
SET id_estado_habitacion = 4
WHERE id_habitacion = 5;

UPDATE servicios
SET activo = 1
WHERE id_servicio IN (1, 2, 3, 4, 5, 6);

-- Reserva activa que se solapa con el rango de prueba de TC-RES-30.
-- Usa la habitación 101, que tiene capacidad 1 y tarifa de $45.00.
INSERT INTO reservas (
	id_reserva, id_cliente, fecha_entrada, fecha_salida,
	cantidad_huespedes, descuento, impuestos, subtotal, total,
	id_estado_reserva, observaciones, id_usuario_registro
) VALUES (
	900001, 1, CURDATE() + INTERVAL 10 DAY, CURDATE() + INTERVAL 12 DAY,
	1, 0.00, 6.30, 90.00, 96.30,
	2, 'AUTO-TEST-SOLAPAMIENTO', 2
);

INSERT INTO detalle_reserva (
	id_reserva, id_habitacion, tarifa_noche, cantidad_noches, subtotal_habitacion
) VALUES (
	900001, 1, 45.00, 2, 90.00
);

ALTER TABLE reservas AUTO_INCREMENT = 900002;

SET FOREIGN_KEY_CHECKS = 1;
COMMIT;
