# Plan de Pruebas Automatizadas — Crear reserva (SISTEMA HOTELERO)

## Alcance

- **Caso de uso:** CU-02 — Crear reserva.
- **Alcance del grupo:** cuatro integrantes prueban el mismo caso de uso; 10 escenarios por persona, 40 en total.
- **Responsable de esta sección:** Persona 3 — Jonathan Briceño (`jonathanb`).
- **Precondición general:** iniciar sesión con un usuario de recepción y usar datos de prueba conocidos: un cliente activo y habitaciones disponibles, ocupadas, en mantenimiento y con distintas capacidades.
- **Prioridad:** alta, por las reglas de capacidad, disponibilidad y prevención de reservas duplicadas.
- **Repositorio:** [https://github.com/inselse/HotelSolaris](https://github.com/inselse/HotelSolaris), carpeta `hotel-solaris-tests/`.
- **Herramientas:** Python 3.11.9, pytest, Selenium, Page Objects, IIS Express y MySQL local.
- **Datos base:** habitaciones 101 (capacidad 1, disponible), 201 (capacidad 4, disponible), 202 (ocupada) y 301 (en mantenimiento). La restauración también crea una reserva activa `AUTO-TEST-SOLAPAMIENTO` para la habitación 101.
- **Guía para otra laptop:** [ejecutar_en_otra_laptop.md](ejecutar_en_otra_laptop.md).

Para esta ejecución, Jonathan autorizó expresamente usar la base local `sistema_hotelero`. La fixture `bd_limpia` ejecuta `hotel-solaris-tests/db/restaurar.sql` antes de cada escenario; el script elimina reservas, pagos y detalles de servicios y restaura los datos semilla. No reutilizar esta configuración destructiva sin autorización.

## Persona 3 — Huéspedes, capacidad y disponibilidad

| ID | Ítem de prueba | Prerrequisitos | Datos de entrada | Resultado esperado | Resultado obtenido | Estado (Aprobado/Fallido) | % Aprobación Ciclo de Prueba Automatizada 1 | % Aprobación Ciclo de Prueba Automatizada 2 | Evidencia/captura |
|---|---|---|---|---|---|---|---:|---:|---|
| TC-RES-21 | Un huésped | Habitación disponible con capacidad C ≥ 1 | Habitación 101; 1 huésped; estadía de 1 noche | Se permite continuar y se crea una sola reserva si los demás datos son válidos. | C1: rechazada por solapamiento accidental al reiniciarse la fecha de entrada a hoy. C2: creada con subtotal $45.00. | Aprobado (C2) | 0 % | 100 % | Reportes JUnit; captura manual pendiente |
| TC-RES-22 | Huéspedes igual a capacidad | Habitación disponible | Habitación 201; C = 4 huéspedes; 1 noche | Se acepta la reserva sin recargo por huéspedes extra. | C1: se guardó con 21 noches por la fecha reiniciada; C2: una noche, subtotal $120.00. | Aprobado (C2) | 0 % | 100 % | Reportes JUnit; captura manual pendiente |
| TC-RES-23 | Un huésped por encima de capacidad | Habitación disponible | Habitación 201; C + 1 = 5 huéspedes; 1 noche | Se acepta; muestra y registra recargo de $10.00. Para tarifa $120: subtotal $130.00, impuesto $9.10, total $139.10. | C1: se guardó con 21 noches y recargo incorrecto; C2: subtotal $130.00, impuesto $9.10, total $139.10. | Aprobado (C2) | 0 % | 100 % | Reportes JUnit; captura manual pendiente |
| TC-RES-24 | Dos huéspedes por encima de capacidad | Habitación disponible | Habitación 201; C + 2 = 6 huéspedes; 2 noches | Se acepta en el límite; muestra y registra recargo de $40.00 ($20 por noche durante 2 noches). Para tarifa $120: subtotal $280.00, impuesto $19.60, total $299.60. | C1: se guardó con 22 noches y recargo incorrecto; C2: subtotal $280.00, impuesto $19.60, total $299.60. | Aprobado (C2) | 0 % | 100 % | Reportes JUnit; captura manual pendiente |
| TC-RES-25 | Exceder capacidad más dos extras | Habitación disponible | Habitación 201; C + 3 = 7 huéspedes | Se rechaza por superar el máximo permitido y no se crea la reserva. | C1 y C2: rechazada por exceder la capacidad; no se creó reserva. | Aprobado | 100 % | 100 % | Reportes JUnit |
| TC-RES-26 | Cero huéspedes | Habitación disponible | Habitación 201; 0 huéspedes | Se rechaza; la cantidad debe ser mayor que cero y no se crea la reserva. | C1 y C2: rechazada; no se creó reserva. | Aprobado | 100 % | 100 % | Reportes JUnit |
| TC-RES-27 | Texto en cantidad de huéspedes | Habitación disponible | Intentar introducir `abc` en huéspedes | La interfaz impide el texto o lo rechaza; no se crea la reserva. | C1 y C2: el campo rechazó el texto y no se creó reserva. | Aprobado | 100 % | 100 % | Reportes JUnit |
| TC-RES-28 | Habitación ocupada | Existe habitación en estado Ocupada | Seleccionar habitación 202 y completar los demás datos | Se rechaza la habitación y no se crea la reserva. | C1 y C2: reserva rechazada por habitación ocupada. | Aprobado | 100 % | 100 % | Reportes JUnit |
| TC-RES-29 | Habitación en mantenimiento | Existe habitación en estado En mantenimiento | Seleccionar habitación 301 y completar los demás datos | Se rechaza la habitación y no se crea la reserva. | C1 y C2: reserva rechazada por mantenimiento. | Aprobado | 100 % | 100 % | Reportes JUnit |
| TC-RES-30 | Habitación con otra reserva en fechas coincidentes | Existe una reserva activa de la habitación 101 | Intentar reservar habitación 101 del día 11 al 13 desde hoy, solapando la reserva semilla del día 10 al 12 | Se rechaza la reserva superpuesta; el trigger de base de datos impide el cruce de fechas. | C1 y C2: la reserva superpuesta fue rechazada; no se creó reserva. | Aprobado | 100 % | 100 % | Reportes JUnit |

`C` = capacidad de la habitación; `T` = tarifa por noche.

## Criterio y promedio de aprobación

Para cada escenario ejecutado, registrar **100 %** si se aprueba y **0 %** si falla. Los casos no ejecutados u omitidos quedan pendientes y no se incluyen en el promedio:

`Promedio del ciclo = casos aprobados / (casos aprobados + casos fallidos) × 100`

`Delta = promedio del ciclo 2 - promedio del ciclo 1` (puntos porcentuales).

El promedio general de CU-02 se calcula sobre los escenarios ejecutados de los cuatro integrantes, no solo sobre los 10 de Jonathan. El objetivo de mejora de 3–5 % debe medirse sobre el conjunto integrado de 40 pruebas. Con 10 pruebas individuales, el promedio cambia en saltos de 10 puntos porcentuales; no se debe alterar ni ponderar el resultado para aparentar un delta de 3–5 %.

## Ejecución realizada

| Fecha | Actividad | Responsable | Evidencia |
|---|---|---|---|
| 9 dic. 2026 | Preparar `.env` local y verificar IIS Express/MySQL | Jonathan Briceño | Captura manual pendiente; no incluir credenciales |
| 9 dic. 2026 | Ejecutar TC-RES-21 a TC-RES-30 como ciclo 1 | Jonathan Briceño | [ciclo1.xml](../reports/ciclo1.xml) |
| 9 dic. 2026 | Corregir el reinicio de fecha de entrada en postback y la espera de redirección de Selenium; compilar Web Forms | Jonathan Briceño | Código fuente y salida de compilación |
| 9 dic. 2026 | Repetir los mismos 10 escenarios como ciclo 2 | Jonathan Briceño | [ciclo2.xml](../reports/ciclo2.xml) |
| 9 dic. 2026 | Calcular promedio personal y delta | Jonathan Briceño | [resumen_jonathanb.csv](../reports/resumen_jonathanb.csv) |

El resumen personal no sustituye el promedio general del CU-02: ese cálculo requiere los 40 escenarios del grupo.

## Resultados de los ciclos

- **Ciclo 1:** 6 aprobados de 10 ejecutados = **60 %**.
- **Ciclo 2:** 10 aprobados de 10 ejecutados = **100 %**.
- **Delta personal:** **+40 puntos porcentuales**. No equivale al objetivo grupal de mejora de 3–5 %; con 10 pruebas binarias el promedio individual cambia en saltos de 10 puntos.
- **Causa principal de fallos iniciales:** `Page_Load` restablecía la fecha de entrada en cada postback, causando entradas inesperadas y recálculos de estadía. También se corrigió la condición de espera de Selenium para confirmar la lista de reservas ya cargada.

## Ejecución y cálculo de resultados

Desde `hotel-solaris-tests`, configurar `.env` según el README y ejecutar:

```powershell
New-Item -ItemType Directory -Force reports\re_ejecuciones | Out-Null
$env:PYTEST_CYCLE = "ciclo1"
python -m pytest tests/test_crear_reserva_jonathanb_21_30.py -m "cu02_crear_reserva and persona_jonathanb and ciclo1" --junitxml=reports/re_ejecuciones/jonathanb_ciclo1.xml --html=reports/re_ejecuciones/jonathanb_ciclo1.html --self-contained-html

$env:PYTEST_CYCLE = "ciclo2"
python -m pytest tests/test_crear_reserva_jonathanb_21_30.py -m "cu02_crear_reserva and persona_jonathanb and ciclo2" --junitxml=reports/re_ejecuciones/jonathanb_ciclo2.xml --html=reports/re_ejecuciones/jonathanb_ciclo2.html --self-contained-html

python tools/resumen_ciclos.py reports/re_ejecuciones/jonathanb_ciclo1.xml reports/re_ejecuciones/jonathanb_ciclo2.xml --csv reports/re_ejecuciones/resumen_jonathanb.csv
```

Los reportes de `re_ejecuciones` corresponden a una nueva repetición con el código actual y no reemplazan la evidencia archivada. El CSV calcula el porcentaje de cada escenario y el promedio/delta solo para los casos ejecutados en ambos reportes.

Para obtener el promedio **general** del CU, primero deben implementarse los 30 escenarios pendientes y agregarse el marcador del ciclo 2 a cada archivo:

```powershell
# Ciclo 1: filtrar solo los escenarios del caso de uso Crear reserva.
$env:PYTEST_CYCLE = "ciclo1"
python -m pytest -m "cu02_crear_reserva and ciclo1" --junitxml=reports/re_ejecuciones/cu02_ciclo1.xml --html=reports/re_ejecuciones/cu02_ciclo1.html --self-contained-html

# Ciclo 2: ejecutar los mismos casos activos con el marcador ciclo2.
$env:PYTEST_CYCLE = "ciclo2"
python -m pytest -m "cu02_crear_reserva and ciclo2" --junitxml=reports/re_ejecuciones/cu02_ciclo2.xml --html=reports/re_ejecuciones/cu02_ciclo2.html --self-contained-html

python tools/resumen_ciclos.py reports/re_ejecuciones/cu02_ciclo1.xml reports/re_ejecuciones/cu02_ciclo2.xml --csv reports/re_ejecuciones/resumen_general_cu02.csv
```

Hasta implementar y ejecutar los 40 casos, el resultado no representa el promedio general final del caso de uso. Los reportes JUnit respaldan estos resultados; las capturas para el documento final quedan pendientes de Jonathan.

## Evidencia y cierre individual

- Capturas de código de TC-RES-21 a TC-RES-30.
- Capturas/reportes de ambos ciclos.
- URL del repositorio indicada en el alcance.
- Adjuntar las capturas solicitadas para el documento de entrega.
- Conclusión de Jonathan: el primer ciclo detectó que el postback modificaba la fecha de entrada, afectando la duración y disponibilidad de la reserva. Tras corregir la inicialización de fecha y sincronizar la espera de Selenium con la carga de la lista, los diez escenarios aprobaron en el segundo ciclo. Se aprendió a validar los datos persistidos, además de la respuesta visual, y a no interpretar una redirección aún en curso como un fallo funcional.
