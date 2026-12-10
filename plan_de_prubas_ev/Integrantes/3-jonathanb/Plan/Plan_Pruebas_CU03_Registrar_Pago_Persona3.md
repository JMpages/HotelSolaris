# 3. Plan de Pruebas – Registrar pago

**Responsable:** Persona 3 — Jonathan Briceño  
**Caso de uso:** CU-03 — Registrar pago  
**Estado del documento:** Ejecutado en dos ciclos el 09/12/2026; resultados individuales y promedios registrados en las tablas.  
**Ubicación:** archivo separado fuera del repositorio del proyecto.

## Introducción

Este Plan de Pruebas define la estrategia, el alcance, los criterios de aceptación y los casos para validar el Caso de Uso CU-03: Registrar pago de Hotel Solaris. Se comprobará el registro de pagos parciales o liquidaciones asociados a una reserva, la selección del método de pago, el recálculo del saldo, la justificación de excedentes, la generación del comprobante y la trazabilidad del usuario en la bitácora.

La aplicación está desarrollada con ASP.NET Web Forms y Visual Basic .NET sobre .NET Framework 4.8, con base de datos MySQL/MariaDB. El módulo de pagos se encuentra en `HotelSolaris.Web/Modulos/Pagos/RegistrarPago.aspx`; la lógica de negocio está en `HotelSolaris.Negocio/Servicios/PagoService.vb` y el acceso a datos en `HotelSolaris.Datos/Repositorios/PagoRepositorio.vb`.

## Objetivos

- Validar que un pago parcial válido se registre y que el saldo pendiente se recalcule correctamente.
- Comprobar que liquidar exactamente el saldo deje la reserva sin saldo pendiente y que ya no aparezca entre las reservas cobrables.
- Verificar los métodos Efectivo, Tarjeta de crédito, Tarjeta de débito y Transferencia bancaria, incluidos los flujos simulados del POS para las tarjetas.
- Comprobar las validaciones para reserva no seleccionada, monto vacío, cero, negativo o no numérico y método de pago ausente.
- Verificar que un monto superior al saldo se rechace sin justificación y que se registre únicamente cuando la justificación sea válida.
- Comprobar que Cancelar no registre pagos ni altere el saldo.
- Verificar la persistencia de fecha, monto, método, usuario y justificación cuando corresponda; comprobar el comprobante y la bitácora.
- Medir el porcentaje de aprobación en dos ciclos, corregir los defectos encontrados después del ciclo 1 y calcular el delta con los mismos casos en ambos ciclos.

## Alcance

Este bloque cubre el formulario de Registrar pago / abono y sus reglas de negocio, con una sesión autenticada de Administrador o Recepcionista. Incluye la selección de reservas con saldo, el resumen de total/abonado/saldo, el monto, los métodos de pago, la justificación, la cancelación, el comprobante, el saldo posterior y la persistencia en MySQL.

Se consideran los requisitos RF-30 a RF-33: registrar fecha, monto, método y usuario; soportar los cuatro métodos; calcular el saldo pendiente; e impedir excedentes sin justificación. No se considera una integración real con bancos o terminales POS: la pantalla muestra una simulación local de autorización para tarjetas.

**Precondición general:** usuario autorizado y reserva semilla 900001 con total/saldo de $96.30 y sin pagos. Los dos ciclos se ejecutaron en la base local con autorización del usuario; se restauró al estado semilla al terminar. El script `hotel-solaris-tests/db/restaurar.sql` elimina pagos y reservas existentes, por lo que las siguientes ejecuciones deben usar una base exclusiva de pruebas.

### Hallazgos del ciclo 1 y correcciones

