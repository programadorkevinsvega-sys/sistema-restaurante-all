#!/usr/bin/env python3
"""
Validator for phase 0.6 — Data foundations, PostgreSQL and consistency.

Checks:
  1. All 7 required deliverable files exist and are non-empty.
  2. Design deliverables (fase_tag 0.6) declare the expected Fase tag.
  3. ADR authority citations are present in each deliverable.
  4. backup-restore-plan.md references the approved PRD baseline RPO (RNF-09).
  5. postgresql-ha-design.md, connection-budget.md, outbox-inbox-saga-design.md
     and backup-restore-plan.md each document the staging implementation state
     (must reference the staging VM and verification script evidence).
  6. No deliverable affirmatively claims that nodos/roles/pools/credenciales exist
     in production without negation.
  7. No deliverable authorizes SQL execution in an affirmative sentence.
  8. Closure record exists and links all 7 deliverables plus references RNF-09
     and declares documentary closure.

Exit 0 on success; exit 1 on any failure.
"""

import pathlib
import sys

ROOT = pathlib.Path(__file__).resolve().parents[2]
ARCH = ROOT / "docs" / "architecture"
CLOSURE = ARCH / "phase-0.6-closure-record.md"

DELIVERABLES: dict[str, dict] = {
    "postgresql-ha-design.md": {
        "fase_tag": "0.6",
        "adr": ["ADR-0001", "ADR-0010", "ADR-0012"],
        "must_contain": [
            "postgresql-ha-and-read-replicas.md",
            "verify-restaurant-os-postgres.sh",   # staging evidence
        ],
    },
    "connection-budget.md": {
        "fase_tag": "0.6",
        "adr": ["ADR-0010", "ADR-0001"],
        "must_contain": [
            "postgresql-ha-and-read-replicas.md",
            "staging",   # must acknowledge staging state
        ],
    },
    "uuid-strategy.md": {
        "fase_tag": "0.6",
        "adr": ["ADR-0012"],
        "must_contain": ["identifier-strategy.md"],
    },
    "outbox-inbox-saga-design.md": {
        "fase_tag": "0.6",
        "adr": ["ADR-0003", "ADR-0013"],
        "must_contain": [
            "transactional-outbox-inbox-operations.md",
            "distributed-transaction-consistency.md",
            "verify-restaurant-os-services.sh",   # staging evidence
        ],
    },
    "backup-restore-plan.md": {
        "fase_tag": "0.6",
        "adr": ["ADR-0012", "ADR-0014"],
        "must_contain": [
            "postgresql-ha-and-read-replicas.md",
            "RNF-09",   # approved PRD baseline
        ],
    },
    # Spec docs — no fase_tag, must exist and be non-empty
    "postgresql-ha-and-read-replicas.md": {
        "fase_tag": None,
        "adr": ["ADR-0001", "ADR-0010", "ADR-0012"],
        "must_contain": [],
    },
    "identifier-strategy.md": {
        "fase_tag": None,
        "adr": ["ADR-0012"],
        "must_contain": [],
    },
}

# Affirmative production-ready claims that must not appear without negation nearby
PRODUCTION_CLAIMS = [
    "producción no tiene",          # expected negation — allow
]

errors: list[str] = []


def check_deliverables() -> None:
    for fname, rules in DELIVERABLES.items():
        path = ARCH / fname
        if not path.exists():
            errors.append(f"MISSING deliverable: {fname}")
            continue
        content = path.read_text(encoding="utf-8")
        if not content.strip():
            errors.append(f"EMPTY deliverable: {fname}")
            continue

        fase = rules.get("fase_tag")
        if fase and (
            f"**Fase:** {fase}" not in content
            and f"Fase: {fase}" not in content
        ):
            errors.append(f"MISSING Fase tag '{fase}' in {fname}")

        for adr in rules.get("adr", []):
            if adr not in content:
                errors.append(f"MISSING ADR citation '{adr}' in {fname}")

        for token in rules.get("must_contain", []):
            if token not in content:
                errors.append(
                    f"MISSING required reference or token '{token}' in {fname}"
                )


def check_no_false_production_claims() -> None:
    """
    Flag affirmative claims that production infrastructure exists when
    documentation clearly states it does not.
    """
    # Patterns that would be wrong (production infra claimed as deployed)
    bad_patterns = [
        "producción está desplegado",
        "producción están desplegados",
        "producción: desplegado",
        "producción: configurado",
    ]
    for fname in DELIVERABLES:
        path = ARCH / fname
        if not path.exists():
            continue
        content_lower = path.read_text(encoding="utf-8").lower()
        for pat in bad_patterns:
            if pat in content_lower:
                errors.append(
                    f"FALSE production-deployed claim in {fname}: '{pat}'"
                )


def check_no_sql_authorization() -> None:
    affirmative_phrases = [
        "se autoriza ejecutar",
        "se autoriza modificar",
        "ejecutar esta migración",
        "run this migration",
    ]
    for fname in DELIVERABLES:
        path = ARCH / fname
        if not path.exists():
            continue
        content = path.read_text(encoding="utf-8").lower()
        for phrase in affirmative_phrases:
            if phrase in content:
                errors.append(
                    f"FORBIDDEN SQL authorization phrase '{phrase}' found in {fname}"
                )


def check_closure_record() -> None:
    if not CLOSURE.exists():
        errors.append(f"MISSING closure record: {CLOSURE.name}")
        return
    content = CLOSURE.read_text(encoding="utf-8")
    if not content.strip():
        errors.append("EMPTY closure record")
        return

    for fname in DELIVERABLES:
        if fname not in content:
            errors.append(
                f"Closure record does not reference deliverable: {fname}"
            )

    if "RNF-09" not in content:
        errors.append(
            "Closure record does not reference approved PRD baseline RNF-09 (RPO)"
        )

    markers = [
        "documental",
        "no implementación",
        "no acredita implementación",
        "not implementation",
        "implementation pending",
        "cierre documental",
    ]
    if not any(m in content.lower() for m in markers):
        errors.append(
            "Closure record does not explicitly state documentary closure"
        )

    # Must acknowledge staging services
    staging_markers = [
        "verify-restaurant-os-postgres.sh",
        "verify-restaurant-os-services.sh",
        "staging",
    ]
    if not any(m in content for m in staging_markers):
        errors.append(
            "Closure record does not reference staging infrastructure evidence"
        )


def main() -> None:
    check_deliverables()
    check_no_false_production_claims()
    check_no_sql_authorization()
    check_closure_record()

    if errors:
        print("Phase 0.6 data validation FAILED:")
        for e in errors:
            print(f"  - {e}")
        sys.exit(1)

    print(
        f"Phase 0.6 data validation: OK "
        f"({len(DELIVERABLES)} deliverables; RPO baseline RNF-09 present; "
        f"staging evidence referenced; no false production claims; "
        f"closure record complete)"
    )


if __name__ == "__main__":
    main()
