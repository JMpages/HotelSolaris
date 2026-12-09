# Pruebas automatizadas de Hotel Solaris

Repositorio de pruebas automatizadas para el caso de uso **Crear reserva** del sistema Hotel Solaris.

El objetivo de este proyecto es validar el comportamiento observable de la aplicación mediante Selenium, simulando las acciones de un usuario de recepción y comprobando los resultados en la interfaz y, cuando corresponda, en la base de datos de pruebas.

## Alcance

Esta primera versión se limita al módulo de creación de reservas. Los 40 escenarios se distribuyen entre cuatro integrantes:

| Integrante | Archivo | Casos |
|---|---|---|
| Cristal Pinilla | `test_crear_reserva_cristalp_01_10.py` | `TC-RES-01` a `TC-RES-10` |
| Jose Matos | `test_crear_reserva_josem_11_20.py` | `TC-RES-11` a `TC-RES-20` |
| Jonathan Briceño | `test_crear_reserva_jonathanb_21_30.py` | `TC-RES-21` a `TC-RES-30` |
| Kelvin Atencio | `test_crear_reserva_kelvina_31_40.py` | `TC-RES-31` a `TC-RES-40` |

Los grupos de escenarios cubren:

- Datos del formulario y observaciones.
- Fechas y duración de la estadía.
- Huéspedes, capacidad y disponibilidad.
- Descuentos, estados y servicios.

## Tecnologías

### Base

- Python 3.11 o superior.
- Entorno virtual `venv`.
- `pytest` como framework de pruebas.
- Selenium 4.
- Chrome o Edge.
- Selenium Manager para administrar los drivers sin configuración manual.

### Complementos

- `pytest-html` para reportes HTML de cada ciclo.
- `PyMySQL` para preparar y verificar datos en MySQL.
- `python-dotenv` para cargar configuración fuera del código.
- `pytest-xdist`, opcional para ejecución paralela cuando los datos estén aislados.

## Requisitos previos

1. Python 3.11 o superior instalado.
2. Hotel Solaris ejecutándose localmente en Visual Studio/IIS Express.
3. MySQL o XAMPP iniciado.
4. Base de datos `sistema_hotelero` creada y preparada.
5. Chrome o Edge instalado.
6. Un usuario de prueba con rol `Recepcionista`.
7. Un cliente activo y habitaciones de prueba con estados y capacidades conocidas.

La aplicación utiliza normalmente una conexión local similar a:

```text
Server=127.0.0.1;Port=3306;Database=sistema_hotelero;Uid=root;Pwd=;
```

La URL y las credenciales de las pruebas deben configurarse en `.env`, no en los archivos Python.

Para habilitar la restauración automática en una base exclusiva de pruebas:

```text
DB_ALLOW_RESET=true
```

La fixture rechaza la operación cuando esta variable no está habilitada.

## Instalación

Desde la carpeta `hotel-solaris-tests`, crear el entorno virtual.

### PowerShell

```powershell
py -3.11 -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install --upgrade pip
pip install -r requirements.txt
```

Si PowerShell bloquea la activación del entorno virtual, debe revisarse la política de ejecución de la máquina o utilizarse directamente el ejecutable de `.venv\Scripts`.

## Configuración

Copiar la plantilla de variables de entorno:

```powershell
Copy-Item .env.example .env
```

Editar `.env` con los datos del entorno local:

```text
APP_URL=http://localhost:xxxxx
BROWSER=auto
HEADLESS=false
TEST_USERNAME=usuario_recepcion_pruebas
TEST_PASSWORD=cambiar_esta_clave
DB_HOST=127.0.0.1
DB_PORT=3306
DB_NAME=sistema_hotelero
DB_USER=root
DB_PASSWORD=
DB_ALLOW_RESET=false
```

No se debe subir `.env` al repositorio. El archivo está excluido mediante `.gitignore`.

`DB_ALLOW_RESET` debe cambiarse a `true` únicamente cuando `DB_NAME` apunte a una base de datos exclusiva para pruebas. La fixture `bd_limpia` rechazará la restauración si esta protección no está habilitada.

## Selección del navegador

La variable `BROWSER` admite:

- `auto`: intenta utilizar Chrome primero y Edge como alternativa.
- `chrome`: fuerza Chrome.
- `edge`: fuerza Edge.

`HEADLESS` admite `true` o `false`:

- `false`: muestra la ventana del navegador, recomendado durante el desarrollo.
- `true`: ejecuta sin mostrar la ventana, útil para ejecuciones automatizadas.

Selenium Manager se encargará de resolver y administrar el driver correspondiente. No se debe descargar manualmente `chromedriver` ni `msedgedriver`.

## Estructura

```text
hotel-solaris-tests/
├── pages/                              # Page Objects
├── tests/                              # Casos de prueba por integrante
│   ├── test_crear_reserva_cristalp_01_10.py
│   ├── test_crear_reserva_josem_11_20.py
│   ├── test_crear_reserva_jonathanb_21_30.py
│   └── test_crear_reserva_kelvina_31_40.py
├── db/
│   ├── restaurar.sql                   # Datos semilla de pruebas
│   └── README.md                       # Reglas de preparación de BD
├── reports/                            # Reportes generados, ignorados por Git
├── screenshots/                        # Evidencias generadas, ignoradas por Git
├── conftest.py                         # Fixtures compartidas
├── pytest.ini                          # Configuración y markers
├── requirements.txt                    # Dependencias
├── .env.example                        # Plantilla de configuración
├── .gitignore
└── README.md
```

## Convenciones previstas