En el ciclo 1 fallaron TC-PAG-01, TC-PAG-07, TC-PAG-08, TC-PAG-09 y TC-PAG-10; los otros cinco casos aprobaron. En TC-PAG-01 y TC-PAG-08 a TC-PAG-10, `txtMonto` estaba en modo solo lectura, impidiendo introducir abonos parciales, montos inválidos y excedentes desde el formulario. En TC-PAG-07, al no elegir una reserva, la pantalla mostraba el error de monto en vez de pedir la selección. Se habilitó el ingreso del monto y se agregó la validación de reserva antes de validar el monto. El ciclo 2 confirmó las correcciones con 10/10 casos aprobados.

## Estrategia y técnicas de diseño de pruebas

Las pruebas se diseñan con enfoque de Caja Negra para el flujo de interfaz y pruebas de integración para las validaciones que la propiedad de solo lectura impide alcanzar desde la pantalla.

- **Clases de equivalencia (CE):** reserva con saldo positivo o sin saldo; pago parcial, pago exacto, pago inválido y excedente; método válido o ausente; operación confirmada o cancelada.
- **Análisis de valor límite (AVL):** monto mínimo válido de $0.01; límite inferior inválido de $0.00; saldo exacto de $96.30 y excedente de $96.31. Los importes son los de la reserva semilla indicada y deben sustituirse si cambia el conjunto de datos.
- **Tabla de decisión (TD):** combinar reserva seleccionada/con saldo, monto numérico y mayor que cero, monto dentro del saldo o excedente justificado, método válido y confirmación/cancelación.
- **Pruebas de interfaz e integración:** introducir las variantes inválidas en el formulario y comprobar en MySQL que no se persisten; verificar que el excedente sin justificación no cree pagos.
- **Criterios de aceptación y automatización:** un caso se considera aprobado únicamente si la respuesta de la interfaz coincide con lo esperado y la base de datos confirma el pago/saldo esperado, o si un caso inválido deja los datos sin cambios. Se ejecutaron los mismos diez escenarios en ambos ciclos; los resultados se consignan abajo.

## Tablas

### Tabla – Clases De Equivalencia (CE)

**TABLA – CLASES DE EQUIVALENCIA (CE) – CASO DE USO REGISTRAR PAGO**  
**Requisitos funcionales probados:** RF-30 (registro del pago), RF-31 (métodos), RF-32 (saldo pendiente), RF-33 (excedente con justificación).

