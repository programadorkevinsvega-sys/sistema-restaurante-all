# Cierre documental de subfase 0.2 — gobernanza documental y desarrollo seguro

**Estado:** cierre documental original con evidencia verificada e integración en `main` mediante [PR #60](https://github.com/programadorkevinsvega-sys/sistema-restaurante-all/pull/60); ampliación de cadena de suministro incorporada el 2026-12-21 y primera ejecución verificada en `main` (run 50855207319, commit `a7fb7cc`).\
**Alcance:** gobernanza del repositorio, protección de `main`, flujo de contribución y revisión, permisos de repositorio/CI, dependencias, secretos y checklist de PR seguro; ampliación posterior: SCA, SBOM y atestaciones de procedencia/SBOM de los binarios release en CI. No incluye código de producto, publicación inmutable, despliegue productivo ni revisión independiente.\
**Fecha de observación:** 2026-12-17; pruebas controladas ejecutadas el 2026-12-17/18.\
**Regla de SQL:** no se modifican, crean, mueven ni ejecutan migraciones, schemas, roles, tablas, políticas o consultas.

## 1. Resultado de la auditoría e implementación

La subfase 0.2 queda cubierta documentalmente y configurada en GitHub en lo aplicable al modelo actual de un único mantenedor:

- Política de ramas, commits, PR, revisión propia estructurada, versionado, changelog, dependencias, Actions, secretos, excepciones y checklist de PR seguro en [gobernanza y contribución segura](../engineering/repository-governance-and-secure-contribution.md).
- Ruleset real `protect-main` (ID `28057956`) activo en `main`: PR obligatorio, dos checks obligatorios, política estricta de actualización, conversaciones resueltas, descarte de aprobaciones obsoletas, bloqueo de force-push y borrado, sin bypass actors.
- Matriz de permisos de repositorio y CI en [repository-permissions-matrix.md](../engineering/repository-permissions-matrix.md), con actores, roles, workflows, secretos, environments, dependencias y límites verificados.
- Política de dependencias y vulnerabilidades en la gobernanza, configuración de Dependabot version updates en `.github/dependabot.yml` para Cargo y GitHub Actions, y alertas de vulnerabilidades/Dependabot security updates habilitadas.
- Checklist de PR seguro en la gobernanza y en `.github/pull_request_template.md`.
- `CHANGELOG.md` con base `[Unreleased]` conforme a Keep a Changelog.
- `CODEOWNERS` ampliado a rutas sensibles y documentación; no se presenta como enforcement de revisión independiente porque `require_code_owner_review` está desactivado por diseño mientras exista un único mantenedor.

No se crearon ni modificaron crates, código de producto, contratos, migraciones ni infraestructura. No se declaró revisión independiente, aprobaciones ficticias ni controles de despliegue productivo.

## 2. Entregables y evidencia

| Entregable | Artefacto principal | Evidencia |
|---|---|---|
| Política de contribución y revisión | [Gobernanza y contribución segura](../engineering/repository-governance-and-secure-contribution.md); [plantilla de PR](../../.github/pull_request_template.md) | Secciones 1–10; flujo solo-maintainer explícito; checklist de PR seguro |
| Rulesets configurados y evidencia de enforcement | [Configuración efectiva de main](../engineering/github-protection-setup.md) | Ruleset `protect-main` ID `28057956` verificado por API; checks obligatorios observados en CI; pruebas controladas en la sección 4 |
| Matriz de permisos de repositorio y CI | [repository-permissions-matrix.md](../engineering/repository-permissions-matrix.md) | Un único propietario admin; sin otros colaboradores, equipos, deploy keys, environments ni secretos; workflows con `contents: read` |
| Política de dependencias y vulnerabilidades | Gobernanza secciones 4 y 5; `.github/dependabot.yml`; matriz sección 4 | Dependabot alerts/security updates habilitados; version updates semanales para Cargo y GitHub Actions; SCA/SBOM/atestaciones ampliados después en `.github/workflows/supply-chain.yml` (sección 8) |
| Checklist de PR seguro | Gobernanza sección 9; plantilla de PR | Checklist versionado y aplicado en los PR de la subfase |
| Estado documental coherente | [Estándar documental](../engineering/documentation-quality-and-security-standard.md); [matriz de amenazas](../security/threat-control-matrix.md); [baseline por proceso](../security/security-baseline-per-process.md); [riesgos residuales](../security/residual-risk-register.md) | Estados actualizados con límites; sin declarar activos controles no verificados |

## 3. Configuración de GitHub verificada

- Reglas del Ruleset: `deletion`, `non_fast_forward`, `pull_request` (0 aprobaciones, `require_code_owner_review: false`, conversaciones resueltas, force-push/borrado bloqueados) y `required_status_checks` con `Markdown and secret validation` y `Format, check and test Cargo workspace`, `strict_required_status_checks_policy: true`, `integration_id: 15368`.
- Bypass actors: `[]`. Branch protection clásica: no configurada (404); cobertura vía Ruleset y `main` con `protected: true`.
- Actions: `enabled: true`, `allowed_actions: selected`, solo GitHub-owned, `sha_pinning_required: true`; permisos por defecto `read`, sin aprobación de revisiones de PR.
- Secretos/entornos: 0 secretos de Actions, 0 de Dependabot, 0 environments, 0 deploy keys; sin workflow de despliegue.
- Seguridad de repositorio: secret scanning y push protection habilitados (0 alertas observadas); vulnerability alerts y Dependabot security updates habilitados (0 alertas observadas); patrones no proveedor y validity checks siguen deshabilitados y no se presentan como activos.
- Cuenta: único colaborador `@programadorkevinsvega-sys` con rol `admin`; MFA/2FA no verificable por el dato público de la API, pendiente de confirmación manual antes de producción.

## 4. Pruebas y evidencia de enforcement

Pruebas ejecutadas sobre el repositorio real; las ramas temporales se cerraron sin fusionar y se eliminaron. No se utilizaron secretos reales ni se modificó `main`.

| Prueba | Método controlado | Resultado observado | Evidencia |
|---|---|---|---|
| Integración en PR | [PR #60](https://github.com/programadorkevinsvega-sys/sistema-restaurante-all/pull/60) real de 0.2 | `Markdown and secret validation` y `Format, check and test Cargo workspace` en `success`; PR sujeto a Ruleset y sin bypass ni aprobación simulada | [Markdown](https://github.com/programadorkevinsvega-sys/sistema-restaurante-all/actions/runs/50198688558/job/154814195117), [Rust](https://github.com/programadorkevinsvega-sys/sistema-restaurante-all/actions/runs/50198688452/job/154814194232); CI del head final verificado antes del merge |
| Push directo a `main` | Commit de prueba local sin cambios de árbol, fast-forward, empujado a `refs/heads/main` sin PR | Rechazado por GitHub: `GH013: Repository rule violations found`; `Changes must be made through a pull request` y `2 of 2 required status checks are expected`. Exit 1; `main` permaneció en `c5d8272` | Ejecución local autorizada el 2026-12-18; API de `main` verificada después |
| Force-push a `main` | Commit de prueba local no fast-forward (mismo árbol, padre anterior al merge) empujado con `--force-with-lease` a `refs/heads/main` | Rechazado por GitHub: `Cannot force-push to this branch`, `Changes must be made through a pull request` y `2 of 2 required status checks are expected`. Exit 1; `main` permaneció en `c5d8272` | Ejecución local autorizada el 2026-12-18; API de `main` verificada después |
| Workflow con permisos excesivos | [PR #64](https://github.com/programadorkevinsvega-sys/sistema-restaurante-all/pull/64) temporal con workflow dummy `permissions: write-all` y solo `echo`, sin secretos ni escrituras | GitHub ejecutó el workflow y el check `Controlled excessive permissions test` terminó `success`; no existe bloqueo automático del exceso de permisos declarado. PR cerrado sin fusionar y rama eliminada; la revisión del diff es el control para rechazarlo | [Run del test de permisos](https://github.com/programadorkevinsvega-sys/sistema-restaurante-all/actions/runs/50199934449/job/154818440067) |
| Exposición de secreto de prueba | [PR #62](https://github.com/programadorkevinsvega-sys/sistema-restaurante-all/pull/62) temporal con patrón tipo token GitHub ficticio de baja entropía; luego [PR #63](https://github.com/programadorkevinsvega-sys/sistema-restaurante-all/pull/63) con API key ficticia de alta entropía | Primer intento: push permitido y CI en verde (Gitleaks no detectó el valor de baja entropía). Segundo intento: push permitido, Gitleaks reportó `leaks found: 1` y `Markdown and secret validation` falló; el check Rust pasó. Ambos PR cerrados sin fusionar; ramas eliminadas; 0 alertas de secret scanning | [Fallo Gitleaks PR #63](https://github.com/programadorkevinsvega-sys/sistema-restaurante-all/actions/runs/50199777069/job/154817900125), [Rust PR #63](https://github.com/programadorkevinsvega-sys/sistema-restaurante-all/actions/runs/50199776943/job/154817899645) |
| Recuperación ante fallo de CI | [PR #61](https://github.com/programadorkevinsvega-sys/sistema-restaurante-all/pull/61) temporal: commit con encabezado Markdown duplicado y segundo commit de corrección | Primer commit: `Markdown and secret validation` falló y Rust pasó. Segundo commit: ambos checks en `success`. PR cerrado sin fusionar y rama eliminada | [Fallo PR #61](https://github.com/programadorkevinsvega-sys/sistema-restaurante-all/actions/runs/50198783791/job/154814533167), [Recuperación Markdown](https://github.com/programadorkevinsvega-sys/sistema-restaurante-all/actions/runs/50198881264/job/154814855727), [Rust](https://github.com/programadorkevinsvega-sys/sistema-restaurante-all/actions/runs/50198881335/job/154814856235) |

## 5. Criterios verificables

| Criterio | Resultado | Evidencia |
|---|---|---|
| `main` no acepta cambios fuera del flujo protegido | Cumplido y probado | Ruleset activo; push directo y force-push rechazados con `GH013`; `main` permaneció en `c5d8272`; PR #60 sujeto al Ruleset |
| Workflows con permisos mínimos y sin secretos expuestos a código no confiable | Cumplido para los workflows versionados; límite de plataforma registrado | Todos los workflows declaran `contents: read` y no usan secretos; el job `attest` de `supply-chain.yml` eleva solo `id-token: write` y `attestations: write` en `main`; están sujetos a Actions GitHub-owned con pinning SHA; la prueba #64 demostró que GitHub no bloquea automáticamente un `write-all` declarado en un PR, por lo que la revisión del diff es obligatoria |
| CODEOWNERS no se presenta como enforcement sin reglas que exijan revisión | Cumplido | `require_code_owner_review: false`; gobernanza y setup lo explicitan; revisión independiente pospuesta a segundo colaborador |
| Política de dependencias y vulnerabilidades definida y parcialmente automatizada | Cumplido con límites | Dependabot configurado y alertas habilitadas; SCA/SBOM/atestaciones incorporados y ejecutados en `supply-chain.yml` (run 50855207319); pendientes checks obligatorios y verificación previa a despliegue; RR-013 permanece abierto |
| Evidencia conservada en el repositorio y en el PR | Cumplido | Documentos actualizados, enlaces de ejecuciones y resultados de pruebas registrados; PR #60 con CI obligatorio |

## 6. Decisiones, límites y riesgos residuales

- La revisión independiente no es posible con un único mantenedor; se mantiene `RR-007` con controles compensatorios verificados y se reevaluará al incorporar un segundo colaborador autorizado, momento en que se actualizarán Ruleset y CODEOWNERS.
- `RR-013` permanece abierto para la incorporación de los checks de cadena de suministro al Ruleset, publicación inmutable, runner de despliegue aislado y environments productivos protegidos. La gobernanza de 0.2 no sustituye esos controles.
- Los secretos operativos siguen pendientes de gestor externo y rotación/revocación (`RR-004`); Gitleaks y secret scanning son controles complementarios. La prueba con un valor sintético de baja entropía no fue detectada; Gitleaks solo bloqueó la API key ficticia de alta entropía. Los escáneres no garantizan detectar todo secreto y no sustituyen la revisión.
- GitHub no impone automáticamente que un workflow declare permisos mínimos: un workflow dummy con `write-all` se ejecutó en el PR temporal #64 y se cerró sin fusionar. Los workflows versionados sí declaran `contents: read`, usan solo acciones GitHub-owned fijadas por SHA y no tienen secretos/environments; la revisión propia estructurada del diff debe rechazar cualquier elevación de permisos.
- Patrones no proveedor y validity checks de secret scanning están deshabilitados; MFA no se verificó por API. Se registran como límites, no como controles activos.
- Las pruebas directas contra `main` se ejecutaron con autorización explícita y commits de prueba sin cambios de árbol; ambas fueron rechazadas por GitHub y `main` no cambió. No deben repetirse sin autorización.
- No se habilita ningún workflow de despliegue ni se crean credenciales productivas en esta subfase.

## 7. Trazabilidad

- [Plan maestro de ejecución](../planning/master-execution-plan.md)
- [Gobernanza y contribución segura](../engineering/repository-governance-and-secure-contribution.md)
- [Configuración efectiva de main](../engineering/github-protection-setup.md)
- [Matriz de permisos de repositorio y CI](../engineering/repository-permissions-matrix.md)
- [Estándar documental](../engineering/documentation-quality-and-security-standard.md)
- [ADR-0020](../adr/0020-integral-security-and-defense-in-depth.md)
- [ADR-0024](../adr/0024-secure-development-cicd-and-software-supply-chain.md)
- [Riesgos residuales](../security/residual-risk-register.md)
- [Matriz amenaza/control](../security/threat-control-matrix.md)
- [Cierre documental de 0.1](../architecture/phase-0.1-closure-record.md)
- PR de cierre de 0.2: [#60](https://github.com/programadorkevinsvega-sys/sistema-restaurante-all/pull/60).
- Workflow de cadena de suministro: [supply-chain.yml](../../.github/workflows/supply-chain.yml) y política [deny.toml](../../deny.toml).
- Pruebas controladas temporales cerradas sin fusionar: PR #61 (recuperación de CI), PR #62 y PR #63 (exposición de secreto ficticio) y PR #64 (permisos excesivos). Las ramas temporales fueron eliminadas.

## 8. Ampliación posterior de cadena de suministro

El 2026-12-21 se incorporó `.github/workflows/supply-chain.yml` para cubrir los controles de build que permanecían pendientes en `RR-013`:

- **SCA:** job `sca` con `cargo-deny` 0.22.3 fijado por versión y `deny.toml`; verifica avisos de seguridad, yanked, licencias, duplicados, wildcards y orígenes de dependencias. Los crates privados del workspace se excluyen de la comprobación de licencias mediante `licenses.private.ignore = true`; cualquier dependencia externa nueva requiere aprobar su licencia en el mismo PR.
- **SBOM:** job `build-sbom` que compila los cuatro binarios release con `--locked`, genera SBOM CycloneDX 1.6 por crate con `cargo-cyclonedx` 0.5.10 y produce `SHA256SUMS`.
- **Procedencia y firma:** job `attest`, solo en `main`, descarga los artefactos, verifica checksums y emite atestaciones keyless de procedencia y de SBOM con `actions/attest` fijado por SHA. Usa `id-token: write` y `attestations: write` únicamente en ese job; no usa secretos, registro de imágenes ni despliegue.

Límites y verificación pendiente:

- El workflow se ejecutó en PR para `SCA with cargo-deny` y `Build and SBOM`; en `main` (run 50855207319) pasaron SCA, build/SBOM y `Attest artifacts and SBOM`. `gh attestation verify` confirmó las atestaciones de procedencia (`https://slsa.dev/provenance/v1`) y SBOM CycloneDX (`https://cyclonedx.org/bom`) de los cuatro binarios contra el repositorio, el workflow `supply-chain.yml`, el commit `a7fb7cc` y `refs/heads/main`.
- Los checks nuevos no están todavía en `required_status_checks` de `protect-main`; añadirlos requiere una actualización autorizada del Ruleset.
- No hay publicación inmutable, escaneo de imágenes/SO, environment protegido ni despliegue; `RR-013` permanece abierto.
- La verificación de atestaciones con `gh attestation verify` antes de desplegar queda pendiente de un pipeline de despliegue.
