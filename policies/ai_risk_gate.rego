package ai.governance.intake

import rego.v1

default allow := false

lifecycle_stage_raw := object.get(
	object.get(input, "deployment_context", {}),
	"lifecycle_stage",
	object.get(input, "lifecycle_stage", null),
)

normalized_lifecycle_stage := lower(lifecycle_stage_raw) if {
	is_string(lifecycle_stage_raw)
}

valid_lifecycle_stage if {
	normalized_lifecycle_stage in {"concept", "pre-pilot", "pre_pilot", "pilot", "production"}
}

system_label := label if {
	is_string(input.system_name)
	label := input.system_name
} else := label if {
	is_string(input.submission_id)
	label := input.submission_id
} else := "UNKNOWN_SYSTEM"

is_deployed_stage if {
	normalized_lifecycle_stage in {"pilot", "production"}
}

is_pre_pilot_stage if {
	normalized_lifecycle_stage in {"pre-pilot", "pre_pilot"}
}

# Schema / identity gate on the intake payload itself
deny contains "BLOCKED: lifecycle_stage is missing or invalid." if {
	not valid_lifecycle_stage
}

deny contains "BLOCKED: system identifier (system_name or submission_id) is missing." if {
	system_label == "UNKNOWN_SYSTEM"
}

# Fail-closed gate from derived classification
deny contains msg if {
	risk_tier == "PROHIBITED"
	msg := sprintf("BLOCKED: %s is classified as PROHIBITED.", [system_label])
}

deny contains msg if {
	is_deployed_stage
	count(blocking_conditions) > 0
	msg := sprintf(
		"BLOCKED: %s (%s) has %d unresolved blocking gap(s): %s",
		[system_label, lifecycle_stage_raw, count(blocking_conditions), concat(", ", blocking_conditions)],
	)
}

# Pre-pilot warnings do not fail the gate
warn contains msg if {
	is_pre_pilot_stage
	count(blocking_conditions) > 0
	msg := sprintf(
		"WARNING: %s (pre-pilot) has %d blocking gap(s) that must be resolved before pilot: %s",
		[system_label, count(blocking_conditions), concat(", ", blocking_conditions)],
	)
}

allow if {
	count(deny) == 0
}