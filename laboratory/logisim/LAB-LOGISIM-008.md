# LAB-LOGISIM-008 — Selector de 32 tareas por buses de 56 bits

**Fecha:** 17 de diciembre de 2026 (Argentina)  
**Entorno:** Logisim-evolution 5.1.0  
**Antecedente:** [LAB-LOGISIM-007](LAB-LOGISIM-007.md)  
**Proyecto:** [FALI32_PRIMOCIRC_v8_BUS32.circ](FALI32_PRIMOCIRC_v8_BUS32.circ), 18 circuitos  
**SHA-256:** `8D15BE84861C1B6B6A1C4938067A93ED93DE1BB9BBF512FA2CB1F1A180927551`

## Objetivo

Ampliar de 16 a 32 entradas el árbol de selección de una tarea. La etapa anterior superó sus 210 vectores antes de construir este bloque.

## Estructura

`SELECTOR_BUS_32_TAREAS` contiene dos instancias de `SELECTOR_BUS_16_TAREAS` y una de `SELECTOR_BUS_2_TAREA`. La rama superior recibe TAREA_0 a TAREA_15 y la inferior TAREA_16 a TAREA_31. Sus ganadoras alimentan el selector final en ese orden. El árbol equivale a 31 selectores de dos entradas en 5 niveles. Cada etapa propaga el paquete completo.

Se reutilizó la distribución de entradas de la v5 con separaciones verticales de 160 y 190 unidades alternadas, ramas alineadas y cables ortogonales. Se comprobaron por coordenadas los cruces entre redes distintas. Queda pendiente la inspección visual en pantalla.

## Pruebas funcionales

[Vectores de 32 tareas](vectores/bus32.txt). La primera fila identifica los pines. Los casos se numeran desde 1 después del encabezado. Se cotejaron los 56 bits de SALIDA. El formato es habilitación [55], ID [54:50], duración [49:34], llegada [33:2] y prioridad [1:0]. Solo compiten tareas habilitadas. Se prefiere mayor prioridad, luego menor llegada sin signo, menor duración y menor ID.

| Casos | Criterio | Correctos |
|---|---|---:|
| 1–32 | Prioridad | 32/32 |
| 33–64 | Llegada | 32/32 |
| 65–96 | Duración | 32/32 |
| 97–128 | ID | 32/32 |
| 129–160 | Única habilitada frente a tareas de prioridad superior | 32/32 |
| 161 | Todas deshabilitadas | 1/1 |
| 162 | Cuatro campos de datos y habilitación con todos los bits en uno | 1/1 |
| 163–290 | Paquetes mixtos seudoaleatorios, semilla 155 | 128/128 |
| **Total del selector** | **0 fallos** | **290/290** |

Las primeras cuatro series hacen ganar por turno a cada entrada, con desempates dentro de cada rama y entre ambas. En el caso 161, todas las tareas estaban deshabilitadas. Se obtuvo TAREA_31 con el bit 55 en cero. Con paquetes idénticos solo se verifica el contenido, sin distinguir la rama de origen.

## Arquitectura acordada el 18 de diciembre de 2026

**Estado del despacho entre núcleos: diseño acordado, todavía sin implementar ni validar.** Las pruebas de este informe cubren la selección de una tarea por consulta.

Dos núcleos idénticos compartirán un único selector de 32 tareas. Cada núcleo solicitará trabajo cuando esté disponible. Si ambos solicitan trabajo al mismo tiempo, el sistema atenderá las solicitudes en secuencia, sin prioridad entre núcleos. El orden de atención de los núcleos es independiente de la prioridad de las tareas.

Al asignar una tarea, el sistema la excluirá de las pendientes antes de atender la siguiente solicitud. Así, la segunda consulta verá el conjunto actualizado. Por ejemplo, si hay dos solicitudes y una sola tarea disponible, la primera asignación retirará esa tarea y la segunda consulta devolverá una salida inválida, salvo que se habilite otra tarea.

Esta decisión sustituye la propuesta de obtener varios ganadores simultáneos planteada en los informes anteriores. No se requiere un selector de múltiples ganadores. Queda por implementar y comprobar la atención secuencial de solicitudes, la exclusión efectiva de tareas asignadas y la ausencia de preferencia entre núcleos.

## Reproducción de los 961 casos

Usar Logisim-evolution 5.1.0. Descargar el repositorio completo para disponer también de [la revisión 4.1](FALI32_PRIMOCIRC_v4_1.circ). Abrir PowerShell en `laboratory/logisim`. Si el ejecutable está instalado en otra ubicación, ajustar la primera línea. Cada comando ejecuta un archivo de vectores y compara las salidas con los valores esperados.

```powershell
$logisim = 'C:\Program Files\logisim-evolution\logisim-evolution.exe'
& $logisim -w DESCOMPONER_TAREA vectores/llegada.txt FALI32_PRIMOCIRC_v4_1.circ | Out-Host
& $logisim -w SELECTOR_BUS_2_TAREA vectores/validez.txt FALI32_PRIMOCIRC_v4_1.circ | Out-Host
& $logisim -w SELECTOR_BUS_4_TAREAS vectores/bus4.txt FALI32_PRIMOCIRC_v5_BUS4.circ | Out-Host
& $logisim -w SELECTOR_BUS_8_TAREAS vectores/bus8.txt FALI32_PRIMOCIRC_v6_BUS8.circ | Out-Host
& $logisim -w SELECTOR_BUS_16_TAREAS vectores/bus16.txt FALI32_PRIMOCIRC_v7_BUS16.circ | Out-Host
& $logisim -w SELECTOR_BUS_32_TAREAS vectores/bus32.txt FALI32_PRIMOCIRC_v8_BUS32.circ | Out-Host
```

| Vectores en orden de ejecución | Casos correctos esperados | Fallos esperados |
|---|---:|---:|
| [llegada.txt](vectores/llegada.txt) | 1 | 0 |
| [validez.txt](vectores/validez.txt) | 1 | 0 |
| [bus4.txt](vectores/bus4.txt) | 33 | 0 |
| [bus8.txt](vectores/bus8.txt) | 426 | 0 |
| [bus16.txt](vectores/bus16.txt) | 210 | 0 |
| [bus32.txt](vectores/bus32.txt) | 290 | 0 |
| **Total** | **961** | **0** |

Comprobar el resumen de cada ejecución. Una prueba omitida o sin resumen no cuenta como aprobada. Las repeticiones de un mismo archivo no aumentan el total.


## Resultado y pendientes

La sesión reúne **961 casos superados**. Las dos comprobaciones de la revisión 4.1 y los 33 casos de [cuatro tareas](LAB-LOGISIM-005.md) se suman a los 426 de [ocho](LAB-LOGISIM-006.md), los 210 de [dieciséis](LAB-LOGISIM-007.md) y los 290 de esta etapa. La repetición previa a la publicación confirmó los mismos resultados. Los 1.792 bits de entrada corresponden a conexiones internas del modelo. El árbol entrega una sola tarea.

El conjunto de máscaras de habilitación es parcial. Queda pendiente el tratamiento del desbordamiento de llegada. La simulación funcional no determina recursos de FPGA, retardos de ruteo, camino crítico ni frecuencia máxima. Esas mediciones requieren síntesis, implementación y análisis temporal.
