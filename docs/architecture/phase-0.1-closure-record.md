# Cierre documental de subfase 0.1 — arquitectura, ownership y contratos

**Estado:** cierre documental aprobado y fusionado en `main` mediante PR #59 (commit de merge `c5d8272`).\
**Alcance:** consolidación y auditoría documental de arquitectura, ownership, persistencia, contratos, eventos y dependencias; no implementación técnica.\
**Fecha de cierre documental:** 2026-12-17.\
**Regla de SQL:** no se modifican, crean, mueven ni ejecutan migraciones, schemas, roles, tablas, políticas o consultas.

## 1. Resultado de la auditoría

Los documentos normativos cubren los entregables de 0.1:

- Mapa de los cuatro procesos independientes, sus fronteras y la comunicación autorizada entre ellos.
- Matriz de los 20 módulos canónicos con propietario único y ubicación física validada contra `requisitos.md`.
- Registro por módulo de schema histórico, rol de migración, rol runtime e historial SQLx independiente.
- Catálogo inicial de contratos públicos con ubicación objetivo del crate Rust y fuente Protobuf versionada.
- Catálogo inicial de eventos con productor propietario y consumidores iniciales, conforme a la subfase 0.9.
- Matriz de dependencias funcionales registradas, reglas de dependencias permitidas y prohibiciones.
- Checklist y proceso de revisión de cambios de arquitectura y desviaciones.

No se crearon módulos, crates, fuentes Protobuf, endpoints, roles, schemas, migraciones ni infraestructura. Este cierre no acredita implementación de producto.

## 2. Entregables y evidencia

| Entregable | Artefacto principal | Evidencia |
|---|---|---|
| Matriz de ownership validada | [Matriz de ownership, contratos y dependencias](./module-ownership-contracts-and-dependencies.md), secciones 2 y 3 | 20 módulos únicos; PLATFORM en Admin Platform Backend; 19 módulos en Public Backend; BFF sin módulos ni persistencia; contraste con `requisitos.md` y ADR-0008 |
| Mapa de procesos y fronteras | Matriz de ownership, secciones 2 y 4; [Arquitectura de Restaurant OS](./restaurant-os-architecture.md); [Diseño de crates](./crate-architecture.md) | Cuatro procesos independientes; HTTP/OpenAPI en BFF; gRPC/Protobuf entre procesos; NATS Core/JetStream para señales y eventos durables |
| Catálogo inicial de contratos y eventos | Matriz de ownership, secciones 4.1 y 4.2; [Contratos de eventos](./event-contracts.md) | 20 crates públicos y fuentes Protobuf objetivo sin operaciones aprobadas; 8 eventos iniciales con productor y consumidores |
| Matriz de dependencias justificadas y prohibidas | Matriz de ownership, sección 5 | Ninguna dependencia funcional entre módulos aprobada todavía; prohibiciones de imports internos, SQL compartido, FKs/joins cross-schema y persistencia en BFF |
| Checklist y proceso de revisión | Matriz de ownership, secciones 6 y 7 | Checklist arquitectónico y flujo de identificación, ADR, sincronización documental, validación, aprobación y cierre |

Los documentos de infraestructura, seguridad y observabilidad de otras subfases no se modifican por este cierre. Sus pendientes propios no acreditan implementación ni sustituyen el cierre de 0.1.

## 3. Criterios verificables

| Criterio | Resultado | Evidencia |
|---|---|---|
| Cada módulo canónico tiene un único propietario | Cumplido | 20 módulos únicos comparados contra `requisitos.md`, matriz de ownership y ADR-0008 |
| PLATFORM es el único módulo de Admin Platform Backend | Cumplido | Tabla de procesos y matriz ADR-0008; Public Backend posee los otros 19 módulos |
| Los BFF no poseen dominios ni persistencia de negocio | Cumplido | Tabla de procesos: ambos BFF con ownership `Ninguno`; prohibición explícita en la sección 5 |
| Cada módulo mantiene su propio historial SQLx | Cumplido | Historial objetivo `<schema>._sqlx_migrations` por módulo; roles y schemas dedicados |
| No existe decisión documental que habilite consultas o FKs entre schemas de módulos distintos | Cumplido | Reglas de dependencias prohibidas y checklist; dependencia funcional no aprobada; validación automática |

