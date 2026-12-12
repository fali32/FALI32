# FALI32 — Adquisición SPI: latencia y contención
**Fecha:** 12 de diciembre de 2026  
**Estado:** modelos temporales experimentales; ambas pruebas Verilog reproducidas en Windows por el usuario con Icarus Verilog 14.0. No constituyen RTL sintetizable.

## Objetivo
Comparar la adquisición autónoma de una muestra de giroscopio mediante registros del SPI, DMA durante la recepción y DMA posterior a la recepción. Evaluar la influencia de la disponibilidad de núcleos, preempción y contención de memoria. Estos ensayos son complementarios a las pruebas funcionales 001 y 002 y no sustituyen la futura validación del Hardware Manager.

## Supuestos
- Reloj interno ideal de 100 MHz (10 ns por ciclo); SPI de 10 MHz; un byte de comando y seis de muestra (56 bits, 560 ciclos o 5,60 µs).
- Muestra fija 0x1234ABCD5678; período de referencia de 125 µs (8 kHz). No se simula un flujo continuo de muestras.
- Despacho del Manager: 2 ciclos; cambio de contexto agregado: 32 ciclos. No son mediciones.
- Dos lecturas de palabras por muestra, un ciclo por acceso concedido; un ciclo por escritura DMA concedida. Sin coste adicional de bus en lectura directa.
- Si ambos núcleos están ocupados, el primero se libera en el ciclo 800 y el segundo en el 900 (supuesto; el modelo usa la primera disponibilidad). La tarea entrante puede provocar preempción cuando se habilita.
- Contención artificial del puerto BRAM en los intervalos inclusivos 401–408, 561–576 y 609–616.

## Archivos y reproducción
Desde esta carpeta, en la consola de OSS CAD Suite:
```cmd
iverilog -g2012 -o latencia_spi.vvp latencia_spi.v
vvp latencia_spi.vvp
iverilog -g2012 -o latencia_spi_carga.vvp latencia_spi_carga.v
vvp latencia_spi_carga.vvp
python latencia_spi_carga.py
```
Los bancos de prueba generan archivos VCD que pueden abrirse en GTKWave. Los fuentes son [latencia_spi.v](latencia_spi.v), [latencia_spi_carga.v](latencia_spi_carga.v) y [latencia_spi_carga.py](latencia_spi_carga.py).

## Ensayo A — Núcleo libre, sin contención
| Variante | Ciclos totales | Latencia (µs) |
| --- | ---: | ---: |
| Directa | 564 | 5,64 |
| DMA streaming | 565 | 5,65 |
| DMA posterior | 566 | 5,66 |

Salida observada: FALI32: DATOS CORRECTOS EN LAS TRES VARIANTES.

## Ensayo B — Cuatro escenarios, tres variantes
Todos los valores temporales de la tabla están expresados en ciclos desde el origen de cada ensayo. La espera BRAM acumula ciclos bloqueados, incluso los solapados con la recepción SPI; no equivale directamente a la diferencia de latencia total.
| Caso | Método | Total | Datos listos | Núcleo asignado | Espera BRAM | Preempción |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| 1 Libre | Directo | 564 | 560 | 562 | 0 | 0 |
| 1 Libre | DMA streaming | 565 | 561 | 563 | 0 | 0 |
| 1 Libre | DMA posterior | 566 | 562 | 564 | 0 | 0 |
| 2 Ocupados | Directo | 802 | 560 | 800 | 0 | 0 |
| 2 Ocupados | DMA streaming | 802 | 561 | 800 | 0 | 0 |
| 2 Ocupados | DMA posterior | 802 | 562 | 800 | 0 | 0 |
| 3 Preempción | Directo | 596 | 560 | 594 | 0 | 1 |
| 3 Preempción | DMA streaming | 597 | 561 | 595 | 0 | 1 |
| 3 Preempción | DMA posterior | 598 | 562 | 596 | 0 | 1 |
| 4 Preempción y contención | Directo | 596 | 560 | 594 | 0 | 1 |
| 4 Preempción y contención | DMA streaming | 618 | 577 | 611 | 29 | 1 |
| 4 Preempción y contención | DMA posterior | 618 | 578 | 612 | 20 | 1 |

Salida observada: FALI32: DATOS CORRECTOS EN LOS 12 ENSAYOS. Los resultados Verilog coinciden con el modelo Python.

## Interpretación y límites
- Con un núcleo libre, el SPI explica más del 98,9 % de la latencia total en las tres variantes.
- En los escenarios de núcleos ocupados, la preempción modelada reduce la latencia directa de 8,02 a 5,96 µs (25,7 %).
- En el escenario artificial de contención, el acceso directo evita la espera BRAM por construcción del modelo. Ambos DMA llegan a 6,18 µs.
- Se comprueba la recuperación de una muestra fija y las latencias bajo los supuestos indicados; no se ejecuta un PID, no se simulan señales físicas SPI, un DMA real, arbitraje general, instrucciones RISC-V, ni guardado/restauración real de contexto. No hay prueba de vuelo, síntesis, medición de consumo o garantía de plazos en el peor caso.
- Mantener como alternativas de investigación la lectura directa de muestras pequeñas y DMA para transferencias mayores. Evaluar registros estables o doble búfer, eventos de muestras consecutivas, arbitraje y costes reales de contexto antes de elegir la implementación.

## Contexto de diseño discutido (prototipo, sujeto a validación)
Dos núcleos RISC-V de 32 bits, una FPU FP32 independiente por núcleo, 32 plazas de tareas y cuatro prioridades (baja, normal, alta, crítica). Ante llegada simultánea de tareas de igual prioridad se propone seleccionar la de menor tiempo de procesamiento estimado; todavía debe comprobarse el efecto sobre plazos y postergación. Manager con memoria dedicada y periféricos autónomos. La aplicación FPV es referencia exigente para dimensionar hardware; el diferencial del proyecto sigue siendo el entorno sencillo y el compilador. Estos modelos no implementan ni validan esas capacidades completas y no modifican la especificación formal.

**Facundo Mendez & Lía — FALI32**
