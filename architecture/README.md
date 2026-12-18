# FALI32 — Registro de decisiones de arquitectura

**Documento:** FALI32-ARCH-001  
**Revisión:** 0.1 — 18 de diciembre de 2026  
**Estado:** diseño en desarrollo; no constituye una especificación de silicio validada.

Este registro reúne las decisiones vigentes para el prototipo, sus motivos y los asuntos pendientes. La [especificación funcional FALI32-SPEC-001 v0.2](../docs/FALI32-SPEC-001.md) conserva los requisitos y objetivos históricos. Cuando una decisión posterior cambia un parámetro preliminar, se indica aquí expresamente. Los informes del laboratorio conservan la evidencia experimental, sin confundirse con decisiones de diseño.

**Estados:** ACORDADO = objetivo de diseño; VALIDADO FUNCIONALMENTE = evidencia de simulación del bloque indicado; PENDIENTE = detalle o implementación no resueltos; HISTÓRICO = propuesta anterior, no vigente para el prototipo.

## Índice de decisiones

| ID | Tema | Estado |
| --- | --- | --- |
| ADR-001 | Dos núcleos RISC-V de 32 bits | Acordado |
| ADR-002 | FPU FP32 dedicada por núcleo | Acordado |
| ADR-003 | Administrador de tareas independiente | Acordado; despacho pendiente |
| ADR-004 | Selector único de 32 tareas | Validado funcionalmente; integración pendiente |
| ADR-005 | Disponibilidad, reposo y preempción | Acordado como objetivo; mecanismos pendientes |
| ADR-006 | Periféricos autónomos e IMU | Acordado; implementación pendiente |
| ADR-007 | Radio y Bluetooth en un mismo componente | Acordado; integración pendiente |
| ADR-008 | Buses e interfaces | Parcialmente acordado |
| ADR-009 | Configuración adaptable y programación multilingüe | Acordado como requisito |
| ADR-010 | Prototipo FPGA y PCB | Acordado como estrategia; selección pendiente |

## ADR-001 — Núcleos principales

El prototipo tendrá **dos núcleos RISC-V de 32 bits, físicamente equivalentes en capacidades y frecuencia de funcionamiento**. Cualquier núcleo podrá ejecutar cualquier tarea compatible; no hay prioridad entre núcleos ni obligación de repartir el trabajo equitativamente. La duplicación del mismo diseño reduce el esfuerzo de desarrollo y validación.

La propuesta inicial de cuatro núcleos de SPEC-001 v0.2 queda como antecedente, no como requisito del prototipo actual. No se ha fijado una frecuencia definitiva ni un conjunto completo de extensiones ISA. El simulador existente usa un subconjunto de RV32I; no demuestra un núcleo completo ni conformidad RISC-V.

## ADR-002 — Recursos matemáticos

Cada núcleo contará con su propia ALU y una **FPU de precisión simple FP32 (IEEE 754)** dedicada. Se descarta una FPU única compartida para el prototipo: ambos núcleos deben poder realizar operaciones en punto flotante sin competir por esa misma unidad. La elección FP32 busca equilibrar precisión, coste lógico y consumo frente a FP64.

La resolución de 0,001 mencionada para aplicaciones de control es un objetivo de aplicación, no una garantía universal de error numérico. Quedan pendientes las operaciones soportadas, extensiones ISA, redondeo, excepciones, latencias, recursos y validación de conformidad.

## ADR-003 — Administrador de tareas (Hardware Manager)

Lógica dedicada e independiente de los núcleos de aplicación. El Manager coordina tareas y eventos; no ejecuta el programa de usuario. Los núcleos notifican su disponibilidad y solicitan trabajo. No se requiere que el Manager consulte continuamente si están libres.

