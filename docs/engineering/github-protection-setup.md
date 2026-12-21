# Protección efectiva de `main` y configuración de GitHub

**Estado observado:** 2026-12-17 — Ruleset `protect-main` (ID `28057956`) activo sobre `main`, sin bypass actors. Requiere Pull Request, 0 aprobaciones y revisión de Code Owners desactivada según el modelo solo-maintainer; exige `Markdown and secret validation` y `Format, check and test Cargo workspace` con política estricta de actualización; requiere resolución de conversaciones, descarta aprobaciones obsoletas y bloquea borrado y force-push.\
**Objetivo:** aplicar la política de [gobernanza y contribución segura](./repository-governance-and-secure-contribution.md) mediante controles reales de GitHub.

La matriz completa de actores, permisos, workflows, secretos y limitaciones está en [Matriz de permisos de repositorio y CI](./repository-permissions-matrix.md). El cierre documental de la subfase está en [Registro de cierre de la subfase 0.2](./phase-0.2-closure-record.md).

## 1. Estado comprobado

| Control | Estado observado | Evidencia |
|---|---|---|
| Rulesets de ramas | ✅ Configurado | Ruleset `protect-main` (ID `28057956`), enforcement `active`, target `branch`; único ruleset del repositorio |
| Protección clásica de `main` | No configurada; cobertura mediante Ruleset | `GET /branches/main/protection` devuelve 404; `GET /branches` confirma `main` con `protected: true` por el Ruleset |
| Pull Request obligatorio | ✅ Activo | Regla `pull_request` en el Ruleset; PR #59 fusionado mediante PR con checks verdes |
| Revisión de Code Owners | ✅ Alineada con modelo solo-maintainer | API del Ruleset: `require_code_owner_review: false`, `required_approving_review_count: 0`, `required_reviewers: []` |
| Checks obligatorios | ✅ Activo | `Markdown and secret validation` y `Format, check and test Cargo workspace`, ambos observados en ejecuciones `success` de PR #59; `strict_required_status_checks_policy: true` |
| CODEOWNERS | ✅ Presente y ampliado | `/CODEOWNERS` cubre `.github/`, código, migraciones, infraestructura, scripts, documentación y archivos normativos raíz |
| Workflows de validación | ✅ Presentes | `.github/workflows/documentation-security.yml`, `rust-workspace.yml`, `phase-0-4-database-security.yml` y `supply-chain.yml`; los tres primeros y los jobs `sca`/`build-sbom` usan `contents: read`; el job `attest` de `supply-chain.yml` solo se ejecuta en `main` con `id-token: write` y `attestations: write` |
| Force push bloqueado | ✅ Activo | Regla `non_fast_forward` en el Ruleset |
| Restricción de borrado | ✅ Activo | Regla `deletion` en el Ruleset |
| Permisos de Actions | ✅ Restringidos | `allowed_actions: selected`; solo GitHub-owned; `sha_pinning_required: true`; token por defecto `read` |
| Secretos y dependencias | ✅ Parcialmente reforzados | Secret scanning y push protection activos; vulnerability alerts y Dependabot security updates habilitados; Dependabot version updates configurado; patrones no proveedor y validity checks deshabilitados |
| Environments / despliegue | No configurados | `environments: 0`, sin workflow de despliegue, sin secretos de Actions/Dependabot, sin deploy keys |