| ID | Requisito Funcional | Escenario | Precondición / Rango | Datos de Prueba | Pasos (resum.) | Resultado Esperado | %Aut1 | Res.Aut1 | %Aut2 | Res.Aut2 | Estado final | Observaciones |
|---|---|---|---|---|---|---|---:|---|---:|---|---|---|
| TC-PAG-01 | RF-30, RF-32 | Registrar un abono parcial (CE válida) | Reserva activa con saldo $96.30; sesión autorizada | Efectivo; monto $40.00; saldo esperado $56.30 | Abrir Registrar pago, elegir la reserva, indicar el monto, confirmar y revisar pago/saldo | Se registra un pago de $40.00; saldo $56.30; comprobante y bitácora asociados al usuario | 0% | Fallido: monto bloqueado | 100% | Aprobado: $40.00, saldo $56.30, voucher y bitácora | Aprobado | El campo era de solo lectura en ciclo 1; corregido antes del ciclo 2 |
| TC-PAG-02 | RF-30, RF-32 | Liquidar el saldo exacto (CE válida) | Reserva activa con saldo $96.30 | Efectivo; monto $96.30 | Seleccionar la reserva con saldo y confirmar el pago por el total pendiente | Se guarda $96.30 y el saldo queda en $0.00; la reserva deja de ofrecerse para cobro | 100% | Aprobado: saldo $0.00 | 100% | Aprobado: pago único y saldo $0.00 | Aprobado | Fixture restaurada entre casos |
| TC-PAG-03 | RF-30, RF-31 | Pago con tarjetas (CE válida; dos variantes) | Reserva activa con saldo $96.30; flujo POS simulado disponible | Tarjeta de crédito y tarjeta de débito; saldo completo | Ejecutar una vez por cada tarjeta; esperar la respuesta del POS simulado y confirmar | Cada variante registra un solo pago con el método correcto, voucher correspondiente y saldo actualizado | 100% | Aprobado: crédito y débito | 100% | Aprobado: método, voucher y bitácora por variante | Aprobado | Crédito (método 2, prefijo `cred`) y débito (método 3, prefijo `deb`) |
| TC-PAG-04 | RF-30, RF-31 | Pago por transferencia bancaria (CE válida) | Reserva activa con saldo positivo | Transferencia; saldo completo | Seleccionar transferencia y confirmar | Se registra el pago con método Transferencia bancaria y voucher con prefijo `trans` | 100% | Aprobado: transferencia | 100% | Aprobado: método, voucher y bitácora | Aprobado | Método e importe verificados |
| TC-PAG-05 | RF-30 | Cancelar el registro (flujo alterno) | Reserva activa con saldo positivo | Seleccionar una reserva y cancelar antes de confirmar | Abrir el modal, elegir la reserva y pulsar Cancelar | El modal se cierra; no se inserta pago y el saldo permanece igual | 100% | Aprobado: sin pago ni cambio de saldo | 100% | Aprobado: sin pago ni cambio de saldo | Aprobado | Conteo de pagos y saldo sin cambios |
| TC-PAG-06 | RF-32, RF-33 | Reserva sin saldo pendiente | Reserva de prueba saldada o cancelada | Saldo $0.00 o estado Cancelada | Abrir el selector de reservas con saldo; intentar seleccionar la reserva de prueba | No se ofrece la reserva o se rechaza el intento; no se inserta pago | 100% | Aprobado: reserva saldada no ofrecida | 100% | Aprobado: reserva no cobrable | Aprobado | Saldo cero preparado en fixture aislada |
| TC-PAG-07 | RF-30 | Reserva sin seleccionar | Formulario abierto; lista con una reserva cobrable | Mantener “Seleccione una reserva con saldo” | Confirmar sin elegir reserva | Se muestra validación; no se inserta pago ni cambia ningún saldo | 0% | Fallido: indicó monto inválido | 100% | Aprobado: solicita seleccionar reserva | Aprobado | Se corrigió el orden de validación en servidor |
| TC-PAG-08 | RF-30 | Datos de pago inválidos (CE inválida) | Reserva con saldo; validación desde la interfaz | Monto vacío, `abc`, $0.00, -$0.01; y método ausente como subcaso | Enviar cada variante y revisar la base | La operación se rechaza y no crea pago; saldo y total pagado no cambian | 0% | Fallido: monto de solo lectura | 100% | Aprobado: entradas y método inválidos rechazados | Aprobado | Se habilitó el monto y se conservó validación de servidor |
| TC-PAG-09 | RF-33 | Exceder el saldo sin justificación (CE inválida) | Reserva con saldo $96.30 | Monto $96.31; justificación vacía | Enviar el intento de pago excedido sin justificación | El servicio/base de datos lo rechaza; no se crea pago ni cambia el saldo | 0% | Fallido: monto de solo lectura | 100% | Aprobado: excedente rechazado sin pago | Aprobado | Se confirmó mensaje y ausencia de registro |
| TC-PAG-10 | RF-30, RF-33 | Exceder el saldo con justificación (CE válida según CU) | Reserva con saldo $96.30 | Monto $96.31; justificación no vacía | Enviar el excedente justificado y revisar pago/justificación/saldo | Se registra el pago con la justificación y se refleja el nuevo saldo según la regla del CU | 0% | Fallido: monto de solo lectura | 100% | Aprobado: pago, justificación, voucher y bitácora | Aprobado | Saldo resultante -$0.01 |
| PROMEDIO CE (10 escenarios) | RF-30 a RF-33 | Promedio de aprobación CE | Diez escenarios de la tabla | TC-PAG-01 a TC-PAG-10 | Aprobados / ejecutados × 100 en cada ciclo | Promedio CE: 50% en ciclo 1 y 100% en ciclo 2; delta +50 puntos porcentuales | 50% | 5/10 aprobados | 100% | 10/10 aprobados | Mejora +50 p.p. | Promedio de este bloque personal; no es el promedio grupal de CU-02 |

