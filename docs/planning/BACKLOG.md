# BACKLOG — Restaurant OS

**Estado:** borrador
**Versión:** 1.1
**Fecha:** 2026-12-22
**Fuentes:** `PRD.md` v1.2 (aprobado 2026-12-22), `master-execution-plan.md` v1.0, `ROADMAP.md`,
`requisitos.md`, ADR-0001 a ADR-0027, registros de cierre de subfases 0.1–0.5.

**Convenciones:**

- Estado: `PENDIENTE` | `IMPLEMENTADO` | `VERIFICADO`
- `IMPLEMENTADO` = existe código/configuración; `VERIFICADO` = existe evidencia
  reproducible ejecutada (tests en CI o evidencia en registro de cierre)
- Una tarea sin registro de cierre en el repositorio es `PENDIENTE` aunque el
  plan la enuncie.
- Los criterios de aceptación heredan los valores **[APROBADO-PRD]** del
  PRD v1.2 §6/§8; cada valor se confirma o ajusta con evidencia en la fase
  indicada por el PRD.

---

## FASE 0 — Fundaciones

### Subfase 0.1 — Arquitectura, ownership y contratos

| ID | Tarea | RF / ADR | Dependencias | Criterios de aceptación | Verificación | Estado |
|---|---|---|---|---|---|---|
| T-0.1.1 | Consolidar mapa de los cuatro procesos y límites de responsabilidad | ADR-0007, ADR-0008 | — | Cada proceso tiene exactamente un propietario de módulos; BFF sin módulos | Revisión documental; script `check_phase_0_1_ownership.py` OK | **VERIFICADO** |
| T-0.1.2 | Validar matriz de los 20 módulos canónicos con ubicaciones físicas | ADR-0001, ADR-0008, `requisitos.md` | T-0.1.1 | 20 módulos únicos; PLATFORM en Admin Platform Backend; otros 19 en Public Backend | Script `check_phase_0_1_ownership.py` OK; PR #59 CI verde | **VERIFICADO** |
| T-0.1.3 | Registrar schema, rol de migración, rol runtime e historial SQLx por módulo | ADR-0001, ADR-0010 | T-0.1.2 | Cada módulo con `<schema>_migrator`, `<schema>_runtime` y `<schema>._sqlx_migrations` | Cierre documental 0.1; tabla en `module-ownership-contracts-and-dependencies.md` | **VERIFICADO** |
| T-0.1.4 | Catalogar contratos públicos iniciales (20 crates + fuentes Protobuf) | ADR-0002, ADR-0005, ADR-0009 | T-0.1.2 | 20 contratos con ubicación objetivo; fuente Protobuf versionada por proceso | Script OK: 20 contracts; `event-contracts.md` | **VERIFICADO** |
| T-0.1.5 | Catalogar eventos iniciales con productor y consumidores | ADR-0003, ADR-0017 | T-0.1.4 | 8 eventos iniciales con productor propietario y consumidores autorizados | Script OK: 8 events; `event-contracts.md` | **VERIFICADO** |
| T-0.1.6 | Documentar dependencias permitidas y prohibidas entre módulos | ADR-0009 | T-0.1.2 | Sin dependencias circulares; FKs/joins cross-schema explícitamente prohibidos | Sección 5 de `module-ownership-contracts-and-dependencies.md` | **VERIFICADO** |
| T-0.1.7 | Definir proceso de revisión de cambios arquitectónicos y ADR | ADR-0007 | T-0.1.1 | Checklist arquitectónico con flujo de identificación, revisión, aprobación y cierre | Sección 6–7 de la matriz; PR #59 | **VERIFICADO** |

