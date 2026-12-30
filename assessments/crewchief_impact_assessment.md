# AI Impact Assessment — CrewChief TO Copilot

* **Submission ID:** `INTAKE-2026-006`
* **System Name:** CrewChief TO Copilot
* **Risk Tier:** `HIGH` (safety-critical flightline maintenance guidance)
* **Lifecycle Stage:** `pre_pilot`
* **Owner:** Operations Engineering
* **Status:** Draft — Pending Steering Committee & EHS/QA Sign-Off
* **Note:** All aircraft designations and Technical Order (T.O.) references (e.g., F-57, `T.O. 1X-99A-2-00-001`) are fictional.

---

## 1. Intended Use & Scope
Retrieval-augmented assistant that helps flightline technicians locate exact F-57 Systems Technical Order (T.O.) troubleshooting trees, pinout tables, and torque/safety warnings during pre-flight and unscheduled maintenance.

**Out of Scope:**
* Signing off Red-X or Red-Diagonal aircraft maintenance discrepancies.
* Substituting for official flightline Technical Order compliance during active troubleshooting.
* Generating improvised wiring or hydraulic bypass procedures absent an approved T.O.

---

## 2. Primary Risks & Safety Impact
| Risk Category | Failure Mode | Severity | Mitigation |
| :--- | :--- | :--- | :--- |
| **Hallucinated / Altered Procedure** | Assistant fabricates torque specs, pinouts, or troubleshooting steps not present in the source T.O. | High | Strict retrieval-only grounding with mandatory inline citation to source T.O. section and revision date. |
| **Superseded T.O. Citation** | Index serves an outdated T.O. or misses a recent Time Compliance Technical Order (TCTO). | High | Automated ingestion gate checking T.O. revision dates; flag unindexed or superseded cards for immediate QA review. |
| **Automation Bias** | Technician trusts assistant summary over official source docs during high-tempo flightline work. | High | Read-only advisory UI; mandatory warning banner prior to bus energization steps; explicit QA verification required. |

---

## 3. ISO/IEC 42001 Annex A Control Mapping
| Control Area | Implementation Status | Evidence / Operational Control |
| :--- | :--- | :--- |
| **A.6.2.6 — Data Provenance** | `met` | Corpus restricted to versioned, QA-approved F-57 T.O. PDFs with revision metadata preserved at chunk level. |
| **A.8.2 — Human Oversight** | `met` | Human-in-the-loop required for all actions; technicians and QA retain sole authority for Red-X / Red-Diagonal sign-offs. |
| **A.9.3 — Incident Reporting** | `in_progress` | Escalation workflow for incorrect citations or superseded T.O. flags to be finalized prior to `pilot` gate approval. |

---

## 4. Residual Risk & Pilot Gate Conditions
* **Pre-Pilot Status:** Eligible for offline/shadow evaluation only.
* **Blocking Conditions for `pilot`:** Complete `A.9.3` incident reporting workflow and record formal EHS/QA and Steering Committee sign-off before live flightline use.