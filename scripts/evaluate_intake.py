import argparse
import glob
import json
import subprocess
import sys
from pathlib import Path


def evaluate_submissions(submissions_glob: str, policies_dir: str) -> tuple[list[dict], int]:
    decisions: list[dict] = []
    exit_code = 0

    for path in sorted(glob.glob(submissions_glob)):
        raw = subprocess.check_output(
            [
                "opa",
                "eval",
                "-f",
                "values",
                "-d",
                policies_dir,
                "-i",
                path,
                "data.ai.governance.intake",
            ],
            text=True,
        ).strip()

        if not raw:
            raise RuntimeError(f"OPA returned empty output for {path}")

        parsed = json.loads(raw)
        if not parsed or not isinstance(parsed[0], dict):
            raise RuntimeError(f"Unexpected OPA result structure for {path}: {parsed!r}")

        pkg = parsed[0]
        if "decision" not in pkg or "deny" not in pkg:
            raise KeyError(
                f"Policy contract mismatch for {path}: expected 'decision' and 'deny', got {sorted(pkg.keys())}"
            )

        decision = pkg["decision"]
        denies = pkg["deny"]
        warns = pkg.get("warn", [])

        if not isinstance(decision, dict):
            raise RuntimeError(f"Expected 'decision' to be an object for {path}, got {type(decision).__name__}")
        if not isinstance(denies, list):
            raise RuntimeError(f"Expected 'deny' to be a list for {path}, got {type(denies).__name__}")

        for req_key in ("risk_tier", "system_name"):
            if req_key not in decision:
                raise KeyError(f"Missing required decision key '{req_key}' for {path}")

        record = {
            "source_file": path,
            "submission_id": decision.get("submission_id") or Path(path).stem,
            "system_name": decision["system_name"],
            "risk_tier": decision["risk_tier"],
            "pilot_gate_status": decision.get("pilot_gate_status"),
            "blocking_conditions": decision.get("blocking_conditions", []),
            "required_artifacts": decision.get("required_artifacts", []),
            "required_approvers": decision.get("required_approvers", []),
            "deny": denies,
            "warn": warns,
        }
        decisions.append(record)

        print(f"\n=== {path} ===")
        print(json.dumps(decision, indent=2))

        for msg in warns:
            print(f"WARN: {msg}")

        if denies:
            for msg in denies:
                print(f"FAIL: {msg}")
            exit_code = 1
        elif decision["risk_tier"] == "PROHIBITED":
            print(f"FAIL: {decision['system_name']} triggered a PROHIBITED rule.")
            exit_code = 1
        elif decision["risk_tier"] == "HIGH":
            print(
                f"GATE: {decision['system_name']} classified HIGH RISK -> Steering Committee packet & EHS sign-off required."
            )

    return decisions, exit_code


def main() -> int:
    parser = argparse.ArgumentParser(description="Evaluate AI intake submissions with OPA.")
    parser.add_argument(
        "--submissions",
        default="intake/submissions/*.json",
        help="Glob pattern for intake submission JSON files.",
    )
    parser.add_argument(
        "--policies",
        default="policies/",
        help="Directory containing Rego policies.",
    )
    parser.add_argument(
        "--output",
        type=Path,
        default=Path("out/decisions.json"),
        help="Output JSON path for evaluated decisions.",
    )
    args = parser.parse_args()

    decisions, exit_code = evaluate_submissions(args.submissions, args.policies)

    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(json.dumps(decisions, indent=2) + "\n", encoding="utf-8")
    print(f"\nWrote {len(decisions)} decision(s) to {args.output}")

    return exit_code


if __name__ == "__main__":
    sys.exit(main())