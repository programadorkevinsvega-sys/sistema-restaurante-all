# Cierre documental de subfase 0.6 — Fundamentos de datos, PostgreSQL y consistencia

**Estado:** cierre documental aprobado.\
**Alcance:** auditoría de los entregables de diseño de PostgreSQL HA, presupuesto
de conexiones, estrategia UUIDv7, Outbox/Inbox/Saga y backup/restore/PITR;
corrección de estados de implementación para reflejar la infraestructura de staging
real; no implementación de producto, SQL, crates ni migraciones canónicas.\
**Fecha de cierre documental:** 2026-12-22.\
**Regla de SQL:** no se modifican, crean, mueven ni ejecutan migraciones, schemas,
roles, tablas, políticas o consultas.

---

## 1. Resultado de la auditoría

La subfase 0.6 queda **cerrada documentalmente**. Los siete entregables existen,
son coherentes entre sí y con los ADR de autoridad, e incorporan la corrección
más importante de esta auditoría: los estados de implementación ahora reflejan
la infraestructura de staging **real** en lugar de la frase genérica "no existen
nodos desplegados, roles creados ni credenciales emitidas".

### Infraestructura de staging verificada

Los scripts `scripts/infrastructure/verify-restaurant-os-postgres.sh` y
`scripts/infrastructure/verify-restaurant-os-services.sh` comprueban, mediante
SSH, que en staging existen y están activos:

**PostgreSQL (VM `postgres`):**

- Base de datos `restaurant_os` y base `ensambria` aislada.
- Roles de proceso: `restaurant_migrator`, `restaurant_admin_platform`,
  `restaurant_admin_bff`, `restaurant_public_backend`, `restaurant_public_bff`.
- Certificados mTLS por rol en
  `/etc/ensambria/credentials/restaurant-os/postgresql/<rol>/` emitidos por la
  PKI interna (`step-ca`, VM `secretos`); renovación automática diaria desde la
  VM `redis`.
- Host publicado vía Tailscale (`100.124.217.53`); red privada entre VMs
  bloqueada por firewall.
- Secretos de las credenciales de cada proceso en AWS Secrets Manager
  (`restaurant-os/staging/postgres/*`, cuenta `939529920494`, región `us-east-1`);
  host, puerto y base en SSM SecureString.
- Rotación automática trimestral de los 5 roles ejecutada desde `servidor-dev`
  con el usuario IAM `restaurant-os-secret-rotator`.

**Redis (VM `redis`):**

- ACL de usuario `restaurant-os-cache` en `/etc/redis/users.acl`.
- Certificados mTLS en `/etc/ensambria/credentials/restaurant-os/redis/`.
- Secreto ACL en AWS Secrets Manager (`restaurant-os/staging/redis/acl`).
- Host y puerto en SSM SecureString.

**NATS (VM `redis`):**

- Autorización TLS con `CN=restaurant-os-nats` en
  `/etc/ensambria/nats/authorization.conf`.
- Certificados mTLS en `/etc/ensambria/credentials/restaurant-os/nats/`.
- Secreto de autorización en AWS Secrets Manager
  (`restaurant-os/staging/nats/authorization`).
- Certificado de renovación del timer `restaurant-os-cert-renew.timer` activo.

### Correcciones aplicadas en esta auditoría

1. `postgresql-ha-design.md` §7: estado actualizado para reflejar los roles de
   proceso de staging, certificados mTLS, Tailscale y rotación automática;
   referencia a `verify-restaurant-os-postgres.sh` como evidencia.
2. `connection-budget.md` §7: estado actualizado para confirmar que el
   dimensionamiento de pools usa la infraestructura PostgreSQL de staging
   ya disponible; pendiente: pools SQLx configurados en los binarios.
3. `outbox-inbox-saga-design.md` §9: estado actualizado para reflejar Redis y
   NATS de staging como infraestructura disponible; referencia a
   `verify-restaurant-os-services.sh` como evidencia; pendiente: tablas
   Outbox/Inbox en la base `restaurant_os` (arrancan en Fase 1).
4. `backup-restore-plan.md` §3.2 y §9: retención incorpora el valor aprobado
   en PRD v1.2 RNF-09 (RPO ≤ 5 min, retención ≥ 30 días); estado actualizado
   para mencionar la VM `postgres` disponible para pruebas de backup;
   producción sin herramientas configuradas.

### Lo que sigue pendiente (no es parte de este cierre)

- Pools SQLx configurados en los cuatro binarios.
- Tablas Outbox/Inbox en la base `restaurant_os` (arrancan en Fase 1 — subfase 1.1).
- RLS activo sobre tablas de módulo con `SET LOCAL app.tenant_id` en transacciones.
- Migraciones canónicas bajo `backend/<backend>/modules/<modulo>/migrations/`
  aplicadas en la base `restaurant_os` (el SQL histórico en `migrations/` no está
  trasladado ni ejecutado en esta base).
- Herramientas de backup (pgBackRest o equivalente) configuradas y probadas.
- `max_connections` del servidor PostgreSQL ajustado; presupuesto numérico fijado.
- Producción: sin infraestructura de ningún tipo desplegada todavía.

---

## 2. Entregables y evidencia

