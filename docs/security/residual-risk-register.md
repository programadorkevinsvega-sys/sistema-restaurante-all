# Registro de riesgos residuales

**Estado:** vigente
**Versión:** 1.7
**Fecha:** 2026-12-21
**Fase:** 0.3/0.4/0.5
**Fuente:** [Modelo de amenazas](./threat-model.md) y [Matriz de control](./threat-control-matrix.md)

---

## Lectura del registro

Un riesgo residual es una amenaza para la que no existe aún un control implementado y verificado,
o cuyo control tiene limitaciones conocidas. Los SQL históricos del repositorio son la base de datos diseñada para cada módulo. La presencia de tablas, constraints o DDL RLS en esos archivos no demuestra que se hayan trasladado a las rutas canónicas, aplicado en una instancia ni probado. Cada entrada incluye:

- **ID:** referencia al ID de amenaza en `threat-model.md`.
- **Descripción:** qué riesgo permanece abierto.
- **Motivo:** por qué el control no está implementado todavía.
- **Tratamiento:** estrategia explícita para reducir, evitar o controlar el riesgo mientras permanezca abierto; no equivale a aceptación formal ni a cierre.
- **Controles compensatorios activos:** mitigaciones parciales ya en lugar.
- **Fase de cierre prevista:** subfase del plan maestro donde se cierra.
- **Propietario:** responsable de implementar el control y cerrar el riesgo.
- **Condición de revisión:** cuándo se revisa este registro aunque no haya llegado la fase.

La aceptación formal de un riesgo que no se cerrará en la fase prevista requiere aprobación
explícita del propietario del producto.

---

## Riesgos abiertos

### RR-001 — Autenticación y sesiones (S-01, S-03, E-06, E-07)

| Campo | Valor |
|---|---|
| ID amenazas | S-01, S-03, E-06, E-07 |
| Descripción | No existe implementación de autenticación, gestión de sesiones, rotación de tokens ni controles de navegador (CSP, cookies seguras). |
| Motivo | El diseño de 0.4 está cerrado documentalmente, pero la implementación de autenticación, sesiones y controles web está pendiente en las fases funcionales. |
| Tratamiento | Mitigar: implementar autenticación, sesiones seguras, rotación, revocación, MFA y controles de navegador en 1.3; mantener las superficies no expuestas hasta verificarlo. |
| Controles compensatorios | El repositorio no tiene superficies públicas desplegadas. No hay endpoints expuestos en esta etapa. |
| Fase de cierre | 1.3 — IDENTITY: usuarios, autenticación y sesiones |
| Propietario | @programadorkevinsvega-sys |
| Condición de revisión | Si se expone cualquier endpoint, sesión o control web antes de completar 1.3 |

### RR-002 — Aislamiento multi-tenant y RBAC (D-01, D-02, E-01, E-02, E-04)

| Campo | Valor |
|---|---|
| ID amenazas | D-01, D-02, E-01, E-02, E-04, DOM-04, DOM-07 |
| Descripción | El diseño de 0.4 está cerrado y PR #54 acreditó en PostgreSQL 15 limpio la aplicación de los 21 SQL históricos y RLS habilitado/forzado con política en 477 tablas tenant-scoped de 19 schemas. No acredita traslado canónico del SQL, corrección de referencias cross-schema, provisión de roles runtime/migrator en entorno real, middleware RBAC/ABAC, aislamiento funcional entre sucursales ni resolución del ámbito del dispositivo. |
| Motivo | Distribución canónica de SQL, reconciliación de referencias cross-schema, roles y verificación en entorno desplegado en 0.6; lógica RBAC/ABAC y pruebas por módulo en 1.4 y fases funcionales. |
| Tratamiento | Mitigar: conservar el SQL histórico sin reescribirlo ahora; trasladar/corregir mediante cambios autorizados, provisionar roles y probar RLS/autorización antes de exponer datos. |
| Controles compensatorios | No hay base de datos en producción ni datos reales expuestos en esta etapa; la cobertura RLS se verifica en CI sobre PostgreSQL limpio. |
| Fase de cierre | Diseño: 0.4 cerrado. SQL canónico/roles/verificación desplegada: 0.6. RBAC/ABAC y pruebas funcionales: 1.4 y fases funcionales correspondientes. |
| Propietario | @programadorkevinsvega-sys |
| Condición de revisión | Antes de trasladar/corregir SQL, aplicar migraciones, provisionar roles o exponer datos; revisar cambios en tablas tenant-scoped |

