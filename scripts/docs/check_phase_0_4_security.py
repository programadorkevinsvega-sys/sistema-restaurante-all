#!/usr/bin/env python3
"""Validate Phase 0.4 identity, authorization and isolation closure coherence."""

from __future__ import annotations

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SECURITY = ROOT / "docs/security"

CLOSURE = SECURITY / "phase-0.4-closure-record.md"
PLAN = ROOT / "docs/planning/master-execution-plan.md"
ARCH_README = ROOT / "docs/architecture/README.md"
RISK_REGISTER = SECURITY / "residual-risk-register.md"
CONTROL_MATRIX = SECURITY / "threat-control-matrix.md"
ADR_0022 = ROOT / "docs/adr/0022-frontend-browser-session-and-api-security.md"

DESIGN_DOCS = (
    "identity-and-authorization-model.md",
    "authenticated-context-contract.md",
    "rbac-abac-matrix.md",
    "isolation-design.md",
    "authorization-negative-cases.md",
    "privileged-access-and-exceptional-support.md",
    "session-revocation-and-step-up-authentication.md",
)
PASSWORD_DOC = "password-and-authentication.md"

NEG_ID = re.compile(r"^\|\s*(NEG-[A-Z]+-\d{2})\s*\|", re.MULTILINE)

EXPECTED_NEG_IDS = {
    "authorization-negative-cases.md": {
        *(f"NEG-{prefix}-{index:02d}" for prefix in ("T", "E", "M", "W") for index in range(1, 6)),
        *(f"NEG-H-{index:02d}" for index in range(1, 5)),
        *(f"NEG-S-{index:02d}" for index in range(1, 7)),
        *(f"NEG-R-{index:02d}" for index in range(1, 5)),
        *(f"NEG-C-{index:02d}" for index in range(1, 13)),
        *(f"NEG-SUP-{index:02d}" for index in range(1, 15)),
    },
    "session-revocation-and-step-up-authentication.md": {
        *(f"NEG-SES-{index:02d}" for index in range(1, 11)),
        *(f"NEG-ELV-{index:02d}" for index in range(1, 13)),
    },
    "privileged-access-and-exceptional-support.md": {
        *(f"NEG-SUP-{index:02d}" for index in range(1, 15)),
    },
}


def read(path: Path, errors: list[str]) -> str:
    if not path.is_file():
        errors.append(f"missing required file: {path.relative_to(ROOT)}")
        return ""
    return path.read_text(encoding="utf-8")


def require(condition: bool, message: str, errors: list[str]) -> None:
    if not condition:
        errors.append(message)


def main() -> int:
    errors: list[str] = []

    closure = read(CLOSURE, errors)
    plan = read(PLAN, errors)
    readme = read(ARCH_README, errors)
    risks = read(RISK_REGISTER, errors)
    matrix = read(CONTROL_MATRIX, errors)
    adr_0022 = read(ADR_0022, errors)

    docs: dict[str, str] = {}
    for name in (*DESIGN_DOCS, PASSWORD_DOC):
        docs[name] = read(SECURITY / name, errors)

    for marker in ("pull/53", "pull/54", "477", "PostgreSQL 15", PASSWORD_DOC):
        require(marker in closure, f"closure record missing evidence marker: {marker}", errors)
    for name in (*DESIGN_DOCS, PASSWORD_DOC):
        require(name in closure, f"closure record does not list audited document: {name}", errors)

    for name in DESIGN_DOCS:
        text = docs.get(name, "")
        require(
            "**Estado:** diseño aprobado — subfase 0.4" in text,
            f"{name}: expected approved design status for phase 0.4",
            errors,
        )
        require(
            "propuesta de diseño para revisión" not in text,
            f"{name}: stale proposal status remains",
            errors,
        )
    require(
        "**Estado:** especificación técnica aprobada" in docs.get(PASSWORD_DOC, ""),
        f"{PASSWORD_DOC}: expected approved technical specification status",
        errors,
    )

    for name, expected in EXPECTED_NEG_IDS.items():
        found = NEG_ID.findall(docs.get(name, ""))
        require(len(found) == len(set(found)), f"{name}: duplicate negative case IDs", errors)
        missing = sorted(expected - set(found))
        require(not missing, f"{name}: missing negative case IDs {missing}", errors)

    require("phase-0.4-closure-record.md" in plan, "plan missing link to phase 0.4 closure", errors)
    require("pull/53" in plan and "pull/54" in plan, "plan missing closure/RLS PR links", errors)
    for name in (*DESIGN_DOCS, PASSWORD_DOC, "phase-0.4-closure-record.md"):
        require(
            f"../security/{name}" in readme,
            f"architecture README missing link to {name}",
            errors,
        )

    require(
        "La subfase 0.4 está pendiente" not in risks,
        "residual-risk-register still says phase 0.4 is pending",
        errors,
    )
    require("1.3 — IDENTITY" in risks, "RR-001 does not reference implementation phase 1.3", errors)
    require("PR #54" in risks and "477" in risks, "RR-002 missing PR #54 RLS evidence", errors)

    require(
        "| D-01 |" in matrix and "En implementación" in matrix and "PR #54" in matrix,
        "threat-control-matrix missing D-01 in-progress evidence",
        errors,
    )
    require(
        "## Estado de implementación\n\nAccepted." in adr_0022,
        "ADR-0022 implementation status is not Accepted",
        errors,
    )

    if errors:
        for error in errors:
            print(f"ERROR: {error}", file=sys.stderr)
        return 1

    print(
        "OK (8 Phase 0.4 documents; 60 authorization/context/support negative cases; "
        "22 session/step-up negative cases; PR #53/#54 evidence; RLS 477 tables)"
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
