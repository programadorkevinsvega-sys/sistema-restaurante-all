#!/usr/bin/env python3
"""Validate Phase 0.3 threat, control, risk and tabletop traceability."""

from __future__ import annotations

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
THREAT_MODEL = ROOT / "docs/security/threat-model.md"
CONTROL_MATRIX = ROOT / "docs/security/threat-control-matrix.md"
RISK_REGISTER = ROOT / "docs/security/residual-risk-register.md"
BASELINE = ROOT / "docs/security/security-baseline-per-process.md"
TABLETOP = ROOT / "docs/security/threat-tabletop-exercise.md"

THREAT_ID = re.compile(r"\b(?:DOM|DS|S|T|R|D|E)-\d{2}\b")
RISK_ID = re.compile(r"\bRR-\d{3}\b")
SEPARATOR_CELL = re.compile(r":?-{3,}:?")
SEVERITIES = {"Crítica", "Alta", "Media", "Baja"}
CONTROL_TYPES = ("Preventivo", "Detectivo", "Correctivo")
CONTROL_STATES = {"Diseñado", "En implementación", "Implementado", "Verificado"}
BASELINE_STATES = {"Diseñado", "En implementación", "Implementado", "Verificado"}
GENERIC_PHASES = (
    re.compile(r"\bFase [0-9]+\b"),
    re.compile(r"Fases? de integración IA", re.IGNORECASE),
    re.compile(r"fases funcionales", re.IGNORECASE),
    re.compile(r"fases de archivos", re.IGNORECASE),
    re.compile(r"Fase de despliegue", re.IGNORECASE),
    re.compile(r"0\.3 como requisito", re.IGNORECASE),
)
SCENARIO_FIELDS = (
    "**Amenazas:**",
    "**Detección esperada:**",
    "**Contención:**",
    "**Evidencia:**",
    "**Recuperación:**",
    "**Brecha/riesgo:**",
    "**Referencia:**",
)
EXECUTION_FIELDS = (
    "**Estado del walkthrough:**",
    "**Fecha de revisión:**",
    "**Decisiones aprobadas:**",
    "**Limitación aceptada:**",
    "**Resultado:**",
    "**Acciones relacionadas:**",
)


class ValidationError(Exception):
    pass


def plain(value: str) -> str:
    return value.replace("`", "").strip()


def split_row(line: str) -> list[str]:
    stripped = line.strip()
    if not (stripped.startswith("|") and stripped.endswith("|")):
        raise ValidationError(f"invalid Markdown table row: {line!r}")
    return [cell.strip() for cell in stripped[1:-1].split("|")]


def parse_tables(text: str) -> list[tuple[list[str], list[dict[str, str]]]]:
    blocks: list[list[str]] = []
    current: list[str] = []
    for line in text.splitlines():
        if line.strip().startswith("|") and line.strip().endswith("|"):
            current.append(line)
        elif current:
            blocks.append(current)
            current = []
    if current:
        blocks.append(current)

    tables = []
    for block in blocks:
        if len(block) < 2:
            continue
        separator = split_row(block[1])
        if not separator or not all(SEPARATOR_CELL.fullmatch(cell) for cell in separator):
            continue
        headers = [plain(cell) for cell in split_row(block[0])]
        rows = []
        for line in block[2:]:
            cells = [plain(cell) for cell in split_row(line)]
            if len(cells) != len(headers):
                raise ValidationError(
                    f"table row has {len(cells)} cells; expected {len(headers)}: {line!r}"
                )
            rows.append(dict(zip(headers, cells)))
        tables.append((headers, rows))
    return tables


def tables_with(
    text: str, required_headers: tuple[str, ...], context: str
) -> list[dict[str, str]]:
    rows = [
        row
        for headers, table_rows in parse_tables(text)
        if all(header in headers for header in required_headers)
        for row in table_rows
    ]
    if not rows:
        raise ValidationError(
            f"{context}: no table with headers {required_headers} found"
        )
    return rows


def read(path: Path) -> str:
    if not path.is_file():
        raise ValidationError(f"missing required file: {path.relative_to(ROOT)}")
    return path.read_text(encoding="utf-8")


def check(condition: bool, message: str, errors: list[str]) -> None:
    if not condition:
        errors.append(message)


