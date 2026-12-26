package ai.governance.intake

import rego.v1

base_intake := {
	"submission_id": "INTAKE-2026-004",
	"system_name": "SmelterSafe LOTO Copilot",
	"deployment_context": {
		"environment": "plant_floor",
		"lifecycle_stage": "pre_pilot",
	},
	"model_architecture": {
		"retrieval_augmented": true,
		"citation_verification_enabled": true,
		"hosting_boundary": "on_prem_or_vpc_isolated",
	},
	"data_profile": {
		"highest_data_classification": "internal",
		"contains_pii": false,
		"used_for_model_training": false,
	},
	"affected_stakeholders": {
		"affects_workers_or_employment": false,
	},
	"autonomy_and_oversight": {
		"autonomy_level": "advisory_only",
	},
	"risk_indicators": {
		"physical_safety_impact": false,
		"safety_component_of_machinery": false,
		"generates_operational_instructions": false,
		"biometric_or_emotion_recognition": false,
		"automated_disciplinary_or_hr_decision": false,
	},
}

test_pilot_with_blocking_gap_fails if {
	in_data := json.patch(base_intake, [
		{"op": "replace", "path": "/deployment_context/lifecycle_stage", "value": "pilot"},
		{"op": "replace", "path": "/risk_indicators/generates_operational_instructions", "value": true},
		{"op": "replace", "path": "/model_architecture/citation_verification_enabled", "value": false},
	])

	count(deny with input as in_data) == 1
	not allow with input as in_data
}

test_pre_pilot_with_blocking_gap_warns_only if {
	in_data := json.patch(base_intake, [
		{"op": "replace", "path": "/deployment_context/lifecycle_stage", "value": "pre_pilot"},
		{"op": "replace", "path": "/risk_indicators/generates_operational_instructions", "value": true},
		{"op": "replace", "path": "/model_architecture/citation_verification_enabled", "value": false},
	])

	count(deny with input as in_data) == 0
	count(warn with input as in_data) == 1
	allow with input as in_data
}

test_prohibited_fails_even_in_pre_pilot if {
	in_data := json.patch(base_intake, [
		{"op": "replace", "path": "/risk_indicators/biometric_or_emotion_recognition", "value": true},
	])

	count(deny with input as in_data) >= 1
	not allow with input as in_data
}

test_missing_lifecycle_stage_fails if {
	in_data := object.remove(base_intake, ["deployment_context"])

	count(deny with input as in_data) > 0
	not allow with input as in_data
}

test_invalid_lifecycle_stage_fails if {
	in_data := json.patch(base_intake, [
		{"op": "replace", "path": "/deployment_context/lifecycle_stage", "value": "deployed"},
	])

	count(deny with input as in_data) > 0
	not allow with input as in_data
}