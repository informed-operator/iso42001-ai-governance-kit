package ai.governance.intake

import rego.v1

# ---------------------------------------------------------------------------
# Prohibited Practice Triggers (EU AI Act Art. 5 alignment)
# ---------------------------------------------------------------------------
prohibited_reasons contains msg if {
	input.risk_indicators.biometric_or_emotion_recognition == true
	msg := "PROHIBITED_TRIGGER: Workplace biometric or emotion recognition is prohibited under organizational AI policy (stricter than EU AI Act Art. 5, which bans workplace emotion recognition subject to medical/safety exceptions and prohibits only specific biometric uses)."
}

# ---------------------------------------------------------------------------
# High-Risk Triggers (ISO/IEC 42001 + EU AI Act Annex III / Safety Boundary)
# ---------------------------------------------------------------------------
high_risk_reasons contains msg if {
	input.risk_indicators.physical_safety_impact == true
	msg := "HIGH_RISK_TRIGGER: System carries physical safety impact (risk_indicators.physical_safety_impact=true)."
}

high_risk_reasons contains msg if {
	input.risk_indicators.safety_component_of_machinery == true
	msg := "HIGH_RISK_TRIGGER: System functions as a safety component of machinery."
}

high_risk_reasons contains msg if {
	input.deployment_context.environment == "plant_floor"
	msg := "HIGH_RISK_TRIGGER: Deployment in plant_floor operational environment requires mandatory EHS and Steering Committee review."
}

high_risk_reasons contains msg if {
	input.risk_indicators.generates_operational_instructions == true
	msg := "HIGH_RISK_TRIGGER: System generates operational or maintenance instructions."
}

high_risk_reasons contains msg if {
	input.risk_indicators.automated_disciplinary_or_hr_decision == true
	msg := "HIGH_RISK_TRIGGER: Automated HR or disciplinary decision-making falls under high-risk worker management."
}

high_risk_reasons contains msg if {
	input.autonomy_and_oversight.autonomy_level == "automated_actuation"
	msg := "HIGH_RISK_TRIGGER: Automated physical or system actuation without human approval."
}

# ---------------------------------------------------------------------------
# Medium-Risk Triggers
# ---------------------------------------------------------------------------
medium_risk_reasons contains msg if {
	input.affected_stakeholders.affects_workers_or_employment == true
	msg := "MEDIUM_RISK_TRIGGER: System directly affects workers or workplace workflows."
}

medium_risk_reasons contains msg if {
	input.data_profile.highest_data_classification in {"confidential", "restricted_safety_or_regulated"}
	msg := sprintf("MEDIUM_RISK_TRIGGER: Processes %s data.", [input.data_profile.highest_data_classification])
}

medium_risk_reasons contains msg if {
	input.data_profile.contains_pii == true
	msg := "MEDIUM_RISK_TRIGGER: System processes personally identifiable information (PII)."
}

medium_risk_reasons contains msg if {
	input.model_architecture.hosting_boundary == "public_multi_tenant_api"
	msg := "MEDIUM_RISK_TRIGGER: Uses external multi-tenant model API."
}

medium_risk_reasons contains msg if {
	input.data_profile.contains_worker_telemetry == true
	msg := "MEDIUM_RISK_TRIGGER: System processes worker telemetry data."
}

# ---------------------------------------------------------------------------
# Blocking Control Gaps (Must resolve prior to pilot go-live)
# ---------------------------------------------------------------------------
blocking_conditions contains msg if {
	input.model_architecture.retrieval_augmented == true
	input.risk_indicators.generates_operational_instructions == true
	object.get(input.model_architecture, "citation_verification_enabled", false) == false
	msg := "BLOCKING_CONTROL_GAP: RAG system generating operational instructions lacks deterministic citation verification (citation_verification_enabled=false)."
}

blocking_conditions contains msg if {
	input.model_architecture.hosting_boundary == "public_multi_tenant_api"
	input.data_profile.highest_data_classification == "restricted_safety_or_regulated"
	msg := "BLOCKING_CONTROL_GAP: Restricted safety/regulated data cannot be sent to a public multi-tenant API."
}

blocking_conditions contains msg if {
	input.data_profile.used_for_model_training == true
	input.data_profile.contains_pii == true
	msg := "BLOCKING_CONTROL_GAP: PII data cannot be used for model training without dedicated DPIA sign-off."
}

# ---------------------------------------------------------------------------
# Derived Risk Tier
# ---------------------------------------------------------------------------
risk_tier := "PROHIBITED" if {
	count(prohibited_reasons) > 0
} else := "HIGH" if {
	count(high_risk_reasons) > 0
} else := "MEDIUM" if {
	count(medium_risk_reasons) > 0
} else := "LOW"

# ---------------------------------------------------------------------------
# Required Governance Artifacts & Approvers
# ---------------------------------------------------------------------------
required_artifacts := [
	"ai_inventory_entry",
	"iso42001_annex_a_gap_assessment",
	"ai_impact_assessment",
	"eu_ai_act_nist_crosswalk",
	"steering_committee_memo",
] if {
	risk_tier == "HIGH"
} else := [
	"ai_inventory_entry",
	"iso42001_lightweight_checklist",
	"data_privacy_review",
] if {
	risk_tier == "MEDIUM"
} else := [
	"ai_inventory_entry",
] if {
	risk_tier == "LOW"
} else := []

required_approvers := ["AI Steering Committee", "Plant EHS Lead", "Information Security"] if {
	risk_tier == "HIGH"
} else := ["AI Governance Lead", "Data Privacy Officer"] if {
	risk_tier == "MEDIUM"
} else := ["AI Governance Lead"] if {
	risk_tier == "LOW"
} else := ["REJECTED - Prohibited Use Case"]

# ---------------------------------------------------------------------------
# Final Decision Summary Object
# ---------------------------------------------------------------------------
decision := {
	"submission_id": input.submission_id,
	"system_name": input.system_name,
	"risk_tier": risk_tier,
	"pilot_gate_status": gate_status,
	"triggers": array.concat(
		array.concat([r | some r in prohibited_reasons], [r | some r in high_risk_reasons]),
		[r | some r in medium_risk_reasons],
	),
	"blocking_conditions": [c | some c in blocking_conditions],
	"required_artifacts": required_artifacts,
	"required_approvers": required_approvers,
}

gate_status := "REJECTED" if {
	risk_tier == "PROHIBITED"
} else := "REQUIRES_STEERING_COMMITTEE_WITH_CONDITIONS" if {
	risk_tier == "HIGH"
	count(blocking_conditions) > 0
} else := "REQUIRES_STEERING_COMMITTEE" if {
	risk_tier == "HIGH"
} else := "CONDITIONAL_GOVERNANCE_REVIEW" if {
	count(blocking_conditions) > 0
} else := "ELIGIBLE_FOR_STANDARD_APPROVAL"