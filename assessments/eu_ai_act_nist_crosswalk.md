# EU AI Act Classification & NIST AI RMF 1.0 Crosswalk — `AIMS-2026-004`

**System:** SmelterSafe LOTO Copilot (`INTAKE-2026-004`)  
**Internal Risk Tier:** `HIGH` (`policy/risk_tiering.rego`)  
**Date:** December 17, 2026  

---

## 1. EU AI Act Risk Classification Analysis

| EU AI Act Provision | Applicability Assessment | Classification Outcome |
| :--- | :--- | :--- |
| **Article 5 — Prohibited Practices** | Does not perform workplace emotion recognition, biometric categorization, social scoring, or subliminal manipulation (`biometric_or_emotion_recognition: false`). | **Not Prohibited** |
| **Annex III — High-Risk AI Systems** | The system is an *advisory-only* RAG lookup tool and **not** a safety component integrated into machinery (`safety_component_of_machinery: false`), nor does it make automated employment/disciplinary decisions. However, because it generates operational energy-isolation guidance on a plant floor (`physical_safety_impact: true`), internal governance voluntarily applies **High-Risk equivalent controls** regardless of strict Annex III boundary interpretation. | **Managed as High-Risk (Internal Policy)** |
| **Article 50 — Transparency Obligations** | Interacts directly with human technicians using a generative LLM (`Llama-3.3-70B-Instruct`). Users must be informed they are interacting with an AI system and that outputs require verification against controlled SOPs. | **Applicable — Closed via A.8 UI Banner** |

> **Governance Rationale:** Treating `AIMS-2026-004` under High-Risk controls avoids legal hair-splitting over "advisory vs. safety component" while ensuring full audit readiness under both ISO/IEC 42001 and the EU AI Act.

---

## 2. NIST AI RMF 1.0 Crosswalk

| NIST AI RMF Function | Core Outcome | Concrete Control in `iso42001-ai-governance-kit` | ISO 42001 Annex A | Owner |
| :--- | :--- | :--- | :---: | :--- |
| **GOVERN** | Clear accountability, policy-as-code guardrails, and executive oversight | `policy/risk_tiering.rego` enforced in GitHub Actions (`intake_gate.yml`); Plant EHS Lead holds unilateral pilot pause authority; AI Steering Committee review memo. | A.2, A.3 | AI Steering Committee / EHS |
| **MAP** | Defined system scope, hazard boundaries, and stakeholder context | `intake/submissions/loto_copilot_intake.json` documents out-of-scope uses, affected worker groups, CMMS/SOP data sources, and `advisory_only` boundary. | A.4, A.5, A.7 | Business Owner |
| **MEASURE** | Quantitative verification of accuracy, groundedness, and drift | Pre-pilot 50-scenario LOTO golden test set; deterministic verbatim citation check; monthly KPI tracking (*Grounded Citation & Abstention Accuracy*, *Override Rate*, *SOP Sync Latency*). | A.6 | Technical Owner |
| **MANAGE** | Operational controls, human oversight, fallback, and incident response | Mandatory zero-energy physical verification; prominent UI disclaimer & inline PDF link; bi-weekly EHS near-miss audit; manual CMMS binder fallback if system abstains or fails. | A.8, A.9, A.10 | Plant EHS Lead / Technical Owner |