def parse_threats(text: str, errors: list[str]) -> dict[str, str]:
    rows = tables_with(text, ("ID", "Amenaza", "Superficie", "Severidad"), "threat-model.md")
    threats: dict[str, str] = {}
    for row in rows:
        threat_id = row["ID"]
        if not THREAT_ID.fullmatch(threat_id):
            errors.append(f"threat-model: invalid threat ID {threat_id!r}")
            continue
        if threat_id in threats:
            errors.append(f"threat-model: duplicate threat {threat_id}")
            continue
        severity = row["Severidad"]
        if severity not in SEVERITIES:
            errors.append(f"threat-model: {threat_id} has invalid severity {severity!r}")
        if not row["Amenaza"] or not row["Superficie"]:
            errors.append(f"threat-model: {threat_id} is missing threat text or surface")
        threats[threat_id] = severity
    if not threats:
        errors.append("threat-model: no threats parsed")
    return threats


def parse_risks(text: str, errors: list[str]) -> tuple[dict[str, set[str]], dict[str, set[str]]]:
    parts = re.split(r"\n### (RR-\d{3}) — [^\n]+\n", text)
    risks: dict[str, set[str]] = {}
    required_fields = (
        "ID amenazas",
        "Descripción",
        "Motivo",
        "Tratamiento",
        "Controles compensatorios",
        "Fase de cierre",
        "Propietario",
        "Condición de revisión",
    )
    for index in range(1, len(parts), 2):
        risk_id = parts[index]
        body = parts[index + 1]
        if risk_id in risks:
            errors.append(f"residual-risk-register: duplicate risk {risk_id}")
            continue
        rows = tables_with(body, ("Campo", "Valor"), f"residual-risk-register {risk_id}")
        fields = {row["Campo"]: row["Valor"] for row in rows}
        for field in required_fields:
            if field not in fields or not fields[field]:
                errors.append(f"residual-risk-register: {risk_id} missing field {field}")
        threat_ids = set(THREAT_ID.findall(fields.get("ID amenazas", "")))
        if not threat_ids:
            errors.append(f"residual-risk-register: {risk_id} has no threat IDs")
        owner = fields.get("Propietario", "")
        if not owner.startswith("@"):
            errors.append(f"residual-risk-register: {risk_id} owner must start with @")
        risks[risk_id] = threat_ids

    trace_section = text.split("## Trazabilidad de amenazas a riesgos residuales", 1)
    if len(trace_section) != 2:
        raise ValidationError("residual-risk-register: traceability section not found")
    trace_body = trace_section[1].split("## Riesgos cerrados", 1)[0]
    trace_rows = tables_with(
        trace_body, ("Riesgo", "Amenazas cubiertas"), "residual-risk-register traceability"
    )
    trace: dict[str, set[str]] = {}
    for row in trace_rows:
        risk_id = row["Riesgo"]
        if not RISK_ID.fullmatch(risk_id):
            errors.append(f"residual-risk-register: invalid trace risk ID {risk_id!r}")
            continue
        if risk_id in trace:
            errors.append(f"residual-risk-register: duplicate trace row for {risk_id}")
            continue
        threat_ids = set(THREAT_ID.findall(row["Amenazas cubiertas"]))
        if not threat_ids:
            errors.append(f"residual-risk-register: trace row {risk_id} has no threats")
        trace[risk_id] = threat_ids
    return risks, trace


