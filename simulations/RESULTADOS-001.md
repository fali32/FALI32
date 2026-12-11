# FALI32 — Prueba 001: ejecución funcional

**Fecha:** 11/12/2026  
**Estado:** modelo funcional reproducido en PC.

## Objetivo

Explorar la ejecución paralela, la suspensión voluntaria y la reanudación de tareas con un administrador central, utilizando un subconjunto de instrucciones RV32I.

## Metodología

El [script](fali32_simulacion.py) interpreta ADDI, ADD, BNE y SW, y utiliza EBREAK como fin de tarea experimental. Cada instrucción ocupa un ciclo ideal. Cada tarea conserva sus registros y contador de programa. No se interrumpen tareas activas mediante preempción.

- LED: escribe una salida, espera ocho ciclos y luego la apaga.
- SUMA: acumula los enteros del 5 al 1.
- AUX: se activa mediante un evento externo en el ciclo 5.
- VERIF: se habilita al finalizar SUMA y escribe 1; no es una comprobación aritmética independiente. Las aserciones del script comprueban las salidas y el orden.

## Resultados

| Configuración | Ciclos ideales | Instrucciones |
| --- | ---: | ---: |
| 1 núcleo | 33 | 33 |
| 2 núcleos | 22 | 33 |

Reducción de ciclos del 33,3 % en esta carga de prueba.

Con dos núcleos, LED libera C1 en el ciclo 3; AUX se ejecuta entre los ciclos 5 y 8. LED se reanuda en el ciclo 12 con PC=16 y finaliza en el 14. SUMA finaliza en C2 en el ciclo 18 y habilita VERIF, que finaliza en el 21.

Salida verificada en ambas configuraciones:

```text
Salidas verificadas: LED=0, SUMA=15, AUX=9, VERIF=1
```

## Limitaciones y conclusión

Se comprueba el comportamiento lógico del modelo bajo las condiciones ensayadas, no la velocidad de un procesador. El despacho y el acceso a registros y memoria son ideales. No hay FPU, interrupciones físicas, protocolo de señales de disponibilidad, preempción activa ni RTL. El resultado no determina el número definitivo de núcleos.

Los resultados fueron reproducidos en la PC del usuario y comprobados nuevamente antes de publicar.

**Facundo Mendez & Lía — FALI32**
