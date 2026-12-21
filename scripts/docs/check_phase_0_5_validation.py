#!/usr/bin/env python3
"""Validate Phase 0.5 input-validation policy, artifacts and traceability."""

from __future__ import annotations

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
ENGINEERING = ROOT / "docs/engineering"
SECURITY = ROOT / "docs/security"
ARCHITECTURE = ROOT / "docs/architecture"

CATALOG = ENGINEERING / "validation-rules-catalog.md"
TEMPLATE = ENGINEERING / "input-contract-template.md"
ERRORS = ENGINEERING / "public-error-catalog.md"
CHECKLIST = ENGINEERING / "validation-review-checklist.md"
MATRIX = ENGINEERING / "validation-negative-test-matrix.md"
CLOSURE = ENGINEERING / "phase-0.5-closure-record.md"
SPEC = ARCHITECTURE / "input-validation-and-data-contracts.md"
PLAN = ROOT / "docs/planning/master-execution-plan.md"
ARCH_README = ARCHITECTURE / "README.md"
RISK_REGISTER = SECURITY / "residual-risk-register.md"
CONTROL_MATRIX = SECURITY / "threat-control-matrix.md"
AUTH_NEGATIVE = SECURITY / "authorization-negative-cases.md"
ADR_0019 = ROOT / "docs/adr/0019-input-validation-and-data-integrity.md"
WORKFLOW = ROOT / ".github/workflows/documentation-security.yml"
CHANGELOG = ROOT / "CHANGELOG.md"

DELIVERABLES = (CATALOG, TEMPLATE, ERRORS, CHECKLIST, MATRIX)
NEG_ID = re.compile(r"^\|\s*(NEG-V-\d{2})\s*\|", re.MULTILINE)


def read(path: Path, errors: list[str]) -> str:
    if not path.is_file():
        errors.append(f"missing required file: {path.relative_to(ROOT)}")
        return ""
    return path.read_text(encoding="utf-8")


def require(condition: bool, message: str, errors: list[str]) -> None:
    if not condition:
        errors.append(message)


def row_line(text: str, case_id: str) -> str:
    for line in text.splitlines():
        if line.startswith(f"| {case_id} |"):
            return line
    return ""


