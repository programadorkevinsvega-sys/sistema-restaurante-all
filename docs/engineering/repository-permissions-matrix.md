# Matriz de permisos de repositorio y CI

**Estado observado:** 2026-12-17, mediante la API de GitHub y la configuración del repositorio; controles de cadena de suministro incorporados el 2026-12-21 y primera ejecución verificada en `main` (run 50855207319, commit `a7fb7cc`).\
**Alcance:** acceso al repositorio `programadorkevinsvega-sys/sistema-restaurante-all`, workflows de Actions, secretos de Actions/Dependabot, environments y claves de despliegue.\
**Regla:** esta matriz no contiene secretos ni valores de tokens. Una capacidad documentada no se presenta como identidad de despliegue ni como permiso de producción.

## 1. Actores y roles de repositorio

| Sujeto | Rol | Repositorio / environment | Acciones permitidas | Aprobador | Fecha de concesión | Revisión / revocación |
|---|---|---|---|---|---|---|
| `@programadorkevinsvega-sys` | Propietario único / administrador | Repositorio; sin environments configurados | Lectura, escritura mediante rama/PR, mantenimiento y administración (Rulesets, permisos, secretos y configuración); no existe rol de despliegue productivo separado | Cuenta propietaria del repositorio (modelo solo-maintainer) | Fecha histórica de creación no disponible; revisado 2026-12-17 | Revisar al incorporar o retirar colaboradores y antes de producción; revocar administración si deja de ser mantenedor |
| Colaboradores externos / equipos | Ninguno | — | Sin acceso adicional observado | — | — | No hay colaboradores distintos del propietario |
| Claves de despliegue (deploy keys) | Ninguna | — | Sin acceso por deploy keys | — | — | Mantener vacío hasta que exista un flujo de despliegue aprobado |
| Environments de despliegue | Ninguno | — | Sin secretos ni aprobaciones de environment | — | — | Crear y proteger antes de habilitar despliegues productivos |
| Bypass de Ruleset | Ninguno | `main` | Sin actores de bypass en `protect-main` | — | Verificado 2026-12-17 | Revisar cualquier solicitud de excepción según la política de gobernanza |

La API de colaboradores devolvió un único actor (`programadorkevinsvega-sys`, `admin`) para el repositorio. No hay equipos de organización porque el repositorio pertenece a una cuenta de usuario. El estado de MFA/2FA de la cuenta no se puede acreditar con el dato público de la API; debe confirmarse en la configuración de la cuenta y considerarse requisito antes de producción.

## 2. Permisos de GitHub Actions

| Control | Estado observado | Evidencia / efecto |
|---|---|---|
| GitHub Actions habilitado | Sí | `enabled: true` en `GET /repos/.../actions/permissions` |
| Acciones permitidas | Seleccionadas | `allowed_actions: selected`; solo acciones GitHub-owned (`github_owned_allowed: true`); acciones verificadas de terceros deshabilitadas; `patterns_allowed: []` |
| Pinning obligatorio de acciones | Sí | `sha_pinning_required: true`; los workflows deben referenciar acciones por SHA completo |
| Permiso por defecto del `GITHUB_TOKEN` | Solo lectura | `default_workflow_permissions: read`; `can_approve_pull_request_reviews: false` |
| Permisos declarados en cada workflow | No impuestos automáticamente | Prueba temporal #64: un workflow dummy con `permissions: write-all` y solo `echo` se ejecutó pese al permiso por defecto; no hubo escrituras y se cerró sin fusionar. La revisión del diff debe rechazar elevaciones; los workflows versionados declaran `contents: read` |
| Workflow con escritura limitada | Solo atestación en `main` | `.github/workflows/supply-chain.yml`: `sca` y `build-sbom` usan `contents: read`; el job `attest` solo se ejecuta en `main` con `id-token: write` y `attestations: write`, sin secretos ni despliegue |
| Aprobación de workflows de forks | Sin secretos de repositorio | Los workflows de validación no reciben secretos ni permisos de escritura; el repositorio es público |
| Secretos de Actions | Ninguno | `total_count: 0` en `GET /repos/.../actions/secrets` |
| Secretos de Dependabot | Ninguno | `total_count: 0` en `GET /repos/.../dependabot/secrets` |
| Environments | Ninguno | `total_count: 0`; no hay aprobaciones ni ramas de despliegue configuradas |
| Code scanning | No configurado | `code-scanning/default-setup` devuelve `state: not-configured`; no se presenta como control activo |

## 3. Matriz de workflows

