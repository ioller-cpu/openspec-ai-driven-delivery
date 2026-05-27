# Template de tarea Jira estructurada

Este template define el estandar de calidad de una tarea Jira en el framework ai-driven-delivery.
Es la referencia que lee `/opsx:valida` (y la skill `openspec-valida-change`) para validar un ticket antes de planificar. Cada seccion tiene un proposito especifico.

> **Principio rector:** mínimo contexto técnico posible. La tarea describe **qué debe pasar** desde el punto de vista funcional. No prescribe arquitectura, capas, patrones, ni librerías. Esos detalles viven en las convenciones del equipo y en las referencias.

---

## Summary (titulo)

```
[Verbo en infinitivo] + [que componente/capability] + [contexto breve]
```

Ejemplos:
- Implementar gestion de citas medicas
- Anadir validacion de disponibilidad de doctores
- Modificar exportacion de datos para soportar formato CSV

> El RS usa el title para derivar el change name en kebab-case. Un titulo claro = un nombre de capability claro = ficheros bien nombrados.

---

## Description (campo descripcion)

### Contexto
[1-2 parrafos: que problema resuelve, por que ahora, que existe hoy]

### Alcance funcional
[Que debe hacer el sistema, en terminos funcionales. Ser especifico sobre:]
- Flujos de usuario afectados
- Entidades / conceptos de negocio involucrados
- Integraciones con sistemas externos (solo a nivel "depende de X", sin detalle de contrato)

### Componentes / capacidades a entregar
[Lista funcional de alto nivel de lo que hay que crear o modificar.
 Una linea por capacidad observable. Sin nombres de clases, sin patrones, sin tests.]

Formato:
- [Capacidad funcional 1]
- [Capacidad funcional 2]
- [Capacidad funcional 3]

Ejemplos:
- Listado de citas filtrable por fecha y estado
- Creacion de cita con validacion de disponibilidad
- Notificacion al paciente cuando se confirma la cita

### Restricciones (opcional)
[Solo si existen limitaciones funcionales o de producto que condicionen el alcance.
 No detallar stack, patrones ni librerias: eso vive en las convenciones del equipo.]
- Ejemplo: "No puede romper el contrato publico v1", "Debe seguir disponible offline"

### Referencias
[Links a documentacion, diagramas, specs, Figma, convenciones del equipo]

---

## Criterios de aceptacion

Formato CUANDO/ENTONCES. **Mínimo 4 escenarios.** Los tipos de escenario (camino feliz, caso de error, validacion de entrada, casos borde, etc.) son a criterio de quien refina la tarea: no hay categorias obligatorias mas alla del numero minimo.

### AC1: [Nombre descriptivo del escenario]
- **CUANDO** [condicion/accion del usuario o sistema]
- **ENTONCES** [resultado esperado observable]
- **Y** [resultado adicional si aplica]

### AC2: [Nombre descriptivo]
- **CUANDO** [condicion]
- **ENTONCES** [resultado]

### AC3: [Nombre descriptivo — p. ej. caso de error]
- **CUANDO** [condicion]
- **ENTONCES** [resultado]

### AC4: [Nombre descriptivo — p. ej. validacion de datos de entrada]
- **CUANDO** [condicion]
- **ENTONCES** [resultado]

> Cada AC se convierte directamente en un `#### Scenario` en los specs, que luego se convierte en un test case.

---

## Labels (etiquetas)

Las labels sustituyen a la informacion tecnica que **no** aparece en la description (capa, repo, capability). Son la unica via para enrutar la tarea sin contaminar el cuerpo con contexto tecnico.

Usar labels para:
1. Asignar repos: `repo:<nombre-repo>` (primario), `repo-sec:<nombre-repo>` (secundario)
2. Agrupar por capability: `cap:<nombre-capability>`
3. Indicar capa: `layer:<capa>` (baas, daas, taas, bff, fe, bo)

---

## Prioridad de campos por impacto en calidad del codigo

| Prioridad | Campo | Impacto |
|-----------|-------|---------|
| 1 (critico) | Acceptance Criteria en CUANDO/ENTONCES (≥4) | Determinan specs, scenarios y tests. Sin ellos la IA improvisa |
| 2 (alto) | Description: Contexto + Alcance funcional | Alimenta proposal, design y context del CI Protocol |
| 3 (alto) | Description: Componentes / capacidades a entregar | Estructura el tasks.md a nivel funcional |
| 4 (medio) | Summary claro con verbo + componente | Naming de capabilities y change |
| 5 (medio) | Labels (repo, cap, layer) | Sustituyen al contexto tecnico en la description |
| 6 (bajo) | Priority, Type | Ordenacion y tipo de operacion (ADDED vs MODIFIED) |