def main() -> int:
    errors: list[str] = []

    catalog = read(CATALOG, errors)
    template = read(TEMPLATE, errors)
    errors_doc = read(ERRORS, errors)
    checklist = read(CHECKLIST, errors)
    matrix = read(MATRIX, errors)
    closure = read(CLOSURE, errors)
    spec = read(SPEC, errors)
    plan = read(PLAN, errors)
    readme = read(ARCH_README, errors)
    risks = read(RISK_REGISTER, errors)
    controls = read(CONTROL_MATRIX, errors)
    auth_negative = read(AUTH_NEGATIVE, errors)
    adr_0019 = read(ADR_0019, errors)
    workflow = read(WORKFLOW, errors)
    changelog = read(CHANGELOG, errors)

    for path, text in (
        (CATALOG, catalog),
        (TEMPLATE, template),
        (ERRORS, errors_doc),
        (CHECKLIST, checklist),
        (MATRIX, matrix),
    ):
        name = path.relative_to(ROOT)
        require(
            "**Estado:** diseño aprobado — subfase 0.5" in text,
            f"{name}: expected approved design status for phase 0.5",
            errors,
        )
        require(
            "**Versión:** 1.1" in text,
            f"{name}: expected audited version 1.1",
            errors,
        )
        require(
            "**Fecha:** 2026-12-21" in text,
            f"{name}: expected audit date 2026-12-21",
            errors,
        )

    for marker in (
        "Cierre documental de subfase 0.5",
        "no implementación técnica",
        "60 casos",
        "RR-003",
        "PR #37",
        "PR #71",
        "2026-12-21",
        "No se implementaron validadores",
        "Decisión aceptada; no implementada",
    ):
        if marker == "Decisión aceptada; no implementada":
            continue
        require(marker in closure, f"closure record missing marker: {marker}", errors)

    for name in (
        "validation-rules-catalog.md",
        "input-contract-template.md",
        "public-error-catalog.md",
        "validation-review-checklist.md",
        "validation-negative-test-matrix.md",
        "phase-0.5-closure-record.md",
    ):
        require(name in closure, f"closure record does not list artifact: {name}", errors)

    require(
        "**Decisión aceptada; no implementada.**" in adr_0019,
        "ADR-0019 implementation status must remain accepted but not implemented",
        errors,
    )

    require(
        "### 0.5 — Política transversal de validación de entradas" in plan,
        "master plan missing phase 0.5 section",
        errors,
    )
    require(
        "Cierre documental de 0.5" in plan and "phase-0.5-closure-record.md" in plan,
        "master plan missing phase 0.5 closure link",
        errors,
    )
    require(
        "60 casos" in readme and "phase-0.5-closure-record.md" in readme,
        "architecture README missing phase 0.5 closure or 60-case count",
        errors,
    )
    for name in (
        "validation-rules-catalog.md",
        "input-contract-template.md",
        "public-error-catalog.md",
        "validation-review-checklist.md",
        "validation-negative-test-matrix.md",
        "phase-0.5-closure-record.md",
    ):
        require(
            f"../engineering/{name}" in readme,
            f"architecture README missing link to {name}",
            errors,
        )

    for name in (
        "validation-rules-catalog.md",
        "input-contract-template.md",
        "public-error-catalog.md",
        "validation-review-checklist.md",
        "validation-negative-test-matrix.md",
        "phase-0.5-closure-record.md",
    ):
        require(
            f"../engineering/{name}" in spec,
            f"input validation specification missing link to {name}",
            errors,
        )

    for marker in (
        "`validation.duplicate` | 422",
        "`validation.depth` | 400",
        "`validation.range.max` | 422",
        "`validation.readonly_field` | 400",
        "`validation.unknown_field` | 400",
        "`file.type_not_allowed` | 415",
        "`limit.payload_too_large` | 413",
        "`resource.wrong_tenant` | 403",
        "`resource.not_found` | 404",
    ):
        require(marker in errors_doc, f"public error catalog missing mapping: {marker}", errors)
    require(
        re.search(r"Ninguno se\s+ignora", errors_doc) is not None,
        "public error catalog must state that readonly/unknown fields are not ignored",
        errors,
    )

    found_ids = NEG_ID.findall(matrix)
    require(len(found_ids) == len(set(found_ids)), "negative test matrix has duplicate IDs", errors)
    expected_ids = {f"NEG-V-{index:02d}" for index in range(1, 61)}
    missing_ids = sorted(expected_ids - set(found_ids))
    require(not missing_ids, f"negative test matrix missing IDs: {missing_ids}", errors)

    expected_rows = {
        "NEG-V-21": ("422 `validation.range.max`",),
        "NEG-V-24": ("422 `validation.duplicate`",),
        "NEG-V-25": ("400 `validation.depth`",),
        "NEG-V-27": ("400 `validation.readonly_field`", "sin efecto"),
        "NEG-V-28": ("400 `validation.readonly_field`",),
        "NEG-V-29": ("400 `validation.readonly_field`",),
        "NEG-V-30": ("400 `validation.readonly_field`",),
        "NEG-V-31": ("400 `validation.readonly_field`",),
        "NEG-V-32": ("400 `validation.readonly_field`",),
        "NEG-V-40": ("415 `file.type_not_allowed`",),
        "NEG-V-43": ("415 `file.type_not_allowed`",),
        "NEG-V-50": ("422 `validation.range.max`", "sin truncado"),
        "NEG-V-53": ("400 `validation.depth`",),
        "NEG-V-55": ("cuarentena/DLQ",),
        "NEG-V-56": ("cuarentena/DLQ",),
        "NEG-V-57": ("Deduplicación",),
        "NEG-V-58": ("no se mapea ni persiste",),
        "NEG-V-59": ("sin escritura parcial",),
        "NEG-V-60": ("Se conserva exactamente",),
    }
    for case_id, markers in expected_rows.items():
        line = row_line(matrix, case_id)
        require(bool(line), f"negative test matrix missing row for {case_id}", errors)
        for marker in markers:
            require(marker in line, f"{case_id} missing expected outcome marker: {marker}", errors)
    require(
        "Ignorado" not in row_line(matrix, "NEG-V-27")
        and "Ignorado" not in row_line(matrix, "NEG-V-31"),
        "mass-assignment cases must not accept silent ignoring",
        errors,
    )
    for area in (
        "Parseo de JSON",
        "Parseo de Protobuf",
        "Cursores de paginación",
        "Parseo de archivos",
        "Expresiones de búsqueda",
        "Campos decimal",
        "Respuestas de proveedores e importaciones",
    ):
        require(
            f"| {area} |" in matrix,
            f"negative test matrix missing fuzz/property area: {area}",
            errors,
        )

    for marker in (
        "La validación no depende del frontend",
        "normalización es explícita",
        "validation.readonly_field",
        "rechazados con",
        "importaciones y respuestas de proveedores",
        "ordenamiento",
        "allowlists",
    ):
        require(marker in checklist, f"checklist missing marker: {marker}", errors)

    for marker in (
        "| Normalización |",
        "### Límites de recursos",
        "### Parámetros de consulta (si aplica)",
        "validation.readonly_field",
        "no se ignora",
        "Campo desconocido en body",
    ):
        require(marker in template, f"input contract template missing marker: {marker}", errors)
    require(
        "ignorado; usa contexto autenticado" not in template,
        "input contract template still says tenant_id is ignored",
        errors,
    )

    for marker in (
        "### 4.5 Archivo y contenido binario",
        "### 4.6 Filtros, orden, paginación y cursores",
        "### 4.7 Eventos, mensajes, Outbox/Inbox y workers",
        "### 4.8 Importaciones y respuestas de proveedores",
        "DNS rebinding",
        "nunca es autorización",
        "No se truncan",
    ):
        require(marker in catalog, f"validation rules catalog missing marker: {marker}", errors)

    require(
        "**Versión:** 1.2" in auth_negative
        and "validation.readonly_field" in row_line(auth_negative, "NEG-T-02")
        and "validation.readonly_field" in row_line(auth_negative, "NEG-M-01")
        and "Campo ignorado" not in auth_negative,
        "authorization negative cases not aligned with phase 0.5 mass-assignment rejection",
        errors,
    )

    require(
        "**Versión:** 1.7" in risks
        and "Política documental cerrada en 0.5" in risks
        and "RR-003" in risks,
        "residual risk register RR-003 not updated for phase 0.5",
        errors,
    )
    require(
        "**Versión:** 1.5" in controls
        and controls.count("Política documental 0.5") >= 6,
        "threat-control-matrix missing phase 0.5 policy traceability",
        errors,
    )
    require(
        "check_phase_0_5_validation.py" in workflow,
        "documentation workflow does not execute phase 0.5 validator",
        errors,
    )
    require(
        "subfase 0.5" in changelog and "check_phase_0_5_validation.py" in changelog,
        "CHANGELOG missing phase 0.5 closure or validator entry",
        errors,
    )

    if errors:
        for error in errors:
            print(f"ERROR: {error}", file=sys.stderr)
        return 1

    print(
        "OK (5 phase 0.5 deliverables; 60 negative cases; 7 fuzz areas; "
        "mass assignment rejection; error catalog consistency; RR-003 and CI traceability)"
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
