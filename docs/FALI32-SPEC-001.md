# FALI32 — Especificaciones funcionales

**Documento:** FALI32-SPEC-001  
**Versión:** 0.2  
**Fecha:** 8 de diciembre de 2026  
**Estado:** En desarrollo

## 1. Propósito del documento

Establecer los requisitos funcionales que deberán orientar el diseño de la arquitectura, el lenguaje de programación y las herramientas de desarrollo del FALI32.

Los requisitos podrán ampliarse y revisarse durante el desarrollo del proyecto, respetando los principios establecidos en su carta de intenciones.

---

## RF-001 — Accesibilidad de programación

**Prioridad: Fundamental**

El FALI32 deberá permitir que cualquier persona capaz de leer y escribir pueda comenzar a programarlo mediante instrucciones sencillas, comprensibles y expresadas en su propio idioma, sin requerir conocimientos previos de programación.

La arquitectura del dispositivo, su lenguaje y sus herramientas de desarrollo deberán diseñarse en función de este requisito.

La simplicidad de uso no deberá reducir la capacidad, versatilidad ni libertad de programación del dispositivo.

---

## RF-002 — Sistema integrado de bibliotecas

**Prioridad: Fundamental**

El FALI32 deberá disponer de un sistema nativo, modular, extensible y multilingüe de bibliotecas reutilizables.

El entorno de desarrollo deberá facilitar su identificación, incorporación, actualización y gestión de dependencias, minimizando la intervención necesaria del usuario.

Las bibliotecas deberán permitir la declaración de los recursos de hardware requeridos y disponer de mecanismos para detectar incompatibilidades.

El usuario avanzado deberá conservar la libertad de crear, modificar, seleccionar y compartir sus propias bibliotecas.

La implementación interna de una biblioteca deberá ser independiente del idioma utilizado por el programador.

---

## RF-003 — Multitarea nativa y gestión de eventos

**Prioridad: Fundamental**

El FALI32 deberá disponer de una arquitectura multinúcleo capaz de ejecutar tareas independientes de manera concurrente y paralela, sin requerir que el usuario administre directamente los núcleos físicos.

Su funcionamiento estará orientado a eventos, evitando la necesidad de ejecutar permanentemente ciclos de comprobación programados por el usuario.

Las tareas deberán poder:

- Activarse mediante eventos, condiciones o temporizadores.
- Ejecutarse independientemente de otras tareas.
- Suspenderse automáticamente durante períodos de espera.
- Liberar los recursos de procesamiento mientras no exista trabajo efectivo.
- Reanudar su ejecución cuando se cumplan las condiciones correspondientes.
- Finalizar y permanecer disponibles para una nueva activación.
- Encadenarse con otras tareas cuando existan dependencias entre ellas.

La cantidad de tareas concurrentes no deberá estar limitada directamente por la cantidad de núcleos físicos.

El sistema deberá preservar el orden lógico de las operaciones y la integridad de los datos compartidos.

La asignación manual de prioridades no deberá ser un requisito para la programación de aplicaciones convencionales.

---

## RF-004 — Administrador de tareas independiente

**Prioridad: Fundamental**

El FALI32 deberá incorporar un administrador de tareas implementado mediante lógica de hardware dedicada, independiente de los núcleos destinados a la ejecución del programa.

Sus funciones principales serán:

- Recibir y registrar eventos.
- Administrar las tareas pendientes.
- Recibir las solicitudes de trabajo de los núcleos disponibles.
- Distribuir tareas según la configuración establecida por el compilador.
- Gestionar la suspensión y reanudación de tareas.
- Coordinar las dependencias entre operaciones.
- Registrar la finalización de los trabajos.
- Administrar el acceso a los recursos compartidos.

Los núcleos deberán comunicar su disponibilidad al administrador, reduciendo la necesidad de consultas permanentes sobre su estado.

Se buscará que la asignación de tareas pueda realizarse simultáneamente cuando existan múltiples núcleos disponibles.

