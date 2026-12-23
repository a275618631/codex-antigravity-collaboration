"""Create review candidates from explicitly supplied, de-identified findings."""
import re

TRIGGERS = {"major_failure", "repeated_waste", "reusable_success", "recurring_error"}
DESTINATIONS = {"one_off": "log", "preference": "rule", "procedure": "skill", "deterministic": "script"}


def candidate(trigger, evidence, root_cause="", kind="one_off", existing_reuse="",
              proposed_change="", scope="", positive_tests=(), negative_tests=(),
              risk="", rollback="", review_date="", source=""):
    if trigger not in TRIGGERS:
        return {"status": "no_change"}
    # Reject common credential markers, even inside a nested test case.
    if re.search(r"(?i)(bearer\s+|(?:cookie|token|password|api[_-]?key|authorization)\s*[:=]|BEGIN .*PRIVATE KEY)", str(locals())):
        raise ValueError("redaction required")
    if not evidence or not root_cause or not source:
        raise ValueError("evidence, root cause and source required")
    if kind not in DESTINATIONS:
        raise ValueError("unknown candidate kind")
    if kind != "one_off" and not all((proposed_change, scope, positive_tests,
                                       negative_tests, risk, rollback, review_date)):
        raise ValueError("review details and tests required")
    return dict(status="candidate", trigger=trigger, evidence=evidence,
                root_cause=root_cause, existing_reuse=existing_reuse,
                proposed_change=proposed_change, scope=scope,
                positive_tests=list(positive_tests), negative_tests=list(negative_tests),
                risk=risk, rollback=rollback, review_date=review_date, source=source,
                destination=DESTINATIONS[kind], approval="pending")
