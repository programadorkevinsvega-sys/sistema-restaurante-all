# Changelog

Todos los cambios relevantes para usuarios, operadores, integradores y despliegues se registran en este archivo. El formato sigue [Keep a Changelog](https://keepachangelog.com/es-ES/1.1.0/) y las versiones publicadas, cuando existan, seguirán Semantic Versioning conforme a la política de gobernanza. No se declara ninguna versión publicada mientras no exista un proceso de publicación aprobado.

## [Unreleased]

### Added

- Cierre documental de la subfase 0.1: matriz de ownership de los 20 módulos, roles PostgreSQL, catálogo inicial de contratos y eventos, matriz de dependencias y proceso de revisión arquitectónica.
- Validación automatizada de la coherencia documental de ownership y contratos de la subfase 0.1 en CI.
- Gobernanza de la subfase 0.2: política de contribución, matriz de permisos de repositorio y CI, configuración protegida de `main`, controles de dependencias/secretos y checklist de PR seguro.

### Changed

- Protección efectiva de `main` ampliada con los checks obligatorios de documentación/seguridad y del workspace Rust.
- GitHub Actions restringido a acciones de GitHub con pinning por SHA y permisos de token de solo lectura por defecto.
- Cobertura de `CODEOWNERS` ampliada a rutas normativas, datos, scripts, infraestructura y código.
- Documentación de seguridad y operación alineada con el estado efectivo de GitHub y sus límites.

### Fixed

- Registro documental del cierre de la subfase 0.1 y enlaces de índices y plan maestro.

### Security

- Alertas de vulnerabilidades y actualizaciones de seguridad de Dependabot habilitadas; actualizaciones de versiones agrupadas configuradas para Cargo y GitHub Actions.
- Secret scanning y push protection habilitados; resultados revisados sin hallazgos abiertos en la verificación de la subfase 0.2.
- Protección de `main` verificada con rechazo real de push directo y force-push; detección de un secreto ficticio en CI y recuperación de un fallo de CI documentadas en el cierre de 0.2.
