#!/usr/bin/env python3
"""Validate Phase 0.1 ownership, persistence, contract and event catalogs."""

from __future__ import annotations

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
REQUISITOS = ROOT / "requisitos.md"
OWNERSHIP = ROOT / "docs/architecture/module-ownership-contracts-and-dependencies.md"
POSTGRES_HA = ROOT / "docs/architecture/postgresql-ha-design.md"
ADR_0008 = ROOT / "docs/adr/0008-module-ownership-across-four-processes.md"
EVENT_CONTRACTS = ROOT / "docs/architecture/event-contracts.md"
MIGRATIONS = ROOT / "migrations"
SEPARATOR_CELL = re.compile(r":?-{3,}:?")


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


def find_table(
    text: str, required_headers: tuple[str, ...], context: str
) -> list[dict[str, str]]:
    matches = [
        rows
        for headers, rows in parse_tables(text)
        if all(header in headers for header in required_headers)
    ]
    if len(matches) != 1:
        raise ValidationError(
            f"{context}: expected one table with headers {required_headers}, found {len(matches)}"
        )
    return matches[0]


def read(path: Path) -> str:
    if not path.is_file():
        raise ValidationError(f"missing required file: {path.relative_to(ROOT)}")
    return path.read_text(encoding="utf-8")


def check(condition: bool, message: str, errors: list[str]) -> None:
    if not condition:
        errors.append(message)


def backend_slug(module: str) -> str:
    return "admin-platform-backend" if module == "PLATFORM" else "public-backend"


def module_process(module: str) -> str:
    return "Admin Platform Backend" if module == "PLATFORM" else "Public Backend"


