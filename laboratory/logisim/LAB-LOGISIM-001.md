# FALI32 — Laboratorio de lógica digital 001

**Sesión:** noche del 12 al 13 de diciembre de 2026  
**Herramienta:** Logisim Evolution 5.1.0  
**Proyecto local:** FALI32_PRIMOCIRC.circ  
**Estado:** seis circuitos dibujados y comprobaciones funcionales manuales realizadas por Facundo.

## Filosofía de trabajo

> «Mi acceso al mundo y tu acceso a la información».

Frase de Facundo, recuperada de sus primeras interacciones con Lía (asistente de inteligencia artificial) y recordada durante esta sesión. Resume la metodología de colaboración: el usuario toma decisiones, construye los circuitos y realiza las pruebas; la IA asiste con información, propuestas de diseño, análisis y revisión. Las decisiones y resultados se contrastan mediante experimentación.

Este principio complementa la carta de intenciones de FALI32: «La complejidad debe estar en la ingeniería, no en la experiencia del usuario».

## Circuitos construidos

| Módulo | Función | Tipo |
| --- | --- | --- |
| HABILITADOR_TAREA | Determinar si una tarea está lista para ejecutarse | Combinacional |
| MEMORIA_BIT | Guardar un bit con un flip-flop D | Secuencial |
| REGISTRO_32 | Guardar 32 bits con habilitación de escritura y reinicio | Secuencial |
| SELECTOR_DATOS | Elegir entre dos buses de 32 bits | Combinacional |
| ALMACENAMIENTO_DATOS | Integrar SELECTOR_DATOS y REGISTRO_32 | Mixto |
| COMPARADOR_PRIORIDAD | Comparar dos prioridades de 2 bits sin signo | Combinacional |

### 1. HABILITADOR_TAREA
Entradas CONFIG, PENDING, SUSPENDED y RUNNING; salida SALIDA. Función: CONFIG AND (PENDING OR SUSPENDED) AND NOT RUNNING. Se dibujaron las tres compuertas y se verificó manualmente la habilitación y el bloqueo durante la ejecución. La función booleana de cuatro entradas puede representarse en una LUT4; no se realizó una síntesis independiente de este módulo.

### 2. MEMORIA_BIT
Entradas DATO, RELOJ, ACTIVAR y REINICIAR; salida SALIDA. Flip-flop D de un bit. Se comprobó el almacenamiento en el flanco ascendente y la conservación del dato entre flancos, así como las entradas de activación y reinicio asíncrono por separado. No se ensayó la activación simultánea de ambas.

### 3. REGISTRO_32
Entradas DATO (32 bits), ESCRIBIR, RELOJ y REINICIAR (1 bit cada una); salida SALIDA (32 bits). Registro con habilitación de escritura. Se observó la transferencia del dato al registro; su conservación con escritura deshabilitada también se verificó en el circuito integrado del apartado 5.

### 4. SELECTOR_DATOS
Multiplexor de dos entradas de 32 bits: DATO_A y DATO_B, SELECCION de un bit y SALIDA de 32 bits. Selección 0 para A y 1 para B. Ambas selecciones fueron comprobadas manualmente.

### 5. ALMACENAMIENTO_DATOS
Primera integración de subcircuitos reutilizables: salida de SELECTOR_DATOS conectada a la entrada DATO de REGISTRO_32 mediante un bus de 32 bits.

Secuencia confirmada por el usuario:
1. Con escritura deshabilitada, un pulso de reloj conserva el registro en cero.
2. Con selección A y escritura habilitada, un flanco ascendente almacena A.
3. Cambiar la selección a B sin flanco conserva A.
4. El siguiente flanco ascendente almacena B.
5. Con escritura deshabilitada y selección A, el registro conserva B incluso después de otro flanco ascendente.

### 6. COMPARADOR_PRIORIDAD
Comparador de dos bits sin signo. Entradas PRIORIDAD_A y PRIORIDAD_B. Salidas A_MAYOR, IGUALES y B_MAYOR. Codificación acordada: 00 baja, 01 normal, 10 alta, 11 crítica.

| Prioridad A | Prioridad B | Salida activa observada |
| --- | --- | --- |
| 00 | 00 | IGUALES |
| 11 | 01 | A_MAYOR |
| 01 | 11 | B_MAYOR |
| 10 | 10 | IGUALES |

## Convenciones y alcance
- Los nuevos módulos y sus señales se nombran en castellano; el habilitador conserva sus entradas originales en inglés.
- El laboratorio representa lógica digital ideal; no sustituye la validación temporal, eléctrica o física de una FPGA ni el diseño de la placa.
- Los seis módulos son bloques de aprendizaje y prototipado, no un Hardware Manager completo.
- Las pruebas fueron manuales y comunicadas durante la sesión. No constituyen una verificación exhaustiva.
- El archivo original [FALI32_PRIMOCIRC.circ](FALI32_PRIMOCIRC.circ) fue incorporado al repositorio sin modificaciones. Se comprobó que contiene los seis circuitos y que el identificador Git del archivo coincide con el original (d436e28270b37ffcaa58c4b14306c9e94b652bf7). SHA-256: 67f640be74b2ce45011a000cf2655f57584dcf48689463eead1f670516ceb446. No se repitió la simulación en Logisim al archivar el archivo.
- Próximo bloque previsto: COMPARADOR_DURACION; luego, combinar la lógica de selección conforme a las reglas del Manager. No se ha modificado M001 ni la especificación formal.

**FALI32 — Facundo Mendez, con asistencia de Lía.**
