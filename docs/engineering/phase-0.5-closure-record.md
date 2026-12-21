# Cierre documental de subfase 0.5 — política transversal de validación de entradas

**Estado:** auditoría documental completada; entregables originales integrados en `main` mediante [PR #37](https://github.com/programadorkevinsvega-sys/sistema-restaurante-all/pull/37) (commit `1370c0e`, 2026-11-25); cierre y auditoría actuales integrados mediante [PR #71](https://github.com/programadorkevinsvega-sys/sistema-restaurante-all/pull/71).\
**Alcance:** consolidación y auditoría documental de la política transversal de validación de entradas; no implementación técnica.\
**Fecha de auditoría:** 2026-12-21.\
**Regla de SQL:** no se modifican, crean, mueven ni ejecutan migraciones, schemas, roles, tablas, políticas o consultas.

## 1. Resultado de la auditoría

La subfase 0.5 queda **cerrada documentalmente**. Los cinco entregables existen y son coherentes con ADR-0019 Accepted y con la especificación técnica de validación:

- Catálogo de reglas y formatos por tipo de dato, incluyendo primitivos, compuestos, dominio, archivos, filtros/paginación, mensajería/workers e importaciones/proveedores.
- Plantilla de contrato de entrada por operación con normalización explícita, límites de recursos, parámetros de consulta, errores y pruebas negativas.
- Catálogo de errores públicos estables con mapeo HTTP/gRPC y códigos distinguibles para estructura, semántica, dominio, estado, límites, autorización, archivos, mensajería e internos.
- Checklist de revisión aplicable antes de aprobar cualquier PR que exponga una frontera de entrada.
- Matriz de 60 casos negativos mínimos y áreas de fuzz/property testing.

La política cubre todas las fronteras y tipos de entrada del ámbito: frontend (solo experiencia, nunca control de seguridad), Admin BFF, Public BFF, frontera backend/gRPC, aplicación, dominio, persistencia, workers, consumidores NATS/JetStream, Outbox/Inbox, importaciones, proveedores y almacenamiento de archivos. La autorización y la validación de estado permanecen como controles separados de la validación sintáctica y semántica.

La auditoría corrigió los siguientes huecos de coherencia:

1. Se unificó el tratamiento de mass assignment: los campos conocidos de solo servidor se rechazan con 400 `validation.readonly_field` y los campos no declarados con 400 `validation.unknown_field`; ninguno se ignora en escrituras HTTP salvo extensión documentada. Se alinearon la plantilla, el checklist, la matriz de pruebas negativas y los casos `NEG-T-02` y `NEG-M-01` a `NEG-M-05` de 0.4.
2. Se corrigieron inconsistencias de códigos y estados HTTP entre catálogo y matriz: duplicados de colección `422 validation.duplicate`, overflow y rango `422 validation.range.max`, y `page_size` fuera de rango rechazado con `422 validation.range.max` sin truncamiento.
3. Se añadió el código estable `validation.depth` (400) para profundidad excesiva de objetos o filtros y se actualizaron los casos correspondientes.
4. Se alineó `file.type_not_allowed` con el mapeo de tipo no admitido de ADR-0019: HTTP 415 e `INVALID_ARGUMENT` en gRPC.
5. Se completó el catálogo con reglas para archivos y contenido binario, filtros/orden/paginación/cursores, eventos/Outbox/Inbox/workers e importaciones/respuestas de proveedores.
6. Se añadieron a la plantilla las secciones de normalización por campo, parámetros de consulta y límites de recursos; el ejemplo de creación de producto ahora rechaza `tenant_id` y `created_at` en lugar de ignorarlos.
7. Se amplió la matriz de 54 a 60 casos negativos con mensajería/workers, respuestas de proveedores, importaciones y normalización prohibida en valores opacos; se añadió el área de fuzz para respuestas de proveedores e importaciones.
8. Se corrigió la fase de inicio de implementación: la política aplica desde la primera subfase que exponga endpoints o consumidores (1.1 PLATFORM, 1.2 ORGANIZATION y 1.3 IDENTITY en adelante), no solo desde 1.3.
9. Se actualizó `RR-003` para distinguir la política documental cerrada de la implementación y pruebas técnicas pendientes, y se añadió trazabilidad de la política en la matriz de controles.
10. Se incorporó el validador `scripts/docs/check_phase_0_5_validation.py` al workflow documental.

No se implementaron validadores, middleware, DTO, tipos de error, contratos OpenAPI/Protobuf, pruebas técnicas, SQL ni infraestructura. No se declaró ningún control de 0.5 como implementado o verificado.

## 2. Entregables y evidencia

| Entregable | Artefacto principal | Evidencia |
|---|---|---|
| Catálogo de reglas y formatos | [validation-rules-catalog.md](./validation-rules-catalog.md) | Tipos primitivos, compuestos, dominio, archivos, filtros/orden/paginación, mensajería/workers e importaciones/proveedores; versión 1.1 |
| Plantilla de contrato de entrada | [input-contract-template.md](./input-contract-template.md) | Estructura por operación con normalización, límites, consultas, errores y ejemplo de CATALOG; versión 1.1 |
| Catálogo de errores públicos | [public-error-catalog.md](./public-error-catalog.md) | Códigos estables HTTP/gRPC, estructura de error y reglas de no filtración; versión 1.1 |
| Checklist de revisión | [validation-review-checklist.md](./validation-review-checklist.md) | Contrato, validación estructural/sintáctica, dominio/estado, recursos, errores, mensajería, observabilidad y pruebas; versión 1.1 |
| Matriz de pruebas negativas y fuzzing | [validation-negative-test-matrix.md](./validation-negative-test-matrix.md) | 60 casos `NEG-V-01` a `NEG-V-60`, protocolo de ejecución y áreas de fuzz/property testing; versión 1.1 |
| Especificación técnica | [input-validation-and-data-contracts.md](../architecture/input-validation-and-data-contracts.md) | Principios, fronteras, catálogo, errores, mensajería, pruebas y límites; enlaza los entregables 0.5 |
| Registro de cierre | `phase-0.5-closure-record.md` (este documento) | Resultado, correcciones, criterios, validación, límites y trazabilidad |
| Validación automatizada | [check_phase_0_5_validation.py](../../scripts/docs/check_phase_0_5_validation.py); [workflow documental](../../.github/workflows/documentation-security.yml) | Verifica entregables, enlaces, estados, códigos, casos negativos, mass assignment y trazabilidad |

## 3. Criterios verificables

| Criterio | Resultado | Evidencia |
|---|---|---|
| Todas las fronteras y tipos de entrada tienen política definida | Cumplido documentalmente | Especificación y catálogo cubren frontend, BFF, backend/gRPC, aplicación, dominio, persistencia, workers, eventos, importaciones, proveedores, archivos, URLs y consultas |
| El frontend nunca es la única validación | Cumplido documentalmente | Especificación, catálogo y checklist exigen revalidación en BFF, backend/gRPC, módulo propietario y consumidores |
| Los cinco entregables existen y son trazables | Cumplido | Tabla de entregables; enlaces en índice de arquitectura, plan maestro y ADR-0019/spec |
| Errores estables y seguros con mapeo HTTP/gRPC | Cumplido documentalmente | Catálogo público y matriz alineados; sin stack traces, SQL, secretos ni valores sensibles |
| Mass assignment rechazado por defecto en escrituras HTTP | Cumplido documentalmente | Plantilla, checklist, matriz y casos de 0.4 alineados con 400 `validation.readonly_field`/`validation.unknown_field` |
| Normalización explícita y no destructiva | Cumplido documentalmente | Catálogo, plantilla y caso `NEG-V-60`; prohibida en contraseñas, tokens, secretos, firmas, claves de idempotencia e IDs opacos |
| Filtros, orden, paginación y cursores con allowlists y límites | Cumplido documentalmente | Catálogo 4.6, checklist y casos `NEG-V-50` a `NEG-V-54` |
| Archivos, URLs, SSRF, importaciones y proveedores cubiertos | Cumplido documentalmente | Catálogo 4.2, 4.5 y 4.8; checklist y casos `NEG-V-36` a `NEG-V-43`, `NEG-V-58` y `NEG-V-59` |
| Eventos, workers, Outbox/Inbox e idempotencia cubiertos | Cumplido documentalmente | Catálogo 4.7, checklist y casos `NEG-V-44` a `NEG-V-46` y `NEG-V-55` a `NEG-V-57` |
| Autorización y estado separados de la validación | Cumplido documentalmente | Especificación, catálogo, checklist y casos de estado/concurrencia |
| No se declara implementación ni verificación sin evidencia | Cumplido | Entregables en estado de diseño aprobado; ADR-0019 sigue `Decisión aceptada; no implementada`; `RR-003` permanece abierto |
| Validación documental automatizada | Cumplido | Validador 0.5 ejecutado en CI documental |

## 4. Validación ejecutada

Validación local en la rama de cierre:

- `python3 scripts/docs/check_phase_0_5_validation.py`: `OK` (entregables, enlaces, estados, códigos, 60 casos negativos y trazabilidad).
- `npx --yes markdownlint-cli2@0.17.2 --config .markdownlint-cli2.jsonc <archivos Markdown cambiados>`: sin errores.
- `python3 scripts/docs/check_markdown_links.py --base-ref origin/main --head-ref HEAD`: sin enlaces locales ni anclas rotas.
- `python3 scripts/docs/check_phase_0_1_ownership.py`: sin regresiones de 0.1.
- `python3 scripts/docs/check_phase_0_3_security.py`: sin regresiones de 0.3.
- `python3 scripts/docs/check_phase_0_4_security.py`: sin regresiones de 0.4.
- `git diff --check`: sin errores de espacios ni conflictos.

El CI del PR #71 ejecutará el validador de 0.5 dentro del check obligatorio `Markdown and secret validation`; el resultado se registrará en el PR y en la evidencia de integración.

## 5. Límites y riesgos residuales

1. El cierre es documental. No acredita validadores, middleware, DTO, manejo de errores, contratos generados, pruebas negativas, fuzz testing ni controles desplegados.
2. `RR-003` permanece abierto: la política está definida, pero su implementación y pruebas técnicas corresponden a las fases funcionales desde 1.1 PLATFORM, 1.2 ORGANIZATION y 1.3 IDENTITY, y a cada módulo cuando exponga operaciones.
3. Los límites numéricos concretos (longitudes, rangos, cardinalidades, profundidades, tamaños, timeouts, cuotas) se definen y dimensionan por contrato y operación; este cierre no fija valores universales.
4. La política no selecciona bibliotecas, frameworks ni middleware; esa selección se realiza al implementar, verificando mantenimiento, seguridad y compatibilidad con el workspace real.
5. Los casos negativos y áreas de fuzz son criterios de diseño; no se declara que estén automatizados o ejecutados. Las pruebas deben ejecutarse contra la frontera real, no solo contra mocks.
6. Los casos de autorización, sesión, step-up y soporte de 0.4 siguen siendo diseño; la actualización de mass assignment no los convierte en pruebas ejecutadas.
7. La política no sustituye autorización, aislamiento multi-tenant, RLS, parametrización SQL, codificación de salida, análisis antimalware, cuarentena ni restricciones de integridad de persistencia.

## 6. Decisiones y dependencias habilitadas

- El cierre documental de 0.5 satisface la puerta documental: política y checklist disponibles antes de implementar el primer endpoint o consumidor.
- Habilita aplicar la política en 1.1 PLATFORM, 1.2 ORGANIZATION, 1.3 IDENTITY y las fases funcionales posteriores, sin autorizar por ello implementación no planificada.
- Cada operación completará una instancia de la plantilla con límites concretos, errores esperados y pruebas negativas antes de implementarse.
- Cualquier nueva frontera, tipo de entrada, código de error o excepción de normalización requiere actualizar los entregables y el checklist en el mismo PR.
- No se requiere un ADR nuevo para esta auditoría: no cambia decisiones arquitectónicas aceptadas.

## 7. Trazabilidad

- [Plan maestro de ejecución](../planning/master-execution-plan.md), subfase 0.5.
- [Índice de arquitectura](../architecture/README.md).
- [Especificación de validación de entradas y contratos de datos](../architecture/input-validation-and-data-contracts.md).
- [Catálogo de reglas y formatos](./validation-rules-catalog.md).
- [Plantilla de contrato de entrada](./input-contract-template.md).
- [Catálogo de errores públicos](./public-error-catalog.md).
- [Checklist de revisión de validación](./validation-review-checklist.md).
- [Matriz de pruebas negativas y fuzzing](./validation-negative-test-matrix.md).
- [ADR-0019](../adr/0019-input-validation-and-data-integrity.md); [ADR-0027](../adr/0027-secure-file-document-and-object-storage-handling.md); [ADR-0025](../adr/0025-api-abuse-bots-ddos-and-data-exfiltration-protection.md).
- [Riesgos residuales](../security/residual-risk-register.md), `RR-003`.
- [Matriz amenaza/control](../security/threat-control-matrix.md), controles T-02, T-04, D-07, DS-03, E-03 y DS-06.
- [Casos negativos de autorización](../security/authorization-negative-cases.md), mass assignment alineado con 0.5.
- [Validador de 0.5](../../scripts/docs/check_phase_0_5_validation.py) y [workflow documental](../../.github/workflows/documentation-security.yml).
- Entregables originales: PR [#37](https://github.com/programadorkevinsvega-sys/sistema-restaurante-all/pull/37), commit `1370c0e`.
- Cierre y auditoría actuales: PR [#71](https://github.com/programadorkevinsvega-sys/sistema-restaurante-all/pull/71).

## 8. Prohibiciones y límites de este cierre

- No crear ni modificar código de producto, crates, DTO, middleware, contratos OpenAPI/Protobuf, endpoints, consumidores o tests de producto por el mero cierre documental.
- No modificar ni ejecutar SQL, migraciones, schemas, roles, tablas, políticas o consultas.
- No declarar implementados, ejecutados ni verificados controles, pruebas o validadores que solo están especificados.
- No fijar límites numéricos universales sin dimensionamiento por contrato.
- No debilitar autorización, aislamiento multi-tenant, RLS, parametrización SQL ni codificación de salida invocando la validación de entradas.