def main() -> int:
    errors: list[str] = []
    try:
        threat_text = read(THREAT_MODEL)
        matrix_text = read(CONTROL_MATRIX)
        risk_text = read(RISK_REGISTER)
        baseline_text = read(BASELINE)
        tabletop_text = read(TABLETOP)

        threats = parse_threats(threat_text, errors)
        threat_ids = set(threats)

        control_rows = tables_with(
            matrix_text,
            ("ID amenaza", "Control", "Tipo", "Fase", "ADR", "Estado", "Evidencia"),
            "threat-control-matrix.md",
        )
        controls_by_threat: dict[str, int] = {}
        for row in control_rows:
            ids = THREAT_ID.findall(row["ID amenaza"])
            if not ids:
                errors.append(f"threat-control-matrix: row without threat ID: {row['Control']}")
                continue
            for threat_id in ids:
                controls_by_threat[threat_id] = controls_by_threat.get(threat_id, 0) + 1
                if threat_id not in threat_ids:
                    errors.append(
                        f"threat-control-matrix: control references unknown threat {threat_id}"
                    )
            if not row["Control"] or not row["Fase"] or not row["ADR"] or not row["Evidencia"]:
                errors.append(f"threat-control-matrix: incomplete row for {row['ID amenaza']}")
            if not any(kind in row["Tipo"] for kind in CONTROL_TYPES):
                errors.append(f"threat-control-matrix: invalid control type for {row['ID amenaza']}")
            for pattern in GENERIC_PHASES:
                if pattern.search(row["Fase"]):
                    errors.append(
                        f"threat-control-matrix: {row['ID amenaza']} has non-concrete phase "
                        f"{row['Fase']!r}"
                    )
            state = row["Estado"]
            if state not in CONTROL_STATES:
                errors.append(f"threat-control-matrix: {row['ID amenaza']} has invalid state {state!r}")
            if state in {"En implementación", "Implementado", "Verificado"}:
                if row["Evidencia"] in {"", "—"}:
                    errors.append(
                        f"threat-control-matrix: {row['ID amenaza']} is {state} without evidence"
                    )
            if state == "Verificado":
                errors.append(
                    f"threat-control-matrix: {row['ID amenaza']} cannot be Verificado without "
                    "a reproducible technical test in its implementation subphase"
                )

        missing_controls = sorted(threat_ids - set(controls_by_threat))
        if missing_controls:
            errors.append(f"threat-control-matrix: threats without control: {missing_controls}")

        criteria_text = matrix_text.split("## Catálogo de pruebas y criterios de aceptación", 1)
        if len(criteria_text) != 2:
            raise ValidationError("threat-control-matrix: criteria section not found")
        criteria_rows = tables_with(
            criteria_text[1],
            ("Amenazas", "Prueba / criterio de aceptación"),
            "threat-control-matrix criteria",
        )
        criteria_threats = set()
        for row in criteria_rows:
            ids = set(THREAT_ID.findall(row["Amenazas"]))
            criteria_threats.update(ids)
            for threat_id in ids - threat_ids:
                errors.append(f"threat-control-matrix: criteria references unknown threat {threat_id}")
            if not row["Prueba / criterio de aceptación"]:
                errors.append(f"threat-control-matrix: empty criteria for {row['Amenazas']}")
        missing_criteria = sorted(threat_ids - criteria_threats)
        if missing_criteria:
            errors.append(f"threat-control-matrix: threats without criteria: {missing_criteria}")

        risks, trace = parse_risks(risk_text, errors)
        if set(risks) != set(trace):
            errors.append(
                "residual-risk-register: trace rows differ from open risk sections: "
                f"missing={sorted(set(risks) - set(trace))}, extra={sorted(set(trace) - set(risks))}"
            )
        for risk_id, threat_set in risks.items():
            if risk_id in trace and trace[risk_id] != threat_set:
                errors.append(
                    f"residual-risk-register: {risk_id} trace mismatch "
                    f"section={sorted(threat_set)} trace={sorted(trace[risk_id])}"
                )
        traced_threats = set().union(*trace.values()) if trace else set()
        unknown_trace_threats = sorted(traced_threats - threat_ids)
        if unknown_trace_threats:
            errors.append(f"residual-risk-register: trace has unknown threats {unknown_trace_threats}")
        missing_trace = sorted(threat_ids - traced_threats)
        if missing_trace:
            errors.append(f"residual-risk-register: threats without residual risk trace: {missing_trace}")
        high_critical = {tid for tid, severity in threats.items() if severity in {"Crítica", "Alta"}}
        missing_high_trace = sorted(high_critical - traced_threats)
        if missing_high_trace:
            errors.append(
                "residual-risk-register: high/critical threats without residual risk trace: "
                f"{missing_high_trace}"
            )

        required_baseline_sections = (
            "## Admin Platform Backend",
            "## Admin BFF",
            "## Public BFF",
            "## Public Backend",
            "## Workers y consumidores de mensajería",
            "## Clientes POS, dispositivos y operación offline",
            "## Datos, caché, backups, objetos e IA",
        )
        for section in required_baseline_sections:
            if section not in baseline_text:
                errors.append(f"security-baseline-per-process: missing section {section}")
        baseline_rows = 0
        for headers, rows in parse_tables(baseline_text):
            if "Estado" not in headers or not ({"Control", "Superficie"} & set(headers)):
                continue
            for row in rows:
                baseline_rows += 1
                state = row.get("Estado", "")
                if state not in BASELINE_STATES:
                    errors.append(
                        f"security-baseline-per-process: invalid state {state!r} for "
                        f"{row.get('Control') or row.get('Superficie')}"
                    )
                if state in {"Implementado", "Verificado"} and not row.get("Notas"):
                    errors.append(
                        f"security-baseline-per-process: {state} control without notes for "
                        f"{row.get('Control') or row.get('Superficie')}"
                    )
                if not row.get("ADR") and "ADR" in headers:
                    errors.append(
                        f"security-baseline-per-process: missing ADR for "
                        f"{row.get('Control') or row.get('Superficie')}"
                    )
        if baseline_rows == 0:
            errors.append("security-baseline-per-process: no control rows parsed")

        scenario_parts = re.split(r"\n### (TT-\d{2}) — [^\n]+\n", tabletop_text)
        scenarios: dict[str, str] = {}
        for index in range(1, len(scenario_parts), 2):
            scenario_id = scenario_parts[index]
            body = scenario_parts[index + 1].split("\n## ", 1)[0]
            if scenario_id in scenarios:
                errors.append(f"threat-tabletop-exercise: duplicate scenario {scenario_id}")
            scenarios[scenario_id] = body
            for field in SCENARIO_FIELDS:
                if field not in body:
                    errors.append(f"threat-tabletop-exercise: {scenario_id} missing {field}")
            for threat_id in set(THREAT_ID.findall(body)) - threat_ids:
                errors.append(
                    f"threat-tabletop-exercise: {scenario_id} references unknown threat {threat_id}"
                )
            for risk_id in set(RISK_ID.findall(body)) - set(risks):
                errors.append(
                    f"threat-tabletop-exercise: {scenario_id} references unknown risk {risk_id}"
                )
        expected_scenarios = {f"TT-{number:02d}" for number in range(1, 9)}
        if set(scenarios) != expected_scenarios:
            errors.append(
                f"threat-tabletop-exercise: expected TT-01..TT-08, found {sorted(scenarios)}"
            )
        execution_parts = re.split(r"\n#### (TT-\d{2}) — [^\n]+\n", tabletop_text)
        execution: dict[str, str] = {}
        for index in range(1, len(execution_parts), 2):
            scenario_id = execution_parts[index]
            body = execution_parts[index + 1].split("\n## ", 1)[0]
            if scenario_id in execution:
                errors.append(f"threat-tabletop-exercise: duplicate execution {scenario_id}")
            execution[scenario_id] = body
            for field in EXECUTION_FIELDS:
                if field not in body:
                    errors.append(
                        f"threat-tabletop-exercise: execution {scenario_id} missing {field}"
                    )
        if set(execution) != expected_scenarios:
            errors.append(
                "threat-tabletop-exercise: expected execution TT-01..TT-08, "
                f"found {sorted(execution)}"
            )
        for action in range(1, 8):
            if f"TA-{action:02d}" not in tabletop_text:
                errors.append(f"threat-tabletop-exercise: missing action TA-{action:02d}")
        scenario_threats = set(THREAT_ID.findall(tabletop_text)) & threat_ids
        if not scenario_threats:
            errors.append("threat-tabletop-exercise: no threat references found")

    except ValidationError as error:
        print(f"Phase 0.3 security validation failed: {error}", file=sys.stderr)
        return 1

    if errors:
        print("Phase 0.3 security validation failed:", file=sys.stderr)
        for error in errors:
            print(f"- {error}", file=sys.stderr)
        return 1

    critical_count = sum(1 for severity in threats.values() if severity == "Crítica")
    high_count = sum(1 for severity in threats.values() if severity == "Alta")
    print(
        "Phase 0.3 security validation: OK "
        f"({len(threats)} threats: {critical_count} critical, {high_count} high; "
        f"{len(control_rows)} controls; {len(risks)} residual risks; "
        f"{len(scenarios)} tabletop scenarios; {len(scenario_threats)} threats exercised)"
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
