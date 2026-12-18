# LAB-LOGISIM-006 — Selector de 8 tareas por buses de 56 bits

**Fecha:** 17 de diciembre de 2026 (Argentina)  
**Entorno:** Logisim-evolution 5.1.0  
**Antecedente:** [LAB-LOGISIM-005](LAB-LOGISIM-005.md)  
**Proyecto:** [FALI32_PRIMOCIRC_v6_BUS8.circ](FALI32_PRIMOCIRC_v6_BUS8.circ), 16 circuitos  
**SHA-256:** `B35C474273CEE37BC7B0112A4764140D820D3724FFE3B3ABB37228CBA6A6EB92`

## Objetivo

Ampliar de 4 a 8 entradas el árbol de selección de una tarea. La etapa anterior superó sus 33 vectores antes de construir este bloque.

## Estructura

`SELECTOR_BUS_8_TAREAS` contiene dos instancias de `SELECTOR_BUS_4_TAREAS` y una de `SELECTOR_BUS_2_TAREA`. La rama superior recibe TAREA_0 a TAREA_3 y la inferior TAREA_4 a TAREA_7. Sus ganadoras alimentan el selector final en ese orden. El árbol equivale a 7 selectores de dos entradas en 3 niveles. Cada etapa propaga el paquete completo.

Se reutilizó la distribución de entradas de la v5 con separaciones verticales de 160 y 190 unidades alternadas, ramas alineadas y cables ortogonales. Se comprobaron por coordenadas los cruces entre redes distintas. Queda pendiente la inspección visual en pantalla.

## Pruebas funcionales

[Vectores de 8 tareas](vectores/bus8.txt). La primera fila identifica los pines. Los casos se numeran desde 1 después del encabezado. Se cotejaron los 56 bits de SALIDA. El formato es habilitación [55], ID [54:50], duración [49:34], llegada [33:2] y prioridad [1:0]. Solo compiten tareas habilitadas. Se prefiere mayor prioridad, luego menor llegada sin signo, menor duración y menor ID.

| Casos | Criterio | Correctos |
|---|---|---:|
| 1–8 | Prioridad | 8/8 |
| 9–16 | Llegada | 8/8 |
| 17–24 | Duración | 8/8 |
| 25–32 | ID | 8/8 |
| 33–40 | Única habilitada frente a tareas de prioridad superior | 8/8 |
| 41 | Todas deshabilitadas | 1/1 |
| 42 | Cuatro campos de datos y habilitación con todos los bits en uno | 1/1 |
| 43–298 | Máscaras de habilitación de 0 a 255 | 256/256 |
| 299–426 | Paquetes mixtos seudoaleatorios, semilla 131 | 128/128 |
| **Total del selector** | **0 fallos** | **426/426** |

Las primeras cuatro series hacen ganar por turno a cada entrada, con desempates dentro de cada rama y entre ambas. En el caso 41, todas las tareas estaban deshabilitadas. Se obtuvo TAREA_7 con el bit 55 en cero. Con paquetes idénticos solo se verifica el contenido, sin distinguir la rama de origen.

## Reproducción

Desde `laboratory/logisim`, con el ejecutable disponible en la ruta de comandos, ejecutar en PowerShell

```powershell
logisim-evolution.exe -w SELECTOR_BUS_8_TAREAS vectores/bus8.txt FALI32_PRIMOCIRC_v6_BUS8.circ
```

## Resultado y pendientes

Las pruebas confirman la selección funcional de una ganadora en los casos ensayados. La etapa siguiente se documenta en [LAB-LOGISIM-007](LAB-LOGISIM-007.md).

El barrido completo de habilitación no cubre todas las combinaciones de datos. Queda pendiente el tratamiento del desbordamiento de llegada. La simulación funcional no determina recursos de FPGA, retardos de ruteo, camino crítico ni frecuencia máxima. Esas mediciones requieren síntesis, implementación y análisis temporal.
