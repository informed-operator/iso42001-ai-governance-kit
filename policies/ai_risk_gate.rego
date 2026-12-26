package ai.governance.intake

import rego.v1

default allow := false

valid_lifecycle_stage if {
    is_string(input.lifecycle_stage)
    lower(input.lifecycle_stage) in {"concept", "pre-pilot", "pre_pilot", "pilot", "production"}
}

normalized_lifecycle_stage := lower(input.lifecycle_stage) if {
    is_string(input.lifecycle_stage)
}

# Existing prohibited check
deny contains msg if {
    input.risk_tier == "PROHIBITED"
    msg := sprintf("BLOCKED: %s is classified as PROHIBITED.", [object.get(input, "system_id", "UNKNOWN_SYSTEM")])
}

deny contains "BLOCKED: lifecycle_stage is missing or invalid." if {
    not valid_lifecycle_stage
}

deny contains "BLOCKED: blocking_gaps must be provided as an array." if {
    not is_array(object.get(input, "blocking_gaps", null))
}

deny contains "BLOCKED: system_id is missing." if {
    not is_string(object.get(input, "system_id", null))
}

deny contains "BLOCKED: risk_tier is missing or invalid." if {
    not object.get(input, "risk_tier", "") in {"PROHIBITED", "HIGH", "MEDIUM", "LOW"}
}

# New: Fail-closed blocker for pilot/production systems with unresolved blocking gaps
is_deployed_stage if {
    normalized_lifecycle_stage in {"pilot", "production"}
}

deny contains msg if {
    is_deployed_stage
    is_array(input.blocking_gaps)
    count(input.blocking_gaps) > 0
    msg := sprintf(
        "BLOCKED: %s (%s) has %d unresolved blocking gap(s): %s",
        [
            object.get(input, "system_id", "UNKNOWN_SYSTEM"),
            input.lifecycle_stage,
            count(input.blocking_gaps),
            concat(", ", input.blocking_gaps),
        ],
    )
}

# Pre-pilot remains a warning only
warn contains msg if {
    normalized_lifecycle_stage in {"pre-pilot", "pre_pilot"}
    is_array(input.blocking_gaps)
    count(input.blocking_gaps) > 0
    msg := sprintf(
        "WARNING: %s (pre-pilot) has %d blocking gap(s) that must be resolved before pilot: %s",
        [object.get(input, "system_id", "UNKNOWN_SYSTEM"), count(input.blocking_gaps), concat(", ", input.blocking_gaps)],
    )
}

allow if {
    count(deny) == 0
}