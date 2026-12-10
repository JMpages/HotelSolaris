# Persona 3 — Jonathan Briceño

## Contenido

- `Plan/Plan_Pruebas_CU03_Registrar_Pago_Persona3.md`: plan final de CU-03 Registrar pago.
- `tests/test_registrar_pago_jonathanb.py`: TC-PAG-01 a TC-PAG-10.
- `pages/`: Page Object de pagos y dependencias de inicio de sesión.
- `reports/Ciclo_1/`: resultados históricos del ciclo inicial (5/10 aprobados).
- `reports/Ciclo_2/`: resultados finales tras corregir los defectos (10/10 aprobados).
- `evidencias/Ciclo_1_fallos/`: capturas de los casos fallidos en el primer ciclo.
- `evidencias/Capturas_codigo/`: carpeta para las capturas de código que se incorporarán al PDF.
- `codigo_aplicacion/`: copias de referencia de los archivos Web Forms tocados; la fuente canónica está en `HotelSolaris.Web/Modulos/Pagos/`.
- `db/`: conexión de pruebas y script de restauración.

## Ejecución

Este paquete incluye `conftest.py`, `pytest.ini`, `requirements.txt` y `.env.example` para documentar y reproducir la suite. Crea un `.env` local a partir del ejemplo, configura la URL de la aplicación y las credenciales de pruebas, y usa una base de datos aislada. No copies el `.env` al repositorio.

Desde esta carpeta, instala los requisitos y ejecuta el ciclo deseado con pytest. Por ejemplo:

```powershell
python -m pip install -r requirements.txt
$env:DB_ALLOW_RESET = "true"
$env:PYTEST_CYCLE = "ciclo2"
python -m pytest -m "persona_jonathanb and ciclo2" --junitxml=reports/Ciclo_2/ciclo2_pago.xml --html=reports/Ciclo_2/ciclo2_pago.html --self-contained-html
```

La suite llama `db/restaurar.sql`, que elimina pagos, detalles y reservas del esquema configurado; `DB_ALLOW_RESET=true` se permite solo con una base exclusiva de pruebas. Los reportes guardados de Ciclo 1 son los resultados históricos previos a las correcciones; volver a ejecutar el código actual no reproduce ese estado inicial.
