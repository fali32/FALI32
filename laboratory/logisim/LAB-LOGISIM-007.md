# LAB-LOGISIM-007 — Selector de 16 tareas por buses de 56 bits

**Fecha:** 17 de diciembre de 2026 (Argentina)  
**Entorno:** Logisim-evolution 5.1.0  
**Antecedente:** [LAB-LOGISIM-006](LAB-LOGISIM-006.md)  
**Proyecto:** [FALI32_PRIMOCIRC_v7_BUS16.circ](FALI32_PRIMOCIRC_v7_BUS16.circ), 17 circuitos  
**SHA-256:** `685374E42ECC2E65B33F0BA3559E0A74149D36AE02715046038A57A1A57D5FAD`

## Objetivo

Ampliar de 8 a 16 entradas el árbol de selección de una tarea. La etapa anterior superó sus 426 vectores antes de construir este bloque.

## Estructura

`SELECTOR_BUS_16_TAREAS` contiene dos instancias de `SELECTOR_BUS_8_TAREAS` y una de `SELECTOR_BUS_2_TAREA`. La rama superior recibe TAREA_0 a TAREA_7 y la inferior TAREA_8 a TAREA_15. Sus ganadoras alimentan el selector final en ese orden. El árbol equivale a 15 selectores de dos entradas en 4 niveles. Cada etapa propaga el paquete completo.

Se reutilizó la distribución de entradas de la v5 con separaciones verticales de 160 y 190 unidades alternadas, ramas alineadas y cables ortogonales. Se comprobaron por coordenadas los cruces entre redes distintas. Queda pendiente la inspección visual en pantalla.

## Pruebas funcionales

[Vectores de 16 tareas](vectores/bus16.txt). La primera fila identifica los pines. Los casos se numeran desde 1 después del encabezado. Se cotejaron los 56 bits de SALIDA. El formato es habilitación [55], ID [54:50], duración [49:34], llegada [33:2] y prioridad [1:0]. Solo compiten tareas habilitadas. Se prefiere mayor prioridad, luego menor llegada sin signo, menor duración y menor ID.

| Casos | Criterio | Correctos |
|---|---|---:|
| 1–16 | Prioridad | 16/16 |
| 17–32 | Llegada | 16/16 |
| 33–48 | Duración | 16/16 |
| 49–64 | ID | 16/16 |
| 65–80 | Única habilitada frente a tareas de prioridad superior | 16/16 |
| 81 | Todas deshabilitadas | 1/1 |
| 82 | Cuatro campos de datos y habilitación con todos los bits en uno | 1/1 |
| 83–210 | Paquetes mixtos seudoaleatorios, semilla 139 | 128/128 |
| **Total del selector** | **0 fallos** | **210/210** |

Las primeras cuatro series hacen ganar por turno a cada entrada, con desempates dentro de cada rama y entre ambas. En el caso 81, todas las tareas estaban deshabilitadas. Se obtuvo TAREA_15 con el bit 55 en cero. Con paquetes idénticos solo se verifica el contenido, sin distinguir la rama de origen.

## Reproducción

Desde `laboratory/logisim`, con el ejecutable disponible en la ruta de comandos, ejecutar en PowerShell

```powershell
logisim-evolution.exe -w SELECTOR_BUS_16_TAREAS vectores/bus16.txt FALI32_PRIMOCIRC_v7_BUS16.circ
```

## Resultado y pendientes

Las pruebas confirman la selección funcional de una ganadora en los casos ensayados. La etapa siguiente se documenta en [LAB-LOGISIM-008](LAB-LOGISIM-008.md).

El conjunto de máscaras de habilitación es parcial. Queda pendiente el tratamiento del desbordamiento de llegada. La simulación funcional no determina recursos de FPGA, retardos de ruteo, camino crítico ni frecuencia máxima. Esas mediciones requieren síntesis, implementación y análisis temporal.