`Res.Aut1` y `Res.Aut2` son los resultados observados en los reportes de cada ciclo. Los porcentajes reflejan la proporción de aprobación por escenario.

### Tabla – Análisis De Valor Límite (AVL)

**TABLA – ANÁLISIS DE VALOR LÍMITE (AVL) – MONTO Y SALDO PENDIENTE**  
**Variables evaluadas:** monto parcial $40.00; monto inválido $0.00; saldo exacto $96.30; y excedente de un centavo $96.31.

| ID | Requisito Funcional | Escenario | Precondición / Rango | Datos de Prueba | Pasos (resum.) | Resultado Esperado | %Aut1 | Res.Aut1 | %Aut2 | Res.Aut2 | Estado final | Observaciones |
|---|---|---|---|---|---|---|---:|---|---:|---|---|---|
| TC-PAG-08 | RF-30 | Límite inferior inválido del monto | Reserva con saldo positivo | $0.00 | Enviar monto cero a la validación | Se rechaza porque el monto debe ser mayor que cero; no se persiste pago | 0% | Fallido: campo bloqueado | 100% | Aprobado: monto inválido rechazado | Aprobado | Caso parametrizado de TC-PAG-08 |
| TC-PAG-01 | RF-30, RF-32 | Monto parcial menor al saldo | Reserva con saldo $96.30 | $40.00; método Efectivo | Registrar el abono y revisar el saldo recalculado | Se registra $40.00 y deja $56.30 pendiente | 0% | Fallido: campo bloqueado | 100% | Aprobado: saldo $56.30, comprobante y bitácora | Aprobado | Frontera parcial válida |
| TC-PAG-02 | RF-30, RF-32 | Monto igual al saldo | Reserva con saldo $96.30 | $96.30 | Registrar el monto exacto y revisar la reserva en el selector | Pago aceptado; saldo $0.00; reserva ya no aparece entre las cobrables | 100% | Aprobado: saldo cero | 100% | Aprobado: pago exacto y reserva no cobrable | Aprobado | Frontera superior válida |
| TC-PAG-09 | RF-33 | Un centavo por encima del saldo sin justificación | Reserva con saldo $96.30 | $96.31; justificación vacía | Enviar el excedente y revisar pago/saldo | Se rechaza; no se crea pago ni cambia el saldo | 0% | Fallido: campo bloqueado | 100% | Aprobado: excedente rechazado | Aprobado | Frontera del excedente |
| TC-PAG-10 | RF-30, RF-33 | Un centavo por encima del saldo con justificación | Reserva con saldo $96.30 | $96.31; justificación válida | Enviar el excedente justificado y revisar pago/saldo | Se guarda el pago y la justificación; saldo resultante -$0.01 | 0% | Fallido: campo bloqueado | 100% | Aprobado: pago y justificación persistidos | Aprobado | Frontera del excedente justificado |
| PROMEDIO AVL (5 escenarios) | RF-30, RF-33 | Promedio de aprobación AVL | Cinco escenarios de límite | TC-PAG-01, 02, 08, 09 y 10 | Aprobados / ejecutados × 100 en cada ciclo | Promedio AVL: 20% en ciclo 1 y 100% en ciclo 2; delta +80 puntos porcentuales | 20% | 1/5 aprobados | 100% | 5/5 aprobados | Mejora +80 p.p. | Cálculo solo sobre los cinco casos AVL incluidos |

### Tabla De Decisión (TD)

**TABLA DE DECISIÓN (TD) – VALIDACIÓN DE REGISTRO DE PAGO**