Evidencia de ejecución: en [PR #59](https://github.com/programadorkevinsvega-sys/sistema-restaurante-all/pull/59) y [PR #60](https://github.com/programadorkevinsvega-sys/sistema-restaurante-all/pull/60) pasaron `Markdown and secret validation` y `Format, check and test Cargo workspace`. [#45](https://github.com/programadorkevinsvega-sys/sistema-restaurante-all/pull/45), [#46](https://github.com/programadorkevinsvega-sys/sistema-restaurante-all/pull/46) y [#33](https://github.com/programadorkevinsvega-sys/sistema-restaurante-all/pull/33) conservan evidencia histórica de validación. Las pruebas controladas de la subfase 0.2 se registran en el [cierre de 0.2](./phase-0.2-closure-record.md).

**Configuración verificada del Ruleset:** `enforcement: active`, `conditions.ref_name.include: ["refs/heads/main", "~DEFAULT_BRANCH"]`, `bypass_actors: []`; `pull_request` con `required_approving_review_count: 0`, `require_code_owner_review: false`, `require_last_push_approval: false`, `required_review_thread_resolution: true`, `dismiss_stale_reviews_on_push: true`, `require_extra_approval_for_unattributed_changes: true`, `allowed_merge_methods: ["merge", "squash", "rebase"]`; `required_status_checks` con `Markdown and secret validation` y `Format, check and test Cargo workspace`, `integration_id: 15368`, `strict_required_status_checks_policy: true`; reglas `deletion` y `non_fast_forward`.

## 2. Configuración requerida de `main`

Valores activos en **Settings → Rules → Rulesets**:

- Nombre: `protect-main`; enforcement: **Active**.
- Target branches: `main` (y `~DEFAULT_BRANCH`); actualmente no existen ramas `release/**` ni otras ramas críticas. Antes de crear o publicar una rama de release se añadirá su protección o se ampliará el Ruleset con revisión.
- Bypass list: vacía; no conceder bypass permanente a administradores, apps o equipos.
- Require a pull request before merging: activado.
- Required approvals: **0** mientras exista un único mantenedor; cambiar a **1** cuando exista un segundo colaborador autorizado.
- Require review from Code Owners: **desactivado mientras exista un único mantenedor**. Activarlo cuando haya al menos un segundo Code Owner autorizado capaz de revisar y aprobar.
- Dismiss stale pull request approvals when new commits are pushed: activado.
- Require conversation resolution: activado.
- Block force pushes: activado.
- Restrict deletions: activado.
- Require status checks to pass: `Markdown and secret validation` y `Format, check and test Cargo workspace`, con política estricta de ramas actualizadas.
- El check `PostgreSQL migrations and RLS enforcement` es de rutas (`migrations/**`, `scripts/security/**` y el workflow) y no se configura como obligatorio global para no bloquear PRs documentales que no lo ejecutan.

**Cuando se incorpore un segundo colaborador autorizado:** actualizar el Ruleset a `Required approvals: 1` y activar `Require review from Code Owners` para las rutas pertinentes antes de que realice su primer PR.

No activar reglas de firma de commits, linear history, merge queue u otras restricciones adicionales sin validar su compatibilidad con el flujo acordado y el estado real del repositorio.

## 3. CODEOWNERS

El archivo raíz `/CODEOWNERS` es una ubicación reconocida por GitHub y está asignado al propietario único `@programadorkevinsvega-sys`. Cubre al menos:

- `.github/`, workflows y reglas de dependencias.
- `docs/` (arquitectura, ADR, ingeniería, infraestructura, planificación y seguridad).
- `scripts/`, `infrastructure/`, `migrations/` y `rules/`.
- Código en `apps/`, `backend/`, `crates/` y `packages/`.
- Archivos normativos raíz, `Cargo.toml`, `Cargo.lock`, `README.md` y el propio `CODEOWNERS`.

CODEOWNERS identifica ownership, pero no debe utilizarse como bloqueo de aprobación independiente en el modelo solo-maintainer. Mantener el archivo con responsables reales. Cuando exista un segundo Code Owner autorizado, activar **Require review from Code Owners** y comprobar que GitHub solicita la revisión en PRs que modifican cada ruta sensible. No se afirma revisión obligatoria de Code Owners mientras `require_code_owner_review` siga en `false`.

## 4. Checks y CI

Workflows activos y permisos:

- `.github/workflows/documentation-security.yml`: `contents: read`; valida Markdown, enlaces/anclas, ownership 0.1 y secretos con Gitleaks. Check obligatorio: `Markdown and secret validation`.
- `.github/workflows/rust-workspace.yml`: `contents: read`; ejecuta `cargo fmt --check`, `cargo check --workspace --all-targets --locked` y `cargo test --workspace --all-targets --locked`. Check obligatorio: `Format, check and test Cargo workspace`.
- `.github/workflows/phase-0-4-database-security.yml`: `contents: read`; prueba PostgreSQL/RLS cuando cambian rutas de base de datos; check `PostgreSQL migrations and RLS enforcement`, no obligatorio global por filtro de rutas.
- `.github/workflows/supply-chain.yml`: `contents: read` en `sca` y `build-sbom`; ejecuta SCA con `cargo-deny`, build release, SBOM CycloneDX y atestaciones de procedencia/SBOM en `main` con `id-token: write` y `attestations: write` en el job `attest`; checks `SCA with cargo-deny`, `Build and SBOM` y `Attest artifacts and SBOM` (este último solo en `main`), todavía no obligatorios en `protect-main`.

Los workflows usan acciones GitHub-owned fijadas por SHA, no reciben secretos y no tienen permisos de despliegue. El job `attest` de cadena de suministro es la única elevación de permisos: emite atestaciones keyless en `main` sin secretos ni publicación. No existe workflow de publicación, release ni despliegue. Cuando se introduzca uno, separar validación de PR y despliegue; usar permisos mínimos por job, environments protegidos, aprobaciones y credenciales temporales. Nunca exponer secretos de producción a código de PR/fork no confiable.

## 5. Permisos, colaboradores y despliegue

El repositorio tiene un único colaborador, `@programadorkevinsvega-sys`, con rol `admin`; no se observaron otros colaboradores, equipos, deploy keys, environments, secretos de Actions ni secretos de Dependabot. La administración de Rulesets, permisos y secretos queda reservada al propietario; no existe una identidad de despliegue productiva separada porque no hay despliegue configurado.

El estado de MFA/2FA de la cuenta no se puede verificar mediante el dato público de la API; debe confirmarse en la configuración de la cuenta antes de producción. El detalle de la matriz de permisos, acciones permitidas y revisiones está en [repository-permissions-matrix.md](./repository-permissions-matrix.md).

## 6. Verificación y evidencia

- La API del Ruleset confirma los valores de la sección de configuración verificada; el Ruleset fue actualizado el 2026-12-17 para exigir también el check del workspace Rust.
- PR #59 ejecutó ambos checks obligatorios en `success` y se fusionó con el Ruleset activo.
- La rama `main` aparece con `protected: true`; no existe branch protection clásica (404) porque la cobertura se realiza mediante Ruleset.
- La matriz de permisos registra las consultas a colaboradores, Actions, secrets, environments, claves y estado de secret scanning/Dependabot.
- Las pruebas controladas (autorizadas) confirmaron en 2026-12-18 que un push directo y un force-push a `main` son rechazados por GitHub con `GH013` (`Changes must be made through a pull request`, `Cannot force-push to this branch`, checks obligatorios); `main` permaneció en `c5d8272`. El workflow dummy con `permissions: write-all` del PR temporal #64 se ejecutó, confirmando que la revisión del diff debe rechazar permisos excesivos; no se fusionó y la rama se eliminó. Detalle en el [cierre de 0.2](./phase-0.2-closure-record.md).
- La primera ejecución de `supply-chain.yml` en `main` (run 50855207319, commit `a7fb7cc`) terminó en `success`; `gh attestation verify` confirmó procedencia SLSA y SBOM CycloneDX de los cuatro binarios. Sus checks aún no están en `required_status_checks`; su incorporación al Ruleset requiere autorización separada.

**Criterio de cierre:** Ruleset activo y alineado con el modelo solo-maintainer; checks reales obligatorios probados; PR obligatorio, resolución de conversaciones, bloqueo de force-push/borrado y bypass vacío verificados; permisos revisados; evidencia almacenada. La revisión independiente se activará cuando se incorpore un segundo colaborador autorizado.

## 7. Relación documental

- [Política de gobernanza y contribución segura](./repository-governance-and-secure-contribution.md)
- [Matriz de permisos de repositorio y CI](./repository-permissions-matrix.md)
- [Registro de cierre de la subfase 0.2](./phase-0.2-closure-record.md)
- [ADR-0024 — Desarrollo seguro, CI/CD y cadena de suministro](../adr/0024-secure-development-cicd-and-software-supply-chain.md)
- [Estándar de calidad, seguridad y mantenimiento documental](./documentation-quality-and-security-standard.md)
- [Reglas de implementación y operación](./implementation-rules.md)
