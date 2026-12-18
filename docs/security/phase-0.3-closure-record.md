# Cierre documental de subfase 0.3 — modelo de amenazas y requisitos de seguridad

**Estado:** evidencia completa y verificada; integración en `main` mediante [PR #66](https://github.com/programadorkevinsvega-sys/sistema-restaurante-all/pull/66).
**Alcance:** consolidación y auditoría documental del modelo de amenazas, matriz de controles, riesgos residuales, baseline por proceso y tabletop de escenarios; no implementación técnica.
**Fecha de auditoría:** 2026-12-18.
**Regla de SQL:** no se modifican, crean, mueven ni ejecutan migraciones, schemas, roles, tablas, políticas o consultas.

## 1. Resultado de la auditoría

Los cinco entregables de 0.3 existen y quedan trazables entre sí:

- Modelo de amenazas con 52 amenazas STRIDE y de dominio, activos, actores, fronteras de confianza y superficies de dispositivo POS, operación offline, proveedores y herramientas de IA.
- Matriz amenaza/control/fase/ADR/estado/evidencia con 59 filas de control y un catálogo de criterios que cubre las 52 amenazas.
- Registro de 16 riesgos residuales abiertos, con propietario, tratamiento, fase de cierre y condición de revisión; todas las amenazas tienen al menos un riesgo trazable y las 45 amenazas altas o críticas tienen riesgo residual asignado.
- Baseline de seguridad por proceso para los cuatro procesos, workers/consumidores, clientes POS/offline y superficies de datos, caché, backups, objetos e IA.
- Registro tabletop con TT-01 a TT-08 revisados y aprobados por el propietario del producto el 2026-11-25; no sustituye pruebas técnicas.

La auditoría corrigió los siguientes huecos de trazabilidad:

1. Se creó `RR-016` para DOM-01, DOM-02 y DOM-05, que tenían control asignado pero no riesgo residual trazable.
2. Se alinearon las secciones de riesgo con la tabla de trazabilidad: DOM-04 y DOM-07 en `RR-002`, R-04 en `RR-005`, D-04 en `RR-006`, DS-03 en `RR-009`, y E-05 en `RR-007`; la tabla ahora usa una fila por riesgo para evitar asociaciones ambiguas.
3. Se concretaron fases de implementación en la matriz, corrigiendo en particular DOM-05 a 4.2, DOM-06 a fases funcionales concretas y varias asignaciones a subfases verificables del plan maestro.
4. Se añadieron ADR-0015 y ADR-0018 a las referencias normativas del modelo de amenazas y se explicitaron las fronteras de dispositivo POS y de proveedores/IA.
5. Se añadió el validador `scripts/docs/check_phase_0_3_security.py` y su ejecución obligatoria en el workflow documental.
6. Se documentó que el tabletop cubre directamente 25 de las 52 amenazas en 8 escenarios; las 27 restantes permanecen en la matriz y en los riesgos y no se declaran validadas por el ejercicio.

No se implementaron controles ni se declaró `Verificado` ningún control. Los únicos estados activos de 0.2 son los ya verificados en su cierre y no sustituyen pruebas técnicas de las subfases de implementación.

## 2. Entregables y evidencia

| Entregable | Artefacto principal | Evidencia |
|---|---|---|
| Modelo de amenazas versionado | [threat-model.md](./threat-model.md) | 52 amenazas, activos, actores, fronteras y amenazas de dominio; versión 1.2 |
| Matriz amenaza/control/fase/prueba/evidencia | [threat-control-matrix.md](./threat-control-matrix.md) | 59 filas de control, 52 amenazas cubiertas, criterios de prueba y estados sin sobredeclaración; versión 1.3 |
| Registro de riesgos residuales | [residual-risk-register.md](./residual-risk-register.md) | 16 riesgos abiertos con propietario, tratamiento, fase y revisión; trazabilidad completa; versión 1.5 |
| Baseline de seguridad por proceso | [security-baseline-per-process.md](./security-baseline-per-process.md) | Controles transversales y por los cuatro procesos, workers, POS/offline, datos, backups, objetos e IA; versión 1.3 |
| Registro de escenarios y revisión de escritorio | [threat-tabletop-exercise.md](./threat-tabletop-exercise.md) | TT-01 a TT-08 aprobados; cobertura y límites documentados; versión 1.2 |
| Validación automatizada de 0.3 | [check_phase_0_3_security.py](../../scripts/docs/check_phase_0_3_security.py); [workflow documental](../../.github/workflows/documentation-security.yml) | Verifica amenazas, controles, criterios, riesgos, trazabilidad, baseline, escenarios y evidencias |

## 3. Criterios verificables

| Criterio | Resultado | Evidencia |
|---|---|---|
| Todas las superficies críticas tienen amenazas y controles asignados | Cumplido documentalmente | 52 amenazas con al menos un control y un criterio en la matriz; superficies de procesos, datos, mensajería, almacenamiento, POS/offline, proveedores e IA |
| No hay amenazas altas/críticas sin control asignado y riesgo residual trazable | Cumplido documentalmente | 13 críticas y 32 altas; todas con control y riesgo residual; 52/52 amenazas trazadas en la tabla por riesgo |
| No se declara verificado ningún control sin evidencia reproducible | Cumplido | No hay estados `Verificado`; estados `Implementado` y `En implementación` tienen evidencia; los límites 0.2 permanecen abiertos |
| Matriz trazable a fases y subfases concretas del plan maestro | Cumplido | Fases corregidas a subfases verificables; el validador rechaza referencias genéricas como “Fase 2” o “fases funcionales” |
| Baseline por proceso y superficies críticas | Cumplido | Secciones para Admin Platform Backend, Admin BFF, Public BFF, Public Backend, workers, POS/offline y datos/caché/backups/objetos/IA |
| Revisión tabletop registrada con detección, contención, evidencia, recuperación y brechas | Cumplido con límite | 8/8 escenarios aprobados y completos en secciones 2–3; cobertura directa de 25 amenazas; no es prueba técnica ni cobertura exhaustiva |
| Evidencia reproducible de las correcciones documentales | Cumplido | Validador local OK; `markdownlint`, enlaces, ownership y `git diff --check`; CI del PR #66 en verde en el job documental que ejecuta el validador de 0.3 |

## 4. Validación ejecutada

Validación local:

- `python3 scripts/docs/check_phase_0_3_security.py`: `OK (52 threats: 13 critical, 32 high; 59 controls; 16 residual risks; 8 tabletop scenarios; 25 threats exercised)`.
- `npx --yes markdownlint-cli2@0.17.2 --config .markdownlint-cli2.jsonc <archivos cambiados>`: sin errores.
- `python3 scripts/docs/check_markdown_links.py --base-ref origin/main --head-ref HEAD`: sin enlaces locales ni anclas rotas.
- `python3 scripts/docs/check_phase_0_1_ownership.py`: sin regresiones de 0.1.
- `git diff --check`: sin errores de espacios ni conflictos.

El CI del [PR #66](https://github.com/programadorkevinsvega-sys/sistema-restaurante-all/pull/66) ejecutó el validador de 0.3 dentro del check obligatorio `Markdown and secret validation` y el check `Format, check and test Cargo workspace`, ambos en verde: [job documental](https://github.com/programadorkevinsvega-sys/sistema-restaurante-all/actions/runs/50202353327/job/154826516687) y [job Rust](https://github.com/programadorkevinsvega-sys/sistema-restaurante-all/actions/runs/50202353932/job/154826518473).

## 5. Límites y riesgos residuales

1. El cierre es documental. No acredita autenticación, autorización, RLS, mTLS, mensajería, caché, backups, restauraciones, almacenamiento de objetos ni controles de IA implementados.
2. `RR-001` a `RR-016` permanecen abiertos con tratamiento y fase de cierre; `RR-007` (revisión independiente) y `RR-013` (SCA/SBOM/procedencia/firma y despliegue) no se cierran por este documento.
3. El tabletop tiene 8 escenarios aprobados y referencia 25 amenazas; 27 amenazas no tienen escenario directo y conservan sus criterios en la matriz. No se declara cobertura total ni simulación técnica.
4. Los límites verificados en 0.2 siguen vigentes: patrones no proveedor y validity checks deshabilitados, MFA no verificable por API y workflows con permisos excesivos no bloqueados automáticamente.
5. Las pruebas técnicas del catálogo se convertirán en pruebas automatizadas o evidencia en las subfases de implementación asignadas (0.4–0.10 y fases funcionales).
6. Cualquier cambio futuro de superficies, actores, proveedores, ADR o controles requiere actualizar modelo, matriz, riesgos y, si corresponde, tabletop.

## 6. Trazabilidad

- [Plan maestro de ejecución](../planning/master-execution-plan.md), subfase 0.3.
- [Índice de arquitectura](../architecture/README.md).
- [Modelo de amenazas](./threat-model.md).
- [Matriz amenaza/control](./threat-control-matrix.md).
- [Riesgos residuales](./residual-risk-register.md).
- [Baseline por proceso](./security-baseline-per-process.md).
- [Tabletop](./threat-tabletop-exercise.md).
- [ADR-0020](../adr/0020-integral-security-and-defense-in-depth.md) a [ADR-0027](../adr/0027-secure-file-document-and-object-storage-handling.md); [ADR-0011](../adr/0011-password-hashing-and-authentication-security.md), [ADR-0015](../adr/0015-integrated-observability-platform.md), [ADR-0018](../adr/0018-privacy-data-retention-legal-terms-and-cookie-consent.md) y [ADR-0019](../adr/0019-input-validation-and-data-integrity.md).
- [Cierre documental de 0.1](../architecture/phase-0.1-closure-record.md) y [cierre documental de 0.2](../engineering/phase-0.2-closure-record.md).
- [Validador de 0.3](../../scripts/docs/check_phase_0_3_security.py) y [workflow documental](../../.github/workflows/documentation-security.yml).
- PR de cierre de 0.3: [#66](https://github.com/programadorkevinsvega-sys/sistema-restaurante-all/pull/66).

## 7. Prohibiciones y límites de este cierre

- No crear ni modificar código de producto, crates, Protobuf, endpoints, SQL, migraciones, roles, schemas, tablas o infraestructura.
- No habilitar proveedores, pagos, IA, sincronización offline ni accesos productivos por el cierre documental.
- No marcar controles como implementados o verificados sin evidencia reproducible en su subfase.
- No presentar el tabletop como pentest, auditoría independiente ni prueba de eficacia operativa.