| Regla | C1: reserva seleccionada con saldo > 0 | C2: monto numérico y > 0 | C3: monto ≤ saldo o excedente justificado | C4: método válido | C5: confirma (no cancela) | Caso asociado | Acción / resultado esperado |
|---|---|---|---|---|---|---|---|
| TD-PAG-01 | Sí | Sí | Sí, parcial | Sí | Sí | TC-PAG-01 | Registrar pago parcial y recalcular saldo |
| TD-PAG-02 | Sí | Sí | Sí, igual al saldo | Sí | Sí | TC-PAG-02 | Registrar pago; saldo $0.00; retirar reserva de la lista cobrable |
| TD-PAG-03 | Sí | Sí | Sí | Sí, tarjeta | Sí | TC-PAG-03 | Completar POS simulado, guardar método y voucher |
| TD-PAG-04 | Sí | Sí | Sí | Sí, transferencia | Sí | TC-PAG-04 | Guardar pago por transferencia |
| TD-PAG-05 | Sí | — | — | — | No | TC-PAG-05 | Cerrar sin insertar ni modificar datos |
| TD-PAG-06 | No | — | — | Sí | Sí | TC-PAG-06 / TC-PAG-07 | No ofrecer reserva sin saldo o pedir seleccionar una reserva |
| TD-PAG-07 | Sí | No | — | Sí | Sí | TC-PAG-08 | Rechazar monto inválido; no crear pago |
| TD-PAG-08 | Sí | Sí | No, excedente sin justificación | Sí | Sí | TC-PAG-09 | Rechazar excedente; no crear pago |
| TD-PAG-09 | Sí | Sí | Sí, excedente justificado | Sí | Sí | TC-PAG-10 | Guardar pago y justificación según CU-03 |
| TD-PAG-10 | Sí | Sí | Sí | No | Sí | TC-PAG-08 | Rechazar método ausente; no crear pago |

### Tabla Consolidada de Planeación y Ejecución Automatizada (TC-PAG-01 al TC-PAG-10)

**RESUMEN DE EJECUCIÓN AUTOMATIZADA – JONATHAN BRICEÑO (10 ESCENARIOS: TC-PAG-01 A TC-PAG-10)**  
**Estado actual:** los diez casos personales de CU-03 Registrar pago se automatizaron y ejecutaron en dos ciclos. La suite existente de CU-02 Crear reserva se conserva por separado y no se incluye en estos porcentajes.