**Puerta 0.1:** ✅ Cerrada documentalmente (PR #59, 2026-12-17). No implica implementación.

---

### Subfase 0.2 — Gobernanza documental y desarrollo seguro

| ID | Tarea | RF / ADR | Dependencias | Criterios de aceptación | Verificación | Estado |
|---|---|---|---|---|---|---|
| T-0.2.1 | Definir política de ramas, PR, revisión, versionado y changelog | ADR-0020, ADR-0024 | T-0.1.1 | `main` no acepta push directo ni force-push; PR obligatorio | Push directo rechazado en prueba controlada; PR #60 | **VERIFICADO** |
| T-0.2.2 | Configurar Ruleset `protect-main` con checks obligatorios | ADR-0024 | T-0.2.1 | Ruleset ID `28057956` activo; dos checks obligatorios; sin bypass | API de GitHub verificada; pruebas controladas PR #61–64 | **VERIFICADO** |
| T-0.2.3 | Definir matriz de permisos de repositorio y CI | ADR-0020, ADR-0024 | T-0.2.1 | Workflows con `contents: read`; sin secretos expuestos a código no confiable | `repository-permissions-matrix.md`; jobs con permisos mínimos | **VERIFICADO** |
| T-0.2.4 | Configurar Dependabot (Cargo + GitHub Actions) y alertas de vulnerabilidades | ADR-0024 | T-0.2.1 | Version updates semanales; alertas de seguridad habilitadas; 0 alertas abiertas | `.github/dependabot.yml`; alertas habilitadas verificadas | **VERIFICADO** |
| T-0.2.5 | Definir checklist de PR seguro y plantilla de PR | ADR-0020 | T-0.2.1 | Checklist disponible en `.github/pull_request_template.md` y gobernanza | Archivo presente; aplicado en todos los PR de la subfase | **VERIFICADO** |
| T-0.2.6 | Incorporar SCA (cargo-deny), SBOM (cargo-cyclonedx) y atestaciones en CI | ADR-0024 | T-0.2.3 | SCA, SBOM y atestaciones keyless en `supply-chain.yml`; verificadas con `gh attestation verify` | Run 50855207319 en `main`; commit `a7fb7cc`; atestaciones de los 4 binarios | **VERIFICADO** |

**Notas:** `RR-007` (revisión independiente con un único mantenedor) y `RR-013` (checks de supply-chain pendientes en Ruleset, publicación inmutable, despliegue aislado) permanecen abiertos.
**Puerta 0.2:** ✅ Cerrada (PR #60 + ampliación `supply-chain.yml`, 2026-12-17/21).

---

### Subfase 0.3 — Modelo de amenazas y requisitos de seguridad

| ID | Tarea | RF / ADR | Dependencias | Criterios de aceptación | Verificación | Estado |
|---|---|---|---|---|---|---|
| T-0.3.1 | Inventariar activos, actores, superficies y fronteras (52 amenazas STRIDE) | ADR-0020 a ADR-0027 | T-0.1.1 | 52 amenazas; todas las críticas/altas con control y riesgo residual trazable | Script `check_phase_0_3_security.py` OK; `threat-model.md` v1.2 | **VERIFICADO** |
| T-0.3.2 | Construir matriz amenaza/control/fase/ADR (59 controles) | ADR-0020 a ADR-0027 | T-0.3.1 | 59 controles; fases asignadas a subfases concretas del plan maestro | `threat-control-matrix.md` v1.3; script OK | **VERIFICADO** |
| T-0.3.3 | Registrar 16 riesgos residuales con propietario, tratamiento y fase de cierre | ADR-0020 | T-0.3.2 | Todas las amenazas con al menos un riesgo trazable; 45 altas/críticas con riesgo asignado | `residual-risk-register.md` v1.5; script OK | **VERIFICADO** |
| T-0.3.4 | Definir baseline de seguridad por proceso (4 procesos + workers + POS/offline) | ADR-0020 a ADR-0027 | T-0.3.1 | Controles transversales y específicos por proceso/superficie | `security-baseline-per-process.md` v1.3; script OK | **VERIFICADO** |
| T-0.3.5 | Registrar tabletop de 8 escenarios de incidente | ADR-0026 | T-0.3.2 | TT-01 a TT-08 aprobados; cobertura directa de 25 amenazas declarada | `threat-tabletop-exercise.md` v1.2; script OK | **VERIFICADO** |

**Puerta 0.3:** ✅ Cerrada documentalmente (PR #66, 2026-12-18). No acredita controles implementados.

---

### Subfase 0.4 — Identidad, autorización y aislamiento (diseño)

| ID | Tarea | RF / ADR | Dependencias | Criterios de aceptación | Verificación | Estado |
|---|---|---|---|---|---|---|
| T-0.4.1 | Diseñar modelo de identidad y autoridades separadas (usuario/servicio/operador) | ADR-0021, RF-04, RF-05 | T-0.3.1 | IDENTITY para usuarios tenant; PLATFORM para operadores; workloads con identidad propia | `identity-and-authorization-model.md` v1.1 | **VERIFICADO** |
| T-0.4.2 | Definir contrato de contexto autenticado (firmado, propagado sin ampliación) | ADR-0004, ADR-0021 | T-0.4.1 | Issuer, audience, vigencia, `kid`, `jti`, mTLS; decisión final en módulo propietario | `authenticated-context-contract.md` v2.0 | **VERIFICADO** |
| T-0.4.3 | Definir matriz RBAC/ABAC con roles, atributos, acciones y ámbitos | ADR-0021, RF-05 | T-0.4.1 | Denegar por defecto; IDs del cliente no son autoridad; separación SaaS/tenant | `rbac-abac-matrix.md` v1.0 | **VERIFICADO** |
| T-0.4.4 | Diseñar aislamiento PostgreSQL/RLS por transacción y pools por módulo | ADR-0001, ADR-0010 | T-0.4.2 | 477 tablas con RLS forzado y política `tenant_isolation` en 19 schemas | PR #54: 21 SQL aplicados en PostgreSQL 15 limpio; CI verde | **VERIFICADO** |
| T-0.4.5 | Definir casos negativos de autorización (BOLA/IDOR, escalada, mass assignment) | ADR-0021, RN-01 | T-0.4.3 | Casos documentados; mass assignment alineado con política 0.5 | `authorization-negative-cases.md` v1.2 | **VERIFICADO** |
| T-0.4.6 | Definir ciclo de sesiones, revocación y step-up | ADR-0022, RF-04 | T-0.4.2 | Rotación, refresh atómico, reutilización, evidencia de step-up y casos negativos | `session-revocation-and-step-up-authentication.md` v1.0 | **VERIFICADO** |
| T-0.4.7 | Definir acceso privilegiado de soporte excepcional | ADR-0021, RF-01.9, RN-15 | T-0.4.3 | Sin autoaprobación, con alcance/duración/revocación; sin break-glass implícito | `privileged-access-and-exceptional-support.md` v1.0 | **VERIFICADO** |
| T-0.4.8 | Especificar seguridad de contraseñas y autenticación (Argon2id) | ADR-0011, RF-04.3 | T-0.4.1 | Argon2id exclusivo, salt único, formato PHC, parámetros mínimos aprobados | `password-and-authentication.md`; script 0.4 OK | **VERIFICADO** |

**Notas:** cierre es de **diseño**. Middleware, aserciones firmadas, KMS/mTLS, sesiones operativas y RLS en entorno desplegado permanecen `PENDIENTE` hasta implementación en Fase 1. 11 decisiones operativas listadas en §5 del cierre de 0.4 bloquean habilitar controles.
**Puerta 0.4:** ✅ Cerrada documentalmente (PR #53 + #54 + #67, 2026-12-18).

---

### Subfase 0.5 — Política de validación de entradas

| ID | Tarea | RF / ADR | Dependencias | Criterios de aceptación | Verificación | Estado |
|---|---|---|---|---|---|---|
| T-0.5.1 | Definir catálogo de reglas y formatos por tipo de dato | ADR-0019, RN-13 | T-0.4.5 | Primitivos, compuestos, dominio, archivos, filtros/paginación, mensajería, importaciones | `validation-rules-catalog.md` v1.1 | **VERIFICADO** |
| T-0.5.2 | Definir plantilla de contrato de entrada por operación | ADR-0019 | T-0.5.1 | Mass assignment rechazado por defecto; normalización explícita; errores estables | `input-contract-template.md` v1.1 | **VERIFICADO** |
| T-0.5.3 | Definir catálogo de errores públicos HTTP/gRPC | ADR-0019 | T-0.5.1 | Códigos estables; sin filtración de información interna; mapeo HTTP/gRPC completo | `public-error-catalog.md` v1.1 | **VERIFICADO** |
| T-0.5.4 | Definir checklist de revisión de validación | ADR-0019 | T-0.5.1 | Aplicable antes de aprobar cualquier PR que exponga una frontera de entrada | `validation-review-checklist.md` v1.1 | **VERIFICADO** |
| T-0.5.5 | Definir matriz de 60 casos negativos y áreas de fuzz | ADR-0019 | T-0.5.2 | 60 casos NEG-V-01 a NEG-V-60 con protocolo de ejecución | `validation-negative-test-matrix.md` v1.1 | **VERIFICADO** |

**Notas:** `RR-003` abierto. Validadores, DTO, middleware y pruebas técnicas pendientes en Fase 1+. La política se aplica desde 1.1 PLATFORM en adelante.
**Puerta 0.5:** ✅ Cerrada documentalmente (PR #37 + PR #71, 2026-12-21).

---

### Subfase 0.6 — Fundamentos de datos, PostgreSQL y consistencia

| ID | Tarea | RF / ADR | Dependencias | Criterios de aceptación | Verificación | Estado |
|---|---|---|---|---|---|---|
| T-0.6.1 | Diseñar PostgreSQL HA: primario, réplicas de lectura y routing por consistencia | ADR-0001, ADR-0010, RNF-06 | T-0.1.3 | Diseño HA con routing lectura/escritura por garantía de consistencia requerida | `postgresql-ha-and-read-replicas.md` existe | **IMPLEMENTADO** |
| T-0.6.2 | Definir presupuesto de conexiones por proceso/módulo/réplica | ADR-0010, RNF-10 | T-0.6.1 | Pools separados por módulo/runtime; presupuesto global sin sobrepasar límites | `connection-budget.md` existe | **IMPLEMENTADO** |
| T-0.6.3 | Definir estrategia UUIDv7 y transición de identificadores existentes | ADR-0012, RNF-09 | T-0.1.3 | UUIDv7 como estándar global; estrategia de transición documentada sin modificar SQL | `identifier-strategy.md` y `uuid-strategy.md` existen | **IMPLEMENTADO** |
| T-0.6.4 | Diseñar Outbox/Inbox, idempotencia y Saga | ADR-0003, ADR-0013, RN-04 | T-0.1.4 | Módulos no usan XA/2PC; flujos multi-módulo con Saga/compensaciones explícitas | `outbox-inbox-saga-design.md`, `distributed-transaction-consistency.md`, `transactional-outbox-inbox-operations.md` existen | **IMPLEMENTADO** |
| T-0.6.5 | Definir plan backup/restore/PITR | RNF-08 | T-0.6.1 | Plan con RPO ≤ 5 minutos y retención de backups ≥ 30 días (RNF-09 [APROBADO-PRD]); pruebas de restauración planificadas | `backup-restore-plan.md` existe | **IMPLEMENTADO** |
| T-0.6.6 | Definir roles separados: migración, runtime, backup, monitoreo y RLS por transacción | ADR-0001, ADR-0010, RN-01 | T-0.4.4 | Roles objetivo documentados; RLS policy `tenant_isolation` en schemas de negocio | Tabla en `module-ownership-contracts-and-dependencies.md`; PR #54 (RLS en PG limpio) | **IMPLEMENTADO** |

**Notas:** los documentos existen pero no hay registro de cierre de subfase 0.6. Las tareas se marcan `IMPLEMENTADO` (documentación existe) pero no `VERIFICADO` (sin evidencia de pruebas integración/operativas ejecutadas ni cierre formal).
**Puerta 0.6:** ⚠️ **PENDIENTE** de cierre formal.

---

### Subfase 0.7 — Infraestructura, red, secretos y criptografía

| ID | Tarea | RF / ADR | Dependencias | Criterios de aceptación | Verificación | Estado |
|---|---|---|---|---|---|---|
| T-0.7.1 | Diseñar redes separadas por entorno y función; exposición pública mínima | ADR-0023 | T-0.3.1 | PG/Redis/NATS/métricas no expuestos públicamente sin justificación | `network-model.md` existe | **IMPLEMENTADO** |
| T-0.7.2 | Diseñar contenedores no privilegiados y filesystem/capacidades mínimas | ADR-0020, ADR-0023 | T-0.7.1 | Baseline de contenedor definido; sin root innecesario | `container-baseline.md` existe | **IMPLEMENTADO** |
| T-0.7.3 | Definir gestor de secretos, identidades separadas y ciclo de rotación | ADR-0023, RNF-02 | T-0.4.2 | Política de secretos; secretos fuera de código/logs/imágenes; rotación documentada | `secrets-policy.md`, `rotation-runbooks.md` existen | **IMPLEMENTADO** |
| T-0.7.4 | Definir TLS entre procesos y política criptográfica | ADR-0023 | T-0.7.3 | TLS en todas las conexiones entre procesos y servicios de datos; certificados de servicio con validez ≤ 30 días y renovación automatizada (RNF-03 [APROBADO-PRD]); confirmación con pruebas previo a producción | `tls-crypto-policy.md` existe | **IMPLEMENTADO** |

**Notas:** documentos existen; sin evidencia de pruebas de configuración, escaneo de imágenes ni certificados en entorno real.
**Puerta 0.7:** ⚠️ **PENDIENTE** de cierre formal.

---

### Subfase 0.8 — Observabilidad, auditoría y respuesta a incidentes

| ID | Tarea | RF / ADR | Dependencias | Criterios de aceptación | Verificación | Estado |
|---|---|---|---|---|---|---|
| T-0.8.1 | Definir estrategia OpenTelemetry + W3C Trace Context | ADR-0004, ADR-0015, RNF-12 | T-0.3.1 | Métricas RED/USE; logs estructurados sin datos sensibles; trazas con propagación | `observability-strategy.md`, `observability-design.md` existen | **IMPLEMENTADO** |
| T-0.8.2 | Definir catálogo de eventos auditables por módulo | ADR-0026, RF-23 | T-0.1.5 | Cada módulo propietario de sus eventos de auditoría; auditoría SaaS separada | `audit-events-catalog.md` existe | **IMPLEMENTADO** |
| T-0.8.3 | Definir matriz de alertas, severidades y escalamiento | ADR-0015, ADR-0026 | T-0.8.1 | Alertas con runbook por severidad; detección de anomalía crítica (venta sin pago, fuga entre tenants) en ≤ 5 minutos desde el evento (RNF-18 [APROBADO-PRD]) | `alert-matrix.md` existe | **IMPLEMENTADO** |
| T-0.8.4 | Definir plan de respuesta a incidentes y runbooks | ADR-0026 | T-0.8.3 | Proceso: detección → triage → contención → erradicación → recuperación → lecciones | `incident-response-plan.md`, `incident-response-runbooks.md` existen | **IMPLEMENTADO** |

**Notas:** documentos existen; sin evidencia de integración real de telemetría ni ejercicio de incidente ejecutado.
**Puerta 0.8:** ⚠️ **PENDIENTE** de cierre formal.

---

### Subfase 0.9 — Plataforma de mensajería, caché y almacenamiento

| ID | Tarea | RF / ADR | Dependencias | Criterios de aceptación | Verificación | Estado |
|---|---|---|---|---|---|---|
| T-0.9.1 | Diseñar NATS Core + JetStream HA: cuentas, subjects, streams, retención, ACK, DLQ | ADR-0017, RNF-07 | T-0.6.4 | NATS Core para señales efímeras; JetStream para eventos durables; sin XA | `nats-core-jetstream-cluster.md`, `nats-design.md` existen | **IMPLEMENTADO** |
| T-0.9.2 | Diseñar Redis Cluster TLS/ACL y política cache-aside | ADR-0016, RNF-11 | T-0.7.4 | Redis no es fuente de verdad ni broker durable; fallback seguro si Redis no disponible | `redis-design.md`, `redis-cache-operations.md` existen | **IMPLEMENTADO** |
| T-0.9.3 | Diseñar almacenamiento de objetos con aislamiento por tenant y acceso temporal | ADR-0027 | T-0.7.3 | Metadata en módulo propietario; cuarentena/análisis de archivos; sin secretos en URL | `object-storage-design.md` existe | **IMPLEMENTADO** |

**Notas:** documentos existen; sin evidencia de failover, replay ni TLS/ACL probados.
**Puerta 0.9:** ⚠️ **PENDIENTE** de cierre formal.

---

### Subfase 0.10 — Fundamentos offline-first del POS

| ID | Tarea | RF / ADR | Dependencias | Criterios de aceptación | Verificación | Estado |
|---|---|---|---|---|---|---|
| T-0.10.1 | Definir identificadores generados en dispositivo y persistencia local durable | ADR-0012, RF-11.1, RF-11.2 | T-0.6.3 | UUID generado en dispositivo antes del primer envío; cola durable local | `offline-first-spec.md` existe | **IMPLEMENTADO** |
| T-0.10.2 | Definir conjunto mínimo de datos locales (catálogo, precios, fiscal, rangos) | RF-11.2, RF-11.6 | T-0.10.1 | Inventario de datos offline por tipo y política de actualización | `offline-operations-matrix.md` existe | **IMPLEMENTADO** |
| T-0.10.3 | Definir cola de operaciones, reintentos, sincronización e idempotencia | ADR-0003, RF-11.3, RF-11.4 | T-0.10.1 | Idempotencia end-to-end; cero duplicados en ventas/pagos/movimientos | `offline-sync-state-machine.md` existe | **IMPLEMENTADO** |
| T-0.10.4 | Definir resolución de conflictos con reglas deterministas y revisión humana | RF-11.8 | T-0.10.3 | Reglas deterministas documentadas; revisión humana para conflictos financieros | `offline-conflict-policy.md` existe | **IMPLEMENTADO** |
| T-0.10.5 | Definir límites offline: pagos, numeración fiscal, operaciones bloqueadas | RF-11.5, RF-11.6, RN-16 | T-0.10.2 | Bloqueo de operaciones no autorizadas; sin emisión fiscal sin rango vigente | `offline-operations-matrix.md` cubre esto | **IMPLEMENTADO** |
| T-0.10.6 | Definir protección de datos locales: cifrado, sesión, revocación, limpieza | RF-11.9, ADR-0022 | T-0.4.6 | Limpieza al logout/revocación/cambio de tenant; datos cifrados localmente | `offline-first-spec.md` cubre esto | **IMPLEMENTADO** |

**Notas:** documentos existen; sin evidencia de pruebas de reconexión, reinicio ni aislamiento de almacenamiento local ejecutadas.
**Puerta 0.10:** ⚠️ **PENDIENTE** de cierre formal.

---

**Resumen Fase 0:**

- Subfases con puerta cerrada (documentalmente verificada): **0.1, 0.2, 0.3, 0.4, 0.5** → 5/10
- Subfases con documentos existentes pero sin cierre formal: **0.6, 0.7, 0.8, 0.9, 0.10** → 5/10
- Tareas VERIFICADAS: 25 | IMPLEMENTADO (doc existe): 22 | PENDIENTE: 0

---

## FASE 1 — Plataforma e identidad

### Subfase 1.1 — PLATFORM y ciclo de vida SaaS

| ID | Tarea | RF / ADR | Dependencias | Criterios de aceptación | Verificación | Estado |
|---|---|---|---|---|---|---|
| T-1.1.1 | Modelar tenants, planes, suscripciones, capacidades y límites en PLATFORM | RF-01.1–01.4, ADR-0008 | T-0.5.1, T-0.6.1 | Schema `platform` con tablas de tenants, planes, suscripciones y overrides; sin módulos de negocio | Tests de integración con schema real | **PENDIENTE** |
| T-1.1.2 | Implementar alta, activación, suspensión, reactivación y baja de tenant (durable) | RF-01.1, ADR-0014, RN-09 | T-1.1.1 | Proceso durable; baja no borra datos de clientes; idempotente | Tests E2E: alta → suspensión → reactivación → baja | **PENDIENTE** |
| T-1.1.3 | Implementar activación de capacidades (Core/Restaurant Pack/Optional) por tenant/marca/sucursal | RF-01.6 | T-1.1.1 | Sin convertir verticales en dependencias de Core; lectura desde contrato PLATFORM | Tests unitarios de activación por ámbito | **PENDIENTE** |
| T-1.1.4 | Implementar medición de consumo y límites con enforcement sin bypass ante fallos | RF-01.7, RF-01.3 | T-1.1.1 | Métricas de usuarios, sucursales, almacenamiento, API, automatizaciones e IA por periodo | Tests de integración con métricas reales | **PENDIENTE** |
| T-1.1.5 | Implementar soporte excepcional temporal: justificación, alcance, auditoría, revocación automática | RF-01.9, RN-15 | T-0.4.7, T-1.1.2 | Sin autoaprobación; acceso revocado al cerrar caso; todas las acciones auditadas | Tests de seguridad de acceso temporal y revocación | **PENDIENTE** |
| T-1.1.6 | Implementar facturación SaaS separada de facturación fiscal de restaurantes | RF-01.5, RF-19.6, RN-10 | T-1.1.1 | Facturas SaaS en schema `platform`; sin mezcla con BILLING de restaurantes | Tests de separación de schemas | **PENDIENTE** |

---

### Subfase 1.2 — ORGANIZATION: estructura empresarial

| ID | Tarea | RF / ADR | Dependencias | Criterios de aceptación | Verificación | Estado |
|---|---|---|---|---|---|---|
| T-1.2.1 | Implementar grupos empresariales, empresas legales, marcas y sucursales con estados | RF-02.1, RF-02.2 | T-1.1.2 | Jerarquía completa; estados con historial; activar/desactivar bloquea nuevas operaciones sin borrar histórico | Tests unitarios de jerarquía + integración | **PENDIENTE** |
| T-1.2.2 | Implementar áreas, estaciones, bodegas, cajas y terminales | RF-02.3 | T-1.2.1 | Cada entidad vinculada a su sucursal y tenant; relaciones cruzadas prohibidas | Tests de integridad referencial y aislamiento | **PENDIENTE** |
| T-1.2.3 | Implementar zona horaria IANA, moneda, idioma, región y datos fiscales por entidad | RF-02.4, RF-03.1, RNF-19 | T-1.2.1 | Zona horaria explícita obligatoria; fechas en UTC con presentación local | Tests de zona horaria en operaciones | **PENDIENTE** |
| T-1.2.4 | Implementar herencia central con excepciones locales y origen visible del valor | RF-02.5, RF-03.3, RN-11 | T-1.2.1 | Excepción local no modifica maestro; origen (central/heredado/local) visible | Tests de herencia y aislamiento de excepción | **PENDIENTE** |
| T-1.2.5 | Registrar dispositivos POS, impresoras y terminales con estado por sucursal | RF-02.6 | T-1.2.2 | Inventario de dispositivos; estado; sin operación antes de provisión | Tests de registro y estado | **PENDIENTE** |
| T-1.2.6 | Asignar rangos fiscales autorizados sin solapamiento a sucursal/punto de venta/dispositivo | RF-02.7, RN-08 | T-1.2.5 | Validación de solapamiento en asignación; alerta de agotamiento | Tests de unicidad de rangos | **PENDIENTE** |

---

### Subfase 1.3 — IDENTITY: usuarios, autenticación y sesiones

| ID | Tarea | RF / ADR | Dependencias | Criterios de aceptación | Verificación | Estado |
|---|---|---|---|---|---|---|
| T-1.3.1 | Implementar identidad global de usuario y membresías por tenant | RF-04.1 | T-1.1.2, T-1.2.1 | Un usuario puede tener N membresías; identidad no se duplica | Tests de membresía múltiple | **PENDIENTE** |
| T-1.3.2 | Implementar registro, invitaciones, activación y recuperación de cuenta | RF-04.2 | T-1.3.1 | Flujo completo sin filtrar existencia de cuenta en errores | Tests de seguridad de enumeración | **PENDIENTE** |
| T-1.3.3 | Implementar autenticación con Argon2id exclusivamente para contraseñas nuevas | RF-04.3, ADR-0011 | T-1.3.1 | Salt único, PHC, parámetros mínimos aprobados — `m_cost ≥ 65 536`, `t_cost ≥ 3`, `p_cost ≥ 1` (RNF-02 [APROBADO-PRD]); rehash gradual al autenticar | Tests unitarios de hash + integración de autenticación | **PENDIENTE** |
| T-1.3.4 | Implementar sesiones, rotación, expiración y revocación (con limpieza de caché) | RF-04.4, RF-04.5 | T-1.3.3 | Sesión revocada no reutilizable; cambio de tenant revida permisos; limpieza de estado local | Tests de sesión, revocación y cambio de tenant | **PENDIENTE** |
| T-1.3.5 | Aplicar cookies seguras, CSRF, CSP, CORS y cabeceras de seguridad | ADR-0022, RNF-02 | T-1.3.3 | Cookies con atributos seguros; sin tokens de larga duración en localStorage | Tests de seguridad de navegador | **PENDIENTE** |
| T-1.3.6 | Excluir credenciales de logs, eventos, trazas y contratos públicos | RF-04.6, RNF-02 | T-1.3.3 | Ningún log/traza/contrato contiene hash, password, token | Tests de redacción en logs | **PENDIENTE** |

---

### Subfase 1.4 — Autorización RBAC/ABAC y contexto confiable

| ID | Tarea | RF / ADR | Dependencias | Criterios de aceptación | Verificación | Estado |
|---|---|---|---|---|---|---|
| T-1.4.1 | Implementar motor de roles y permisos por acción, módulo, tenant y ámbito | RF-05.1, RF-05.2, ADR-0021 | T-1.3.4 | Denegar por defecto; decisión final en backend propietario | Tests negativas de BOLA/IDOR y escalada | **PENDIENTE** |
| T-1.4.2 | Implementar propagación de contexto confiable entre procesos (sin ampliación) | RF-05.3, ADR-0004 | T-1.4.1 | El BFF no toma decisiones de autorización finales; el contexto no se amplía en tránsito | Tests de propagación entre procesos | **PENDIENTE** |
| T-1.4.3 | Implementar separación de funciones y aprobaciones en acciones de alto impacto | RF-05.4, RN-14 | T-1.4.1 | Autor no aprueba su propia operación cuando política lo exige | Tests de separación de funciones | **PENDIENTE** |
| T-1.4.4 | Separar privilegios PLATFORM de acceso operativo de tenant | RF-05.5, RF-05.6, RN-15 | T-1.1.5, T-1.4.1 | Superadministrador no obtiene datos operativos automáticamente | Tests de aislamiento SaaS/tenant | **PENDIENTE** |

---

### Subfase 1.5 — Configuración operativa inicial

| ID | Tarea | RF / ADR | Dependencias | Criterios de aceptación | Verificación | Estado |
|---|---|---|---|---|---|---|
| T-1.5.1 | Implementar configuración fiscal y numeraciones por entidad/sucursal | RF-03.1, RF-02.7, RN-08 | T-1.2.3, T-1.4.1 | Datos fiscales por empresa legal; numeraciones sin solapamiento | Tests de unicidad y herencia | **PENDIENTE** |
| T-1.5.2 | Implementar plantillas versionadas de documentos | RF-03.2 | T-1.2.4 | Variables dinámicas; versionado; sin alterar facturas históricas al cambiar plantilla | Tests de versión y renderizado | **PENDIENTE** |
| T-1.5.3 | Implementar aplicación central de configuraciones con previsualización y reversión | RF-03.3, RN-11 | T-1.2.4 | Cambio central no sobrescribe excepciones locales sin autorización | Tests de herencia y reversión | **PENDIENTE** |

**Resumen Fase 1:** 19 tareas — todas **PENDIENTE**

---

## FASE 2 — Catálogo y ventas básicas

### Subfase 2.1 — CATALOG: productos comerciales

| ID | Tarea | RF / ADR | Dependencias | Criterios de aceptación | Verificación | Estado |
|---|---|---|---|---|---|---|
| T-2.1.1 | Implementar categorías, productos, variantes, presentaciones, modificadores y combos | RF-06.1, ADR-0008 | T-1.2.1, T-1.4.1 | Catálogo maestro por marca; excepción local no altera maestro; productos ≠ recetas | Tests de catálogo y aislamiento de excepción | **PENDIENTE** |
| T-2.1.2 | Implementar precios por sucursal e impuestos por producto | RF-06.2, RF-06.3 | T-2.1.1 | Precio local no modifica maestro; impuestos versionados por jurisdicción | Tests de precios y herencia | **PENDIENTE** |
| T-2.1.3 | Implementar disponibilidad por sucursal: agotados temporales y restricciones | RF-06.3 | T-2.1.1 | Disponibilidad calculada dentro de la sucursal; POS solo ve productos disponibles | Tests de disponibilidad por sucursal | **PENDIENTE** |
| T-2.1.4 | Versionar publicaciones y cambios comerciales | RF-06.4 | T-2.1.1 | Historial de versiones; versión efectiva al crear pedido reproducible | Tests de versionado de catálogo | **PENDIENTE** |
| T-2.1.5 | Gestionar imágenes y documentos mediante flujo seguro (ADR-0027) | RF-06.5, ADR-0027 | T-2.1.1 | Cuarentena, análisis, acceso temporal autorizado; metadata en CATALOG; imágenes de producto ≤ 20 MB por archivo (RNF-07 [APROBADO-PRD]) | Tests de archivo seguro | **PENDIENTE** |

---

### Subfase 2.2 — SALES: pedidos y cuentas

| ID | Tarea | RF / ADR | Dependencias | Criterios de aceptación | Verificación | Estado |
|---|---|---|---|---|---|---|
| T-2.2.1 | Implementar ciclo de pedido con estados explícitos (mesa, mostrador, llevar, delivery) | RF-08.1, ADR-0003 | T-2.1.1, T-1.4.1 | Máquina de estados; pedido no duplica efectos ante reintentos | Tests de estados y concurrencia | **PENDIENTE** |
| T-2.2.2 | Implementar descuentos, anulaciones y cambios con permisos por rol | RF-08.2, RF-08.5 | T-2.2.1 | Descuento/anulación requiere permiso; idempotente | Tests de permisos y reintentos | **PENDIENTE** |
| T-2.2.3 | Implementar división/unión de cuentas, transferencia de mesa y asignación de mesero | RF-08.3 | T-2.2.1 | Transferencias trazadas; una mesa no asignada a cuentas incompatibles simultáneamente | Tests de concurrencia de mesa | **PENDIENTE** |
| T-2.2.4 | Separar estado pedido / estado pago / estado documento fiscal | RF-08.4, RN-10 | T-2.2.1 | Tres estados independientes; pago no confundido con factura | Tests de separación de estados | **PENDIENTE** |
| T-2.2.5 | Versionado y secuencia del agregado pedido para concurrencia y eventos | ADR-0003, ADR-0013 | T-2.2.1 | Secuencia de versiones detecta huecos; Outbox/Inbox idempotente | Tests de Outbox/Inbox duplicados | **PENDIENTE** |

---

### Subfase 2.3 — PAYMENTS: cobros y devoluciones

| ID | Tarea | RF / ADR | Dependencias | Criterios de aceptación | Verificación | Estado |
|---|---|---|---|---|---|---|
| T-2.3.1 | Modelar intentos, autorizaciones, capturas, fallos, timeouts y devoluciones | RF-09.1, RF-09.2, ADR-0003 | T-2.2.4 | Ninguna repetición produce doble cobro; timeout no asumido como fallo | Tests de idempotencia y timeout | **PENDIENTE** |
| T-2.3.2 | Implementar validación de callbacks/webhooks de pasarelas | RF-09.4 | T-2.3.1 | Firmas verificadas; callbacks duplicados/fuera de orden manejados | Tests de replay y firma | **PENDIENTE** |
| T-2.3.3 | Separar credenciales de proveedores por entorno; no registrar datos sensibles de tarjeta | RF-09.3, ADR-0023, RNF-02 | T-2.3.1 | Ningún dato sensible en logs/trazas; credenciales aisladas por tenant | Tests de redacción y aislamiento | **PENDIENTE** |

---

### Subfase 2.4 — CASH: apertura, movimientos y cierre

| ID | Tarea | RF / ADR | Dependencias | Criterios de aceptación | Verificación | Estado |
|---|---|---|---|---|---|---|
| T-2.4.1 | Implementar apertura y cierre de caja con fondo, retiros, entradas y gastos | RF-10.1, RF-10.2, ADR-0003 | T-1.2.2, T-1.4.1 | Saldo reconstruible desde movimientos; diferencias no se ocultan | Tests de conciliación | **PENDIENTE** |
| T-2.4.2 | Vincular movimientos con actor, motivo y operación; corregir mediante operaciones trazables | RF-10.3, RF-10.5, RN-05 | T-2.4.1 | Sin edición destructiva de movimientos; correcciones son operaciones nuevas | Tests de inmutabilidad | **PENDIENTE** |
| T-2.4.3 | Aplicar permisos, límites y doble aprobación cuando política lo exija | RF-10.4, RN-14 | T-2.4.1, T-1.4.3 | Segregación de funciones en cierres y retiros de alto importe | Tests de permisos | **PENDIENTE** |

---

### Subfase 2.5 — POS web/PWA y seguridad de borde

| ID | Tarea | RF / ADR | Dependencias | Criterios de aceptación | Verificación | Estado |
|---|---|---|---|---|---|---|
| T-2.5.1 | Construir interfaz POS con validación UX (no como barrera de seguridad) | RF-08, ADR-0019 | T-2.1.1, T-2.2.1 | Validación siempre replicada en backend; operaciones autorizadas en módulo propietario | Tests E2E por rol y sucursal | **PENDIENTE** |
| T-2.5.2 | Implementar rate limits, cuotas, body limits y protección de WebSockets | ADR-0025, RNF-04 | T-2.5.1 | Rate limits aprobados (RNF-06 [APROBADO-PRD]): ≤ 60 req/min por IP en endpoints públicos no autenticados; ≤ 300 req/min por token autenticado; bloqueo temporal tras ≤ 10 intentos de autenticación fallidos por usuario en 15 minutos; sin secretos en bundles; caché aislada por usuario/tenant | Tests de abuso y rate limiting | **PENDIENTE** |

---

### Subfase 2.6 — Offline-first: venta y caja habilitadas

| ID | Tarea | RF / ADR | Dependencias | Criterios de aceptación | Verificación | Estado |
|---|---|---|---|---|---|---|
| T-2.6.1 | Implementar persistencia local y cola durable de operaciones autorizadas | RF-11.1–RF-11.4, ADR-0012 | T-0.10.1, T-2.2.1 | Identificador generado en dispositivo; cola recuperable tras reinicio con capacidad ≥ 500 operaciones en cola sin degradación (RNF-21 [APROBADO-PRD]) | Tests de reinicio y cola durable | **PENDIENTE** |
| T-2.6.2 | Implementar sincronización idempotente: cero duplicados en ventas/pagos/movimientos | RF-11.3, RN-03, ADR-0003 | T-2.6.1 | Cero duplicados en ventas/pagos/movimientos en pruebas de desconexión prolongada | Tests E2E de desconexión, reinicio, dos terminales, conflicto | **PENDIENTE** |
| T-2.6.3 | Bloquear operaciones no autorizadas offline; bloquear emisión fiscal sin rango vigente | RF-11.5, RF-11.6, RN-16 | T-2.6.1, T-1.2.6 | Ninguna operación offline no autorizada; sin documento fiscal sin numeración vigente; bloqueo de operaciones críticas tras 24 horas continuas sin sincronizar, umbral configurable por sucursal (RNF-22 [APROBADO-PRD]) | Tests de bloqueo offline | **PENDIENTE** |
| T-2.6.4 | Limpiar datos privados al logout/revocación/cambio de tenant | RF-11.9, ADR-0022 | T-2.6.1, T-1.3.4 | Datos locales limpiados; estado privado no filtrado tras cierre de sesión | Tests de limpieza de almacenamiento local | **PENDIENTE** |

**Resumen Fase 2:** 20 tareas — todas **PENDIENTE**

---

## FASE 3 — Operación de mesas y cocina

| ID | Tarea | RF / ADR | Dependencias | Criterios de aceptación | Verificación | Estado |
|---|---|---|---|---|---|---|
| T-3.1.1 | Implementar zonas, mesas, capacidad, estados y mapa visual del salón | RF-12.1, ADR-0008 | T-1.2.2, T-2.2.3 | Estados de mesa sin asignación simultánea incompatible; transferencias trazadas | Tests de concurrencia de mesa | **PENDIENTE** |
| T-3.1.2 | Implementar reservas, lista de espera, estimación de tiempo y no presentados | RF-12.2, RF-12.3 | T-3.1.1, T-1.3.1 | Historial de visitas; notificaciones de cambio | Tests E2E reserva → asignación → cuenta | **PENDIENTE** |
| T-3.2.1 | Implementar menús gastronómicos por horario/sucursal/modalidad bajo Restaurant vertical | RF-07.1–07.5, ADR-0008 | T-2.1.1 | Menú no duplica productos; versión efectiva reproducible al crear pedido | Tests de versionado de menú | **PENDIENTE** |
| T-3.2.2 | Implementar modificadores culinarios, cursos y reglas de servicio | RF-07.3 | T-3.2.1 | Reglas pertenecen a vertical, no a CATALOG; sin consultas cross-schema | Tests de propiedad de vertical | **PENDIENTE** |
| T-3.3.1 | Implementar KITCHEN: comandas desde pedidos por contrato/evento, separación por estaciones | RF-13.1–13.4, ADR-0003 | T-2.2.5 | Reentrega de evento no duplica comanda; estado de cocina no modifica schema SALES | Tests de JetStream/Outbox duplicados | **PENDIENTE** |
| T-3.3.2 | Implementar KDS, cronómetros, alertas de demora y notificación a servicio | RF-13.2, RF-13.3 | T-3.3.1 | Alertas medibles; canal de notificación aislado por sucursal/tenant | Tests de WebSocket con aislamiento | **PENDIENTE** |
| T-3.4.1 | Medir tiempos de preparación/servicio y detectar cuellos de botella | RF-13 | T-3.3.2, T-0.8.1 | Métricas de servicio reproducibles; alertas predictivas | Tests de telemetría de cocina | **PENDIENTE** |

**Resumen Fase 3:** 7 tareas — todas **PENDIENTE**

---

## FASE 4 — Inventario, recetas y producción

| ID | Tarea | RF / ADR | Dependencias | Criterios de aceptación | Verificación | Estado |
|---|---|---|---|---|---|---|
| T-4.1.1 | Implementar INVENTORY: ledger inmutable con entradas, salidas, reservas y ajustes | RF-14.1, RF-14.2, RN-05, ADR-0001 | T-1.2.2, T-1.4.1 | Saldo reconstruible desde movimientos; sin edición destructiva | Tests de conciliación de ledger | **PENDIENTE** |
| T-4.1.2 | Implementar bodegas, lotes, vencimientos y saldo por sucursal | RF-14.2 | T-4.1.1 | Saldo separado por sucursal/bodega; lote con número y vencimiento | Tests de lotes y saldo por bodega | **PENDIENTE** |
| T-4.1.3 | Implementar inventario en tránsito y transferencias entre sucursales con estados | RF-14.3 | T-4.1.1 | Tránsito registrado; diferencias explícitas; sin crea/elimina stock sin movimiento | Tests E2E despacho → tránsito → recepción con diferencia | **PENDIENTE** |
| T-4.1.4 | Implementar alertas de vencimiento y stock mínimo/máximo | RF-14.5 | T-4.1.1 | Alertas configurables por sucursal; visibles en observabilidad | Tests de alertas con umbral | **PENDIENTE** |
| T-4.2.1 | Implementar PRODUCTION: recetas, subrecetas, ingredientes, rendimientos versionados | RF-15.1–15.3, ADR-0008 | T-2.1.1, T-4.1.1 | Versión nueva al cambiar receta; sin alterar órdenes iniciadas; cálculo decimal | Tests de versionado y precisión decimal | **PENDIENTE** |
| T-4.2.2 | Implementar consumo automático de inventario por receta efectiva versionada | RF-14.6, RF-15.4, RN-12, ADR-0013 | T-4.1.1, T-4.2.1 | PRODUCTION solicita movimiento a INVENTORY por contrato; sin escritura directa cross-schema; sin duplicados por reintento | Tests de Saga + Outbox/Inbox | **PENDIENTE** |
| T-4.3.1 | Implementar órdenes y lotes de producción con recuperación ante fallo parcial | RF-15.4, ADR-0003, ADR-0013 | T-4.2.1 | Compensaciones explícitas; repetición no duplica consumos ni salidas | Tests E2E producción con fallo parcial | **PENDIENTE** |
| T-4.4.1 | Registrar mermas y desperdicios con motivo/responsable; calcular costo real | RF-15 | T-4.1.1, T-4.2.1 | Métricas de merma reproducibles; variación costo esperado vs real | Tests de conciliación de costos | **PENDIENTE** |

**Resumen Fase 4:** 8 tareas — todas **PENDIENTE**

---

## FASE 5 — Compras y proveedores

| ID | Tarea | RF / ADR | Dependencias | Criterios de aceptación | Verificación | Estado |
|---|---|---|---|---|---|---|
| T-5.1.1 | Implementar PROCUREMENT: proveedores, datos fiscales, productos, condiciones, contratos y documentos | RF-16.1, ADR-0027 | T-1.2.1, T-1.4.1 | Proveedor y documentos en módulo/tenant correcto; archivos mediante flujo seguro con documentos de proveedor ≤ 10 MB por archivo (RNF-07 [APROBADO-PRD]) | Tests E2E alta y actualización de proveedor | **PENDIENTE** |
| T-5.1.2 | Implementar historial de precios y evaluación de desempeño de proveedores | RF-16.1 | T-5.1.1 | Precios históricos reproducibles; calificaciones con historial | Tests de historial | **PENDIENTE** |
| T-5.2.1 | Implementar solicitudes, cotizaciones y órdenes con estados, versiones y aprobaciones | RF-16.2, RN-14, ADR-0013 | T-5.1.1, T-1.4.3 | Autor no aprueba su propia operación cuando política lo requiere; cambios versionados | Tests de flujo de aprobación | **PENDIENTE** |
| T-5.2.2 | Soportar compras centralizadas y por sucursal con límites por rol/importe | RF-16.5 | T-5.2.1 | Distribución a bodegas correctas; límites de aprobación respetados | Tests de compras multi-sucursal | **PENDIENTE** |
| T-5.3.1 | Implementar recepción parcial/completa y conciliación de orden/recepción/factura | RF-16.3, RF-16.4, ADR-0013 | T-5.2.1, T-4.1.1 | Sin doble recepción ni factura duplicada; diferencias registradas; Saga con recuperación | Tests de conciliación de tres vías | **PENDIENTE** |
| T-5.3.2 | Implementar OCR/IA asistida para extracción de datos de facturas con revisión humana | RF-16.8 | T-5.3.1 | Extracción propuesta; validación contra proveedor/orden/recepción; sin contabilizar sin revisión | Tests de flujo de revisión humana | **PENDIENTE** |
| T-5.4.1 | Implementar transferencias entre sucursales: solicitud, aprobación, despacho, tránsito, recepción | RF-16.6, RF-14.3, ADR-0013 | T-4.1.3, T-5.2.1 | Movimiento trazable; diferencias no ocultas; sin crea/elimina stock sin movimiento | Tests E2E despacho → diferencia | **PENDIENTE** |

**Resumen Fase 5:** 7 tareas — todas **PENDIENTE**

---

## FASE 6 — Personal y clientes

| ID | Tarea | RF / ADR | Dependencias | Criterios de aceptación | Verificación | Estado |
|---|---|---|---|---|---|---|
| T-6.1.1 | Implementar WORKFORCE: empleados, cargos, departamentos, contratos y documentos laborales | RF-17.1, ADR-0018 | T-1.2.1, T-1.3.1, T-1.4.1 | Datos laborales no expuestos a roles no autorizados; documentos con flujo seguro | Tests de acceso mínimo | **PENDIENTE** |
| T-6.2.1 | Implementar horarios, turnos, asistencia, horas extra, ausencias y vacaciones | RF-17.2 | T-6.1.1 | Cálculos reproducibles; correcciones auditadas con motivo/actor | Tests de asistencia y correcciones | **PENDIENTE** |
| T-6.2.2 | Entregar a FINANCE datos autorizados de turnos, asistencia y variables laborales | RF-17.4, RF-17.5 | T-6.2.1 | WORKFORCE no calcula nómina; propinas como datos de origen | Tests de contrato WORKFORCE → FINANCE | **PENDIENTE** |
| T-6.3.1 | Implementar CUSTOMERS: perfiles, historial, preferencias, derechos y conservación post-baja | RF-18.1, ADR-0014, ADR-0018 | T-1.3.1, T-2.2.1 | Baja de tenant no destruye datos de clientes que deben conservarse; derechos enrutados al módulo responsable | Tests de baja de tenant y derechos | **PENDIENTE** |
| T-6.4.1 | Implementar puntos, cupones, tarjetas de regalo y fidelización | RF-18.2 | T-6.3.1 | Vigencias respetadas; alcance autorizado; sin condicionamiento del servicio al marketing | Tests de reglas de acumulación y canje | **PENDIENTE** |
| T-6.4.2 | Implementar consentimientos por finalidad/canal con revocación efectiva | RF-18.3, ADR-0018 | T-6.3.1 | Revocación efectiva antes de nuevas comunicaciones; consentimiento de marketing separado | Tests E2E revocar y verificar bloqueo de campaña | **PENDIENTE** |
| T-6.4.3 | Implementar campañas, segmentación y recuperación de clientes inactivos | RF-18.4, RF-18.5 | T-6.3.1, T-6.4.2 | Campañas en AUTOMATION; segmentos de CUSTOMERS; sin inferir consentimiento | Tests de límites de comunicación | **PENDIENTE** |

**Resumen Fase 6:** 7 tareas — todas **PENDIENTE**

---

## FASE 7 — Contabilidad, facturación y finanzas

| ID | Tarea | RF / ADR | Dependencias | Criterios de aceptación | Verificación | Estado |
|---|---|---|---|---|---|---|
| T-7.1.1 | Implementar BILLING: documentos fiscales (factura, nota crédito, nota ajuste), numeración y autorización | RF-19.3, RF-19.7, RN-08, ADR-0027 | T-1.2.3, T-1.2.6, T-2.2.4, T-2.3.1 | Numeración sin solapamiento; estado DIAN trazable; sin emisión sin autorización | Tests fiscales + contingencia | **PENDIENTE** |
| T-7.1.2 | Implementar integración DIAN/proveedor de facturación electrónica (Colombia) | RF-19.3, RF-22.1 | T-7.1.1, T-9.2.1 | Reintentos sin duplicar documentos; firma verificada; contingencia offline con rango previo | Tests E2E factura/nota/anulación/contingencia | **PENDIENTE** |
| T-7.2.1 | Implementar FINANCE: plan de cuentas, asientos balanceados y cierres de periodo | RF-19.1, RN-05, ADR-0001 | T-7.1.1, T-2.3.1, T-2.4.1 | Asientos balanceados; periodos cerrados no alterados silenciosamente; reapertura auditada | Tests de balance + cierre | **PENDIENTE** |
| T-7.2.2 | Implementar nómina, propinas y comisiones en FINANCE usando datos de WORKFORCE | RF-19.5, RF-17.4 | T-7.2.1, T-6.2.2 | Cálculos reproducibles y conciliables con datos de WORKFORCE | Tests de nómina con datos laborales | **PENDIENTE** |
| T-7.3.1 | Implementar conciliaciones: caja, banco, tesorería y pasarelas | RF-19.2 | T-7.2.1, T-2.3.1, T-2.4.1 | Diferencias explicadas y no borradas; sin duplicación de contabilización | Tests E2E conciliar caja/pasarela/banco | **PENDIENTE** |
| T-7.4.1 | Generar estados financieros (balance, resultados, flujo) por sucursal/empresa/consolidado | RF-19.1, RF-20.2 | T-7.2.1 | Cifras reproducibles desde fuentes; usuario no consulta fuera de permiso | Tests de reportes por rol y entidad legal | **PENDIENTE** |

**Resumen Fase 7:** 6 tareas — todas **PENDIENTE**

---

## FASE 8 — Analytics e inteligencia

| ID | Tarea | RF / ADR | Dependencias | Criterios de aceptación | Verificación | Estado |
|---|---|---|---|---|---|---|
| T-8.1.1 | Definir catálogo de métricas de negocio con propietarios, unidades, moneda y periodo | RF-20.1, ADR-0006 | T-0.8.1, eventos de Fases 2–7 | Cada métrica tiene propietario, definición, frescura y origen; minimización aplicada | Tests de reproducibilidad de indicadores | **PENDIENTE** |
| T-8.2.1 | Construir dashboards por sucursal/marca/empresa/consolidado con KPIs y comparativos | RF-20.1 | T-8.1.1 | Cifras con definición y frescura visibles; acceso respeta tenant/sucursal | Tests BOLA/exportación | **PENDIENTE** |
| T-8.3.1 | Implementar detección de anomalías en ventas, caja, inventario y cocina | RF-20.5, ADR-0006 | T-8.1.1 | Falsos positivos medidos; incertidumbre visible; decisión humana para acciones; detección de anomalía crítica en ≤ 5 minutos (RNF-18 [APROBADO-PRD]) | Tests de anomalías y revisión humana | **PENDIENTE** |
| T-8.3.2 | Implementar predicciones de ventas, demanda, inventario y personal con incertidumbre | RF-20.4 | T-8.1.1 | Periodo, fuente, confianza y supuestos visibles; historial de calidad | Tests de calidad predictiva | **PENDIENTE** |
| T-8.4.1 | Implementar agentes de IA (AI Manager + especializados) como capacidades lógicas sin schema propio | RF-20.3, RF-20.7, RF-20.8, ADR-0006 | T-8.1.1, T-1.4.1 | IA no elude permisos; sin schema AI propio; aprobación humana para acciones sensibles; sin prompt injection | Tests adversariales y de autorización | **PENDIENTE** |
| T-8.5.1 | Implementar REPORTING: plantillas versionadas, generación, programación y distribución | RF-24.1–24.3 | T-8.1.1, T-0.9.3 | Artefactos reproducibles; descargas auditadas; retención respetada | Tests E2E generación + descarga auditada | **PENDIENTE** |
| T-8.6.1 | Implementar AUDIT: registro de eventos de seguridad y accesos por contratos versionados | RF-23.1–23.3, ADR-0026 | T-0.8.2, Outbox de todos los módulos | Acción sensible reconstruible; AUDIT no sustituye historial propio de módulos; sin secrets en registros | Tests de trazabilidad y consulta restringida | **PENDIENTE** |

**Resumen Fase 8:** 7 tareas — todas **PENDIENTE**

---

## FASE 9 — Automatización e integraciones

| ID | Tarea | RF / ADR | Dependencias | Criterios de aceptación | Verificación | Estado |
|---|---|---|---|---|---|---|
| T-9.1.1 | Implementar AUTOMATION: motor de flujos con disparadores, condiciones, acciones, versiones, aprobaciones y límites | RF-21.1–21.4, ADR-0003 | T-0.8.1, eventos Fases 2–8 | Duplicados no repiten efectos; aprobación para acciones financieras/inventario | Tests de idempotencia y límites | **PENDIENTE** |
| T-9.2.1 | Implementar INTEGRATIONS: credenciales por tenant/proveedor/entorno, rotación, revocación | RF-22.5, RF-22.6, ADR-0023 | T-0.7.3, T-1.4.1 | Sin secretos en logs/frontend; scope mínimo; respuestas externas como no confiables | Tests SSRF/replay/credenciales | **PENDIENTE** |
| T-9.3.1 | Publicar API pública versionada con autenticación, scopes, cuotas y documentación | RF-22.2, RF-22.3, ADR-0002 | T-9.2.1 | Sin endpoints sin autorización y cuota; webhook duplicado no duplica efectos | Tests de abuso y compatibilidad de contrato | **PENDIENTE** |
| T-9.3.2 | Implementar canales digitales: pedidos desde web/app/WhatsApp/marketplaces; gestión de domicilios | RF-22.1 | T-9.3.1, T-2.2.1 | Canal normalizado en contrato SALES; deduplicación de reintentos | Tests E2E canal externo → pedido | **PENDIENTE** |
| T-9.4.1 | Implementar conectores concretos habilitados (pasarelas, DIAN, WhatsApp, correo, SMS, mapas, delivery) | RF-22.1, ADR-0018 | T-7.1.2, T-9.2.1 | Proveedor evaluado antes de habilitar; fallback y reconciliación por proveedor | Tests con sandbox/proveedor | **PENDIENTE** |
| T-9.5.1 | Integrar hardware: POS, impresoras, lectores, cajones, KDS, terminales de pago | RF-22.4 | T-1.2.5, T-9.2.1 | Dispositivo no opera en otra sucursal sin autorización; impresión no altera estado fiscal | Tests en escenarios normales, desconexión y recuperación | **PENDIENTE** |

**Resumen Fase 9:** 6 tareas — todas **PENDIENTE**

---

## FASE 10 — Escala, resiliencia y portal cliente

| ID | Tarea | RF / ADR | Dependencias | Criterios de aceptación | Verificación | Estado |
|---|---|---|---|---|---|---|
| T-10.1.1 | Implementar portal de clientes: perfil, reservas, pedidos, seguimiento y fidelización | RF-25.1, RF-25.2, ADR-0018, ADR-0022 | T-1.3.1, T-6.3.1, T-9.3.1 | Cliente solo ve sus datos; revocación y derechos disponibles | Tests de seguridad BOLA/IDOR y sesiones | **PENDIENTE** |
| T-10.2.1 | Probar escala de sincronización offline: múltiples terminales, colas grandes, conflictos | RF-11, ADR-0003 | T-2.6.2 | Cola recuperable (≥ 500 operaciones, RNF-21 [APROBADO-PRD]); conflictos visibles; sin pérdida ni duplicación ante desconexión prolongada; medición de latencia, tamaño de cola y tasa de conflictos por dispositivo/sucursal | Tests de carga y E2E multi-dispositivo | **PENDIENTE** |
| T-10.3.1 | Desplegar y verificar PostgreSQL HA, Redis Cluster y NATS HA con failover probado | ADR-0001, ADR-0010, ADR-0016, ADR-0017, RNF-06, RNF-07 | T-0.6.1, T-0.9.1, T-0.9.2 | Failover, fencing, quorum y recuperación; failover PostgreSQL HA ≤ 15 minutos y RTO de desastre completo ≤ 4 horas (RNF-10 [APROBADO-PRD]) | Tests de failover, restore y PITR en entorno real | **PENDIENTE** |
| T-10.3.2 | Verificar backups, WAL, PITR y restauración en entorno desplegado real | RNF-08 | T-10.3.1 | Restauración completa y PITR demostrables con RPO ≤ 5 minutos; restauración de prueba ejecutada antes de producción y al menos una vez al mes en producción (RNF-09 [APROBADO-PRD]); runbooks probados | Tests operativos de backup/restore | **PENDIENTE** |
| T-10.4.1 | Ejecutar pruebas de carga y validar latencias y volumen aprobados | RF-08, RF-20.1, ADR-0015 | T-10.2.1, T-10.3.1 | p99 ≤ 500 ms en comandos POS (crear pedido, registrar cobro) y p99 ≤ 1 s en consultas de catálogo y dashboard de sucursal (RNF-13/RNF-14 [APROBADO-PRD]); carga de referencia de 50 sucursales activas con hasta 5 terminales POS concurrentes cada una (RNF-16 [APROBADO-PRD]) | Informe de pruebas de carga con evidencia ejecutada y métricas OpenTelemetry RED | **PENDIENTE** |

**Resumen Fase 10:** 5 tareas — todas **PENDIENTE**

---

## FASE FINAL — Privacidad, cumplimiento legal y lanzamiento

**Fuente:** `ROADMAP.md` §Fase final; ADR-0018.
**Puerta de lanzamiento:** producción no se habilita para ningún mercado si falta alguno de estos entregables.

| ID | Tarea | RF / ADR | Dependencias | Criterios de aceptación | Verificación | Estado |
|---|---|---|---|---|---|---|
| T-F.1 | Confirmar jurisdicciones, mercados, tipos de cliente y superficies habilitadas | ADR-0018 | Decisión de producto | Inventario completo por mercado | Aprobación de negocio | **PENDIENTE** |
| T-F.2 | Completar inventario de tratamientos, categorías de datos, finalidades, proveedores, subencargados y cookies/SDKs | ADR-0018 | T-F.1 | Inventario auditado por jurisdicción | Revisión jurídica | **PENDIENTE** |
| T-F.3 | Aprobar matriz de retención/eliminación por categoría, finalidad, jurisdicción y excepciones legales | ADR-0018 | T-F.2 | Incluye backups, legal hold y datos de menores | Aprobación jurídica | **PENDIENTE** |
| T-F.4 | Redactar, revisar y versionar: política de privacidad, retención, términos, DPA y política de cookies | ADR-0018 | T-F.3 | Revisión jurídica por jurisdicción; versión publicada | Aprobación jurídica + de negocio | **PENDIENTE** |
| T-F.5 | Implementar y probar banner y centro de preferencias para tecnologías no esenciales | ADR-0018 | T-F.4 | Aceptación, rechazo granular y revocación funcionando | Tests E2E de consentimiento | **PENDIENTE** |
| T-F.6 | Verificar flujos de derechos, consentimientos, eliminación individual, baja de tenant y legal hold | ADR-0014, ADR-0018 | T-6.3.1, T-F.4 | Todos los flujos probados contra implementación real | Tests funcionales y de seguridad | **PENDIENTE** |
| T-F.7 | Revisar contratos y controles de proveedores y subencargados | ADR-0018 | T-F.2 | DPA firmados; controles verificados | Aprobación jurídica | **PENDIENTE** |
| T-F.8 | Completar checklist Go/No-Go y conservar evidencias | ADR-0018 | T-F.1–T-F.7 | Sin ítems aplicables pendientes | Aprobación jurídica + de negocio | **PENDIENTE** |

**Resumen Fase Final:** 8 tareas — todas **PENDIENTE**

---

## Resumen global de tareas por fase

| Fase | Total tareas | VERIFICADO | IMPLEMENTADO | PENDIENTE |
|---|---|---|---|---|
| Fase 0 — Fundaciones | 47 | 25 | 22 | 0 |
| Fase 1 — Plataforma e identidad | 19 | 0 | 0 | 19 |
| Fase 2 — Catálogo y ventas básicas | 20 | 0 | 0 | 20 |
| Fase 3 — Mesas y cocina | 7 | 0 | 0 | 7 |
| Fase 4 — Inventario, recetas y producción | 8 | 0 | 0 | 8 |
| Fase 5 — Compras y proveedores | 7 | 0 | 0 | 7 |
| Fase 6 — Personal y clientes | 7 | 0 | 0 | 7 |
| Fase 7 — Contabilidad y finanzas | 6 | 0 | 0 | 6 |
| Fase 8 — Analytics e inteligencia | 7 | 0 | 0 | 7 |
| Fase 9 — Automatización e integraciones | 6 | 0 | 0 | 6 |
| Fase 10 — Escala y portal cliente | 5 | 0 | 0 | 5 |
| Fase Final — Privacidad y lanzamiento | 8 | 0 | 0 | 8 |
| **TOTAL** | **147** | **25** | **22** | **100** |

**Tareas con evidencia ejecutada (VERIFICADO):** 25 — todas en Fase 0 (subfases 0.1–0.5).
**Tareas con documentación existente pero sin cierre formal (IMPLEMENTADO):** 22 — subfases 0.6–0.10.
**Tareas pendientes de implementación:** 100 — Fases 1–10 y Fase Final completas.

---

## Trazabilidad RNF → tareas (valores [APROBADO-PRD] del PRD v1.2)

Todo RNF con valor aprobado tiene al menos una tarea que lo valida:

| RNF | Valor aprobado | Tareas |
|---|---|---|
| RNF-02 | Argon2id: `m_cost ≥ 65 536`, `t_cost ≥ 3`, `p_cost ≥ 1` | T-1.3.3 |
| RNF-03 | Certificados de servicio: validez ≤ 30 días, renovación automatizada | T-0.7.4 |
| RNF-06 | Rate limits: 60 req/min IP pública; 300 req/min por token; bloqueo tras 10 fallos/15 min | T-2.5.2 |
| RNF-07 | Archivos: ≤ 20 MB imágenes de producto; ≤ 10 MB documentos de proveedor | T-2.1.5, T-5.1.1 |
| RNF-09 | RPO ≤ 5 min; retención ≥ 30 días; restore de prueba mensual | T-0.6.5, T-10.3.2 |
| RNF-10 | Failover HA ≤ 15 min; RTO de desastre ≤ 4 h | T-10.3.1 |
| RNF-13 / RNF-14 | p99 ≤ 500 ms comandos POS; p99 ≤ 1 s consultas | T-10.4.1 |
| RNF-16 | Carga de referencia: 50 sucursales × hasta 5 terminales | T-10.4.1 |
| RNF-18 | Detección de anomalía crítica ≤ 5 min | T-0.8.3, T-8.3.1 |
| RNF-21 | Cola offline ≥ 500 operaciones sin degradación | T-2.6.1, T-10.2.1 |
| RNF-22 | Bloqueo offline tras 24 h sin sincronizar | T-2.6.3 |

## Trazabilidad de RF → tareas

Todos los requisitos funcionales del PRD tienen al menos una tarea asignada:

| RF | Tareas principales |
|---|---|
| RF-01 | T-1.1.1 a T-1.1.6 |
| RF-02 | T-1.2.1 a T-1.2.6 |
| RF-04 | T-1.3.1 a T-1.3.6 |
| RF-05 | T-1.4.1 a T-1.4.4 |
| RF-03 | T-1.5.1 a T-1.5.3 |
| RF-06 | T-2.1.1 a T-2.1.5 |
| RF-07 | T-3.2.1, T-3.2.2 |
| RF-08 | T-2.2.1 a T-2.2.5, T-2.5.1 |
| RF-09 | T-2.3.1 a T-2.3.3 |
| RF-10 | T-2.4.1 a T-2.4.3 |
| RF-11 | T-2.6.1 a T-2.6.4, T-10.2.1 |
| RF-12 | T-3.1.1, T-3.1.2 |
| RF-13 | T-3.3.1, T-3.3.2, T-3.4.1 |
| RF-14 | T-4.1.1 a T-4.1.4, T-4.2.2 |
| RF-15 | T-4.2.1 a T-4.4.1 |
| RF-16 | T-5.1.1 a T-5.4.1 |
| RF-17 | T-6.1.1 a T-6.2.2 |
| RF-18 | T-6.3.1 a T-6.4.3 |
| RF-19 | T-7.1.1 a T-7.4.1 |
| RF-20 | T-8.1.1 a T-8.4.1 |
| RF-21 | T-9.1.1 |
| RF-22 | T-9.2.1 a T-9.5.1 |
| RF-23 | T-8.6.1 |
| RF-24 | T-8.5.1 |
| RF-25 | T-10.1.1 |

*Fin del BACKLOG v1.1 — criterios alineados con el PRD v1.2 aprobado.*
