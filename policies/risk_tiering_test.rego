package ai.governance.intake_test

import rego.v1

import data.ai.governance.intake

base_low_risk := {
	"submission_id": "INTAKE-2026-999",
	"submitted_at_utc": "2026-12-16T15:00:00Z",
	"system_name": "ShiftBrief Handover Summarizer",
	"business_unit": "Logistics",
	"business_owner": {"name": "Elena Rostova", "role": "Manager", "email": "e@example.com"},
	"technical_owner": {"name": "Marcus Vance", "role": "Engineer", "email": "m@example.com"},
	"purpose_and_use_case": {
		"summary": "Summarizes non-safety railcar and truck notes during shift handovers.",
		"intended_benefits": ["Faster handovers"],
		"out_of_scope_uses": ["Safety decisions"],
	},
	"deployment_context": {
		"environment": "corporate_office",
		"pilot_site": "Pittsburgh Hub",
		"estimated_user_count": 18,
		"lifecycle_stage": "pre_pilot",
	},
	"model_architecture": {
		"build_type": "in_house_rag",
		"vendor_or_model_name": "Llama-3.3-70B-Instruct",
		"hosting_boundary": "on_prem_or_vpc_isolated",
		"retrieval_augmented": true,
		"citation_verification_enabled": true,
	},
	"data_profile": {
		"data_sources": ["Shift Logs"],
		"highest_data_classification": "internal",
		"contains_pii": false,
		"contains_worker_telemetry": false,
		"used_for_model_training": false,
	},
	"affected_stakeholders": {
		"direct_users": ["Logistics Coordinators"],
		"indirectly_affected_groups": [],
		"affects_workers_or_employment": false,
	},
	"autonomy_and_oversight": {
		"autonomy_level": "advisory_only",
		"human_in_the_loop_role": "Coordinator",
		"override_mechanism": "Manual edit",
		"fallback_procedure": "Manual notes",
	},
	"risk_indicators": {
		"physical_safety_impact": false,
		"generates_operational_instructions": false,
		"safety_component_of_machinery": false,
		"biometric_or_emotion_recognition": false,
		"automated_disciplinary_or_hr_decision": false,
	},
}

test_low_risk_submission_passes_standard_gate if {
	res := intake.decision with input as base_low_risk
	res.risk_tier == "LOW"
	res.pilot_gate_status == "ELIGIBLE_FOR_STANDARD_APPROVAL"
	count(res.blocking_conditions) == 0
	res.required_artifacts == ["ai_inventory_entry"]
}

test_loto_copilot_routes_to_high_risk_with_blocking_condition if {
	loto := json.patch(base_low_risk, [
		{"op": "replace", "path": "/submission_id", "value": "INTAKE-2026-004"},
		{"op": "replace", "path": "/system_name", "value": "SmelterSafe LOTO Copilot"},
		{"op": "replace", "path": "/deployment_context/environment", "value": "plant_floor"},
		{"op": "replace", "path": "/model_architecture/citation_verification_enabled", "value": false},
		{"op": "replace", "path": "/data_profile/highest_data_classification", "value": "restricted_safety_or_regulated"},
		{"op": "replace", "path": "/affected_stakeholders/affects_workers_or_employment", "value": true},
		{"op": "replace", "path": "/risk_indicators/physical_safety_impact", "value": true},
		{"op": "replace", "path": "/risk_indicators/generates_operational_instructions", "value": true},
	])

	res := intake.decision with input as loto
	res.risk_tier == "HIGH"
	res.pilot_gate_status == "REQUIRES_STEERING_COMMITTEE_WITH_CONDITIONS"
	count(res.blocking_conditions) == 1
	"steering_committee_memo" in res.required_artifacts
	"Plant EHS Lead" in res.required_approvers
}

test_advisory_only_cannot_bypass_plant_floor_safety_gate if {
	attempted_bypass := json.patch(base_low_risk, [
		{"op": "replace", "path": "/autonomy_and_oversight/autonomy_level", "value": "advisory_only"},
		{"op": "replace", "path": "/risk_indicators/physical_safety_impact", "value": true},
	])

	res := intake.decision with input as attempted_bypass
	res.risk_tier == "HIGH"
}

test_emotion_recognition_is_prohibited if {
	prohibited := json.patch(base_low_risk, [
		{"op": "replace", "path": "/risk_indicators/biometric_or_emotion_recognition", "value": true},
	])

	res := intake.decision with input as prohibited
	res.risk_tier == "PROHIBITED"
	res.pilot_gate_status == "REJECTED"
}

test_worker_telemetry_escalates_to_medium_risk if {
	telemetry := json.patch(base_low_risk, [
		{"op": "replace", "path": "/data_profile/contains_worker_telemetry", "value": true},
	])

	res := intake.decision with input as telemetry
	res.risk_tier == "MEDIUM"
	res.pilot_gate_status == "ELIGIBLE_FOR_STANDARD_APPROVAL"
}