Al asignar una tarea, debe excluirla de las pendientes antes de atender otra solicitud. Si ambos núcleos solicitan trabajo al mismo tiempo, las solicitudes se atienden secuencialmente; el orden entre núcleos es independiente de las prioridades de tareas. No se exige equidad en el reparto de trabajo. Si no hay tarea válida, la solicitud puede permanecer pendiente.

Esta decisión actualiza la aspiración de despacho simultáneo de RF-004 de SPEC-001 v0.2. La ejecución paralela de los núcleos no exige selección simultánea de dos ganadores. La lógica de asignación, confirmación y exclusión atómica sigue pendiente de integración y validación.

## ADR-004 — Selector de tareas

Se reutiliza un único selector de 32 entradas, basado en un árbol binario de 31 selectores de dos entradas y cinco niveles. Cada entrada contiene un paquete paralelo de 56 bits:

| Campo | Bits |
| --- | --- |
| Habilitación/validez | 55 |
| ID | 54:50 |
| Duración | 49:34 |
| Llegada | 33:2 |
| Prioridad | 1:0 |

Orden de selección: tarea habilitada, mayor prioridad (0 a 3), menor llegada sin signo, menor duración, menor ID. Si no existe una tarea habilitada, la salida es inválida; los demás campos no representan una asignación.

Los selectores de 2, 4, 8, 16 y 32 entradas permiten reutilizar la estructura. El laboratorio registra 961 casos correctos y cero fallidos para los seis conjuntos de vectores de la sesión, incluidos 290 casos del selector de 32. No constituyen una comprobación exhaustiva de todas las combinaciones ni del despacho entre núcleos.

Evidencia: [LAB-LOGISIM-008](../laboratory/logisim/LAB-LOGISIM-008.md). Pendiente: desbordamiento de llegada, integración con almacenamiento y despacho, síntesis física y temporización.

## ADR-005 — Reposo, energía y preempción

Un núcleo sin trabajo puede mantener activa su solicitud y esperar una asignación, sin ejecutar un bucle de consultas. Se busca reducir actividad y consumo de núcleos, FPU y periféricos no utilizados; los mecanismos concretos de habilitación de reloj y despertar deben diseñarse según la tecnología seleccionada.

La suspensión, reanudación y preempción son objetivos de la arquitectura multitarea. Se conservará el contexto necesario para reanudar una tarea. No está definido aún cuándo se interrumpe una tarea en ejecución, cómo se guarda/restaura su contexto ni cómo se resuelven solicitudes durante una suspensión. El despacho básico a un núcleo disponible no debe confundirse con la política de preempción.

Antecedentes: RF-003, RF-004 y RF-008 de SPEC-001; [simulaciones](../simulations/) y [prototipo experimental M001](../laboratory/manager/M001/). No equivalen a la integración física final.

## ADR-006 — Procesamiento autónomo de movimiento

La placa CORE incluirá una IMU de seis ejes (giroscopio y acelerómetro), con comunicación SPI dedicada hacia la lógica de adquisición. El modelo de sensor sigue abierto; se evaluaron ICM-42688-P y BMI270.

El subsistema de procesamiento IMU será independiente de los dos núcleos principales, de modo que pueda adquirir y procesar datos de movimiento y entregar resultados sin intervención continua de ellos. No reemplaza las FPU de los núcleos. Se busca delegar trabajo repetitivo a periféricos especializados para mejorar el rendimiento global sin depender solo de la frecuencia de CPU.

Pendientes: ubicación e implementación física exactas de la lógica autónoma, algoritmos, frecuencia de muestreo, precisión, sincronización, registros de resultados y notificación.

## ADR-007 — Comunicaciones inalámbricas

La placa CORE incorporará un componente independiente **Nordic nRF52840** como objetivo de diseño para Bluetooth LE y radio propietaria de 2,4 GHz. Un único componente gestionará ambas modalidades, en lugar de dos módulos separados. Su procesador y firmware de comunicaciones permitirán descargar trabajo de los núcleos FALI32.

