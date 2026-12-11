# FALI32 — Simulaciones experimentales

**Fecha:** 11 de diciembre de 2026  
**Estado:** investigación funcional, anterior al diseño RTL.

Estos experimentos exploran la arquitectura orientada a eventos y la distribución automática de tareas descritas en [FALI32-SPEC-001](../docs/FALI32-SPEC-001.md), especialmente RF-003 y RF-004. No son una implementación física del CORE.

| Prueba | Código | Informe |
| --- | --- | --- |
| 001 — Ejecución funcional | [Python](fali32_simulacion.py) | [Resultados](RESULTADOS-001.md) |
| 002 — Planificación periódica | [Python](fali32_prueba_002.py) | [Resultados](RESULTADOS-002.md) |

## Reproducción

Desde esta carpeta, con Python 3 (probado también en Python 3.13 bajo Windows), sin dependencias externas:

```sh
python fali32_simulacion.py
python fali32_prueba_002.py
```

En Visual Studio Code se puede abrir cada script y ejecutarlo con Ctrl+F5, seleccionando el intérprete de Python instalado.

## Criterios de diseño y alcance

- Los núcleos comunican su disponibilidad al administrador (RF-004). La implementación física de este intercambio por señales o eventos queda pendiente. Los modelos actuales consultan estados internos en pasos discretos; no implementan ese protocolo de hardware.
- Se aprovechan los núcleos disponibles antes de interrumpir tareas activas; la preempción queda reservada para situaciones en que la prioridad y la ocupación lo justifiquen.
- Dos núcleos constituyen una hipótesis de investigación, no una especificación definitiva. Los cuatro núcleos de la especificación original siguen siendo un objetivo preliminar revisable.
- Los scripts se conservan como experimentos independientes: la prueba 002 no ejecuta el intérprete RV32I parcial de la prueba 001.
- No se han medido frecuencia física, utilización de LUT, consumo energético ni latencias de cambio de contexto. La prueba 002 utiliza cargas hipotéticas, no algoritmos de vuelo.

Próximo paso propuesto: modelar notificaciones explícitas de disponibilidad y finalización, latencias de despacho y cambios de contexto, dependencias entre tareas y contención de memoria; después validar mediante RTL y síntesis.

**Facundo Mendez & Lía — FALI32**
