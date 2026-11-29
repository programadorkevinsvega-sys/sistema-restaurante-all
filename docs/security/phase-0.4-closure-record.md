# Cierre documental de subfase 0.4 — identidad, autorización y aislamiento

**Estado:** propuesta de cierre documental para revisión.  
**Alcance:** consolidación/auditoría de diseño; no implementación técnica.  
**Regla de SQL:** no modificar archivos `.sql` de `migrations`, no crear migraciones ni alterar schemas, tablas, columnas, índices, triggers, constraints, roles o políticas existentes.

## 1. Resultado de la auditoría

Los documentos normativos existentes cubren:

- Identidad de usuarios tenant, operadores PLATFORM y workloads, con autoridades separadas.
- Contexto autenticado confiable, firmado, issuer/audience, expiración, kid, jti y mTLS.
- Propagación sin ampliación de claims y decisión final de autorización en módulo propietario.
- RBAC+ABAC, ámbitos tenant/grupo/empresa/marca/sucursal/recurso/operación y denegar por defecto.
- Separación de BFF y backend, y de PLATFORM vs IDENTITY.
- Aislamiento por schema/módulo, pools y patrón RLS por transacción.
- Sesiones, refresh token, rotación, revocación, step-up y evidencia independiente.
- Acceso excepcional de soporte con alcance, aprobaciones, vigencia, revocación y auditoría.
- Casos negativos de autorización, contexto, sesiones, step-up y soporte.

## 2. Documentos auditados

- `docs/security/identity-and-authorization-model.md`
- `docs/security/authenticated-context-contract.md`
- `docs/security/rbac-abac-matrix.md`
- `docs/security/isolation-design.md`
- `docs/security/authorization-negative-cases.md`
- `docs/security/privileged-access-and-exceptional-support.md`
- `docs/security/session-revocation-and-step-up-authentication.md`

Los PR #50, #51 y #52 ya fusionados forman parte de este baseline; no se rehacen.

## 3. Hallazgos y dependencias que no bloquean el cierre documental, pero sí la implementación

1. Cuantificar y probar el SLA end-to-end de revocación de sesión, familia, rol/membresía y concesión de soporte.
2. Aprobar límites de inactividad y expiración absoluta para PLATFORM y límites globales de IDENTITY.
3. Clasificar operaciones y definir catálogo exacto de MFA, reautenticación, doble aprobación y soporte excepcional.
4. Aprobar frescura y duración máxima de evidencia step-up por riesgo.
5. Definir contrato técnico de refresh atómico/reutilización en PLATFORM, compatible con las estructuras SQL existentes.
6. Definir Protobuf tipado y anti-replay de la evidencia step-up.
7. Definir contrato de consulta/versionado de sesión, autorización, cachés y comportamiento degradado.
8. Definir estado/cookies web BFF y protección CSRF compatible con ADR-0022.
9. Resolver política de revocación de sesiones ante contraseña, recuperación, MFA, roles, membresía y desactivación.
10. Definir el mecanismo y SLA de concesión/revocación de soporte, aprobación, escalamiento, notificación y cualquier eventual break-glass (que no queda autorizado por este cierre).
11. Auditar y corregir, en proceso posterior y expresamente autorizado, las referencias cross-schema detectadas en SQL histórico IDENTITY incompatibles con ADR-0001. **No tocar SQL ahora.**
12. Verificar en una instancia real la cobertura de RLS, roles runtime/migrator, pools y aislamiento; la documentación/DDL en Git no acredita aplicación ni enforcement.

Cada decisión pendiente debe tener propietario, análisis de riesgo, valor/contrato verificable, pruebas y runbook cuando corresponda.

## 4. Casos negativos

Los casos existentes en `authorization-negative-cases.md`, `privileged-access-and-exceptional-support.md` y `session-revocation-and-step-up-authentication.md` son criterios de diseño. No se afirma que estén automatizados ni ejecutados. Deben mapearse a pruebas unitarias, integración, contrato, seguridad y E2E en las fases de implementación correspondientes.

## 5. Criterio de cierre

Se propone aceptar 0.4 como **cerrada documentalmente**: modelo y especificaciones coherentes, matriz de autorización, contrato de contexto, diseño de aislamiento y casos negativos definidos. Este cierre no acredita implementación, despliegue, RLS activa, autenticación funcional, emisión/verificación de aserciones, sesiones/revocación efectivas, acceso de soporte operativo ni pruebas técnicas.

## 6. Prohibiciones y límites

- No editar ni crear SQL/migraciones.
- No trasladar ni aplicar SQL.
- No inventar tablas o columnas ni crear modelo paralelo.
- No marcar controles como implementados o probados.
- No habilitar acceso excepcional, break-glass ni permisos de producción por el mero cierre documental.