Las pantallas se modelarán mediante Page Objects, una clase por pantalla o responsabilidad principal:

- `LoginPage`: inicio de sesión.
- `CrearReservaPage`: formulario, fechas, huéspedes, descuento, estado, observaciones y servicios.
- `ReservasPage`: consulta de reservas y verificación de resultados.

Las pruebas deben:

- Utilizar fechas calculadas con `date.today()` y `timedelta`.
- Evitar fechas fijas salvo los casos que prueban explícitamente un año bisiesto.
- Usar datos conocidos y controlados.
- Verificar tanto los mensajes de validación como la ausencia o creación de la reserva.
- Guardar evidencia cuando una prueba falle.
- No depender del orden accidental de los registros.
- Mantener la base de datos en un estado conocido.

## Fixtures compartidas

`conftest.py` es el punto común para las siguientes fixtures:

- `driver`: crea y cierra Chrome o Edge.
- `login_recepcion`: inicia sesión con el usuario de recepción.
- `bd_limpia`: ejecuta `db/restaurar.sql` antes de los escenarios que modifican datos.
- Hook de fallo: guarda una captura de pantalla asociada al caso fallido.

Los escenarios que creen o modifiquen reservas deben declarar `bd_limpia` junto con `login_recepcion`:

```python
def test_tc_res_01_crear_reserva_valida(login_recepcion, bd_limpia):
	...
```

## Base de datos

La base de datos esperada es `sistema_hotelero`. El archivo `db/restaurar.sql` es reproducible, pero solo debe ejecutarse mediante la fixture sobre una base exclusiva de pruebas.

Los datos confirmados en los scripts incluidos son:

- Usuario `recep` con contraseña de prueba `admin123` y rol `Recepcionista`.
- Clientes activos `Carlos Mendez`, `Ana Rodriguez`, `Laura Perez` y `Diana Pinilla`.
- Habitaciones 101, 102, 201, 202 y 301.
- Estados de habitación `Disponible`, `Reservada`, `Ocupada` y `En mantenimiento`.
- Estados de reserva `Pendiente`, `Confirmada`, `Cancelada`, `En curso` y `Finalizada`.
- Servicios activos como `Desayuno`, `Estacionamiento` y `Servicio de lavandería`.

La restauración deja preparada una habitación ocupada, una habitación en mantenimiento y una reserva activa `AUTO-TEST-SOLAPAMIENTO` para probar cruces de fechas.

Debe existir información suficiente para cubrir:

- Usuario de recepción.
- Cliente activo.
- Habitaciones disponibles.
- Habitaciones ocupadas.
- Habitaciones en mantenimiento.
- Capacidades diferentes.
- Estados de reserva.
- Servicios activos.
- Reserva activa para probar solapamientos.

No se recomienda ejecutar pruebas en paralelo mientras se comparta la misma base de datos. `pytest-xdist` solo debe utilizarse cuando cada prueba tenga datos aislados y deje el entorno limpio.

## Markers

Los markers definidos en `pytest.ini` permiten filtrar por integrante o ciclo:

```text
persona_cristalp
persona_josem
persona_jonathanb
persona_kelvina
ciclo1
ciclo2
```

## Ejecución

### Todas las pruebas

```powershell
pytest
```

### Reporte del ciclo 1

```powershell
pytest --html=reports/ciclo1.html --self-contained-html
```

### Reporte del ciclo 2

```powershell
pytest --html=reports/ciclo2.html --self-contained-html
```

Los reportes HTML muestran el resumen de pruebas aprobadas, fallidas, omitidas y no ejecutadas. En una fase posterior se añadirá el hook de reporte que calculará y mostrará explícitamente el porcentaje de aprobación y el delta entre ciclos.

### Ejecutar las pruebas de una persona

```powershell
pytest -m persona_cristalp
pytest -m persona_josem
pytest -m persona_jonathanb
pytest -m persona_kelvina
```

### Ejecutar un ciclo de una persona

```powershell
pytest -m "persona_cristalp and ciclo1"
```

### Ejecutar un archivo concreto

```powershell
pytest tests/test_crear_reserva_cristalp_01_10.py
```

### Ejecutar un caso específico

Cuando los escenarios estén implementados con nombres individuales, se podrá ejecutar uno concreto con:

```powershell
pytest tests/test_crear_reserva_cristalp_01_10.py -k "tc_res_01"
```

## Ejecución paralela opcional

Para instalar soporte de ejecución paralela:

```powershell
pip install pytest-xdist
```

No se debe utilizar `-n auto` por defecto. Las pruebas pueden compartir clientes, habitaciones, servicios y reservas. El paralelismo solo debe habilitarse cuando los datos estén aislados:

```powershell
pytest -n 2
```

## Evidencias y resultados

Las capturas de fallos se almacenarán en `screenshots/` y los reportes HTML en `reports/`. Estas carpetas se excluyen del control de versiones para evitar subir resultados generados automáticamente.

Para cada caso se debe registrar:

- ID del caso.
- Datos de entrada.
- Resultado esperado.
- Resultado obtenido.
- Estado: Aprobado o Fallido.
- Ruta de la captura o evidencia.
- Observación del defecto, si corresponde.

Un caso no debe marcarse como aprobado hasta haber sido ejecutado y verificado.

## Alcance futuro

Después de esta fase inicial se implementarán, en este orden:

1. Implementación de los cuerpos de los 40 escenarios.
2. Ajuste fino de los selectores según el entorno IIS Express real.
3. Porcentaje de aprobación y comparación entre ciclos.