### RR-003 — Validación de entradas en fronteras (T-01, T-02, E-03, D-07)

| Campo | Valor |
|---|---|
| ID amenazas | T-01, T-02, E-03, D-07 |
| Descripción | Existe la política documental de validación de entradas de 0.5 (catálogo de reglas, plantilla de contrato, catálogo de errores, checklist y matriz de pruebas negativas), pero no hay validadores, DTO específicos, middleware ni pruebas técnicas implementadas en ninguna frontera (BFF, backend/gRPC, workers o consumidores). |
| Motivo | Política documental cerrada en 0.5; la implementación de validadores, DTO, manejo de errores y pruebas negativas corresponde a las fases funcionales desde 1.1 PLATFORM, 1.2 ORGANIZATION y 1.3 IDENTITY; la parametrización SQL de T-01 corresponde a 0.6. |
| Tratamiento | Mitigar: aplicar la política 0.5 en cada operación antes de exponer endpoints o consumers, con pruebas negativas, de contrato y fuzz/property según la matriz; no habilitar superficies sin evidencia ejecutada. |
| Controles compensatorios | No hay endpoints expuestos ni datos de entrada procesados en esta etapa. La política documental, el checklist de revisión y la matriz de pruebas negativas existen, pero no sustituyen controles técnicos. |
| Fase de cierre | 0.5 para política documental; implementación y pruebas en 1.1–1.3 y fases funcionales correspondientes; T-01 en 0.6 |
| Propietario | @programadorkevinsvega-sys |
| Condición de revisión | Antes de implementar cualquier endpoint o consumer; y al incorporar una nueva frontera o tipo de entrada |

### RR-004 — Secretos de infraestructura (D-05 parcial)