| ID | Requisito Funcional | Escenario | Precondición / Rango | Datos de Prueba | Pasos (resum.) | Resultado Esperado | %Aut1 | Res.Aut1 | %Aut2 | Res.Aut2 | Estado final | Observaciones |
|---|---|---|---|---|---|---|---:|---|---:|---|---|---|
| TC-PAG-01 | RF-30, RF-32 | Pago parcial en efectivo | Reserva activa con saldo $96.30 | $40.00; efectivo | Seleccionar reserva, establecer monto, confirmar y revisar base | Pago $40.00; saldo $56.30; comprobante y auditoría | 0% | Fallido: monto bloqueado | 100% | Aprobado: $40.00, saldo $56.30, voucher y bitácora | Aprobado | Se retiró `ReadOnly` del campo para permitir abonos parciales |
| TC-PAG-02 | RF-30, RF-32 | Liquidación exacta | Reserva activa con saldo $96.30 | $96.30; efectivo | Confirmar pago por saldo completo; volver a consultar reservas cobrables | Pago guardado una vez; saldo cero; reserva no cobrable | 100% | Aprobado: saldo $0.00 | 100% | Aprobado: pago único, saldo cero | Aprobado | Fixture restaurada |
| TC-PAG-03 | RF-30, RF-31 | Pago con tarjeta | Reserva activa con saldo $96.30 | Tarjeta de crédito y débito; ambas variantes | Seleccionar tarjeta, esperar resultado POS y confirmar | Pago por variante; método correcto; voucher `cred-*` o `deb-*` | 100% | Aprobado: crédito y débito | 100% | Aprobado: métodos, vouchers y bitácora | Aprobado | POS es simulación local, no integración bancaria real |
| TC-PAG-04 | RF-30, RF-31 | Pago por transferencia | Reserva activa con saldo $96.30 | Transferencia bancaria; saldo completo | Seleccionar método y confirmar | Pago persistido con método correcto y voucher `trans-*` | 100% | Aprobado: transferencia | 100% | Aprobado: método, voucher y bitácora | Aprobado | Detalle del pago verificado |
| TC-PAG-05 | RF-30 | Cancelación antes de confirmar | Reserva con saldo positivo | Seleccionar reserva; pulsar Cancelar | Abrir formulario, seleccionar reserva, cancelar y revisar base | No se registra pago; saldo y conteo de pagos no cambian | 100% | Aprobado: datos sin cambios | 100% | Aprobado: datos sin cambios | Aprobado | Flujo alterno FA5 |
| TC-PAG-06 | RF-32 | Reserva sin saldo pendiente | Fixture con una reserva pagada | Saldo $0.00 | Abrir selector de reservas con saldo | La reserva no se ofrece o el servidor rechaza el intento | 100% | Aprobado: reserva no ofrecida | 100% | Aprobado: reserva no cobrable | Aprobado | Caso saldado preparado en fixture aislada |
| TC-PAG-07 | RF-30 | Reserva no seleccionada | Modal abierto; selector en valor inicial | Sin seleccionar reserva | Confirmar y revisar el registro de pagos | Validación; no insertar pago ni cambiar saldo | 0% | Fallido: mostró monto inválido | 100% | Aprobado: pide seleccionar reserva | Aprobado | Se añadió validación explícita de selección antes del monto |
| TC-PAG-08 | RF-30 | Monto inválido o método ausente | Reserva con saldo positivo; interfaz local | Vacío, texto, $0.00, -$0.01 y método vacío, en subcasos | Ejecutar cada variación contra validación y revisar la base | Cada variación se rechaza sin pago; saldo no cambia | 0% | Fallido: monto bloqueado | 100% | Aprobado: montos y método inválidos rechazados | Aprobado | Validación de servidor conservada |
| TC-PAG-09 | RF-33 | Excedente sin justificación | Reserva con saldo $96.30 | $96.31; justificación vacía | Enviar excedente y revisar pago/saldo | Rechazo por exceder saldo; no se registra pago | 0% | Fallido: monto bloqueado | 100% | Aprobado: excedente rechazado sin pago | Aprobado | Servicio y trigger impiden guardar |
| TC-PAG-10 | RF-30, RF-33 | Excedente justificado | Reserva con saldo $96.30 | $96.31; justificación “Ajuste autorizado para prueba” | Enviar excedente justificado y consultar pago/saldo | Se registra monto, método, usuario y justificación; se muestra comprobante | 0% | Fallido: monto bloqueado | 100% | Aprobado: datos, voucher y bitácora | Aprobado | Saldo resultante -$0.01 |
| PROMEDIO GENERAL (10 PRUEBAS PERSONALES) | RF-30 a RF-33 | Promedio de aprobación del ciclo | Diez escenarios ejecutados | TC-PAG-01 a TC-PAG-10 | Aprobados / ejecutados × 100 en cada ciclo | Promedio personal: 50% en ciclo 1 y 100% en ciclo 2; delta +50 puntos porcentuales | 50% | 5/10 aprobados | 100% | 10/10 aprobados | Mejora +50 p.p. | No representa el promedio grupal de los 40 escenarios de CU-02 |

**Promedio de aprobación por ciclo:** casos aprobados / casos ejecutados × 100.  
**Delta:** promedio ciclo 2 − promedio ciclo 1, en puntos porcentuales.  
Los diez casos personales fueron ejecutados en ambos ciclos. El 50% y 100% son promedios de este bloque de CU-03, no del grupo ni del CU-02 Crear reserva.

