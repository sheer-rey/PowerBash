#!/bin/bash
# ============================================================================
# test_syntax.sh — Verify ExecOnHosts passes syntax checks and contains the
# expected structure and host-key machinery.
# ============================================================================

SCRIPT="$ROOT_DIR/HOME/.nicetools/bin/ExecOnHosts"

run_tests() {
    print_section_header "Syntax Checks"

    local rc
    bash -n "$SCRIPT" 2>/dev/null; rc=$?
    assert_eq "$rc" "0" "Bash syntax check passes"

    test -x "$SCRIPT"; rc=$?
    assert_eq "$rc" "0" "File is executable"

    assert_contains "$(head -1 "$SCRIPT")" "#!/bin/bash" "File starts with bash shebang"

    grep -q 'function PrintHelp' "$SCRIPT"; rc=$?
    assert_eq "$rc" "0" "File contains PrintHelp function"

    grep -q 'function main' "$SCRIPT"; rc=$?
    assert_eq "$rc" "0" "File contains main function"

    grep -q 'source.*predefined' "$SCRIPT"; rc=$?
    assert_eq "$rc" "0" "File sources predefined"

    grep -q 'source.*host_discovery' "$SCRIPT"; rc=$?
    assert_eq "$rc" "0" "File sources shared host_discovery module"

    bash -n "$ROOT_DIR/HOME/.nicetools/host_discovery" 2>/dev/null; rc=$?
    assert_eq "$rc" "0" "Shared host_discovery module passes syntax check"

    grep -q 'source.*host_discovery' "$ROOT_DIR/HOME/.nicetools/bin/SyncToHosts"; rc=$?
    assert_eq "$rc" "0" "SyncToHosts also sources the shared host_discovery module"

    grep -q 'source.*job_control' "$SCRIPT"; rc=$?
    assert_eq "$rc" "0" "File sources shared job_control module"

    bash -n "$ROOT_DIR/HOME/.nicetools/job_control" 2>/dev/null; rc=$?
    assert_eq "$rc" "0" "Shared job_control module passes syntax check"

    grep -q 'source.*job_control' "$ROOT_DIR/HOME/.nicetools/bin/SyncToHosts"; rc=$?
    assert_eq "$rc" "0" "SyncToHosts also sources the shared job_control module"

    print_section_header "Host-Key Machinery (structure)"

    grep -q 'StrictHostKeyChecking=accept-new' "$SCRIPT"; rc=$?
    assert_eq "$rc" "0" "Uses StrictHostKeyChecking=accept-new for first connections"

    grep -q 'REMOTE HOST IDENTIFICATION HAS CHANGED' "$SCRIPT"; rc=$?
    assert_eq "$rc" "0" "Detects the host-key-change banner"

    grep -q 'ssh-keygen -R' "$SCRIPT"; rc=$?
    assert_eq "$rc" "0" "Remediates changed keys via ssh-keygen -R"

    # Commands are executed as bash arrays, never through eval.
    grep -qE 'eval.*(ssh|ssh-keygen)' "$SCRIPT"; rc=$?
    assert_eq "$rc" "1" "No eval on ssh/ssh-keygen commands"
}
