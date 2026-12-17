# ISO/IEC 42001:2023 Annex A Gap Assessment — `AIMS-2026-004`

**System:** SmelterSafe LOTO Copilot (`INTAKE-2026-004`)  
**Site / Scope:** Massena Rolling Mill — Line 2 (Pre-Pilot, 45 maintenance users)  
**Risk Tier:** `HIGH` (derived via `policy/risk_tiering.rego`)  
**Assessment Date:** December 17, 2026  

---

## Executive Summary

Across the **9 ISO/IEC 42001:2023 Annex A control domains (A.2–A.10)** evaluated for `AIMS-2026-004`:

* **Compliant:** 2 (`A.5`, `A.9`)
* **Partial:** 3 (`A.3`, `A.7`, `A.10`)
* **Gap (Pre-Pilot Blocker / Condition):** 4 (`A.2`, `A.4`, `A.6`, `A.8`)

No system-level control blocks conceptual approval, but **`A.4` (SOP corpus hygiene)**, **`A.6` (deterministic citation verification + golden test set)**, and **`A.8` (plant-floor UI disclaimers)** must be closed prior to Line 2 pilot launch.

---

## Control-by-Control Gap Matrix (Annex A.2 – A.10)

| Annex A Control | Objective Summary | Current State for `AIMS-2026-004` | Status | Remediation Action & Owner | Target Gate |
| :--- | :--- | :--- | :---: | :--- | :--- |
| **A.2 — Policies Related to AI** | Establish, approve, and maintain an organizational AI policy aligned with business and safety objectives. | Corporate AI Acceptable Use Policy exists, but it does not specify mandatory EHS rules for RAG assistants querying life-safety SOPs. | **Gap** | Add a *Plant-Floor Safety AI Addendum* prohibiting unverified procedural outputs. *(Owner: AI Governance Lead + EHS)* | Pre-Pilot |
| **A.3 — Internal Organization** | Define clear roles, accountability, escalation paths, and reporting structures for AI risk. | `business_owner` and `technical_owner` are assigned in `registry/ai_inventory.json`, and `HIGH` tier routes to the AI Steering Committee. Formal EHS stop-work / kill-switch authority is not yet written into the charter. | **Partial** | Update AI Steering Committee charter to grant Plant EHS Lead unilateral pilot pause authority. *(Owner: AI Steering Committee)* | Pre-Pilot |
| **A.4 — Resources for AI Systems** | Identify and document data, tooling, compute, and human competence resources required across the lifecycle. | VPC-hosted `Llama-3.3-70B-Instruct` compute is provisioned. However, SharePoint contains superseded/archived LOTO PDFs alongside active revisions, creating stale-procedure risk. | **Gap** | Freeze an approved SOP corpus manifest with SHA-256 revision tracking and purge archived PDFs from the RAG index. *(Owner: Technical Owner + Document Control)* | **Blocker** (Pre-Pilot) |
| **A.5 — Assessing Impacts of AI Systems** | Conduct structured impact assessments covering safety, human rights, workforce, and operational risks. | Formal impact assessment completed for `AIMS-2026-004` (`assessments/ai_impact_assessment.md`), covering omitted isolation steps, wrong equipment IDs, and automation complacency. | **Compliant** | Re-run impact assessment upon any scope expansion beyond Rolling Mill Line 2. *(Owner: Business Owner)* | Ongoing |
| **A.6 — AI System Life Cycle** | Define verification, validation, testing, deployment, and monitoring controls throughout the AI lifecycle. | Pre-pilot intake and OPA risk-tiering gate run in CI (`intake_gate.yml`). **Critical gap:** `citation_verification_enabled` is `false`, and no automated safety evaluation set exists yet. | **Gap** | Enable verbatim citation verification + abstention on unindexed equipment IDs, and pass a 50-scenario LOTO golden test set before go-live. *(Owner: Technical Owner)* | **Blocker** (Pre-Pilot) |
| **A.7 — Data for AI Systems** | Govern data acquisition, quality, provenance, and preparation for AI training, testing, and RAG retrieval. | CMMS Energy Isolation Matrix and `SOP-LOTO-001`–`312` are inventoried and contain no PII (`used_for_model_training: false`). Automated sync latency between CMMS/SOP edits and vector re-indexing is unmeasured. | **Partial** | Implement automated 24-hour SOP sync check and report *SOP Corpus Sync Latency* monthly to the Steering Committee. *(Owner: Data Engineering)* | Pilot Week 2 |
| **A.8 — Information for Interested Parties** | Provide clear transparency, usage boundaries, and documentation to users and affected stakeholders. | Out-of-scope uses are documented in intake JSON, but the plant-floor query UI lacks prominent banners stating outputs are advisory-only and cannot replace physical zero-energy verification. | **Gap** | Deploy mandatory UI acknowledgment banner, inline SOP revision link, and technician feedback/flag button before onboarding 45 Line 2 users. *(Owner: Technical Owner + EHS)* | **Blocker** (Pre-Pilot) |
| **A.9 — Use of AI Systems** | Ensure responsible operation, human oversight, and adherence to intended use boundaries. | Human-in-the-loop requirement mandates authorized technician and shift supervisor cross-check plus physical zero-energy testing; manual CMMS binder fallback procedure is documented. | **Compliant** | Audit adherence via bi-weekly EHS near-miss reviews and monthly technician override-rate metric. *(Owner: Plant EHS Lead)* | Pilot |
| **A.10 — Third-Party & Customer Relationships** | Manage supplier, model-provider, and hosting obligations affecting AI safety and compliance. | Open-weights `Llama-3.3-70B-Instruct` runs inside VPC isolation (`external_data_egress: false`), avoiding public multi-tenant API exposure. Model license terms and internal security patching SLA require formal annual attestation. | **Partial** | Attach open-weights license compliance note and VPC patching schedule to vendor/model record in `registry/ai_inventory.json`. *(Owner: InfoSec + Legal)* | Day 30 |

---

## Traceability to Automated CI Gate

The **A.6 gap** above maps 1:1 to the deterministic failure flagged by `policy/risk_tiering.rego`:

```text
BLOCKING_CONTROL_GAP: RAG system generating operational instructions lacks deterministic citation verification (citation_verification_enabled=false).