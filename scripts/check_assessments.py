import json
import sys
from pathlib import Path

def check_inventory_coverage(submissions_dir: Path, inventory_path: Path) -> list[str]:
    inventory = json.loads(inventory_path.read_text(encoding="utf-8"))
    inventory_items = inventory.get("systems", [])
    inventory_ids = {
        item["system_id"]
        for item in inventory_items
        if isinstance(item, dict) and isinstance(item.get("system_id"), str)
    }
    errors = []

    for sub_path in sorted(submissions_dir.glob("*.json")):
        sub = json.loads(sub_path.read_text(encoding="utf-8"))
        system_id = sub.get("system_id") or sub.get("system_name") or sub_path.stem

        if sub.get("risk_tier") == "HIGH" and system_id not in inventory_ids:
            errors.append(
                f"FAIL: HIGH-risk submission '{system_id}' ({sub_path}) is missing from {inventory_path.name}"
            )

    return errors

if __name__ == "__main__":
    errs = check_inventory_coverage(Path("intake/submissions"), Path("registry/ai_inventory.json"))
    if errs:
        for e in errs:
            print(e, file=sys.stderr)
        sys.exit(1)
    print("OK: All HIGH-risk submissions are tracked in ai_inventory.json.")