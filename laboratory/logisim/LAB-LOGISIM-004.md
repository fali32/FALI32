# LAB-LOGISIM-004 — Bus de tareas y selector de paquetes de 56 bits

**Fecha:** 13–14 de diciembre de 2026 (Argentina)  
**Entorno:** Logisim-evolution 5.1.0  
**Antecedente:** [LAB-LOGISIM-003](LAB-LOGISIM-003.md)  
**Archivo original archivado:** [FALI32_PRIMOCIRC_v4.circ](FALI32_PRIMOCIRC_v4.circ), 14 circuitos, 57.293 bytes, blob Git `743f986c696d037597ad32f0a9c9d506a0e3cb3e` verificado contra el archivo recibido.

## Objetivo

Simplificar las interconexiones visibles del árbol del Hardware Manager mediante un formato común de tarea, manteniendo sus reglas de selección y evitando volver a empaquetar la tarea ganadora.

## Formato provisional del bus

56 bits en paralelo, sin serialización ni reloj propio. Índices inclusivos:

| Campo | Bits del bus | Ancho |
|---|---|---:|
| PRIORIDAD | 1:0 | 2 |
| LLEGADA | 33:2 | 32 |
| DURACION | 49:34 | 16 |
| ID | 54:50 | 5 |
| HABILITADA / VALIDEZ | 55 | 1 |

Prioridades: 00 baja, 01 normal, 10 alta, 11 crítica. Los campos numéricos se interpretan sin signo. En el árbol, el bit 55 indica si el candidato puede participar; en la salida final indica si existe un ganador válido.

## Nuevos circuitos

### BUS_TAREA

Cinco entradas de 2, 32, 16, 5 y 1 bits, conectadas a un separador de cinco ramificaciones utilizado en sentido inverso (orientación Oeste). Salida BUS_SALIDA de 56 bits. Es una agrupación de conexiones, no una operación de procesamiento.

### DESCOMPONER_TAREA

Entrada ENTRADA_BUS_DESC de 56 bits. Separador orientado al Este, misma asignación de bits. Cinco salidas correspondientes a los campos originales. Durante el montaje se detectaron y corrigieron los bits 44 y 50, inicialmente intercambiados entre duración e ID.

### SELECTOR_BUS_2_TAREAS

Dos entradas y una salida de 56 bits; dos instancias de DESCOMPONER_TAREA; una instancia del SELECTOR_TAREA anterior; un multiplexor 2:1 de 56 bits.

- Cada bus original se deriva hacia su descomponedor y directamente al multiplexor.
- Los campos de A y B alimentan las entradas respectivas de SELECTOR_TAREA.
- Entrada 0 del multiplexor: bus B. Entrada 1: bus A.
- SELECCION_A controla el multiplexor. La salida SELECCION_VALIDA del selector no necesita cable externo en este diseño: la validez viaja en el bit 55 del paquete seleccionado.
- Si ninguno está habilitado, SELECCION_A=0 y se transmite B con bit 55=0. Los demás bits se ignoran.
- La tarea ganadora se transmite intacta. No se necesita un BUS_TAREA adicional a la salida del selector.

La preferencia entre dos tareas habilitadas permanece: mayor prioridad, menor marca temporal de llegada, menor duración estimada, menor ID. La habilitación prevalece sobre todos los criterios. No se introduce una nueva regla de planificación.

## Pruebas manuales de agrupación y separación

Representación del bus en siete filas de ocho bits, de más significativo a menos significativo:

| Campo activado | Patrón hexadecimal del bus (56 bits) |
|---|---|
| Prioridad, todos en 1 | 00000000000003 |
| Habilitación | 80000000000000 |
| ID, todos en 1 | 7C000000000000 |
| Duración, todos en 1 | 03FFFC00000000 |
| Llegada, todos en 1 | 000003FFFFFFFC |

BUS_TAREA: cinco pruebas individuales correctas mediante capturas o confirmación del operador. DESCOMPONER_TAREA: habilitación, ID, duración y prioridad correctas. En llegada se observó un bit de entrada en cero y la salida lo reprodujo correctamente; no se recibió captura posterior con los 32 bits en uno. Se considera validado el comportamiento observado, con la repetición del patrón completo pendiente. Las resistencias Pull introducidas durante las bromas del montaje no forman parte del diseño previsto y deben estar ausentes en la versión final.

