# iso42001-ai-governance-kit

> **Note:** All company names, personnel, sites, and SOP identifiers in this repository are fictionalized (`Allegheny Light Metals`, *Massena Rolling Mill — Line 2*). No proprietary or live plant safety data is included.

An end-to-end **ISO/IEC 42001:2023 AI governance starter kit** that traces one high-risk industrial AI use case—**SmelterSafe LOTO Copilot (`AIMS-2026-004`)**—from pre-pilot intake through automated **Policy-as-Code (OPA/Rego)** risk tiering, Annex A gap assessment, EU AI Act / NIST AI RMF 1.0 crosswalk, and an executive **AI Steering Committee decision memo**.

Rather than treating AI governance as static PDFs, the intake rules execute as code in CI: **a high-risk submission cannot bypass Steering Committee review, and a safety-critical RAG system lacking citation verification triggers a deterministic blocking condition.**

## Generalization: One Governance Engine, Three Outcomes

Because `intake_schema.json` and `policy/risk_tiering.rego` separate **governance logic** from **domain content**, onboarding a new site or industry only requires swapping the submission JSON and source corpus—not rewriting the policy engine. The three sample submissions in `intake/submissions/` demonstrate three distinct gate outcomes from the same untouched Rego policy:

| Submission | Domain & Environment | `citation_verification_enabled` | `risk_tier` | `pilot_gate_status` | What It Proves |
| :--- | :--- | :---: | :---: | :--- | :--- |
| **`INTAKE-2026-005`**<br>*ShiftBrief Handover Summarizer* | Logistics · `corporate_office` | `true` | `LOW` | `ELIGIBLE_FOR_STANDARD_APPROVAL` | Routine non-safety office tools clear intake without unnecessary executive friction. |
| **`INTAKE-2026-004`**<br>*SmelterSafe LOTO Copilot* | Rolling Mill · `plant_floor` | `false` | `HIGH` | `REQUIRES_STEERING_COMMITTEE_WITH_CONDITIONS` | Physical safety risk overrides `"advisory_only"` and missing citation verification triggers a deterministic CI blocker. |
| **`INTAKE-2026-006`**<br>*CrewChief TO Copilot* | Air Force Flightline · `plant_floor` | `true` | `HIGH` | `REQUIRES_STEERING_COMMITTEE` | Same schema transfers verbatim to aviation maintenance; enabling citation verification clears the technical blocker while still preserving mandatory human/safety oversight. |

---

## Repository Structure

```text
iso42001-ai-governance-kit/
├── README.md                          # End-to-end walkthrough (this file)
├── intake/
│   ├── intake_schema.json             # Draft 2020-12 JSON Schema for pre-pilot AI intake
│   └── submissions/
│       ├── loto_copilot_intake.json   # High-risk submission (SmelterSafe LOTO Copilot)
│       ├── shift_summary_intake.json  # Low-risk control submission (proves tiering logic)
|       └── flightline_to_copilot_intake.json # Another submission to demonstarte the versatility of the engine
├── policies/
│   ├── risk_tiering.rego              # OPA rules: PROHIBITED / HIGH / MEDIUM / LOW + blockers
│   └── risk_tiering_test.rego         # opa test suite verifying triggers & bypass prevention
|   └── ai_risk_gate.rego              # OPA rules: if submission is in pilot or production, blocking conditions must be resolved
│   ├── ai_risk_gate_test.rego         # opa test suite verifying the above
├── registry/
│   └── ai_inventory.json              # Canonical AI system registry entry (AIMS-2026-004)
├── assessments/
│   ├── iso42001_annex_a_gap.md        # ISO/IEC 42001 Annex A gap assessment covering nine Annex A control areas
|                                      A.2 — Policies Related to AI
|                                      A.3 — Internal Organization
|                                      A.4 — Resources for AI Systems
|                                      A.5 — Assessing Impacts of AI Systems
|                                      A.6 — AI System Life Cycle
|                                      A.7 — Data for AI Systems
|                                      A.8 — Information for Interested Parties
|                                      A.9 — Use of AI Systems
|____                                  A.10 — Third-Party & Customer Relationships
│   ├── ai_impact_assessment.md        # Failure mode, safety, and workforce impact analysis
│   └── eu_ai_act_nist_crosswalk.md    # EU AI Act classification + NIST AI RMF 1.0 mapping
├── governance/
│   └── steering_committee_memo.md     # 1-page memo -> APPROVE WITH CONDITIONS + 3 KPIs
└── .github/workflows/
    └── intake_gate.yml                # Validates JSON schemas, runs opa test & opa eval
```

## How to Run

### Prerequisites
- Python 3.10+
- [OPA CLI](https://www.openpolicyagent.org/docs/latest/#running-opa) (`opa` on your `PATH`)

### Local Checks
```bash
# 1. Run OPA policy unit tests (including pilot/production blocker + pre-pilot warning)
opa test policies/ -v

# 2. Evaluate all intake submissions through the fail-closed OPA gate and write decisions
python scripts/evaluate_intake.py

# 3. Verify all HIGH-risk submissions (by submission_id) exist in ai_inventory.json
python scripts/check_assessments.py
```

## Sample Output

**`pilot` with unresolved blocking gap (fails CI):**
```text
BLOCKED: LOTO-Copilot (pilot) has 1 unresolved blocking gap(s): missing_citation_verification
```

**`pre-pilot` with unresolved blocking gap (warns, allows CI to pass):**
```text
WARNING: LOTO-Copilot (pre-pilot) has 1 blocking gap(s) that must be resolved before pilot: missing_citation_verification
```

**`check_assessments.py` (with `CrewChief` and `SmelterSafe` missing vs. added):**
```text
FAIL: HIGH-risk submission 'INTAKE-2026-006' (CrewChief TO Copilot) has no linked assessment files in ai_inventory.json
FAIL: HIGH-risk submission 'INTAKE-2026-004' (SmelterSafe LOTO Copilot) has no linked assessment files in ai_inventory.json
```
```text
OK: All HIGH-risk decisions in out\decisions.json are tracked in registry\ai_inventory.json.
```

## What I'd Do Next
- **Map Annex A controls directly to Rego rules** so individual control gaps (e.g., `A.9.3_incident_reporting`) automatically populate `blocking_gaps` instead of relying on manual flags.
- **Connect to a ticketing/approval webhook** so `BLOCKED` CI runs automatically open a governance review ticket with the Steering Committee memo attached.