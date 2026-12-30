import argparse
import json
import sys
from pathlib import Path

def _index_inventory_by_submission_id(inventory_data: object) -> dict[str, dict]:
    if isinstance(inventory_data, list):
        items = inventory_data
    elif isinstance(inventory_data, dict):
        items = inventory_data.get("systems", [])
    else:
        raise RuntimeError(
            f"Unexpected ai_inventory.json structure: {type(inventory_data).__name__}"
        )

    by_id: dict[str, dict] = {}
    for item in items:
        if not isinstance(item, dict):
            continue
        sub_id = item.get("submission_id")
        if isinstance(sub_id, str) and sub_id:
            by_id[sub_id] = item
    return by_id


def _extract_linked_files(item: dict) -> list[str]:
    linked: list[str] = []

    for key in ("linked_artifacts", "linked_assessments", "assessment_files", "evidence_files"):
        val = item.get(key)
        if isinstance(val, list):
            linked.extend(str(p) for p in val if p)
        elif isinstance(val, dict):
            linked.extend(str(p) for p in val.values() if p)

    assessments = item.get("assessments")
    if isinstance(assessments, dict):
        for section in assessments.values():
            if isinstance(section, dict):
                for key in ("file", "path", "document"):
                    val = section.get(key)
                    if isinstance(val, str) and val:
                        linked.append(val)

    return linked


def check_inventory_coverage(decisions_path: Path, inventory_path: Path) -> list[str]:
    if not decisions_path.exists():
        raise FileNotFoundError(f"Decisions file not found: {decisions_path}")
    if not inventory_path.exists():
        raise FileNotFoundError(f"Inventory file not found: {inventory_path}")

    decisions = json.loads(decisions_path.read_text(encoding="utf-8"))
    if not isinstance(decisions, list):
        raise RuntimeError(f"Expected a JSON array in {decisions_path}")

    inventory = json.loads(inventory_path.read_text(encoding="utf-8"))
    inventory_by_id = _index_inventory_by_submission_id(inventory)

    errors: list[str] = []
    for entry in decisions:
        if entry.get("risk_tier") != "HIGH":
            continue

        submission_id = entry.get("submission_id")
        system_name = entry.get("system_name", "<unknown>")
        source_file = entry.get("source_file", "<unknown>")

        if not isinstance(submission_id, str) or not submission_id:
            errors.append(
                f"FAIL: HIGH-risk decision from {source_file} is missing submission_id"
            )
            continue

        item = inventory_by_id.get(submission_id)
        if item is None:
            errors.append(
                f"FAIL: HIGH-risk submission '{submission_id}' ({system_name}) "
                f"is missing from {inventory_path.name}"
            )
            continue

        linked_files = _extract_linked_files(item)
        if not linked_files:
            errors.append(
                f"FAIL: HIGH-risk submission '{submission_id}' ({system_name}) "
                f"has no linked assessment files in {inventory_path.name}"
            )
            continue

        for rel_path in linked_files:
            if not Path(rel_path).exists():
                errors.append(
                    f"FAIL: Linked assessment file '{rel_path}' for '{submission_id}' "
                    f"({system_name}) does not exist"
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