## Programación de pruebas automatizada

| Fase | Actividad | Responsable | Evidencia |
|---|---|---|---|
| Preparación | Confirmar aplicación local, base de pruebas exclusiva, reserva 900001 con saldo $96.30 y métodos de pago | Jonathan Briceño | Fixture local; sin credenciales en evidencias |
| Ciclo 1 — 09/12/2026, 17:00 | Ejecutar TC-PAG-01 a TC-PAG-10 antes de las correcciones | Jonathan Briceño | `hotel-solaris-tests/reports/ciclo1_pago.xml` y `.html`; 5/10 aprobados (50%) |
| Corrección — 09/12/2026 | Habilitar edición del monto y validar la reserva seleccionada antes de validar el monto | Jonathan Briceño / responsable del módulo | `RegistrarPago.aspx`, `RegistrarPago.aspx.vb`; compilación correcta |
| Ciclo 2 — 09/12/2026, 17:12 | Repetir los diez escenarios tras las correcciones; verificar pagos, saldos, métodos, vouchers y bitácora | Jonathan Briceño | `hotel-solaris-tests/reports/ciclo2_pago.xml` y `.html`; 10/10 aprobados (100%) |
| Cierre — 09/12/2026 | Calcular promedios y delta individual, y documentar los hallazgos | Jonathan Briceño | Este plan; CE 50%→100% (+50 p.p.); AVL 20%→100% (+80 p.p.) |

El objetivo de mejora de 3–5 % corresponde al ejercicio global acordado para el grupo. El resultado personal de CU-03 aumentó 50 puntos porcentuales en CE; no se presenta como promedio del grupo ni como el resultado de CU-02.

## Evidencia de código y repositorio

- **Repositorio del proyecto:** [https://github.com/inselse/HotelSolaris](https://github.com/inselse/HotelSolaris).
- **Automatización CU-03:** `hotel-solaris-tests/tests/test_registrar_pago_jonathanb.py` (TC-PAG-01 a TC-PAG-10) y `hotel-solaris-tests/pages/registrar_pago_page.py`.
- **Evidencia de ejecución:** `hotel-solaris-tests/reports/ciclo1_pago.xml`, `ciclo1_pago.html`, `ciclo2_pago.xml` y `ciclo2_pago.html`.
- **Cambio funcional aplicado:** `HotelSolaris.Web/Modulos/Pagos/RegistrarPago.aspx` y `RegistrarPago.aspx.vb`.
- **Automatización existente de Persona 3 para CU-02:** permanece en `hotel-solaris-tests/tests/test_crear_reserva_jonathanb_21_30.py`; no se mezcló con estos resultados.
- **Capturas para el documento PDF:** Jonathan puede capturar el código de la suite y los reportes. No incluir credenciales en las capturas.

## Conclusiones y Aprendizajes — Jonathan Briceño

**Conclusión de pruebas:** en el primer ciclo aprobaron 5 de 10 escenarios (50%). Se detectaron dos defectos: el monto no se podía editar, lo que bloqueaba pagos parciales, montos inválidos y excedentes; y al omitir la reserva se mostraba una validación incorrecta de monto. Tras habilitar el campo y corregir el orden de validación, el segundo ciclo aprobó 10 de 10 casos (100%), una mejora personal de **+50 puntos porcentuales**. En el subconjunto AVL, el resultado pasó de 1/5 (20%) a 5/5 (100%), **+80 puntos porcentuales**.

**Aprendizajes:** comprobar no solo el mensaje de la interfaz, sino también monto, método, usuario, justificación, saldo, voucher y bitácora persistidos; validar las entradas inválidas y las fronteras de monto; y utilizar una base aislada restaurable. La suite CU-02 Crear reserva se mantuvo intacta y separada de este plan CU-03 Registrar pago.
