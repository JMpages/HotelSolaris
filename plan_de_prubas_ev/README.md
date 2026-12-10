# Plan de prubas Ev

Carpeta común para reunir planes, automatización, resultados y evidencias de las pruebas del proyecto. El nombre se conserva como se solicitó.

## Estructura por integrante

Cada integrante trabaja en su carpeta bajo `Integrantes/` y conserva esta organización:

```text
Integrantes/N-alias/
├── Plan/
├── tests/
├── pages/
├── reports/
│   ├── Ciclo_1/
│   └── Ciclo_2/
├── evidencias/
└── codigo_aplicacion/
```

Las carpetas corresponden a `1-cristalp`, `2-josem`, `3-jonathanb` y `4-kelvina`.

En `Plan/` va el plan individual; `tests/` contiene sus pruebas automatizadas; `pages/`, los Page Objects que esas pruebas necesiten; `reports/`, los informes de cada ciclo; `evidencias/`, las capturas; y `codigo_aplicacion/`, únicamente copias de referencia de los cambios relacionados.

## Paquete de Jonathan

`Integrantes/3-jonathanb/` reúne el trabajo de CU-03 Registrar pago: plan, suite ejecutable y dependencias, Page Objects, datos de prueba, reportes de ambos ciclos, capturas de fallos del ciclo 1 y copias de referencia del código de la aplicación. Los originales de automatización y de la aplicación permanecen en sus ubicaciones existentes en el repositorio.

Las carpetas `1-cristalp`, `2-josem` y `4-kelvina` están preparadas para que sus integrantes agreguen su propio trabajo sin sobrescribir los archivos de los demás.

## Seguridad y base de datos

- No subir `.env`, contraseñas, tokens ni capturas que los muestren. Cada integrante configura su propio `.env` a partir de `.env.example`.
- Las pruebas restauran datos. `Integrantes/3-jonathanb/db/restaurar.sql` borra pagos, detalles y reservas del esquema configurado; ejecutar únicamente contra una base exclusiva de pruebas.
- Mantener `DB_ALLOW_RESET=false` salvo durante una ejecución autorizada contra esa base de pruebas.
- Los archivos de `codigo_aplicacion/` son copias para consulta/evidencia; la fuente canónica sigue siendo el proyecto principal.