El administrador deberá limitar su intervención a las operaciones de coordinación necesarias, evitando convertirse en un cuello de botella para la arquitectura.

Su capacidad, latencia y rendimiento deberán comprobarse experimentalmente.

---

## RF-005 — Arquitectura adaptable y modos de funcionamiento

**Prioridad: Fundamental**

El FALI32 deberá adaptar la organización de sus recursos internos a las necesidades de cada aplicación, dentro de sus capacidades físicas.

El compilador será responsable de analizar los requerimientos del programa y establecer la configuración de funcionamiento más adecuada.

La arquitectura deberá contemplar, como mínimo, las siguientes modalidades:

### Funcionamiento económico

Utilización de los recursos estrictamente necesarios para ejecutar aplicaciones sencillas, manteniendo inactivos aquellos que no sean requeridos.

### Funcionamiento multitarea

Distribución de tareas independientes entre los núcleos disponibles, permitiendo su ejecución concurrente y paralela.

### Funcionamiento en cascada

Organización de tareas dependientes en etapas sucesivas de procesamiento, permitiendo que los resultados de una operación activen las operaciones posteriores.

### Funcionamiento combinado

Utilización simultánea de diferentes modalidades, permitiendo que determinados recursos trabajen coordinadamente mientras otros ejecutan tareas independientes.

El compilador deberá poder establecer prioridades, reservar recursos y organizar las dependencias de acuerdo con las necesidades de la aplicación.

Las aplicaciones con requerimientos de tiempo real deberán disponer de mecanismos que permitan establecer y verificar sus restricciones temporales.

La selección de los modos de funcionamiento deberá realizarse, preferentemente, durante la compilación, reduciendo la complejidad y la carga de trabajo del administrador durante la ejecución.

Los modos descritos no deberán representar configuraciones rígidas ni impedir el desarrollo de nuevas modalidades.

---

## RF-006 — Asistente de configuración y compilación

**Prioridad: Fundamental**

El entorno de desarrollo del FALI32 deberá incorporar un asistente interactivo, capaz de orientar al usuario desde la definición inicial de su proyecto.

El usuario deberá poder expresar el propósito de su aplicación mediante instrucciones sencillas y en su propio idioma.

Por ejemplo:

> ¿Qué desea construir?
>
> Un dron FPV.
>
> El entorno preparará una configuración inicial y solicitará la información necesaria sobre sus componentes.

A partir de los requerimientos indicados, el entorno de desarrollo deberá poder:

- Seleccionar perfiles de aplicación.
- Identificar los componentes declarados por el usuario.
- Incorporar las bibliotecas correspondientes.
- Preparar las configuraciones de comunicación.
- Identificar los recursos matemáticos necesarios.
- Establecer las necesidades de procesamiento y temporización.
- Detectar incompatibilidades.
- Proponer una configuración inicial del sistema.

Las bibliotecas deberán poder proporcionar información adicional sobre sus necesidades de procesamiento, memoria, comunicaciones, recursos matemáticos y restricciones temporales.

El compilador utilizará esta información para organizar anticipadamente los recursos del dispositivo.

Cuando se modifiquen los componentes o los requerimientos de una aplicación, el entorno deberá poder recalcular su configuración.

El programador avanzado deberá conservar la posibilidad de prescindir del asistente y configurar manualmente los recursos disponibles.

Los perfiles de aplicación deberán ser extensibles y podrán incorporarse mediante aportes de la comunidad.

---

## RF-007 — Recursos matemáticos y coma flotante

**Prioridad: Alta**

El FALI32 deberá incorporar recursos de procesamiento matemático mediante hardware dedicado, incluyendo unidades de coma flotante (FPU).

El objetivo será reducir la cantidad de ciclos necesarios para realizar operaciones matemáticas complejas, especialmente en aplicaciones de procesamiento de señales, robótica y sistemas de control en tiempo real.