def main() -> int:
    errors: list[str] = []
    try:
        requirements_rows = find_table(
            read(REQUISITOS),
            ("Dominio canonico", "Responsabilidad", "Ubicacion fisica"),
            "requisitos.md",
        )
        ownership_text = read(OWNERSHIP)
        ownership_rows = find_table(
            ownership_text,
            (
                "Módulo",
                "Proceso propietario",
                "Schema histórico",
                "Rol migración",
                "Rol runtime",
                "Historial SQLx objetivo",
            ),
            "module-ownership-contracts-and-dependencies.md",
        )
        ha_rows = find_table(
            read(POSTGRES_HA),
            ("Módulo", "Schema", "Rol migración", "Rol runtime"),
            "postgresql-ha-design.md",
        )
        process_rows = find_table(
            ownership_text,
            ("Proceso independiente", "Responsabilidad", "Módulos propietarios"),
            "module-ownership-contracts-and-dependencies.md process table",
        )
        adr_rows = find_table(
            read(ADR_0008),
            ("Proceso", "Módulos propietarios"),
            "ADR-0008",
        )
        contract_rows = find_table(
            ownership_text,
            (
                "Módulo",
                "Proceso propietario",
                "Ruta objetivo del crate público",
                "Ruta objetivo Protobuf",
                "Operaciones aprobadas",
            ),
            "module-ownership-contracts-and-dependencies.md contract catalog",
        )
        event_rows = find_table(
            ownership_text,
            ("Evento", "Subject", "Productor propietario", "Consumidores iniciales"),
            "module-ownership-contracts-and-dependencies.md event catalog",
        )
        source_event_rows = find_table(
            read(EVENT_CONTRACTS),
            ("Evento", "Subject", "Productor", "Consumidores iniciales"),
            "event-contracts.md",
        )
    except ValidationError as exc:
        print(f"Phase 0.1 ownership validation failed: {exc}", file=sys.stderr)
        return 1

    requirement_modules: dict[str, str] = {}
    for row in requirements_rows:
        module = row["Dominio canonico"]
        if module in requirement_modules:
            errors.append(f"requisitos.md duplicates canonical module {module}")
        requirement_modules[module] = row["Ubicacion fisica"]

    canonical = set(requirement_modules)
    check(len(canonical) == 20, f"expected 20 canonical modules; found {len(canonical)}", errors)
    check("PLATFORM" in canonical, "PLATFORM is missing from requisitos.md", errors)

    for module, location in requirement_modules.items():
        expected = f"backend/{backend_slug(module)}/modules/{module.lower()}/"
        check(
            location == expected,
            f"{module}: physical location '{location}' does not match '{expected}'",
            errors,
        )

    ownership_modules: dict[str, dict[str, str]] = {}
    for row in ownership_rows:
        module = row["Módulo"]
        if module in ownership_modules:
            errors.append(f"ownership table duplicates module {module}")
        ownership_modules[module] = row
    check(
        set(ownership_modules) == canonical,
        f"ownership modules differ from requisitos.md: {sorted(set(ownership_modules) ^ canonical)}",
        errors,
    )

    ha_modules: dict[str, dict[str, str]] = {}
    for row in ha_rows:
        module = row["Módulo"]
        if module in ha_modules:
            errors.append(f"PostgreSQL HA table duplicates module {module}")
        ha_modules[module] = row
    check(
        set(ha_modules) == canonical,
        f"PostgreSQL HA roles differ from requisitos.md: {sorted(set(ha_modules) ^ canonical)}",
        errors,
    )

    for module in sorted(canonical & set(ownership_modules)):
        row = ownership_modules[module]
        schema = module.lower()
        process = module_process(module)
        migrator = f"{schema}_migrator"
        runtime = f"{schema}_runtime"
        history = f"{schema}._sqlx_migrations"

        check(row["Proceso propietario"] == process, f"{module}: wrong process owner", errors)
        check(row["Schema histórico"] == schema, f"{module}: schema must be {schema}", errors)
        check(row["Rol migración"] == migrator, f"{module}: migration role must be {migrator}", errors)
        check(row["Rol runtime"] == runtime, f"{module}: runtime role must be {runtime}", errors)
        check(row["Historial SQLx objetivo"] == history, f"{module}: history must be {history}", errors)

        for migration in (item.strip() for item in row["Migración(es) histórica(s)"].split(";")):
            check(
                migration.endswith(".sql") and (MIGRATIONS / migration).is_file(),
                f"{module}: historical migration not found: {migration}",
                errors,
            )

        if module in ha_modules:
            ha_row = ha_modules[module]
            check(ha_row["Schema"] == schema, f"{module}: HA schema mismatch", errors)
            check(ha_row["Rol migración"] == migrator, f"{module}: HA migration role mismatch", errors)
            check(ha_row["Rol runtime"] == runtime, f"{module}: HA runtime role mismatch", errors)

    expected_processes = {
        "Admin Platform Backend",
        "Admin BFF",
        "Public BFF",
        "Public Backend",
    }
    process_map = {row["Proceso independiente"]: row for row in process_rows}
    check(set(process_map) == expected_processes, "ownership process table must list four processes", errors)
    if "Admin Platform Backend" in process_map:
        check(
            process_map["Admin Platform Backend"]["Módulos propietarios"] == "PLATFORM",
            "Admin Platform Backend must own only PLATFORM",
            errors,
        )
    for bff in ("Admin BFF", "Public BFF"):
        if bff in process_map:
            check(
                process_map[bff]["Módulos propietarios"] == "Ninguno",
                f"{bff} must not own modules or persistence",
                errors,
            )
    if "Public Backend" in process_map:
        check(
            "19" in process_map["Public Backend"]["Módulos propietarios"],
            "Public Backend must own the other 19 canonical modules",
            errors,
        )

    adr_map = {row["Proceso"]: row["Módulos propietarios"] for row in adr_rows}
    check(set(adr_map) == expected_processes, "ADR-0008 matrix must list four processes", errors)
    if "Admin Platform Backend" in adr_map:
        check(adr_map["Admin Platform Backend"] == "PLATFORM", "ADR-0008 must assign PLATFORM only to Admin Platform Backend", errors)
    if "Public Backend" in adr_map:
        public_modules = {item.strip() for item in adr_map["Public Backend"].split(",") if item.strip()}
        check(
            public_modules == canonical - {"PLATFORM"},
            "ADR-0008 Public Backend module list does not match requisitos.md",
            errors,
        )
    for bff in ("Admin BFF", "Public BFF"):
        if bff in adr_map:
            check(adr_map[bff].startswith("Ninguno"), f"ADR-0008 must not assign modules to {bff}", errors)

    contract_modules: dict[str, dict[str, str]] = {}
    for row in contract_rows:
        module = row["Módulo"]
        if module in contract_modules:
            errors.append(f"contract catalog duplicates module {module}")
        contract_modules[module] = row
    check(
        set(contract_modules) == canonical,
        f"contract catalog modules differ from requisitos.md: {sorted(set(contract_modules) ^ canonical)}",
        errors,
    )

    for module in sorted(canonical & set(contract_modules)):
        row = contract_modules[module]
        backend = backend_slug(module)
        schema = module.lower()
        crate_path = f"backend/{backend}/modules/{schema}/contracts/"
        crate_name = f"{schema}-contracts"
        protobuf_path = f"contracts/protobuf/{backend}/{schema}/v1/"
        contract_text = row["Ruta objetivo del crate público"]
        check(
            row["Proceso propietario"] == module_process(module),
            f"{module}: contract process owner mismatch",
            errors,
        )
        check(
            crate_path in contract_text and f"({crate_name})" in contract_text,
            f"{module}: contract crate path/name must be '{crate_path}' ({crate_name})",
            errors,
        )
        check(
            row["Ruta objetivo Protobuf"] == protobuf_path,
            f"{module}: Protobuf path must be {protobuf_path}",
            errors,
        )
        check(
            row["Operaciones aprobadas"] == "Ninguna todavía",
            f"{module}: no contract operations are approved in Phase 0.1",
            errors,
        )

    def event_key(row: dict[str, str], producer_key: str) -> tuple[str, str, str, str]:
        return (
            row["Evento"],
            row["Subject"],
            row[producer_key],
            row["Consumidores iniciales"],
        )

    phase_events = {event_key(row, "Productor propietario") for row in event_rows}
    source_events = {event_key(row, "Productor") for row in source_event_rows}
    check(phase_events == source_events, "Phase 0.1 event catalog differs from event-contracts.md", errors)
    for event, subject, producer, _ in phase_events:
        check(event.endswith(".v1"), f"event {event} must carry an explicit v1 version", errors)
        check(bool(subject.strip()), f"event {event} is missing a subject", errors)
        check(producer in canonical, f"event {event} has non-canonical producer {producer}", errors)

    required_markers = (
        "Catálogo inicial de contratos públicos",
        "Catálogo inicial de eventos",
        "Matriz de dependencias funcionales registradas",
        "Proceso de revisión de cambios de arquitectura y desviaciones",
        "Checklist de revisión arquitectónica",
    )
    for marker in required_markers:
        check(marker in ownership_text, f"ownership document is missing deliverable marker: {marker}", errors)

    if errors:
        print("Phase 0.1 ownership validation failed:", file=sys.stderr)
        for error in errors:
            print(f"- {error}", file=sys.stderr)
        return 1

    print(
        "Phase 0.1 ownership validation: OK "
        f"({len(canonical)} modules, {len(contract_modules)} contracts, {len(phase_events)} events)"
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