Modalidades previstas: Bluetooth, radio propietaria, comunicación cableada y funcionamiento con radio desactivada. Esto no implica que ambas modalidades de radio puedan operar simultáneamente sin coordinación.

Se evaluó el módulo Raytac MDBT50Q-1MV2 como alternativa de integración; su selección definitiva, antena, protocolo, compatibilidad con dispositivos externos, coexistencia, consumo y latencias permanecen pendientes. No se declara una implementación inalámbrica validada.

## ADR-008 — Interconexión

SPI se utilizará para la comunicación con la IMU integrada en la PCB. SPI es también una interfaz candidata para el nRF52840; aún no se ha fijado su protocolo de intercambio ni si compartirá infraestructura con otros periféricos.

La interconexión interna del FALI32, entre núcleos, Manager, memoria y subsistemas autónomos, se definirá separadamente de los enlaces SPI de la placa. Quedan pendientes la topología, arbitraje, mapa de memoria, DMA, interrupciones, coherencia y protección del acceso concurrente. No se ha seleccionado un bus interno definitivo.

## ADR-009 — Arquitectura adaptable y lenguaje

Se mantienen los requisitos RF-001, RF-002, RF-005 y RF-006 de SPEC-001: programación accesible y multilingüe, bibliotecas integradas, ejecución orientada a eventos y perfiles de aplicación configurables desde el entorno y el compilador.

El usuario expresa qué desea construir. El entorno identifica los componentes declarados y sus necesidades, selecciona bibliotecas y propone la configuración; el compilador organiza recursos, prioridades y dependencias; el Manager coordina la ejecución; los núcleos y periféricos realizan el trabajo. Se preservará la posibilidad de configuración avanzada.

Los perfiles podrán combinar funcionamiento económico, multitarea y en cascada. No se han fijado la gramática, el compilador, el formato de ejecutables ni el mecanismo de configuración física.

## ADR-010 — Prototipado y placa CORE

El prototipado inicial se realizará sobre FPGA. No se seleccionará ni comprará una placa definitiva antes de estimar y comprobar los recursos de un núcleo completo con FPU y del conjunto integrado. Se estudiarán lógica, memoria, GPIO, herramientas de síntesis y ruteo, documentación, disponibilidad y coste.

La placa CORE deberá ser compacta e incorporar los sensores y comunicaciones indicados arriba. No se han fijado sus dimensiones definitivas, memoria externa, alimentación, conectores ni asignación de pines. Las frecuencias iniciales discutidas (incluidos 240 MHz/núcleo en SPEC-001 y una propuesta de 100 MHz) no son especificaciones aprobadas ni resultados medidos.

## Mapa conceptual (no es un esquema eléctrico)

```text
PCB FALI32 CORE
  FPGA / lógica FALI32
    Hardware Manager — selector de 32 tareas
    Núcleo 0 — ALU + FPU FP32
    Núcleo 1 — ALU + FPU FP32
    Subsistemas autónomos / controladores
    Interconexión y memoria por definir
  IMU de seis ejes — SPI dedicado hacia adquisición autónoma
  nRF52840 — Bluetooth LE / radio propietaria
```

La partición física de los subsistemas autónomos y los enlaces internos sigue abierta.

## Mantenimiento de este registro

- Cada nueva decisión debe registrar fecha, estado, motivo y alternativas relevantes.
- Las decisiones sustituidas conservarán su antecedente; no se borrará su historia.
- Las pruebas se enlazarán al informe correspondiente, sin elevar un objetivo a resultado validado.
- Antes de diseñar un bloque, revisar este registro y la especificación funcional.
- Los detalles no confirmados se mantienen pendientes, aunque se hayan discutido en conversaciones previas.

## Historial

| Revisión | Fecha | Cambio |
| --- | --- | --- |
| 0.1 | 18/12/2026 | Consolidación inicial de decisiones vigentes de núcleos, FPU, despacho, periféricos, comunicaciones y estrategia de prototipado. |
