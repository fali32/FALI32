# FALI32 — Hardware Manager M001
**Fecha:** 12 de diciembre de 2026  
**Estado:** primera síntesis RTL para ECP5 completada. Validación funcional y física pendientes.

## Propósito y decisiones de arquitectura
El Hardware Manager es el supervisor autónomo de la ejecución: recibe eventos, selecciona tareas, asigna trabajo a los dos núcleos y coordina la preempción. Cada núcleo ejecuta instrucciones sin consultar al Manager por cada operación. La comunicación de control de cada núcleo debe ser independiente del bus de instrucciones y datos. Se busca aceptar notificaciones de ambos núcleos simultáneamente.

Configuración de referencia del prototipo: dos núcleos RISC-V de 32 bits, cada uno con FPU FP32; 32 plazas de tareas; cuatro prioridades (0 baja, 1 normal, 2 alta, 3 crítica). Para tareas de igual prioridad, se favorece la llegada anterior; si llegan simultáneamente, la menor duración estimada; si todo coincide, el menor ID como desempate determinista. Se propone BRAM dedicada para datos/contextos del Manager, aún no incorporada. Estas decisiones describen el prototipo, no una modificación de la especificación formal.

## Implementación M001
- Tabla de 32 tareas con configuración, eventos pendientes y suspensión; duración estimada de 16 bits y llegada de 32 bits.
- Un bit pendiente por tarea: eventos repetidos se pueden agrupar; no es una cola de eventos sin pérdida.
- Árbol combinacional de torneo de cinco niveles: 31 nodos, hasta 93 llamadas estructurales a la función de comparación; cada candidato tiene 56 bits. La optimización puede eliminar instancias redundantes.
- Selección de hasta dos candidatos, despacho a dos núcleos, solicitudes de preempción por prioridad estrictamente mayor y confirmaciones de pausa/fin por núcleo.
- La lógica espera que terminen las suspensiones pendientes antes de iniciar nuevas solicitudes de preempción. Se permite despachar al otro núcleo si queda libre.
- Señal de reanudación de tareas suspendidas. No implementa guardado/restauración física de registros ni núcleos reales. No incorpora todavía una BRAM de contextos.
- La comparación modular de marcas de llegada supone diferencias inferiores a 2^31 ciclos. Debe verificarse el comportamiento frente a desbordamiento, eventos coincidentes con despacho y eventos repetidos.

## Reproducción
Archivos originales de laboratorio: [manager.v](manager.v), [prueba_manager.v](prueba_manager.v). Ejecutar desde esta carpeta en OSS CAD Suite:
```cmd
iverilog -g2012 -o manager.vvp manager.v prueba_manager.v
vvp manager.vvp
yosys -p "read_verilog manager.v; synth_ecp5 -top manager -json manager.json; stat"
```

## Resultado observado de síntesis
Fuente: salida de consola de la PC del usuario (Windows, OSS CAD Suite), [extracto conservado](sintesis-yosys.txt). Yosys 0.71+238, git ca6fc34ae, hash de log 9df6f84208.

| Recurso | Cantidad |
| --- | ---: |
| LUT4 | 28.897 |
| TRELLIS_FF | 1.756 |
| CCU2C | 1.489 |
| L6MUX21 | 4.553 |
| PFUMX | 10.077 |
| Celdas totales | 46.772 |
| DP16KD (BRAM) | 0 |
| Problemas reportados por CHECK | 0 |
| Wires | 40.307 |
| Wire bits | 66.259 |
| Puertos | 17 |
| Bits de puertos | 113 |

Sobre 84.000 LUT4 nominales de la ECP5-85, la cuenta de LUT4 equivale aritméticamente a 34,4 %. No es ocupación física final: también deben considerarse acarreo, multiplexación y reglas de empaquetado. No se ha ejecutado place and route ni análisis de frecuencia alcanzable. El JSON de síntesis no fue recibido.

## Interpretación y próximos ensayos
La elevada cantidad de LUT y multiplexores justifica investigar la selección de candidatos completos de 56 bits y las restas de marcas de tiempo. Es una hipótesis de consumo, no un desglose medido por bloque. Conservar M001 sin alterar para medir objetivamente una futura optimización del selector (separar decisión de movimiento de datos, estudiar representación del orden de llegada). Mantener las prestaciones y verificar equivalencia funcional.

CHECK sin problemas es evidencia de consistencia estructural, no de corrección funcional. El banco de pruebas se conserva, pero todavía no se recibió su salida de Icarus. Tampoco hay validación de frecuencia, de arbitraje de memoria real, de integridad de eventos ni de cambio real de contexto. No afirmar que la versión está lista para un vuelo o para producción.

**Facundo Mendez & Lía — FALI32**
