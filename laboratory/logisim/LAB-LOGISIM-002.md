# LAB-LOGISIM-002 — Selección de tareas y propagación de datos

**Fecha:** 13 de diciembre de 2026  
**Entorno:** Logisim-evolution 5.1.0  
**Proyecto original:** [FALI32_PRIMOCIRC_v2.circ](FALI32_PRIMOCIRC_v2.circ)  
**Commit del archivo:** `4b58b5f79b08d3ab719e025ffa051c693c2dbc9a`  
**Blob Git verificado:** `f9711588c56aaa6533bf829d032c3bcfe9a7e76f` (33.608 bytes, idéntico al archivo recibido).

## Objetivo y continuidad

Continuar LAB-LOGISIM-001 y construir bloques combinacionales reutilizables para la selección del Hardware Manager del FALI32. La versión anterior se conserva sin modificaciones.

## Inventario del proyecto

| Circuito | Estado |
|---|---|
| REGISTRO_32 | Previo |
| HABILITADOR_TAREA | Previo |
| MEMORIA_BIT | Previo |
| SELECTOR_DATOS | Previo |
| ALMACENAMIENTO_DATOS | Previo |
| COMPARADOR_PRIORIDAD | Previo |
| COMPARADOR_DURACIONAL | Nuevo |
| COMPARADOR_LLEGADA | Nuevo |
| SELECTOR_TAREA | Nuevo |
| SELECTOR_2_TAREAS | Nuevo |

Se mantiene el nombre exacto COMPARADOR_DURACIONAL del archivo original.

## Comparadores nuevos

- Duración: 16 bits sin signo; gana la menor duración estimada.
- Llegada: 32 bits sin signo; gana la marca temporal menor. Comparación directa provisional, sin tratamiento de desbordamiento.
- Ambos comparadores probados manualmente con A=B=0, A=1/B=0 y A=0/B=1. Las salidas esperadas fueron confirmadas durante la sesión.

## SELECTOR_TAREA

Reglas en orden: mayor prioridad (2 bits), llegada más antigua (32 bits), menor duración (16 bits), menor identificador (5 bits). La habilitación prevalece sobre todos los criterios.

Sea C la preferencia estricta por A obtenida con los cuatro criterios; HA y HB son las habilitaciones:

```
C = prioridad_A_mayor
  OR (prioridad_igual AND llegada_A_anterior)
  OR (prioridad_igual AND llegada_igual AND duracion_A_menor)
  OR (prioridad_igual AND llegada_igual AND duracion_igual AND ID_A_menor)
SELECCION_VALIDA = HA OR HB
SELECCION_A = HA AND (C OR NOT HB)
```

Si la selección es válida, 1 selecciona A y 0 selecciona B. Si no es válida, no se debe despachar ninguna tarea.

### Pruebas manuales del selector

Datos en decimal; cada pareja se expresa A/B. Primeras cinco pruebas realizadas antes de agregar la habilitación.

| Caso | Prioridad | Llegada | Duración | ID | HA/HB | Selección A | Válida |
|---|---|---|---|---|---|---|---|
| Prioridad | 3/1 | 1/0 | 1/0 | 1/0 | — | 1 | — |
| Antigüedad | 1/1 | 0/1 | 1/0 | 1/0 | — | 1 | — |
| Duración | 1/1 | 0/0 | 0/1 | 1/0 | — | 1 | — |
| ID menor A | 1/1 | 0/0 | 0/0 | 0/1 | — | 1 | — |
| ID menor B | 1/1 | 0/0 | 0/0 | 1/0 | — | 0 | — |
| Ninguna habilitada | 1/1 | 0/0 | 0/0 | 1/0 | 0/0 | 0 | 0 |
| Solo A | 1/1 | 0/0 | 0/0 | 1/0 | 1/0 | 1 | 1 |
| Solo B | 1/1 | 0/0 | 0/0 | 1/0 | 0/1 | 0 | 1 |
| Ambas, gana B | 1/1 | 0/0 | 0/0 | 1/0 | 1/1 | 0 | 1 |
| Ambas, gana A | 3/1 | 0/0 | 0/0 | 1/0 | 1/1 | 1 | 1 |

Los diez escenarios fueron confirmados mediante capturas y/o confirmaciones del operador durante la sesión.

## SELECTOR_2_TAREAS

Instancia SELECTOR_TAREA y cuatro multiplexores 2:1 de 2, 32, 16 y 5 bits. La entrada 0 corresponde a B y la 1 a A. Todos comparten SELECCION_A. Se propagan 55 bits de datos y un bit de validez (56 bits en total). Cuando la validez es 0, los datos de salida deben ignorarse.

Datos de prueba (decimal): A=(3,2,3,5); B=(1,1,1,2), en orden prioridad, llegada, duración, ID.

| HA/HB | Salida esperada | Validez | Evidencia |
|---|---|---|---|
| 1/1 | Datos A | 1 | Captura coincide |
| 0/1 | Datos B | 1 | Operador confirma 1; no se capturaron las cuatro salidas en ese estado |
| 0/0 | Datos B, inválidos | 0 | Captura coincide |
| 1/0 | Datos A | 1 | Captura coincide |

## Próxima etapa y límites

- Construir selector de cuatro tareas con tres instancias de SELECTOR_2_TAREAS. Conectar la validez de cada ganador a la habilitación del nivel siguiente.
- Evaluar árbol de 32 tareas: 31 selectores, cinco niveles; esta estructura selecciona un ganador, no dos simultáneos.
- Resolver desbordamiento temporal antes de validar el orden global; definir límites de antigüedad y duración.
- Completar pruebas inversas, límites, escenarios de validez y pruebas en cascada; automatizar pruebas si corresponde.
- Sintetizar y medir utilización y temporización en FPGA. No hay mediciones de LUT, frecuencia ni retardo para estos circuitos todavía. No se afirma equivalencia con M001 ni reducción de recursos.

Las pruebas son manuales en Logisim y se documentan a partir de la sesión. Se verificó la estructura XML y la identidad del archivo archivado, sin ejecutar nuevamente el simulador en este entorno.
