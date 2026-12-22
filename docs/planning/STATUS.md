# STATUS — Estado real del repositorio y gobernanza

**Estado:** documento de referencia operativa
**Versión:** 1.0
**Fecha:** 2026-12-22
**Propósito:** contiene el estado de avance del repositorio, el estado del CI
y las reglas de gobernanza de PR. Estos datos cambian con cada sprint y no
pertenecen al PRD.

---

## 1. Estado real del código

| Componente | Estado |
|---|---|
| Cargo workspace | Un único workspace en la raíz con un único `Cargo.lock` |
| Binarios (admin-platform-backend, admin-bff, public-backend, public-bff) | Scaffolds de 3 líneas — `println!` + return; compilan en release |
| Código Rust en `backend/` y `crates/` | 0 archivos `.rs` — ningún módulo de negocio tiene código |
| Migraciones SQL (`migrations/`) | 21 archivos, 26.352 líneas en total; aplicados en PostgreSQL 15 limpio en CI (PR #54); no trasladados a rutas canónicas; no ejecutados en entorno desplegado |
| Rutas canónicas de módulos (`backend/<backend>/modules/<modulo>/`) | Directorios vacíos con README |
| Infraestructura de producción | No desplegada |
| PKI interna | Existe en staging con step-ca; producción no tiene CAs ni certificados |

---

## 2. Estado de subfases del Plan Maestro

| Subfase | Estado | Evidencia |
|---|---|---|
| 0.1 — Arquitectura y ownership | ✅ Cierre documental verificado | PR #59; script OK: 20 módulos, 20 contratos, 8 eventos |
| 0.2 — Gobernanza y desarrollo seguro | ✅ Cierre documental verificado | PR #60; Ruleset `protect-main` ID `28057956`; supply-chain.yml run 50855207319 |
| 0.3 — Modelo de amenazas | ✅ Cierre documental verificado | PR #66; script OK: 52 amenazas, 59 controles, 16 riesgos residuales |
| 0.4 — Identidad y autorización (diseño) | ✅ Cierre documental verificado | PR #53 + #54 + #67; RLS en 477 tablas en PG 15 limpio |
| 0.5 — Validación de entradas | ✅ Cierre documental verificado | PR #37 + #71; script OK: 60 casos negativos |
| 0.6 — Datos, PostgreSQL y consistencia | ⚠️ Documentos existen; sin cierre formal | Docs: `postgresql-ha-and-read-replicas.md`, `connection-budget.md`, `outbox-inbox-saga-design.md`, etc. |
| 0.7 — Infraestructura, red y secretos | ⚠️ Documentos existen; sin cierre formal | Docs: `network-model.md`, `container-baseline.md`, `tls-crypto-policy.md`, etc. |
| 0.8 — Observabilidad y respuesta a incidentes | ⚠️ Documentos existen; sin cierre formal | Docs: `observability-strategy.md`, `alert-matrix.md`, `incident-response-plan.md`, etc. |
| 0.9 — Mensajería, caché y almacenamiento | ⚠️ Documentos existen; sin cierre formal | Docs: `nats-core-jetstream-cluster.md`, `redis-design.md`, `object-storage-design.md` |
| 0.10 — Offline-first POS | ⚠️ Documentos existen; sin cierre formal | Docs: `offline-first-spec.md`, `offline-operations-matrix.md`, `offline-sync-state-machine.md`, etc. |
| Fases 1–10 y Fase Final | ❌ Sin implementación | — |

**Nota:** los cierres de 0.1–0.5 son documentales; no implican implementación de producto ni infraestructura desplegada.

---

## 3. CI activo

| Check | Configuración | Estado |
|---|---|---|
| `Markdown and secret validation` | Obligatorio en Ruleset `protect-main` | Activo |
| `Format, check and test Cargo workspace` | Obligatorio en Ruleset `protect-main` | Activo |
| Supply-chain (SCA + SBOM + atestaciones) | `supply-chain.yml`; no obligatorio en Ruleset aún | Activo en main |
| Validadores de subfases (0.1, 0.3, 0.4, 0.5) | Dentro del check de Markdown/secretos | Activos |

**Riesgos residuales abiertos relevantes:**

- `RR-007`: revisión independiente no posible con un único mantenedor; `require_code_owner_review: false` por diseño.
- `RR-013`: checks de supply-chain pendientes de incorporar al Ruleset; publicación inmutable y environment protegido pendientes.

---

## 4. Reglas de gobernanza de PR

Definidas en `docs/engineering/repository-governance-and-secure-contribution.md`.
Resumen:

1. Crear la rama desde GitHub primero (`git checkout -b <rama> origin/main && git push -u origin <rama>`).
2. Implementar en local sobre esa rama.
3. Documentación y código van en el mismo commit/PR; nunca cerrar una subfase y actualizar documentación después.
4. Push y abrir PR hacia `main`.
5. Esperar CI verde antes de fusionar.
6. Fusionar a `main`.
7. Sincronizar local (`git checkout main && git pull origin main`).
8. No iniciar la siguiente subfase hasta sincronizar.

---

## 5. Riesgos residuales abiertos (resumen)

La lista completa está en `docs/security/residual-risk-register.md`.

| ID | Descripción abreviada | Fase de cierre |
|---|---|---|
| RR-001 | Autenticación funcional pendiente de implementación | 1.3 |
| RR-002 | RBAC/ABAC y aislamiento pendientes | 1.4 |
| RR-003 | Validadores, DTO y middleware de validación pendientes | Desde 1.1 |
| RR-004 | Secretos operativos pendientes de gestor externo | 0.7 |
| RR-007 | Revisión independiente sin segundo colaborador | Al incorporar segundo colaborador |
| RR-013 | Supply-chain: Ruleset, publicación inmutable, despliegue aislado | Antes de producción |

---

*Este documento se actualiza al cerrar cada subfase o al cambiar el estado de CI.*
