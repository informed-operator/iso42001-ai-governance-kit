# AI Impact Assessment — `AIMS-2026-004`

**System:** SmelterSafe LOTO Copilot (`INTAKE-2026-004`)  
**Site / Scope:** Massena Rolling Mill — Line 2 (45 maintenance users, pre-pilot)  
**Business Owner:** Dana Kowalski (Plant EHS & Reliability Manager)  
**Risk Tier:** `HIGH` (derived via `policy/risk_tiering.rego`)  
**Assessment Date:** December 17, 2026  

---

## 1. Affected Stakeholders & Context

* **Direct Users:** Millwrights, industrial electricians, and shift maintenance supervisors executing Lockout/Tagout (LOTO) energy isolation across rolling mill equipment.
* **Indirectly Affected Groups:** Line operators working in adjacent lockout zones and contract maintenance personnel relying on permit handoffs.
* **Operational Context:** Advisory-only lookup assistant querying `SOP-LOTO-001` through `SOP-LOTO-312`, CMMS energy isolation matrices, and PPE/arc-flash hazard tables. **The system does not actuate equipment, sign permits, or replace physical zero-energy verification.**

---

## 2. Failure Mode & Risk Analysis

| Failure Mode | Potential Harm / Impact | Affected Group | Inherent Severity | Inherent Likelihood | Required Mitigation | Residual Risk |
| :--- | :--- | :--- | :---: | :---: | :--- | :---: |
| **Omitted energy isolation step** (e.g., drops secondary pneumatic bleed or residual hydraulic valve) | Catastrophic — severe injury, crush hazard, electrocution, or fatality | Millwrights, electricians, nearby operators | **Critical** | Moderate *(without citation gate)* | Mandatory verbatim SOP citation verification (`A.6`) + abstention on partial matches + physical zero-energy test | **Low–Moderate** |
| **Stale / superseded SOP retrieval** (pulls archived SharePoint PDF instead of active revision) | High — technician follows outdated lockout sequence or PPE rating | All maintenance staff & contractors | **Critical** | High *(pre-remediation)* | Purge archived PDFs; SHA-256 revision-tracked corpus manifest; 24-hour sync SLA (`A.4`, `A.7`) | **Low** |
| **Wrong equipment ID cross-mapping** (confuses Line 1 vs. Line 2 breaker/valve tags) | High — isolation performed on wrong circuit; unexpected startup | Maintenance technicians | **Critical** | Moderate | Hard-coded abstention when equipment tag is absent or ambiguous; mandatory tag cross-check in CMMS | **Low** |
| **Automation complacency** (technicians skip reading canonical SOP PDF and treat assistant summary as authoritative) | High — gradual erosion of stop-work rigor and independent verification | Plant workforce | **High** | Moderate–High | Persistent UI disclaimer banner, inline link to controlled PDF, monthly override-rate tracking (`A.8`, `A.9`) | **Low–Moderate** |
| **Unapproved scope creep** (used for ad-hoc procedures on non-indexed equipment or emergency troubleshooting) | Moderate–High — improvised unsafe work steps | Contractors & night-shift crews | **High** | Moderate | Out-of-scope refusal prompt, logged query audits, Plant EHS Lead kill-switch authority (`A.3`) | **Low** |

---

## 3. Workforce, Equity & Privacy Considerations

* **No Worker Surveillance or Disciplinary Use:** `contains_pii: false`, `contains_worker_telemetry: false`, and `used_for_model_training: false`. Query logs are aggregated strictly for safety accuracy and system drift auditing—not individual technician performance scoring.
* **Skill & Experience Disparity:** Newer apprentices and short-term contractors are more vulnerable to automation complacency than senior electricians. Onboarding for the 60-day pilot must explicitly train all 45 users that the copilot is a **search aid, not a safety permit**.
* **Fallback Continuity:** Manual CMMS binder lookup and supervisor pre-job briefs remain the active fallback procedure if the assistant abstains or goes offline.

---

## 4. Residual Risk Sign-Off

Pending closure of the three pre-pilot blockers in `assessments/iso42001_annex_a_gap.md` (`A.4`, `A.6`, `A.8`), residual risk for a supervised 60-day pilot on Rolling Mill Line 2 is **Acceptable with Controls**. Any expansion to additional mill lines or plant sites requires a fresh impact assessment.