# AI Steering Committee Decision Memo

**TO:** AI Steering Committee; VP of Primary Metals Operations; Plant EHS Lead  
**FROM:** AI Governance Lead  
**DATE:** December 17, 2026  
**SUBJECT:** Pre-Pilot Gate 1 Decision — SmelterSafe LOTO Copilot (`AIMS-2026-004`)  
**RECOMMENDED DECISION:** **APPROVE WITH CONDITIONS** (60-Day Supervised Pilot — Line 2 Only)

---

## 1. Purpose & Context

Primary Metals Operations submitted `INTAKE-2026-004` (*SmelterSafe LOTO Copilot*), a VPC-hosted RAG assistant (`Llama-3.3-70B-Instruct`, zero external data egress) designed to help 45 maintenance technicians at Massena Rolling Mill Line 2 locate Lockout/Tagout (LOTO) procedures across 1,400+ pages of SOPs.

Automated policy-as-code evaluation (`policy/risk_tiering.rego`) classified the system as **`HIGH` risk** due to `plant_floor` deployment, `physical_safety_impact: true`, and `generates_operational_instructions: true`. It also triggered a deterministic blocking condition: **`citation_verification_enabled` is currently `false`**.

---

## 2. Decision & Release Conditions

**Decision: APPROVE WITH CONDITIONS** — Authorized for a **limited 60-day supervised pilot on Rolling Mill Line 2 only**, pending closure of **4 mandatory pre-pilot conditions** (verified prior to granting user access):

1. **Deterministic Citation Verification & Abstention (`A.6` — CI Blocker):** Enable `citation_verification_enabled: true` so every response includes a verbatim, filename-verified SOP quote or abstains automatically. Pass a 50-scenario LOTO golden test set with **0% ungrounded safety instructions**.
2. **SOP Corpus Freeze & Lineage (`A.4`):** Purge all superseded/archived SharePoint PDFs from the vector index and lock an approved manifest of `SOP-LOTO-001`–`312` with SHA-256 revision hashing.
3. **Plant-Floor UI Transparency & Acknowledgment (`A.8`):** Deploy a persistent banner stating outputs are **advisory only and cannot replace physical zero-energy verification**, with one-click links to the controlled PDF and a flag-inaccuracy button.
4. **EHS Stop-Work Authority & Bi-Weekly Audit (`A.3` / `A.9`):** Formally grant the Plant EHS Lead unilateral authority to pause the pilot immediately upon any safety discrepancy, with bi-weekly near-miss reviews during the 60-day window.

---

## 3. Three Monthly Executive Governance Metrics

To maintain pilot authorization, the Technical Owner and Business Owner will report three metrics monthly to the AI Steering Committee:

1. **Grounded Citation & Abstention Accuracy (%)**
   * *Definition:* Percentage of sampled plant-floor queries returning a verbatim-verified SOP citation or an appropriate abstention on unindexed equipment.
   * *Target:* **≥ 99.0%** overall; **0%** ungrounded LOTO instructions.
2. **Human-in-the-Loop Override & Disagreement Rate (%)**
   * *Definition:* Share of technician queries flagged as inaccurate, incomplete, or overridden in favor of manual CMMS lookup (monitors both model quality and automation complacency).
   * *Target:* Tracked baseline; sustained drop near 0% paired with safety audit misses triggers refresher training for complacency.
3. **SOP Corpus Sync Latency (Hours / %)**
   * *Definition:* Percentage of approved EHS/LOTO SOP revisions re-indexed into the RAG store within 24 hours of Document Control approval.
   * *Target:* **≥ 99.0% within 24 hours** (prevents stale-procedure hallucinations).

---

## 4. Next Review Gate

* **Pilot Launch Gate:** Verified closure of Conditions 1–4 and passing `intake_gate.yml` CI run.
* **Formal Re-Evaluation:** **February 15, 2027** (End of 60-day pilot — decide *Expand*, *Extend*, or *Retire*).