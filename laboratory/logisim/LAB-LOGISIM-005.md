# LAB-LOGISIM-005 — Selector de 4 tareas por buses de 56 bits

**Fecha:** 17 de diciembre de 2026 (Argentina)  
**Entorno:** Logisim-evolution 5.1.0  
**Antecedente:** [LAB-LOGISIM-004](LAB-LOGISIM-004.md)  
**Proyecto:** [FALI32_PRIMOCIRC_v5_BUS4.circ](FALI32_PRIMOCIRC_v5_BUS4.circ), 15 circuitos  
**SHA-256:** `2E579A1A2DEDD609EE6E66425A7D692D5CE03629C0C5FD476D31CCE62E8B1BE8`

## Objetivo

Cerrar dos comprobaciones de la revisión 4.1 y construir la primera cascada de selectores de paquetes completos. El selector de cuatro tareas con señales separadas de LAB-LOGISIM-003 se conserva como referencia.

## Comprobaciones de la revisión 4.1

Se utilizó [FALI32_PRIMOCIRC_v4_1.circ](FALI32_PRIMOCIRC_v4_1.circ), ya archivado en el repositorio.

| Circuito y vector | Estímulo | Resultado verificado |
|---|---|---|
| DESCOMPONER_TAREA · [llegada.txt](vectores/llegada.txt) | Entrada `0x000003FFFFFFFC` | Llegada `0xFFFFFFFF`, otros campos en cero. 1/1 |
| SELECTOR_BUS_2_TAREA · [validez.txt](vectores/validez.txt) | A y B deshabilitadas con prioridades 3 y 1 | Salida B `0x00000000000001`, bit 55 en cero. 1/1 |

El segundo caso completa la prueba manual 5 de LAB-LOGISIM-004. El valor de los campos de una salida inválida debe ignorarse.

## Estructura

`SELECTOR_BUS_4_TAREAS` contiene tres instancias de `SELECTOR_BUS_2_TAREA`. La rama superior recibe TAREA_0 a TAREA_1 y la inferior TAREA_2 a TAREA_3. Sus ganadoras alimentan el selector final en ese orden. El árbol equivale a 3 selectores de dos entradas en 2 niveles. Cada etapa propaga el paquete completo.

### Revisión de la distribución

Facundo reubicó manualmente las entradas y ajustó el recorrido de los cables en Logisim. La versión guardada tiene las entradas alineadas en x = 150, con alturas 100, 260, 450 y 610. Las dos ramas están alineadas en x = 510 y la final en x = 870. Los 33 vectores pasaron antes y después del ajuste. Se publica la versión corregida y se cuentan los 33 casos una sola vez. Esta distribución sirvió de referencia para las etapas siguientes.

## Pruebas funcionales

[Vectores de 4 tareas](vectores/bus4.txt). La primera fila identifica los pines. Los casos se numeran desde 1 después del encabezado. Se cotejaron los 56 bits de SALIDA. El formato es habilitación [55], ID [54:50], duración [49:34], llegada [33:2] y prioridad [1:0]. Solo compiten tareas habilitadas. Se prefiere mayor prioridad, luego menor llegada sin signo, menor duración y menor ID.

| Casos | Criterio | Correctos |
|---|---|---:|
| 1–4 | Prioridad | 4/4 |
| 5–8 | Llegada | 4/4 |
| 9–12 | Duración | 4/4 |
| 13–16 | ID | 4/4 |
| 17–32 | Las 16 máscaras de habilitación | 16/16 |
| 33 | Todos los bits en uno | 1/1 |
| **Total del selector** | **0 fallos** | **33/33** |

Las primeras cuatro series hacen ganar por turno a cada entrada, con desempates dentro de cada rama y entre ambas. En el caso 17, todas las tareas estaban deshabilitadas. Se obtuvo TAREA_3 con el bit 55 en cero. Con paquetes idénticos solo se verifica el contenido, sin distinguir la rama de origen.

## Reproducción

Desde `laboratory/logisim`, con el ejecutable disponible en la ruta de comandos, ejecutar en PowerShell

```powershell
logisim-evolution.exe -w DESCOMPONER_TAREA vectores/llegada.txt FALI32_PRIMOCIRC_v4_1.circ
logisim-evolution.exe -w SELECTOR_BUS_2_TAREA vectores/validez.txt FALI32_PRIMOCIRC_v4_1.circ
logisim-evolution.exe -w SELECTOR_BUS_4_TAREAS vectores/bus4.txt FALI32_PRIMOCIRC_v5_BUS4.circ
```

## Resultado y pendientes

Las pruebas confirman la selección funcional de una ganadora en los casos ensayados. La etapa siguiente se documenta en [LAB-LOGISIM-006](LAB-LOGISIM-006.md).

El barrido completo de habilitación no cubre todas las combinaciones de datos. Queda pendiente el tratamiento del desbordamiento de llegada. La simulación funcional no determina recursos de FPGA, retardos de ruteo, camino crítico ni frecuencia máxima. Esas mediciones requieren síntesis, implementación y análisis temporal.
