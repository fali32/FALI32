# LAB-LOGISIM-003 — Árbol de selección de cuatro tareas

**Fecha:** 13 de diciembre de 2026  
**Entorno:** Logisim-evolution 5.1.0  
**Archivo original:** [FALI32_PRIMOCIRC_v3.circ](FALI32_PRIMOCIRC_v3.circ)  
**Commit:** `32c5993f55f224c75f40acd007ed5ca4e8b6b3cc`  
**Blob Git verificado:** `c4077eeee898e69d659b718180efe0b1e8ffbee2` (45.203 bytes; idéntico al archivo recibido).

## Objetivo

Validar la composición jerárquica de los selectores desarrollados en [LAB-LOGISIM-002](LAB-LOGISIM-002.md), sin añadir nuevas compuertas discretas al nivel superior.

## Estructura

El proyecto XML contiene once circuitos. El nuevo circuito SELECTOR_4_TAREAS contiene tres instancias de SELECTOR_2_TAREAS, 20 pines de entrada, cinco pines de salida y 104 segmentos de cable.

- Primer selector: tareas 0 y 1.
- Segundo selector: tareas 2 y 3.
- Tercer selector: compara los dos ganadores intermedios.
- La salida SELECCION_VALIDA de cada selector intermedio alimenta la entrada HABILITADA correspondiente del selector final.
- Cada tarea aporta prioridad (2 bits), llegada (32), duración (16), ID (5) y habilitación (1).
- Salida: 55 bits de datos de la tarea ganadora y un bit de validez.
- Los datos de salida deben ignorarse cuando SELECCION_VALIDA=0.

Orden de preferencia: mayor prioridad, llegada más antigua, menor duración estimada y menor ID, entre tareas habilitadas.

## Pruebas manuales

Valores expresados en decimal. Evidencia: capturas de pantalla de Logisim durante la sesión; no se volvió a ejecutar el simulador en el entorno de documentación.

| N.º | Escenario | ID esperado | Validez | Resultado |
|---|---|---:|---:|---|
| 1 | Ninguna tarea habilitada, datos inicialmente en cero | Ignorar | 0 | Correcto |
| 2 | Solo tarea 2 habilitada, ID=2 | 2 | 1 | Correcto |
| 3 | Tareas 0 y 2 habilitadas, prioridades 1 y 3 | 2 | 1 | Correcto |
| 4 | Igual prioridad 3, llegada 0=1, llegada 2=0 | 2 | 1 | Correcto |
| 5 | Igual prioridad y llegada, duración 0=1, duración 2=0 | 2 | 1 | Correcto |
| 6 | Igual prioridad, llegada y duración; ID 0 menor | 0 | 1 | Correcto |
| 7 | Cuatro habilitadas, configuración indicada abajo | 3 | 1 | Correcto |
| 8 | Retirar tarea 3 | 2 | 1 | Correcto |
| 9 | Retirar tarea 2 | 1 | 1 | Correcto |
| 10 | Retirar tarea 1, dejando únicamente 0 | 0 | 1 | Correcto |
| 11 | Retirar tarea 0 | Ignorar | 0 | Correcto |

En la prueba 10 se deshabilitó inicialmente la tarea 0 por error del operador; el selector mantuvo correctamente la tarea 1. Se corrigieron las entradas y se confirmó el resultado esperado.

Configuración de la prueba 7 y base de las pruebas 8–11:

| Tarea | Prioridad | Llegada | Duración | ID |
|---|---:|---:|---:|---:|
| 0 | 3 | 1 | 0 | 0 |
| 1 | 3 | 0 | 2 | 1 |
| 2 | 3 | 0 | 1 | 2 |
| 3 | 3 | 0 | 0 | 3 |

Secuencia observada al retirar manualmente los ganadores: 3 → 2 → 1 → 0 → selección inválida. Esta prueba demuestra la reevaluación combinacional, no el despacho autónomo ni la ejecución real en núcleos.

## Conclusión y próximos pasos

Once escenarios manuales superados. La composición de dos niveles funcionó en los casos probados. El diseño sigue siendo provisional: comparación temporal sin tratamiento de desbordamiento, duración estimada de 16 bits, sin comprobación exhaustiva de límites ni medición de recursos o retardos físicos.

Próximo paso previsto: ampliar a ocho tareas con dos bloques SELECTOR_4_TAREAS y un SELECTOR_2_TAREAS final. La arquitectura de 32 tareas requiere cinco niveles y 31 selectores elementales si se adopta este árbol binario completo. Para dos núcleos aún debe diseñarse la obtención de dos ganadores sin duplicar asignaciones.

Se verificaron el XML, el inventario de once circuitos y la identidad del archivo archivado. Se conservan las versiones anteriores.
