#!/bin/bash
# ============================================================================
# test_verbose.sh — Verify verbosity levels
# ============================================================================

SCRIPT="$ROOT_DIR/HOME/.nicetools/bin/ExecOnHosts"

run_tests() {
    print_section_header "Verbosity: Default (quiet)"

    run_test_case "Default mode does not show discovery message" \
        "$SCRIPT --ssh-timeout 1 --hosts '10.0.0.1' --dry-run -- uptime 2>&1" \
        assert_not_contains "Discovering target hosts"

    print_section_header "Verbosity: -v (info)"

    run_test_case "-v shows discovery message" \
        "$SCRIPT --ssh-timeout 1 --hosts '10.0.0.1' --dry-run -v -- uptime 2>&1" \
        assert_contains "Discovering target hosts"

    print_section_header "Verbosity: -vv (debug)"

    run_test_case "-vv shows resolved host list" \
        "$SCRIPT --ssh-timeout 1 --hosts '10.0.0.1,10.0.0.2' --dry-run -vv -- uptime 2>&1" \
        assert_contains "Resolved host list (2): 10.0.0.1 10.0.0.2"

    run_test_case "-vvv also shows debug messages" \
        "$SCRIPT --ssh-timeout 1 --hosts '10.0.0.1' --dry-run -vvv -- uptime 2>&1" \
        assert_contains "Resolved host list"
}
