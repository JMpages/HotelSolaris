# Base de datos de pruebas

Las pruebas utilizan la base MySQL `sistema_hotelero`, configurada en el proyecto Hotel Solaris. La conexión se define mediante las variables `DB_*` del archivo `.env`.

La variable `DB_ALLOW_RESET` debe tener el valor `true` para permitir que la fixture ejecute `restaurar.sql`. Esta protección evita borrar datos por accidente. No se debe activar en una base de datos real o compartida con usuarios del hotel.

## Requisitos

- MySQL o XAMPP iniciado.
- Base de datos `sistema_hotelero` creada.
- Scripts oficiales de la aplicación ejecutados previamente.
- Usuario de base de datos con permisos suficientes para consultar y preparar datos de prueba.

## Datos semilla necesarios

El entorno debe disponer de:

- Un usuario con rol `Recepcionista`.
- Un cliente activo.
- Una habitación disponible.
- Una habitación ocupada.
- Una habitación en mantenimiento.
- Habitaciones con distintas capacidades.
- Estados de reserva necesarios para los casos asignados.
- Al menos dos servicios activos.
- Una reserva activa para validar solapamientos.

Los datos base confirmados son el usuario `recep` con contraseña `admin123`, los clientes activos incluidos en `database/sistema_hotelero_datos.sql`, habitaciones 101, 102, 201, 202 y 301, y los servicios definidos en `database/sistema_hotelero.sql`.

## `restaurar.sql`

El archivo `restaurar.sql` es el script reproducible de preparación de datos. La fixture lo ejecuta después de comprobar `DB_ALLOW_RESET=true`. No debe ejecutarse contra una base con información real.

Las tablas, claves, restricciones y datos utilizados fueron confirmados en:

- `database/sistema_hotelero.sql`
- `database/sistema_hotelero_datos.sql`

La restauración elimina pagos, detalles y reservas existentes en la base indicada, y luego crea la reserva `AUTO-TEST-SOLAPAMIENTO`. Nunca debe utilizarse sobre una base con información real del hotel.

## Estrategia de limpieza

La fixture `bd_limpia` restaura el conjunto de datos semilla antes de cada prueba que la declare. Las pruebas que creen reservas deben usarla para evitar que un escenario afecte a otro.

## Ejecución paralela

No se habilitará `pytest-xdist` por defecto. Las pruebas comparten la misma base de datos y pueden crear reservas, modificar estados o utilizar las mismas habitaciones. El paralelismo solo será válido si cada prueba utiliza datos aislados y deja el estado completamente limpio.