| Campo | Valor |
|---|---|
| ID amenazas | D-05 |
| Descripción | No existe gestor de secretos operativo configurado; la decisión de AWS administrado está aprobada, pero no desplegada. Los secretos de infraestructura (DSN, claves API, certificados) no tienen ciclo de rotación ni revocación automatizado. |
| Motivo | Depende de 0.7 (infraestructura, red, secretos y criptografía). Gitleaks en CI detecta exposición accidental en repositorio, pero no gestiona secretos operativos. |
| Tratamiento | Mitigar: AWS Secrets Manager, IAM y KMS según ADR-0023; desplegar y probar en 0.7. Gitleaks solo es un control complementario de repositorio. |
| Controles compensatorios | Gitleaks activo en CI (verificado en PR #33, #45, #46 y #59), secret scanning y push protection habilitados, Actions restringido a GitHub-owned con pinning SHA (verificado 2026-12-17). Sin infraestructura productiva desplegada. |
| Fase de cierre | 0.7 |
| Propietario | @programadorkevinsvega-sys |
| Condición de revisión | Si se configura cualquier servicio de infraestructura antes de 0.7 |

### RR-005 — Auditoría y detección de incidentes (R-01, R-02, R-03, D-03)

| Campo | Valor |
|---|---|
| ID amenazas | R-01, R-02, R-03, R-04, D-03 |
| Descripción | No existe módulo AUDIT implementado ni plataforma de observabilidad configurada. No hay alertas, runbooks ni proceso de respuesta a incidentes operativo; la trazabilidad de sincronizaciones offline y sus conflictos aún no está implementada. |
| Motivo | Depende de 0.8 (observabilidad, auditoría y respuesta a incidentes). |
| Tratamiento | Mitigar: implementar auditoría, observabilidad, alertas y respuesta a incidentes en 0.8, con pruebas de detección y operación. |
| Controles compensatorios | Ninguno operativo en esta etapa. |
| Fase de cierre | 0.8 |
| Propietario | @programadorkevinsvega-sys |
| Condición de revisión | Si se exponen superficies productivas antes de completar 0.8 |

### RR-006 — DDoS, abuso de APIs, scraping y exportaciones (DS-01, DS-04, D-04)

| Campo | Valor |
|---|---|
| ID amenazas | DS-01, DS-04, D-04 |
| Descripción | No existe WAF, rate limiting, cuotas anti-scraping ni protección DDoS configurada en ningún BFF; las exportaciones y reportes tampoco tienen límites de volumen verificados. |
| Motivo | Depende de 0.7 (infraestructura y red), de la existencia de BFF desplegados y de los módulos de reportes/exportación. |
| Tratamiento | Mitigar: diseñar y desplegar WAF, límites, paginación, cuotas de exportación y protección DDoS en 0.7 y antes de exponer BFF; mantenerlos sin exposición pública hasta verificar. |
| Controles compensatorios | No hay BFF desplegado públicamente en esta etapa. |
| Fase de cierre | 0.7 y Fase 1 (despliegue inicial de BFF) |
| Propietario | @programadorkevinsvega-sys |
| Condición de revisión | Antes de exponer cualquier BFF a tráfico externo |

### RR-007 — Revisión independiente no disponible en modelo solo-maintainer

| Campo | Valor |
|---|---|
| ID amenazas | E-05 (riesgo organizativo; no equivale a una vulnerabilidad técnica del workflow documental) |
| Descripción | El proyecto tiene un único mantenedor. No existe una segunda persona que pueda realizar revisión humana independiente; no se simula esa aprobación. |
| Motivo | Restricción organizativa conocida y aceptada para el estado actual del proyecto. |
| Tratamiento | Mitigar parcialmente mediante PR obligatorio, revisión propia estructurada, CI y Ruleset; no simular revisión independiente ni declarar eliminado el riesgo organizativo. Reevaluar al incorporar un segundo mantenedor. |
| Controles compensatorios | PR obligatorio; revisión propia estructurada; CI obligatorio; Ruleset activo; resolución de conversaciones; bloqueo de force-push/borrado; bypass vacío; evidencia del diff y checks. |
| Fase de cierre | Al incorporar un segundo colaborador autorizado con capacidad real de revisión. No bloquea por sí solo la operación actual mientras los controles compensatorios se mantengan. |
| Propietario | @programadorkevinsvega-sys |
| Condición de revisión | Cada cambio sensible y cada modificación del Ruleset; además, inmediatamente al incorporar otro colaborador. |
| Estado | Riesgo organizativo conocido; controles compensatorios verificados en PR #59 y Ruleset `protect-main` (ID 28057956): PR obligatorio, dos checks requeridos, conversaciones resueltas, force-push/borrado bloqueados, bypass vacío; 0 aprobaciones y revisión de Code Owners desactivada por diseño. Reevaluar al incorporar un segundo colaborador autorizado. |

---

### RR-008 — Dispositivos POS y operación offline

| Campo | Valor |
|---|---|
| ID amenazas | S-06, T-06, R-04, D-08, DS-06, E-08, DOM-06, DOM-07 |
| Descripción | No existe todavía implementación verificada de enrolamiento/revocación de dispositivos, protección del almacenamiento local, integridad de cola, sincronización idempotente ni reconciliación de conflictos offline. |
| Motivo | El diseño offline-first se implementará en 0.10 y las capacidades transversales de identidad, validación, infraestructura y auditoría dependen de 0.4, 0.5, 0.7 y 0.8. |
| Tratamiento | Mitigar: implementar enrolamiento/revocación, protección local, integridad, idempotencia y reconciliación offline conforme a la política 0.5 y las fases 0.4/0.5/0.7/0.8/0.10; no habilitar sincronización productiva antes de las pruebas. |
| Controles compensatorios | No declarar el dispositivo autoridad de tenant, permisos, precios ni estado final; limitar datos locales y no habilitar sincronización productiva antes de los controles. Son requisitos de diseño, no controles técnicos ya desplegados. |
| Fase de cierre | 0.4, 0.5, 0.7, 0.8 y 0.10; pruebas de flujo en las fases funcionales correspondientes. |
| Propietario | @programadorkevinsvega-sys |
| Condición de revisión | Antes de habilitar almacenamiento local con datos reales, enrolamiento o sincronización de ventas. |

### RR-009 — Backups, almacenamiento de objetos y recuperación

| Campo | Valor |
|---|---|
| ID amenazas | T-04, DS-03, T-08, D-09, D-10, DS-07 |
| Descripción | Cifrado, aislamiento, permisos, integridad, validación de archivos y restauración de backups/objetos no están implementados ni probados en entornos reales. |
| Motivo | Depende del diseño de datos, infraestructura, almacenamiento y operación de recuperación. |
| Tratamiento | Mitigar: implementar cifrado, aislamiento, retención, integridad y restauración probada en las fases asignadas; no almacenar datos reales ni considerar réplicas como backups. |
| Controles compensatorios | No almacenar datos reales ni exponer buckets/objetos/backups públicamente; no considerar réplicas como backup. |
| Fase de cierre | 0.6, 0.7, 0.8, 0.9 y 10.7 según activo. |
| Propietario | @programadorkevinsvega-sys |
| Condición de revisión | Antes de almacenar archivos o datos persistentes reales y antes de cualquier despliegue productivo. |

### RR-010 — Uso de IA y herramientas externas

| Campo | Valor |
|---|---|
| ID amenazas | D-11, E-09, DS-04 (parcial) |
| Descripción | No existe todavía política técnica implementada para minimización de datos enviados a IA, aislamiento de contexto, permisos de herramientas, retención, prompt injection ni aprobación de acciones sensibles. |
| Motivo | Las integraciones de IA y sus proveedores se incorporarán solo cuando exista caso de uso, evaluación y contrato aprobados. |
| Tratamiento | Evitar temporalmente la exposición: no habilitar proveedores, modelos ni herramientas IA con datos o capacidad de acción hasta aprobar evaluación, contrato, minimización y controles técnicos. |
| Controles compensatorios | No enviar secretos, PAN, datos sensibles ni información de tenant a herramientas/modelos externos sin autorización, evaluación del proveedor y controles contractuales/técnicos. |
| Fase de cierre | Antes de cada integración IA; 0.3 define requisitos, y las fases de integración ejecutan controles. |
| Propietario | @programadorkevinsvega-sys |
| Condición de revisión | Antes de habilitar cualquier proveedor, agente o herramienta con acceso a datos o acciones. |

### RR-011 — Aislamiento e integridad de caché Redis

| Campo | Valor |
|---|---|
| ID amenazas | T-07 |
| Descripción | Las claves, namespaces, invalidación y pruebas de aislamiento de caché no están implementadas ni verificadas. |
| Motivo | Depende de Redis, ownership por módulo, autorización y estrategia de caché distribuida. |
| Tratamiento | Mitigar: definir namespaces por tenant/alcance, invalidación segura y pruebas de aislamiento al implementar Redis y autorización; no cachear datos sensibles hasta verificar. |
| Controles compensatorios | Redis no es fuente autoritativa ni mecanismo de autorización; no reutilizar entradas entre tenants/alcances. |
| Fase de cierre | 0.6 y 0.7; pruebas de aislamiento en las fases de implementación. |
| Propietario | @programadorkevinsvega-sys |
| Condición de revisión | Antes de cachear respuestas con datos de usuario, tenant o permisos. |

### RR-012 — Identidad de servicios y seguridad de mensajería

| Campo | Valor |
|---|---|
| ID amenazas | S-02, S-04, S-05, T-03, DS-05 |
| Descripción | Identidades de servicio, mTLS, ACL/subjects NATS, validación de callbacks y protección de replay no están implementados ni probados. |
| Motivo | Depende de identidad, infraestructura, mensajería y contratos de eventos. |
| Tratamiento | Mitigar: implementar identidad de servicios, mTLS, ACL de mensajería, validación de callbacks y protección contra replay antes de conectar procesos o aceptar eventos externos. |
| Controles compensatorios | No exponer endpoints administrativos ni subjects amplios; no procesar eventos externos sin validación e idempotencia. |
| Fase de cierre | 0.4, 0.6, 0.7 y fases de integración con proveedores. |
| Propietario | @programadorkevinsvega-sys |
| Condición de revisión | Antes de conectar procesos, publicar eventos o aceptar callbacks externos. |

### RR-013 — Cadena de suministro y despliegue

| Campo | Valor |
|---|---|
| ID amenazas | T-05, D-05 (parcial), E-05 (técnico) |
| Descripción | Gitleaks, el workflow documental, el Ruleset de `main`, las restricciones de Actions, secret scanning/push protection, las alertas de vulnerabilidades y Dependabot están activos. El workflow `supply-chain.yml` incorpora SCA con `cargo-deny`, SBOM CycloneDX por crate y atestaciones de procedencia/SBOM con `actions/attest` en `main`; la primera ejecución en `main` se verificó en el run 50855207319 (commit `a7fb7cc`) y las atestaciones de procedencia y SBOM de los cuatro binarios se verificaron con `gh attestation verify`. Faltan la incorporación de sus checks al Ruleset, runner de despliegue aislado y environment productivo protegido. |
| Motivo | El pipeline ya construye binarios release y emite atestaciones keyless sin secretos, pero no publica imágenes ni artefactos en un registro ni despliega. La gobernanza de repositorio de 0.2 no sustituye controles de despliegue productivo. |
| Tratamiento | Mitigar: mantener y reverificar SCA/SBOM/atestaciones, hacer obligatorios los checks aplicables y ampliar el pipeline con publicación inmutable y despliegues protegidos antes de publicar o desplegar artefactos. |
| Controles compensatorios | PR obligatorio y checks requeridos en `protect-main`; workflows con `contents: read`; `supply-chain.yml` con `cargo-deny` 0.22.3, `deny.toml`, `cargo-cyclonedx` 0.5.10 y `actions/attest` fijado por SHA; `attest` solo en `main` con `id-token: write` y `attestations: write`; sin secretos; primera ejecución en `main` verificada (run 50855207319) y atestaciones de los cuatro binarios verificadas con `gh attestation verify`; Gitleaks; Actions restringido a GitHub-owned con pinning SHA; secret scanning/push protection; Dependabot alerts/security updates/version updates. La prueba 0.2 confirmó que GitHub no impone automáticamente permisos mínimos por workflow: la revisión propia estructurada del diff debe rechazar `write-all` u otros excesos. |
| Fase de cierre | 0.2 para gobernanza y cadena de suministro de build (parcial); 0.7 y 10.5/F.6 para publicación, despliegue y verificación previa a producción. |
| Propietario | @programadorkevinsvega-sys |
| Condición de revisión | Antes de generar/publicar imágenes, artefactos o desplegar a staging/producción. |

### RR-014 — Integridad y autorización de operaciones de pago

| Campo | Valor |
|---|---|
| ID amenazas | D-06, DOM-03 |
| Descripción | El flujo PSP, tokenización, autorización de reversos/anulaciones y pruebas de integridad financiera no están implementados ni certificados. |
| Motivo | Depende de las fases de pagos/caja y de la integración con proveedor seleccionado. |
| Tratamiento | Evitar temporalmente el procesamiento financiero real: no procesar pagos ni ejecutar reversos reales hasta implementar y probar integración PSP, tokenización, autorización e idempotencia. |
| Controles compensatorios | No almacenar PAN ni datos completos de tarjeta; no marcar pagos como confirmados por callback no verificado; no permitir anulación sin autorización. |
| Fase de cierre | Fase 2 y fases de caja/pagos; preparación de cumplimiento antes de producción. |
| Propietario | @programadorkevinsvega-sys |
| Condición de revisión | Antes de procesar pagos reales o almacenar tokens/datos financieros. |

### RR-015 — Disponibilidad de PostgreSQL y límites de recursos

| Campo | Valor |
|---|---|
| ID amenazas | DS-02 |
| Descripción | Los pools, circuit breakers, timeouts y límites reales aún no están implementados ni dimensionados. |
| Motivo | Depende de la implementación de PostgreSQL y de pruebas de carga/degradación. |
| Tratamiento | Mitigar: dimensionar y configurar pools, límites, timeouts, circuit breakers y pruebas de carga/degradación antes de habilitar concurrencia productiva. |
| Controles compensatorios | No exponer el servicio ni aceptar tráfico productivo sin límites y pruebas; el diseño de pooling no equivale a configuración ejecutada. |
| Fase de cierre | 0.6, 0.7 y pruebas de carga/operación. |
| Propietario | @programadorkevinsvega-sys |
| Condición de revisión | Antes de habilitar tráfico concurrente o cargas productivas. |

### RR-016 — Integridad de precios, inventario y versión de recetas (DOM-01, DOM-02, DOM-05)

| Campo | Valor |
|---|---|
| ID amenazas | DOM-01, DOM-02, DOM-05 |
| Descripción | No existen controles implementados que restrinjan cambios de precios o ajustes de inventario a roles autorizados con auditoría, ni versionado inmutable de recetas con historial de cambios. |
| Motivo | Requiere RBAC/ABAC y auditoría en 0.4/0.8, además de la implementación funcional de CATALOG en 2.1, INVENTORY en 4.1 y PRODUCTION en 4.2. |
| Tratamiento | Mitigar: implementar autorización en el módulo propietario, registro de actor/valor anterior/valor nuevo en AUDIT y recetas versionadas con historial inmutable antes de habilitar esas operaciones en producción. |
| Controles compensatorios | No existen superficies funcionales desplegadas; no se habilitan cambios de precio, ajustes de inventario ni edición de recetas productivas hasta contar con autorización, auditoría y pruebas. |
| Fase de cierre | 0.4, 0.8, 2.1, 4.1 y 4.2; pruebas en las fases funcionales correspondientes. |
| Propietario | @programadorkevinsvega-sys |
| Condición de revisión | Antes de habilitar CATALOG, INVENTORY o PRODUCTION para datos reales; revisar si cambia el modelo de roles o auditoría. |

## Trazabilidad de amenazas a riesgos residuales

La tabla relaciona cada riesgo con las mismas amenazas declaradas en su sección. Un riesgo puede cubrir varias amenazas y una amenaza puede aparecer en más de un riesgo cuando participa de varios controles o fases.

| Riesgo | Amenazas cubiertas |
|---|---|
| RR-001 | S-01, S-03, E-06, E-07 |
| RR-002 | D-01, D-02, E-01, E-02, E-04, DOM-04, DOM-07 |
| RR-003 | T-01, T-02, E-03, D-07 |
| RR-004 | D-05 |
| RR-005 | R-01, R-02, R-03, R-04, D-03 |
| RR-006 | DS-01, DS-04, D-04 |
| RR-007 | E-05 |
| RR-008 | S-06, T-06, R-04, D-08, DS-06, E-08, DOM-06, DOM-07 |
| RR-009 | T-04, DS-03, T-08, D-09, D-10, DS-07 |
| RR-010 | D-11, E-09, DS-04 |
| RR-011 | T-07 |
| RR-012 | S-02, S-04, S-05, T-03, DS-05 |
| RR-013 | T-05, D-05, E-05 |
| RR-014 | D-06, DOM-03 |
| RR-015 | DS-02 |
| RR-016 | DOM-01, DOM-02, DOM-05 |

## Riesgos cerrados

| ID | Descripción breve | Fecha de cierre | Evidencia |
|---|---|---|---|
| — | No hay riesgos cerrados en esta versión | — | — |
