# Cierre documental de subfase 0.4 — identidad, autorización y aislamiento

**Estado:** auditoría documental completada; integración inicial en `main` mediante [PR #53](https://github.com/programadorkevinsvega-sys/sistema-restaurante-all/pull/53); integración de esta auditoría mediante [PR #67](https://github.com/programadorkevinsvega-sys/sistema-restaurante-all/pull/67).
**Alcance:** consolidación y auditoría de diseño; no implementación técnica.
**Fecha de auditoría:** 2026-12-18.
**Regla de SQL:** no modificar archivos `.sql` de `migrations`, no crear migraciones ni alterar schemas, tablas, columnas, índices, triggers, constraints, roles o políticas existentes.

## 1. Resultado de la auditoría

La subfase 0.4 queda **cerrada documentalmente**. Los documentos normativos cubren:

- Identidad de usuarios tenant, operadores PLATFORM y workloads, con autoridades separadas.
- Contexto autenticado confiable, firmado, issuer/audience, expiración, `kid`, `jti` y mTLS.
- Propagación sin ampliación de claims y decisión final de autorización en el módulo propietario.
- RBAC + ABAC, ámbitos tenant/grupo/empresa/marca/sucursal/recurso/operación y denegar por defecto.
- Separación de BFF y backend, y de PLATFORM frente a IDENTITY.
- Aislamiento por schema/módulo, pools y patrón RLS por transacción.
- Contraseñas, MFA, recuperación y protección contra ataques online conforme a ADR-0011.
- Sesiones, refresh token, rotación, revocación, step-up y evidencia independiente.
- Acceso excepcional de soporte con alcance, aprobaciones, vigencia, revocación y auditoría.
- Casos negativos de autorización, contexto, sesiones, step-up y soporte.

La auditoría corrigió los siguientes huecos de coherencia y trazabilidad:

1. Se normalizó el estado de `privileged-access-and-exceptional-support.md` y `session-revocation-and-step-up-authentication.md` a diseño aprobado de subfase 0.4, coherente con el cierre registrado en PR #53; sus decisiones operativas pendientes siguen bloqueando la implementación.
2. Se incorporó `password-and-authentication.md` al conjunto auditado y al índice de arquitectura.
3. Se registró la evidencia de [PR #54](https://github.com/programadorkevinsvega-sys/sistema-restaurante-all/pull/54): aplicación de los 21 SQL históricos en PostgreSQL 15 limpio, RLS habilitado/forzado y política `tenant_isolation` en 477 tablas tenant-scoped de 19 schemas de negocio, más pruebas negativas de IDENTITY, ORGANIZATION y CATALOG y de resolución de contexto tenant.
4. Se retiró de las dependencias abiertas la afirmación de que la cobertura RLS no estaba verificada; permanece pendiente la verificación en entorno desplegado, la provisión de roles runtime/migrator, el traslado canónico del SQL y la cobertura funcional de cada tabla.
5. Se actualizó `RR-001` y `RR-002` para distinguir el cierre documental de 0.4 de la implementación pendiente en 1.3, 1.4 y 0.6.
6. Se añadió evidencia de PR #54 a la fila D-01 de la matriz de controles y se actualizó el estado del control a `En implementación`, sin declararlo verificado.
7. Se añadieron el registro de cierre, los documentos de sesiones y soporte excepcional al índice de arquitectura, y se enlazó el cierre en el plan maestro.
8. Se añadió el validador `scripts/docs/check_phase_0_4_security.py` al workflow documental.

No se implementaron controles ni se declaró `Verificado` ningún control de 0.4.

## 2. Documentos auditados y evidencia

| Documento | Artefacto | Evidencia |
|---|---|---|
| Modelo de identidad y autorización | [identity-and-authorization-model.md](./identity-and-authorization-model.md) | Tipos de identidad, autoridades, RBAC/ABAC, sesiones, revocación y propagación; versión 1.1 |
| Contrato de contexto autenticado | [authenticated-context-contract.md](./authenticated-context-contract.md) | Campos, firma, claves, propagación, validación, rotación de sesión y evidencia step-up; versión 2.0 |
| Matriz rol/atributo/acción/ámbito | [rbac-abac-matrix.md](./rbac-abac-matrix.md) | Roles de plataforma, tenant y servicio; atributos ABAC y acciones por dominio; versión 1.0 |
| Diseño de aislamiento | [isolation-design.md](./isolation-design.md) | Schemas, roles, RLS por transacción, pools, procesos, mensajería y verificación; versión 1.1 |
| Casos negativos de autorización | [authorization-negative-cases.md](./authorization-negative-cases.md) | Casos BOLA/IDOR, escalada, sesión, mass assignment, workers, contexto y soporte; versión 1.2 (mass assignment alineado con la política 0.5 el 2026-12-21) |
| Acceso privilegiado y soporte excepcional | [privileged-access-and-exceptional-support.md](./privileged-access-and-exceptional-support.md) | Ciclo de vida de concesiones, aprobación, validación, revocación, auditoría y casos negativos; versión 1.0 |
| Sesiones, revocación y step-up | [session-revocation-and-step-up-authentication.md](./session-revocation-and-step-up-authentication.md) | Ciclo de vida, rotación, reutilización, revocación, step-up y casos negativos; versión 1.0 |
| Seguridad de contraseñas y autenticación | [password-and-authentication.md](./password-and-authentication.md) | Argon2id, política, throttling, MFA, recuperación y matriz de pruebas futuras; especificación vigente |
| Cierre documental de 0.4 | Este registro | Resultado, evidencia, límites, decisiones pendientes y trazabilidad |

Los PR #50, #51 y #52 ya fusionados forman parte de este baseline y no se rehacen. El [PR #53](https://github.com/programadorkevinsvega-sys/sistema-restaurante-all/pull/53) registró el cierre documental inicial y el [PR #54](https://github.com/programadorkevinsvega-sys/sistema-restaurante-all/pull/54) añadió la verificación de RLS en PostgreSQL limpio.

## 3. Criterios verificables

| Criterio | Resultado | Evidencia |
|---|---|---|
| Modelo de identidad y autoridades separadas | Cumplido documentalmente | IDENTITY para usuarios tenant; PLATFORM para operadores; workloads con identidad propia |
| Contexto autenticado firmado y propagado sin ampliación | Cumplido documentalmente | Contrato v2.0 con issuer, audience, vigencia, `kid`, `jti`, mTLS y validación en receptor |
| RBAC + ABAC y decisión final en módulo propietario | Cumplido documentalmente | Matriz y modelo; IDs del cliente nunca son autoridad; denegar por defecto |
| Aislamiento multi-tenant y RLS | Cumplido en PostgreSQL limpio; pendiente en entorno desplegado | PR #54: 21 SQL aplicados, 477 tablas en 19 schemas con RLS forzado y política; pruebas IDENTITY/ORGANIZATION/CATALOG y contexto tenant |
| Sesiones, revocación y step-up definidos | Cumplido documentalmente | Rotación de sesión, refresh atómico, reutilización, evidencia independiente y casos negativos |
| Soporte excepcional temporal, aprobado y auditable | Cumplido documentalmente | Concesión por tenant/módulo/recurso/acción/ventana; sin autoaprobación ni break-glass implícito |
| Casos negativos definidos antes de construir operaciones | Cumplido documentalmente | `authorization-negative-cases.md`, `session-revocation-and-step-up-authentication.md` y `privileged-access-and-exceptional-support.md` |
| No se declara implementación ni verificación sin evidencia | Cumplido | Controles de 0.4 sin estado `Verificado`; límites de RLS y pruebas funcionales explícitos |
| Trazabilidad documental y validación automatizada | Cumplido | Enlaces en plan, índice y changelog; validador de 0.4 y CI documental |

## 4. Evidencia técnica existente y límites

El [PR #54](https://github.com/programadorkevinsvega-sys/sistema-restaurante-all/pull/54) ejecutó el workflow `Phase 0.4 Database Security` en PostgreSQL 15 y acreditó:

- aplicación de los 21 archivos SQL históricos de módulos en una base limpia;
- RLS habilitado, forzado y con política `tenant_isolation` en 477 tablas con `tenant_id` de los 19 schemas de negocio;
- pruebas negativas de lectura e inserción cruzada entre tenants en IDENTITY;
- pruebas CRUD y negativas de RLS en ORGANIZATION y CATALOG;
- resolución fail-closed del contexto tenant en los helpers de los módulos de negocio, incluido rechazo de contexto ausente o malformado.

Esta evidencia **no acredita** que el SQL esté trasladado a las rutas canónicas, que los roles runtime/migrator estén provisionados en un entorno real, que el middleware RBAC/ABAC o la emisión/verificación de aserciones existan, ni que todas las tablas tengan pruebas funcionales de CRUD y autorización. PLATFORM queda excluido de la política genérica de RLS por tenant y su autorización de operador requiere el diseño específico de PLATFORM.

Los casos negativos de autorización, sesiones, step-up y soporte excepcional siguen siendo criterios de diseño; no se declara que estén automatizados o ejecutados en su totalidad.

## 5. Decisiones y dependencias que bloquean la implementación

1. Cuantificar y probar el SLA end-to-end de revocación de sesión, familia, rol/membresía y concesión de soporte.
2. Aprobar límites de inactividad y expiración absoluta para PLATFORM y límites globales de IDENTITY.
3. Clasificar operaciones y definir el catálogo exacto de MFA, reautenticación, doble aprobación y soporte excepcional.
4. Aprobar frescura y duración máxima de evidencia step-up por riesgo.
5. Definir el contrato técnico de refresh atómico/reutilización en PLATFORM, compatible con las estructuras SQL existentes.
6. Definir el Protobuf tipado y anti-replay de la evidencia step-up.
7. Definir el contrato de consulta/versionado de sesión, autorización, cachés y comportamiento degradado.
8. Definir estado/cookies web del BFF y protección CSRF compatible con ADR-0022.
9. Resolver la política de revocación de sesiones ante contraseña, recuperación, MFA, roles, membresía y desactivación.
10. Definir el mecanismo y SLA de concesión/revocación de soporte, aprobación, escalamiento, notificación y cualquier eventual break-glass, que no queda autorizado por este cierre.
11. Completar en un proceso posterior y expresamente autorizado el traslado canónico del SQL histórico, la corrección de referencias cross-schema incompatibles con ADR-0001, la provisión de roles runtime/migrator y la verificación de RLS en el entorno desplegado. **No tocar SQL ahora.**

Cada decisión pendiente debe tener propietario, análisis de riesgo, valor/contrato verificable, pruebas y runbook cuando corresponda.

## 6. Límites y riesgos residuales

1. El cierre es documental. No acredita autenticación funcional, middleware RBAC/ABAC, emisión/verificación de aserciones firmadas, KMS/mTLS, sesiones operativas, revocación efectiva, acceso de soporte operativo ni despliegue productivo.
2. La evidencia de RLS de PR #54 corresponde a una base PostgreSQL 15 limpia en CI; no sustituye la verificación en el entorno desplegado ni la provisión de credenciales y roles reales.
3. `RR-001` y `RR-002` permanecen abiertos con implementación pendiente en 1.3, 1.4 y 0.6; el cierre de 0.4 no los cierra.
4. Los casos negativos de autorización, sesiones, step-up y soporte excepcional deben mapearse a pruebas unitarias, integración, contrato, seguridad y E2E en las fases de implementación correspondientes.
5. Las decisiones del apartado 5 bloquean habilitar los controles hasta que se aprueben valores, contratos y runbooks verificables.

## 7. Trazabilidad

- [Plan maestro de ejecución](../planning/master-execution-plan.md), subfase 0.4.
- [Índice de arquitectura](../architecture/README.md).
- [Modelo de identidad y autorización](./identity-and-authorization-model.md).
- [Contrato de contexto autenticado](./authenticated-context-contract.md).
- [Matriz rol/atributo/acción/ámbito](./rbac-abac-matrix.md).
- [Diseño de aislamiento](./isolation-design.md).
- [Casos negativos de autorización](./authorization-negative-cases.md).
- [Acceso privilegiado y soporte excepcional](./privileged-access-and-exceptional-support.md).
- [Sesiones, revocación y step-up](./session-revocation-and-step-up-authentication.md).
- [Seguridad de contraseñas y autenticación](./password-and-authentication.md).
- [Riesgos residuales](./residual-risk-register.md).
- [Matriz amenaza/control](./threat-control-matrix.md).
- [ADR-0020](../adr/0020-integral-security-and-defense-in-depth.md) a [ADR-0023](../adr/0023-infrastructure-network-secrets-and-cryptography-security.md); [ADR-0008](../adr/0008-module-ownership-across-four-processes.md), [ADR-0010](../adr/0010-postgresql-connection-pooling-and-resource-management.md), [ADR-0011](../adr/0011-password-hashing-and-authentication-security.md) y [ADR-0012](../adr/0012-uuid-v7-global-identifiers-and-postgresql.md).
- [Validador de 0.4](../../scripts/docs/check_phase_0_4_security.py) y [workflow documental](../../.github/workflows/documentation-security.yml).
- PR de cierre inicial: [#53](https://github.com/programadorkevinsvega-sys/sistema-restaurante-all/pull/53).
- PR de verificación RLS: [#54](https://github.com/programadorkevinsvega-sys/sistema-restaurante-all/pull/54).
- PR de auditoría de cierre: [#67](https://github.com/programadorkevinsvega-sys/sistema-restaurante-all/pull/67).

## 8. Prohibiciones y límites de este cierre

- No editar ni crear SQL/migraciones.
- No trasladar ni aplicar SQL.
- No inventar tablas o columnas ni crear modelo paralelo.
- No marcar controles como implementados o probados sin evidencia.
- No habilitar acceso excepcional, break-glass ni permisos de producción por el mero cierre documental.