| Entregable | Artefacto | Evidencia de completitud |
|---|---|---|
| Topología HA, roles, RLS y routing | [postgresql-ha-design.md](./postgresql-ha-design.md) | 20 módulos con schema y roles; routing por semántica de negocio; staging: roles creados y verificados |
| Presupuesto de conexiones | [connection-budget.md](./connection-budget.md) | Capas del presupuesto; módulos con pool de lectura elegible; staging disponible |
| Estrategia UUIDv7 y transición | [uuid-strategy.md](./uuid-strategy.md) | Reglas de generación por caso; usos prohibidos; plan de transición |
| Diseño Outbox/Inbox/Saga | [outbox-inbox-saga-design.md](./outbox-inbox-saga-design.md) | Esquemas de tablas; dispatcher; estados de Saga; staging: Redis y NATS verificados |
| Plan backup/restore/PITR | [backup-restore-plan.md](./backup-restore-plan.md) | Tipos de backup; RPO ≤ 5 min (RNF-09); runbooks; verificación periódica |
| Especificación técnica HA | [postgresql-ha-and-read-replicas.md](./postgresql-ha-and-read-replicas.md) | Topología, seguridad, WAL, migraciones y observabilidad |
| Estrategia técnica UUIDv7 | [identifier-strategy.md](./identifier-strategy.md) | RFC 9562; orden temporal; migración futura; validaciones previas |

---

## 3. Criterios verificables

| Criterio | Resultado | Evidencia |
|---|---|---|
| Los 7 entregables existen y son coherentes con sus ADR de autoridad | Cumplido | Validador `check_phase_0_6_data.py` OK |
| Los estados de implementación reflejan la infraestructura real de staging | Cumplido | Scripts de verificación referenciados; secciones §7/§9 actualizadas |
| RPO ≤ 5 min (PRD v1.2 RNF-09) presente en backup-restore-plan.md | Cumplido | §3.2 con valor y condición de confirmación por pruebas |
| Ningún entregable reclama que producción tiene infraestructura desplegada | Cumplido | Producción marcada como pendiente en cada §Estado de implementación |
| Ningún entregable autoriza ejecutar SQL o migraciones | Cumplido | Frases de no-autorización en todos los diseños |
| ADR-0001, ADR-0003, ADR-0010, ADR-0012, ADR-0013, ADR-0014 citados correctamente | Cumplido | Validador verifica citas por entregable |

---

## 4. Validación ejecutada

```text
python3 scripts/docs/check_phase_0_6_data.py
→ Phase 0.6 data validation: OK (7 deliverables; RPO baseline RNF-09 present;
  staging evidence referenced; no false production claims; closure record complete)

npx markdownlint-cli2 --config .markdownlint-cli2.jsonc <archivos cambiados>
→ 0 errores

python3 scripts/docs/check_markdown_links.py --base-ref origin/main --head-ref HEAD
→ links OK; sin espacios finales

python3 scripts/docs/check_phase_0_1_ownership.py  → OK
python3 scripts/docs/check_phase_0_3_security.py   → OK
python3 scripts/docs/check_phase_0_4_security.py   → OK
python3 scripts/docs/check_phase_0_5_validation.py → OK

git diff --check → sin errores
```

---

## 5. Límites y riesgos residuales

1. **Cierre documental.** No acredita pools SQLx configurados, tablas de módulo,
   RLS activo en la base `restaurant_os`, migraciones canónicas aplicadas ni
   infraestructura de producción.
2. **Infraestructura de staging.** La VM `postgres` tiene la base `restaurant_os`
   y los 5 roles de proceso creados, pero sin los schemas de módulo, RLS por
   módulo ni historial SQLx. Esta base es el destino cuando la Fase 1 aplique
   las migraciones canónicas.
3. **RPO ≤ 5 min aprobado en PRD.** Es la línea base; requiere confirmación con
   pruebas de backup y PITR antes de producción (subfase 10.3).
4. **Presupuesto de conexiones.** Los valores numéricos (pool sizes,
   `max_connections`) se dimensionan con carga medida; el diseño establece la
   estructura pero no fija números.
5. **Redis y NATS en la misma VM de staging.** El diseño de producción los
   separa en VMs o nodos independientes; la colocación actual en staging es
   operativa pero no es la topología objetivo.

---

## 6. Trazabilidad

- [Plan maestro de ejecución](../planning/master-execution-plan.md), subfase 0.6.
- [Índice de arquitectura](./README.md).
- ADR-0001, ADR-0003, ADR-0010, ADR-0012, ADR-0013, ADR-0014.
- [Cierre documental de 0.1](./phase-0.1-closure-record.md).
- [Cierre documental de 0.2](../engineering/phase-0.2-closure-record.md).
- [Cierre documental de 0.3](../security/phase-0.3-closure-record.md).
- [Cierre documental de 0.4](../security/phase-0.4-closure-record.md).
- [Cierre documental de 0.5](../engineering/phase-0.5-closure-record.md).
- [Validador de 0.6](../../scripts/docs/check_phase_0_6_data.py).
- Scripts de verificación de infraestructura de staging:
  - `scripts/infrastructure/verify-restaurant-os-postgres.sh`
  - `scripts/infrastructure/verify-restaurant-os-services.sh`

---

## 7. Prohibiciones de este cierre

- No crear ni modificar código de producto, crates, contratos Protobuf,
  endpoints, SQL, migraciones, roles, schemas, tablas o infraestructura.
- No trasladar ni aplicar SQL histórico de `migrations/`.
- No marcar controles como implementados o verificados sin evidencia.
- No inferir que los servicios de staging son la topología objetivo de producción.
