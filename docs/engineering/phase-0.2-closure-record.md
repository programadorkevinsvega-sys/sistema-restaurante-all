# Cierre documental de subfase 0.2 — gobernanza documental y desarrollo seguro

**Estado:** evidencia en verificación; pruebas controladas pendientes de completar y registrar en este documento antes de fusionar.\
**Alcance:** gobernanza del repositorio, protección de `main`, flujo de contribución y revisión, permisos de repositorio/CI, dependencias, secretos y checklist de PR seguro. No incluye código de producto, despliegue productivo, SCA/SBOM/firma de artefactos ni revisión independiente.\
**Fecha de observación:** 2026-12-17.\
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
| Política de dependencias y vulnerabilidades | Gobernanza secciones 4 y 5; `.github/dependabot.yml`; matriz sección 4 | Dependabot alerts/security updates habilitados; version updates semanales para Cargo y GitHub Actions; sin SCA/SBOM/firma |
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

Pendiente de completar las pruebas controladas y registrar resultados, comandos y enlaces verificables:

| Prueba | Método controlado | Resultado esperado | Evidencia |
|---|---|---|---|
| Integración en PR | PR real de 0.2 | Ambos checks obligatorios ejecutados y verdes; sin bypass ni aprobación simulada | Pendiente |
| Push directo a `main` | Intento desde un commit de prueba sin PR | Rechazo del servidor por flujo protegido; `main` sin cambios | Pendiente de autorización explícita |
| Force-push a `main` | Intento con commit no fast-forward de prueba | Rechazo por `non_fast_forward` y regla de PR; `main` sin cambios | Pendiente de autorización explícita |
| Workflow con permisos excesivos | PR temporal con workflow dummy sin acciones de escritura ni secretos | Se observa el comportamiento real de permisos y se cierra sin fusionar; no se presenta como permitido en el flujo normal | Pendiente |
| Exposición de secreto de prueba | PR temporal con valor ficticio detectable, sin secreto real | CI/escaneo bloquea; PR cerrado sin fusionar | Pendiente |
| Recuperación ante fallo de CI | PR temporal con fallo de validación corregido en commit posterior | El check pasa del fallo a verde en la misma rama; evidencia registrada | Pendiente |

## 5. Criterios verificables

| Criterio | Resultado | Evidencia |
|---|---|---|
| `main` no acepta cambios fuera del flujo protegido | En verificación | Ruleset activo; confirmación empírica pendiente de pruebas controladas |
| Workflows con permisos mínimos y sin secretos expuestos a código no confiable | Cumplido para workflows actuales | Matriz de permisos; todos declaran `contents: read`, sin secretos; Actions restringido y pinning SHA |
| CODEOWNERS no se presenta como enforcement sin reglas que exijan revisión | Cumplido | `require_code_owner_review: false`; gobernanza y setup lo explicitan; revisión independiente pospuesta a segundo colaborador |
| Política de dependencias y vulnerabilidades definida y parcialmente automatizada | Cumplido con límites | Dependabot configurado y alertas habilitadas; SCA/SBOM/firma pendientes y registrados en RR-013 |
| Evidencia conservada en el repositorio y en el PR | En verificación | Documentos actualizados; enlaces y resultados de pruebas pendientes de cierre |

## 6. Decisiones, límites y riesgos residuales

- La revisión independiente no es posible con un único mantenedor; se mantiene `RR-007` con controles compensatorios verificados y se reevaluará al incorporar un segundo colaborador autorizado, momento en que se actualizarán Ruleset y CODEOWNERS.
- `RR-013` permanece abierto para SCA integral, SBOM, procedencia/firma de artefactos, runner de despliegue aislado y environments productivos protegidos. La gobernanza de 0.2 no sustituye esos controles.
- Los secretos operativos siguen pendientes de gestor externo y rotación/revocación (`RR-004`); Gitleaks y secret scanning son controles complementarios.
- Patrones no proveedor y validity checks de secret scanning están deshabilitados; MFA no se verificó por API. Se registran como límites, no como controles activos.
- Las pruebas destructivas sobre `main` solo se ejecutarán con autorización explícita y evidencia previa de que `main` no será modificado si el rechazo funciona; cualquier fallo inesperado se detendrá y reportará sin continuar.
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