## Pruebas manuales del selector de buses

Valores de prioridad, ID, llegada y duración expresados en decimal. Las pruebas se realizaron en Logisim; los datos proceden de capturas y confirmaciones del operador.

| N.º | Escenario | Resultado esperado | Evidencia |
|---|---|---|---|
| 1 | Solo A habilitada | A, válido | Captura correcta |
| 2 | Solo B habilitada, prioridad 3 | B, válido | Captura correcta tras completar los bits |
| 3 | Ambas habilitadas, prioridad A=1, B=3 | B | Captura correcta |
| 4 | Ambas habilitadas, prioridad A=3, B=1 | A | Captura correcta |
| 5 | Ninguna habilitada, prioridades A=3, B=1 | B por defecto, inválido | Operador confirma B; bit 55 no verificado en captura |
| 6 | Solo B habilitada, prioridad A=3, B=1 | B, válido | Captura correcta |
| 7 | Ambas habilitadas, prioridad 3, llegada y duración 0, ID A=1, B=2 | A | Confirmación del operador tras igualar prioridades |
| 8 | Mismas condiciones, ID A=2, B=1 | B | Captura correcta |
| 9 | ID A=2, B=1, llegada A=0, B=1 | A | Captura correcta |
| 10 | Llegadas iguales a 0, duración A=0, B=1 | A | Confirmación del operador |
| 11 | Llegadas iguales a 0, duración A=2, B=1 | B | Captura correcta |

Once escenarios realizados con resultados esperados comunicados; la verificación completa del bit de validez en la prueba 5 queda pendiente. No constituyen una validación exhaustiva, ni se volvió a ejecutar Logisim desde el entorno de documentación.

## Resultado y decisiones de diseño

El selector anterior exponía 10 entradas y 5 salidas; el nuevo expone dos entradas y una salida. Esto reduce de 15 a 3 las conexiones externas visibles (80%), sin reducir la información transportada: 112 bits de entrada y 56 de salida.

Los separadores no introducen procesamiento lógico por sí mismos. No se afirma una reducción de LUT, área o latencia física por agrupar buses. La implementación de los multiplexores y el ruteo deberán evaluarse mediante síntesis y análisis temporal.

La alternativa inicial de descomponer, seleccionar y volver a empaquetar fue descartada en favor de conservar los buses originales y multiplexar el paquete completo. El circuito fue cableado por el operador con revisión posterior; se corrigió el orden de las entradas del multiplexor.

## Pendientes

- Nombrar los tres pines del nuevo selector en una futura revisión. El archivo original archivado conserva el nombre exacto SELECTOR_BUS_2_TAREA (singular); en el informe se utiliza SELECTOR_BUS_2_TAREAS como nombre descriptivo. Se verificó la ausencia de resistencias Pull y la asignación de los campos en ambos separadores mediante inspección XML, sin repetir la simulación.
- Repetir los casos pendientes y probar patrones mixtos y límites de campos.
- Construir SELECTOR_BUS_4_TAREAS con tres instancias del nuevo selector, validarlo en cascada y ampliar hacia 8, 16 y 32 tareas. Se conservan los selectores anteriores como referencia.
- Resolver el desbordamiento de las marcas temporales y diseñar la selección/asignación de dos ganadores sin duplicaciones.
- Sintetizar y medir utilización, camino crítico y frecuencia alcanzable en el FPGA. No hay mediciones nuevas todavía.

Este informe documenta la sesión; no sustituye al archivo original ni implica que el Hardware Manager completo esté terminado.

## Revisión 4.1

Archivo original actualizado: [FALI32_PRIMOCIRC_v4_1.circ](FALI32_PRIMOCIRC_v4_1.circ), 57.427 bytes, blob `d8fa836602e7af9c18ac4f2cea1da4127a750216`. Comparación textual con v4: únicamente se agregaron tres etiquetas de pines a SELECTOR_BUS_2_TAREA: ENTRADA_SUPERIOR (A), ENTRADA_INFERIOR (B) y SALIDA. No se modificaron conexiones ni otros componentes. Sin resistencias Pull. Esta revisión resuelve el pendiente de nombrar los pines; no se repitió la simulación.