## 4. Validación ejecutada

Validación local prevista para este cierre:

- `python3 scripts/docs/check_phase_0_1_ownership.py`: valida tablas de requisitos, ownership, roles PostgreSQL HA, procesos, ADR-0008, catálogo de contratos, catálogo de eventos y referencias de migraciones históricas.
- `npx --yes markdownlint-cli2@0.17.2 --config .markdownlint-cli2.jsonc <archivos Markdown cambiados>`: estilo Markdown.
- `python3 scripts/docs/check_markdown_links.py --base-ref origin/main --head-ref HEAD`: enlaces locales y anclas.
- `git diff --check`: espacios y conflictos de diff.

Resultado local registrado en el PR de cierre: script de ownership `OK (20 modules, 20 contracts, 8 events)`; Markdown, enlaces y diff sin errores. El PR #59 obtuvo CI verde en ambos checks obligatorios y se fusionó en `main` con el Ruleset activo; el [cierre de 0.2](../engineering/phase-0.2-closure-record.md) contiene la evidencia y las limitaciones de controles.

## 5. Decisiones y dependencias habilitadas

- El cierre documental de 0.1 satisface la puerta documental de arquitectura, ownership y contratos.
- Habilita continuar con las subfases dependientes según el plan maestro, sin autorizar por ello implementación no planificada fuera de sus propias puertas.
- No habilita dependencias funcionales, eventos, operaciones, migraciones, roles ni despliegues nuevos. Cualquier incorporación posterior requiere el proceso de revisión de la sección 7 de la matriz.

## 6. Riesgos residuales y límites

1. **Roles no provisionados.** La tabla registra nombres objetivo; no acredita creación, permisos efectivos, RLS ni pruebas en instancia. Esa evidencia corresponde a la implementación de infraestructura y datos.
2. **Contratos y eventos no implementados.** No existen crates, fuentes Protobuf, endpoints, consumidores, Outbox/Inbox ni eventos publicados por este cierre.
3. **Procesos no desplegados.** Los cuatro binarios y sus topologías de despliegue no están acreditados por la matriz documental.
4. **Dependencias funcionales abiertas.** La matriz está vacía a propósito; no se inventó un grafo. Cada dependencia futura necesita caso de uso, contrato y aprobación.
5. **Deuda documental de otras subfases.** Las inconsistencias de estado de 0.4 y la documentación de infraestructura de 0.7 identificadas en la revisión de Fase 0 siguen fuera del alcance de este cierre y deben corregirse en sus propios cambios.
6. **SQL histórico intacto.** No se modificaron migraciones ni esquemas; las referencias históricas listadas son evidencia documental, no autorización de ejecución.

## 7. Prohibiciones de este cierre

- No crear ni modificar código de producto, crates, contratos Protobuf, endpoints, manifiestos, migraciones, roles, schemas o tablas.
- No mover ni ejecutar migraciones históricas.
- No aprobar nuevos eventos, dependencias funcionales o accesos entre módulos por inferencia.
- No declarar implementados ni probados controles de infraestructura, autenticación, RLS o mensajería.

## 8. Referencias y trazabilidad

- [Matriz de ownership, contratos y dependencias](./module-ownership-contracts-and-dependencies.md)
- [Arquitectura de Restaurant OS](./restaurant-os-architecture.md)
- [Diseño de crates y dependencias](./crate-architecture.md)
- [Diseño de PostgreSQL HA y réplicas](./postgresql-ha-design.md)
- [Contratos de eventos y fallback seguro](./event-contracts.md)
- [Plan maestro de ejecución](../planning/master-execution-plan.md)
- [Requisitos](../../requisitos.md)
- ADR-0001, ADR-0002, ADR-0005, ADR-0007, ADR-0008 y ADR-0009.
- Antecedentes del catálogo: PR #43 y PR #45, ya fusionados.
- PR de cierre de 0.1: [#59](https://github.com/programadorkevinsvega-sys/sistema-restaurante-all/pull/59).
