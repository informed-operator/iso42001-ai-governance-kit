import argparse
import json
import sys
from pathlib import Path


def _extract_inventory_ids(inventory_data: object) -> set[str]:
    if isinstance(inventory_data, list):
        items = inventory_data
    elif isinstance(inventory_data, dict):
        items = inventory_data.get("systems", [])
    else:
        raise RuntimeError(f"Unexpected ai_inventory.json structure: {type(inventory_data).__name__}")

    ids: set[str] = set()
    for item in items:
        if not isinstance(item, dict):
            continue
        for key in ("system_id", "submission_id", "system_name", "id"):
            val = item.get(key)
            if isinstance(val, str) and val:
                ids.add(val)
    return ids


def check_inventory_coverage(decisions_path: Path, inventory_path: Path) -> list[str]:
    if not decisions_path.exists():
        raise FileNotFoundError(f"Decisions file not found: {decisions_path}")
    if not inventory_path.exists():
        raise FileNotFoundError(f"Inventory file not found: {inventory_path}")

    decisions = json.loads(decisions_path.read_text(encoding="utf-8"))
    if not isinstance(decisions, list):
        raise RuntimeError(f"Expected a JSON array in {decisions_path}")

    inventory = json.loads(inventory_path.read_text(encoding="utf-8"))
    inventory_ids = _extract_inventory_ids(inventory)

    errors: list[str] = []
    for entry in decisions:
        if entry.get("risk_tier") != "HIGH":
            continue

        submission_id = entry.get("submission_id")
        system_name = entry.get("system_name")
        source_file = entry.get("source_file", "<unknown>")

        matched = (
            (isinstance(submission_id, str) and submission_id in inventory_ids)
            or (isinstance(system_name, str) and system_name in inventory_ids)
        )
        if not matched:
            label = system_name or submission_id or source_file
            errors.append(
                f"FAIL: HIGH-risk submission '{label}' (submission_id={submission_id!r}, source={source_file}) "
                f"is missing from {inventory_path.name}"
            )

    return errors


def main() -> int:
    parser = argparse.ArgumentParser(description="Verify HIGH-risk intake decisions are tracked in ai_inventory.json.")
    parser.add_argument(
        "--decisions",
        type=Path,
        default=Path("out/decisions.json"),
        help="Path to evaluated decisions JSON produced by evaluate_intake.py.",
    )
    parser.add_argument(
        "--inventory",
        type=Path,
        default=Path("registry/ai_inventory.json"),
        help="Path to AI inventory JSON.",
    )
    args = parser.parse_args()

    errs = check_inventory_coverage(args.decisions, args.inventory)
    if errs:
        for e in errs:
            print(e, file=sys.stderr)
        return 1

    print(f"OK: All HIGH-risk decisions in {args.decisions} are tracked in {args.inventory}.")
    return 0


if __name__ == "__main__":
    sys.exit(main())