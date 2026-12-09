# Adaptación de HotelDesign

Se aplicó el lenguaje visual de `DESIGN.md`, `code.html` y `screen.png` a las 21 pantallas internas con barra lateral. La pantalla de usuarios incorpora la composición de la referencia: encabezado y acción dentro del panel, búsqueda, filtros, tabla y pie de paginación.

## Matices conservados

- El archivo, marcado y tratamiento visual del logo original siguen intactos.
- Se conservan los enlaces disponibles en cada pantalla y sus controles ASP.NET; se agrupan en operaciones, gestión y administración.
- Los filtros de usuarios empiezan en todos los estados para no ocultar cuentas inactivas. Búsqueda, filtros y paginación se ejecutan en el navegador sobre los registros cargados.
- La barra lateral conserva espacio para el logo en tableta y pasa a un menú desplegable en móvil, con cierre mediante Escape y gestión del foco.
- Se utiliza el sistema existente de fuentes, iconos, validación y confirmaciones; no se incorpora Tailwind ni otro framework.

## Archivos principales

- `HotelSolaris.Web/Content/hotel-design.css`: tema compartido y adaptación a diferentes anchuras.
- `HotelSolaris.Web/Scripts/hotel-design.js`: menú móvil.
- `HotelSolaris.Web/Scripts/usuarios-design.js`: presentación y controles locales de la tabla de usuarios.
- Páginas `.aspx`: referencias al tema, agrupación de enlaces y composición de usuarios.
- Proyecto `.vbproj`: inclusión de los tres recursos nuevos.

## Verificación

- Compilación del proyecto web.
- Pruebas aisladas con datos ficticios: búsqueda sin distinción de acentos, filtros combinados, paginación, cambio de tamaño de página y tabla vacía.
- Menú móvil, Escape y comprobación de desbordamientos a 390, 768 y 1440 píxeles en las 21 pantallas.
- Comparación de los controles del servidor y del marcado del logo con las copias originales.
- Comparación de huellas de los archivos `.vb`, `.config`, `.sql` y `.png`: sin modificaciones.

No se inició la aplicación conectada a la base de datos ni se ejecutaron consultas, migraciones o escrituras sobre ella. Las capturas de `verification` contienen datos ficticios y no acreditan pruebas de operaciones reales de negocio. La vista de prueba omite la descarga de Google Fonts y usa la fuente alternativa instalada.

Las copias previas de las páginas están en `originals`. `verify-design.cjs` permite repetir la revisión local con el entorno de Node/Playwright y Microsoft Edge de este equipo.