| Workflow | Disparadores | Permisos declarados | Secretos usados | Nivel de confianza / función | Check reportado |
|---|---|---|---|---|---|
| `.github/workflows/documentation-security.yml` | `pull_request`, `push` a `main`, `workflow_dispatch` | `contents: read` | Ninguno | Validación no privilegiada de Markdown, enlaces, ownership 0.1, Gitleaks; no despliega | `Markdown and secret validation` (obligatorio en `protect-main`) |
| `.github/workflows/rust-workspace.yml` | `pull_request`, `push` a `main`, `workflow_dispatch` | `contents: read` | Ninguno | Validación no privilegiada de formato, check y tests del workspace | `Format, check and test Cargo workspace` (obligatorio en `protect-main`) |
| `.github/workflows/phase-0-4-database-security.yml` | `pull_request` y `push` a `main` filtrados por `migrations/**`, `scripts/security/**` y el propio workflow; `workflow_dispatch` | `contents: read` | Ninguno | Prueba de seguridad de base de datos con servicio PostgreSQL; no despliega | `PostgreSQL migrations and RLS enforcement`; check condicionado por rutas, no obligatorio globalmente |
| `.github/workflows/supply-chain.yml` | `pull_request`, `push` a `main`, `workflow_dispatch` | `contents: read`; job `attest` en `main` con `id-token: write` y `attestations: write` | Ninguno | SCA con `cargo-deny`, build release, SBOM CycloneDX y atestaciones de procedencia/SBOM con `actions/attest`; no publica ni despliega | `SCA with cargo-deny`, `Build and SBOM`; `Attest artifacts and SBOM` solo en `main`; no incluidos aún como obligatorios en `protect-main` |

No existe workflow de build de imagen, publicación, release ni despliegue. El workflow de cadena de suministro construye binarios release y emite atestaciones keyless en `main`, pero no publica artefactos ni despliega; su incorporación a despliegue exigirá separar validación y publicación, usar environment protegido y credenciales de corta duración conforme a ADR-0024. El job documental usa una imagen Docker por tag versionado en un contexto sin secretos; no es un pipeline privilegiado.

## 4. Secretos, dependencias y cadena de suministro

| Control | Estado observado | Límite / nota |
|---|---|---|
| Secret scanning | Habilitado | Alertas consultadas: 0 hallazgos abiertos en la verificación del 2026-12-17 |
| Push protection de secret scanning | Habilitado | Bloquea pushes que detecten secretos reconocidos; no sustituye revisión ni rotación |
| Patrones no proveedor / validity checks | Deshabilitados según la configuración observada | No se presentan como activos; revisar su habilitación cuando la cuenta/plan lo permita |
| Vulnerability alerts / Dependabot alerts | Habilitados | `GET /repos/.../vulnerability-alerts` respondió 204 tras la habilitación; alertas consultadas: 0 |
| Dependabot security updates | Habilitado | `dependabot_security_updates.status: enabled` |
| Dependabot version updates | Configurado | `.github/dependabot.yml` para Cargo y GitHub Actions, semanal, agrupado para minor/patch y con límite de PRs abiertos |
| Gitleaks | Activo en CI documental | Escanea commits cambiados en el PR; no sustituye SCA ni revisión de dependencias |
| SCA / SBOM / procedencia y firma de artefactos | Implementado y verificado en `main` (run 50855207319) | `.github/workflows/supply-chain.yml` usa `cargo-deny` 0.22.3 con `deny.toml`, `cargo-cyclonedx` 0.5.10 para SBOM CycloneDX 1.6 por crate y `actions/attest` fijado por SHA para procedencia y SBOM en `main`; `gh attestation verify` confirmó procedencia y SBOM CycloneDX de los cuatro binarios; sin secretos, sin registro de imágenes y sin despliegue |

## 5. Reglas de administración

- Todo cambio de permisos, Rulesets, secretos, workflows o configuración del repositorio se realiza mediante PR cuando afecta al repositorio y queda trazado; las acciones administrativas directas se limitan al propietario y se registran en la evidencia de la subfase.
- No se conceden bypass permanentes ni se comparte el acceso administrativo con identidades de despliegue o CI.
- Cualquier nueva persona colaboradora debe recibir el rol mínimo necesario; si puede revisar, se actualizarán Ruleset y CODEOWNERS antes de activar aprobaciones independientes.
- Antes de producción se confirmará MFA en la cuenta administradora, se crearán environments protegidos y se separarán las credenciales de despliegue de las de validación.

## 6. Evidencia y documentos relacionados

- [Gobernanza del repositorio y contribución segura](./repository-governance-and-secure-contribution.md)
- [Configuración efectiva de protección de `main`](./github-protection-setup.md)
- [Cierre documental de la subfase 0.2](./phase-0.2-closure-record.md)
- [ADR-0024 — Desarrollo seguro, CI/CD y cadena de suministro](../adr/0024-secure-development-cicd-and-software-supply-chain.md)
- [CODEOWNERS](../../CODEOWNERS)
- [Workflow documental y de secretos](../../.github/workflows/documentation-security.yml)
- [Workflow del workspace Rust](../../.github/workflows/rust-workspace.yml)
- [Workflow de seguridad de base de datos](../../.github/workflows/phase-0-4-database-security.yml)
- [Workflow de cadena de suministro](../../.github/workflows/supply-chain.yml)
- [Política de dependencias de cargo-deny](../../deny.toml)
