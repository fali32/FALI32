# FALI32 — Prueba 002: planificación bajo carga periódica

**Fecha:** 11/12/2026  
**Estado:** modelo abstracto reproducido en PC.

## Objetivo

Comparar uno, dos y cuatro núcleos con y sin preempción ante una carga periódica hipotética inspirada en control de vuelo. No es una simulación de vuelo ni un benchmark de instrucciones RISC-V.

## Metodología

El [script](fali32_prueba_002.py) genera tareas durante 100 ms (100.000 µs) y después vacía las colas. Resolución temporal: 5 µs. Prioridad fija (0 es la mayor); desempate por plazo absoluto, llegada e identificador. La preempción selecciona las tareas mejor clasificadas, sin coste de despacho ni cambio de contexto.

| Tarea | Período (µs) | CPU supuesta (µs) | Plazo relativo (µs) | Prioridad |
| --- | ---: | ---: | ---: | ---: |
| GIRO | 250 | 35 | 250 | 0 |
| CONTROL | 250 | 110 | 250 | 0 |
| MANDO | 2000 | 80 | 2000 | 1 |
| TELEMETRIA | 10000 | 450 | 10000 | 2 |
| REGISTRO | 10000 | 650 | 10000 | 3 |
| EVENTO | 20000 (3 simultáneos) | 200 | 1000 | 1 |

Se generan 885 instancias: 400 GIRO, 400 CONTROL, 50 MANDO, 10 TELEMETRIA, 10 REGISTRO y 15 EVENTO. Los plazos son relativos a la llegada de cada instancia. Las tareas son independientes, incluso GIRO y CONTROL; todavía no se modelan dependencias de datos.

## Resultados reproducidos

| Núcleos | Preempción | Fuera de plazo | Ocupación media | Preempciones |
| ---: | --- | ---: | ---: | ---: |
| 1 | No | 160 | 76,0 % | 0 |
| 2 | No | 20 | 38,0 % | 0 |
| 4 | No | 0 | 19,0 % | 0 |
| 1 | Sí | 5 | 76,0 % | 145 |
| 2 | Sí | 0 | 38,0 % | 70 |
| 4 | Sí | 0 | 19,0 % | 0 |

### Detalle de dos núcleos

| Tarea | Tarde sin / con preempción | Máxima respuesta sin / con (µs) | Plazo (µs) |
| --- | --- | --- | ---: |
| GIRO | 5 / 0 | 345 / 35 | 250 |
| CONTROL | 15 / 0 | 455 / 110 | 250 |
| MANDO | 0 / 0 | 515 / 440 | 2000 |
| TELEMETRIA | 0 / 0 | 905 / 990 | 10000 |
| REGISTRO | 0 / 0 | 1310 / 1440 | 10000 |
| EVENTO | 0 / 0 | 435 / 565 | 1000 |

## Conclusión y limitaciones

Dos núcleos con preempción cumplen los 885 plazos de esta carga hipotética, igual que cuatro núcleos. La ocupación media del 38 % no garantiza por sí sola el cumplimiento en el peor caso. Los resultados no prueban suficiencia para un dron real, ni frecuencia de reloj, ni rendimiento físico.

El código mantiene las tareas que siguen seleccionadas y utiliza núcleos libres; solo desplaza tareas activas cuando quedan fuera de la selección de mayor prioridad. Sin embargo, reevalúa el estado en pasos discretos, no representa aún las notificaciones físicas de disponibilidad exigidas por RF-004. El siguiente modelo deberá representar este intercambio explícitamente y añadir costes de despacho, cambios de contexto, accesos a memoria y dependencias.

Los resultados fueron reproducidos en Python 3.13 en Windows y comprobados nuevamente antes de publicar.

**Facundo Mendez & Lía — FALI32**
