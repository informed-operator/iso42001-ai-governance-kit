# iso42001-ai-governance-kit

> **Note:** All company names, personnel, sites, and SOP identifiers in this repository are fictionalized (`Allegheny Light Metals`, *Massena Rolling Mill — Line 2*). No proprietary or live plant safety data is included.

An end-to-end **ISO/IEC 42001:2023 AI governance starter kit** that traces one high-risk industrial AI use case—**SmelterSafe LOTO Copilot (`AIMS-2026-004`)**—from pre-pilot intake through automated **Policy-as-Code (OPA/Rego)** risk tiering, Annex A gap assessment, EU AI Act / NIST AI RMF 1.0 crosswalk, and an executive **AI Steering Committee decision memo**.

Rather than treating AI governance as static PDFs, the intake rules execute as code in CI: **a high-risk submission cannot bypass Steering Committee review, and a safety-critical RAG system lacking citation verification triggers a deterministic blocking condition.**

---

## Repository Structure

```text
iso42001-ai-governance-kit/
├── README.md                          # End-to-end walkthrough (this file)
├── intake/
│   ├── intake_schema.json             # Draft 2020-12 JSON Schema for pre-pilot AI intake
│   └── submissions/
│       ├── loto_copilot_intake.json   # High-risk submission (SmelterSafe LOTO Copilot)
│       └── shift_summary_intake.json  # Low-risk control submission (proves tiering logic)
├── policy/
│   ├── risk_tiering.rego              # OPA rules: PROHIBITED / HIGH / MEDIUM / LOW + blockers
│   └── risk_tiering_test.rego         # opa test suite verifying triggers & bypass prevention
├── registry/
│   └── ai_inventory.json              # Canonical AI system registry entry (AIMS-2026-004)
├── assessments/
│   ├── iso42001_annex_a_gap.md        # Clause-by-clause Annex A.2–A.10 gap assessment
│   ├── ai_impact_assessment.md        # Failure mode, safety, and workforce impact analysis
│   └── eu_ai_act_nist_crosswalk.md    # EU AI Act classification + NIST AI RMF 1.0 mapping
├── governance/
│   └── steering_committee_memo.md     # 1-page memo -> APPROVE WITH CONDITIONS + 3 KPIs
└── .github/workflows/
    └── intake_gate.yml                # Validates JSON schemas, runs opa test & opa eval