# Ejecutar las pruebas en otra laptop

Guía para Windows, IIS Express, MySQL y Chrome/Edge. Los resultados históricos se conservan; las ejecuciones nuevas se guardan bajo `reports/re_ejecuciones/` para no sobrescribirlos.

## 1. Preparar el equipo

Instala:

- Python 3.11.9 y agrega `py` al PATH.
- Python Install Manager, si se usará `py install` para obtener el runtime.
- Visual Studio con IIS Express y los componentes requeridos por el proyecto.
- MySQL o XAMPP.
- Chrome o Edge actualizado.
- MySQL Workbench (recomendado para importar el esquema).

Clona el repositorio y entra al directorio:

```powershell
git clone https://github.com/inselse/HotelSolaris.git
Set-Location HotelSolaris\hotel-solaris-tests
```

## 2. Crear una base local desechable

Las pruebas restauran datos antes de cada escenario. `db/restaurar.sql` borra todas las reservas, pagos y detalles del esquema configurado; **no la ejecutes en una base compartida ni con datos que deban conservarse**.

1. Crea un esquema local, por ejemplo `sistema_hotelero_test`.
2. Desde la raíz del repositorio, abre `database\sistema_hotelero.sql` en MySQL Workbench y guárdalo como copia temporal. En esa copia, reemplaza `sistema_hotelero` por `sistema_hotelero_test` y ejecútala. Repite con `database\sistema_hotelero_datos.sql`, ejecutándolo después del esquema. No edites ni subas copias con cambios.
3. En `HotelSolaris.Web\Web.config` local, apunta la cadena de conexión de IIS Express al mismo esquema `sistema_hotelero_test`.
4. Verifica que el esquema contenga los datos semilla requeridos por [db/README.md](../db/README.md).

El restaurador de esta suite no contiene un `USE` fijo: usa la base seleccionada al abrir la conexión en el paso de configuración.

## 3. Instalar y configurar la suite

Desde `hotel-solaris-tests`:

```powershell
py install 3.11.9
py -3.11.9 --version
py -3.11.9 -m venv .venv
.\.venv\Scripts\Activate.ps1
python --version
python -m pip install --upgrade pip
python -m pip install -r requirements.txt
Copy-Item .env.example .env
notepad .env
```

En `.env`, configura:

- `APP_URL`: URL completa que muestra IIS Express, incluyendo protocolo y puerto.
- `TEST_USERNAME` y `TEST_PASSWORD`: cuenta local de recepción para pruebas.
- `DB_HOST`, `DB_PORT`, `DB_USER` y `DB_PASSWORD`: conexión a MySQL local.
- `DB_NAME=sistema_hotelero_test`.
- Mantén `DB_ALLOW_RESET=false` por defecto.

No subas `.env`. El `.gitignore` lo excluye. La aplicación y la suite deben apuntar al mismo esquema de prueba.

## 4. Iniciar y comprobar la aplicación

Abre la solución en Visual Studio, restaura/compila el proyecto si es necesario e inicia HotelSolaris con IIS Express. Confirma que `APP_URL` abra la página de login desde el navegador. Si IIS Express usa HTTPS y muestra un error de certificado, instala/confía el certificado de desarrollo local o usa la URL HTTP configurada para esa máquina.

Selenium Manager descarga o resuelve el driver de Chrome/Edge en la primera ejecución; se requiere conexión a Internet para esa preparación.

## 5. Recopilar escenarios sin modificar la base

Este comando comprueba descubrimiento y markers sin ejecutar Selenium ni restaurar MySQL:

```powershell
python -m pytest --collect-only -q -k tc_res
```

Lista 40 IDs TC-RES. Actualmente, solo TC-RES-21 a TC-RES-30 están implementados; los otros treinta son placeholders omitidos y no cuentan como aprobados.

## 6. Ejecutar los escenarios implementados

Antes de habilitar la restauración, verifica una vez más que `DB_NAME` y la conexión de IIS Express señalen la base desechable del paso 2. Los archivos históricos `reports/ciclo1.xml`, `ciclo2.xml`, `ciclo1_pago.*` y `ciclo2_pago.*` no se deben reemplazar.

### CU-02 — Crear reserva (Persona 3)

```powershell
New-Item -ItemType Directory -Force reports\re_ejecuciones | Out-Null
$env:DB_ALLOW_RESET = "true"
try {
    foreach ($cycle in @("ciclo1", "ciclo2")) {
        $env:PYTEST_CYCLE = $cycle
        $junit = "reports\re_ejecuciones\cu02_persona3_$cycle.xml"
        $html = "reports\re_ejecuciones\cu02_persona3_$cycle.html"
        python -m pytest tests/test_crear_reserva_jonathanb_21_30.py -m "cu02_crear_reserva and $cycle" "--junitxml=$junit" "--html=$html" --self-contained-html
        if ($LASTEXITCODE -ne 0) { throw "Falló CU-02 en $cycle." }
    }
} finally {
    $env:DB_ALLOW_RESET = "false"
}
```

### CU-03 — Registrar pago (Persona 3)

```powershell
New-Item -ItemType Directory -Force reports\re_ejecuciones | Out-Null
$env:DB_ALLOW_RESET = "true"
try {
    foreach ($cycle in @("ciclo1", "ciclo2")) {
        $env:PYTEST_CYCLE = $cycle
        $junit = "reports\re_ejecuciones\cu03_persona3_$cycle.xml"
        $html = "reports\re_ejecuciones\cu03_persona3_$cycle.html"
        python -m pytest tests/test_registrar_pago_jonathanb.py -m "cu03_registrar_pago and $cycle" "--junitxml=$junit" "--html=$html" --self-contained-html
        if ($LASTEXITCODE -ne 0) { throw "Falló CU-03 en $cycle." }
    }
} finally {
    $env:DB_ALLOW_RESET = "false"
}
```

No ejecutes estos casos en paralelo: comparten la misma base y los mismos registros semilla.

## 7. Calcular el resumen de CU-02

El script solo procesa identificadores `TC-RES`; no mezcles reportes de pago:

```powershell
python tools/resumen_ciclos.py reports/re_ejecuciones/cu02_persona3_ciclo1.xml reports/re_ejecuciones/cu02_persona3_ciclo2.xml --csv reports/re_ejecuciones/resumen_jonathanb.csv
```

Los reportes archivados reflejan los ciclos previamente ejecutados: CU-02 pasó de 6/10 (60%) a 10/10 (100%); CU-03, de 5/10 (50%) a 10/10 (100%). El ciclo 1 es evidencia histórica previa a las correcciones; volver a ejecutar el código corregido no reconstruye ese estado inicial. Para recalcular la tabla histórica sin sobrescribirla, guarda la salida en otra ruta, por ejemplo `--csv reports/re_ejecuciones/resumen_historico.csv`. El promedio de grupo de CU-02 no está listo hasta que las otras treinta pruebas se implementen y ejecuten en ambos ciclos.
