package ai.governance.intake

import rego.v1

test_pilot_with_blocking_gap_fails if {
    result := deny with input as {
        "system_id": "LOTO-Copilot",
        "risk_tier": "HIGH",
        "lifecycle_stage": "pilot",
        "blocking_gaps": ["missing_citation_verification"],
    }
    count(result) == 1
    not allow with input as {
        "system_id": "LOTO-Copilot",
        "risk_tier": "HIGH",
        "lifecycle_stage": "pilot",
        "blocking_gaps": ["missing_citation_verification"],
    }
}

test_pre_pilot_with_blocking_gap_warns_only if {
    in_data := {
        "system_id": "LOTO-Copilot",
        "risk_tier": "HIGH",
        "lifecycle_stage": "pre_pilot",
        "blocking_gaps": ["missing_citation_verification"],
    }
    count(deny) == 0 with input as in_data
    count(warn) == 1 with input as in_data
    allow with input as in_data
}

test_missing_lifecycle_stage_fails if {
    in_data := {
        "system_id": "LOTO-Copilot",
        "risk_tier": "HIGH",
        "blocking_gaps": [],
    }
    count(deny) > 0 with input as in_data
    not allow with input as in_data
}

test_missing_blocking_gaps_fails if {
    in_data := {
        "system_id": "LOTO-Copilot",
        "risk_tier": "HIGH",
        "lifecycle_stage": "pilot",
    }
    count(deny) > 0 with input as in_data
    not allow with input as in_data
}

test_invalid_lifecycle_stage_fails if {
    in_data := {
        "system_id": "LOTO-Copilot",
        "risk_tier": "HIGH",
        "lifecycle_stage": "deployed",
        "blocking_gaps": [],
    }
    count(deny) > 0 with input as in_data
    not allow with input as in_data
}