# Changelog

Todos los cambios relevantes para usuarios, operadores, integradores y despliegues se registran en este archivo. El formato sigue [Keep a Changelog](https://keepachangelog.com/es-ES/1.1.0/) y las versiones publicadas, cuando existan, seguirán Semantic Versioning conforme a la política de gobernanza. No se declara ninguna versión publicada mientras no exista un proceso de publicación aprobado.

## [Unreleased]

### Added

- Cierre documental de la subfase 0.6: auditoría de los siete entregables de datos y consistencia (PostgreSQL HA, presupuesto de conexiones, UUIDv7, Outbox/Inbox/Saga y backup/PITR); estados de implementación corregidos para reflejar la infraestructura de staging real (PostgreSQL en VM `postgres`; Redis y NATS en VM `redis`; mTLS con step-ca; secretos en AWS Secrets Manager; rotación automática trimestral). RPO ≤ 5 min (PRD v1.2 RNF-09) incorporado en backup-restore-plan.md.
- Validación automatizada de la coherencia documental de la subfase 0.6 en CI mediante `check_phase_0_6_data.py`.

- Cierre documental de la subfase 0.1: matriz de ownership de los 20 módulos, roles PostgreSQL, catálogo inicial de contratos y eventos, matriz de dependencias y proceso de revisión arquitectónica.
- Validación automatizada de la coherencia documental de ownership y contratos de la subfase 0.1 en CI.
- Gobernanza de la subfase 0.2: política de contribución, matriz de permisos de repositorio y CI, configuración protegida de `main`, controles de dependencias/secretos y checklist de PR seguro.
- Cierre documental de la subfase 0.3: trazabilidad completa de las 52 amenazas, 59 controles, 16 riesgos residuales, baseline por proceso y tabletop de 8 escenarios.
- Validación automatizada de la trazabilidad de amenazas, controles, criterios, riesgos, baseline y tabletop de la subfase 0.3 en CI.
- Cierre documental de la subfase 0.4: auditoría del modelo de identidad y autorización, contexto autenticado, RBAC/ABAC, aislamiento, sesiones, step-up, soporte excepcional y seguridad de contraseñas.
- Validación automatizada de la coherencia documental del cierre de la subfase 0.4 en CI.
- Cierre documental de la subfase 0.5: auditoría de la política transversal de validación de entradas, corrección de mass assignment, errores HTTP/gRPC, normalización, filtros/paginación, archivos, eventos, workers, importaciones y respuestas de proveedores.
- Validación automatizada de la coherencia documental del cierre de la subfase 0.5 en CI mediante `check_phase_0_5_validation.py`.
- Workflow de cadena de suministro en CI con SCA (`cargo-deny`), SBOM CycloneDX por crate (`cargo-cyclonedx`) y atestaciones keyless de procedencia/SBOM en `main` (`actions/attest`).

### Changed

- Protección efectiva de `main` ampliada con los checks obligatorios de documentación/seguridad y del workspace Rust.
- GitHub Actions restringido a acciones de GitHub con pinning por SHA y permisos de token de solo lectura por defecto.
- Cobertura de `CODEOWNERS` ampliada a rutas normativas, datos, scripts, infraestructura y código.
- Documentación de seguridad y operación alineada con el estado efectivo de GitHub y sus límites.
- Fases de control de la matriz de amenazas alineadas a subfases concretas del plan maestro y referencias ADR completadas.
- Estado de los documentos de sesiones y soporte excepcional alineado con el cierre documental de 0.4; índice de arquitectura, plan maestro y riesgos residuales actualizados con la evidencia de PR #54.
- Matriz de controles D-01 actualizada a `En implementación` con evidencia de RLS en PostgreSQL limpio y límites explícitos.

### Fixed

- Registro documental del cierre de la subfase 0.1 y enlaces de índices y plan maestro.
- Riesgo residual faltante para DOM-01, DOM-02 y DOM-05; trazabilidad de amenazas y riesgos normalizada por riesgo.
- Cierre de 0.4 enlazado a PR #53 y #54, con RLS verificada en CI y pendientes de entorno desplegado correctamente delimitados.
- Cierre de 0.5 enlazado a PR #37 y [PR #71](https://github.com/programadorkevinsvega-sys/sistema-restaurante-all/pull/71); matriz de pruebas negativas ampliada de 54 a 60 casos y alineada con el catálogo de errores y los casos de mass assignment de 0.4.
- Estado de implementación de ADR-0022 corregido a `Accepted`, coherente con su encabezado y el índice de ADR.

### Security

- SCA, SBOM y atestaciones de procedencia/SBOM incorporados en `.github/workflows/supply-chain.yml`; atestaciones solo en `main` con `id-token: write` y `attestations: write`, sin secretos ni despliegue. Primera ejecución verificada en `main` (run 50855207319, commit `a7fb7cc`) y atestaciones de los cuatro binarios verificadas con `gh attestation verify`; pendientes checks obligatorios y verificación antes de desplegar.
- Riesgos residuales de integridad de precios, inventario y versionado de recetas registrados en `RR-016`; todas las amenazas altas/críticas quedan vinculadas a un riesgo residual.
- Cierre documental de 0.4 sin declarar implementados autenticación, RBAC/ABAC, aserciones firmadas, KMS/mTLS, revocación efectiva ni RLS en entorno desplegado; la evidencia de PR #54 se limita a PostgreSQL 15 limpio y pruebas RLS seleccionadas.
- Cierre documental de 0.5 sin declarar implementados validadores, DTO, middleware, contratos, pruebas técnicas ni controles desplegados; la política y los 60 casos negativos quedan definidos y trazados, con `RR-003` abierto para las fases funcionales.
- Alertas de vulnerabilidades y actualizaciones de seguridad de Dependabot habilitadas; actualizaciones de versiones agrupadas configuradas para Cargo y GitHub Actions.
- Secret scanning y push protection habilitados; resultados revisados sin hallazgos abiertos en la verificación de la subfase 0.2.
- Protección de `main` verificada con rechazo real de push directo y force-push; detección de un secreto ficticio en CI y recuperación de un fallo de CI documentadas en el cierre de 0.2.