Se estudiará la implementación de operaciones de precisión simple de 32 bits conforme al estándar IEEE 754.

La arquitectura adaptable deberá permitir que el compilador identifique las necesidades matemáticas del programa y configure la utilización de los recursos disponibles.

Cuando una aplicación lo requiera, deberá contemplarse la posibilidad de reservar recursos matemáticos para tareas específicas, evitando interferencias innecesarias.

La cantidad de unidades de coma flotante, su distribución y sus mecanismos de acceso se determinarán durante el diseño y la validación de la arquitectura.

Se evaluarán tanto las unidades independientes por núcleo como las configuraciones compartidas.

---

## RF-008 — Eficiencia energética

**Prioridad: Fundamental**

El FALI32 deberá diseñarse para aprovechar eficientemente sus recursos de procesamiento y reducir el consumo energético innecesario.

Los núcleos, periféricos y unidades matemáticas que no sean requeridos por una aplicación deberán poder permanecer inactivos.

Se estudiarán mecanismos de:

- Detención selectiva de señales de reloj.
- Activación de recursos bajo demanda.
- Regulación de frecuencias de funcionamiento.
- Suspensión de unidades de procesamiento inactivas.
- Ejecución autónoma de periféricos.

La eficiencia energética no deberá comprometer los requerimientos temporales ni la capacidad de procesamiento exigida por la aplicación.

Las frecuencias de funcionamiento deberán determinarse mediante pruebas de rendimiento, consumo energético, estabilidad y tiempos de respuesta.

El objetivo no será maximizar permanentemente la velocidad de procesamiento, sino disponer de la capacidad necesaria cuando sea requerida.

---

## 2. Parámetros preliminares de arquitectura

Los siguientes parámetros constituyen objetivos iniciales de investigación y no especificaciones definitivas:

| Parámetro | Objetivo preliminar |
| --- | --- |
| Arquitectura | 32 bits |
| Núcleos físicos | 4 |
| Frecuencia máxima por núcleo | 240 MHz |
| Administrador | Lógica de hardware dedicada |
| Modelo de ejecución | Orientado a eventos |
| Organización de recursos | Adaptable mediante compilación |
| Periféricos | Funcionamiento autónomo |
| Procesamiento matemático | FPU por hardware |
| Lenguaje | Sencillo y multilingüe |
| Prototipado inicial | FPGA |

---

## 3. Aspectos pendientes de investigación

- Arquitectura interna y conjunto de instrucciones de los núcleos.
- Organización de la memoria y buses internos.
- Comunicación directa entre núcleos.
- Capacidad y latencia del administrador.
- Cantidad y distribución de las unidades de coma flotante.
- Mecanismos de arbitraje y protección de recursos compartidos.
- Comportamiento ante eventos simultáneos o repetidos.
- Estrategias de asignación de prioridades.
- Capacidad máxima de tareas concurrentes.
- Verificación de restricciones de tiempo real.
- Sintaxis y gramática del lenguaje.
- Viabilidad de implementación sobre FPGA.
- Rendimiento y eficiencia energética reales.

---

## 4. Principio arquitectónico

El FALI32 deberá adaptar la organización de sus recursos a las necesidades del programa, evitando trasladar al usuario la complejidad de su arquitectura interna.

El usuario define qué desea realizar.

El compilador determina cómo organizar los recursos.

El administrador coordina su utilización.

Los núcleos y periféricos ejecutan el trabajo.

**La complejidad debe estar en la ingeniería, no en la experiencia del usuario.**

---

## Historial de revisiones

| Versión | Fecha | Modificación |
| --- | --- | --- |
| 0.1 | 08/12/2026 | Incorporación de RF-001 y RF-002. |
| 0.2 | 08/12/2026 | Incorporación de RF-003 a RF-008, arquitectura adaptable y parámetros preliminares. |

---

**Facundo Mendez & Lía — FALI32**

Argentina — 2026.
