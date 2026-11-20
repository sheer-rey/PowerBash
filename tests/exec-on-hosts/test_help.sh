#!/bin/bash
# ============================================================================
# test_help.sh — Verify ExecOnHosts help output
# ============================================================================

SCRIPT="$ROOT_DIR/HOME/.nicetools/bin/ExecOnHosts"

run_tests() {
    print_section_header "Help Output"

    local help
    help=$("$SCRIPT" --help 2>&1)

    assert_contains "$help" "Usage:" "usage line shown"
    assert_contains "$help" "-v" "verbose option documented"
    assert_contains "$help" "--serial" "serial option documented"
    assert_contains "$help" "--dry-run" "dry-run option documented"
    assert_contains "$help" "--show-output" "show-output option documented"
    assert_contains "$help" "--log <FILE>" "log option documented"
    assert_contains "$help" "Wildcards match SSH config" "host selection documented"
    assert_contains "$help" "--all" "all-hosts option documented"
    assert_contains "$help" "-c, --config" "config option documented"
    assert_contains "$help" "--ssh-timeout" "ssh timeout documented"
    assert_contains "$help" "--known-hosts" "known-hosts option documented"
    assert_contains "$help" "concurrent exec jobs" "concurrency documented"
    assert_contains "$help" "Host key handling" "host-key handling section present"
    assert_contains "$help" "accept-new" "first-connection handling documented"
    assert_contains "$help" "ssh-keygen -R" "changed-key handling documented"
    assert_contains "$help" "Plain hostname" "host resolution rules documented"
    assert_contains "$help" "ExecOnHosts --hosts" "examples documented"
    assert_contains "$help" "MUST be quoted" "quoting reminder documented"

    local rc
    "$SCRIPT" --help >/dev/null 2>&1; rc=$?
    assert_eq "$rc" "0" "--help exits with code 0"

    "$SCRIPT" -h >/dev/null 2>&1; rc=$?
    assert_eq "$rc" "0" "-h exits with code 0"
}
