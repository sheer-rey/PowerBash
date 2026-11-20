#!/bin/bash
# ============================================================================
# test_validation.sh — Verify argument validation
# ============================================================================

SCRIPT="$ROOT_DIR/HOME/.nicetools/bin/ExecOnHosts"

run_tests() {
    print_section_header "Argument Validation"

    # Missing command (no "--" at all)
    run_test_case "Exit 1 when no command given" \
        "$SCRIPT --ssh-timeout 1 --hosts '10.0.0.1'" \
        assert_exit_code 1

    # Empty command after "--"
    run_test_case "Exit 1 when command is empty after --" \
        "$SCRIPT --ssh-timeout 1 --hosts '10.0.0.1' --" \
        assert_exit_code 1

    # Error mentions the "--" requirement
    run_test_case "Error mentions missing command" \
        "$SCRIPT --ssh-timeout 1 --hosts '10.0.0.1' 2>&1" \
        assert_contains "No remote command"

    # Missing hosts
    run_test_case "Exit 1 when no hosts specified" \
        "$SCRIPT --ssh-timeout 1 -- uptime" \
        assert_exit_code 1

    # Error mentions host selection options
    run_test_case "Error mentions --hosts/--config/--all" \
        "$SCRIPT --ssh-timeout 1 -- uptime 2>&1" \
        assert_contains "--config"

    # Minimal valid args (dry-run, so no connection is made)
    run_test_case "Exit 0 with valid minimal args (dry-run)" \
        "$SCRIPT --ssh-timeout 1 --hosts '10.0.0.1' --dry-run -- uptime" \
        assert_exit_code 0

    # Command flags after "--" are NOT parsed as tool options
    run_test_case "Command flags after -- pass through" \
        "$SCRIPT --ssh-timeout 1 --hosts '10.0.0.1' --dry-run -- ls -la /var/log" \
        assert_contains "ls -la /var/log"

    # Command with quoted spaces survives intact
    run_test_case "Quoted command arguments kept as one token" \
        "$SCRIPT --ssh-timeout 1 --hosts '10.0.0.1' --dry-run -- bash -c \"echo hi\"" \
        assert_contains "echo hi"

    # Unknown options
    run_test_case "Exit 1 on unrecognized long option" \
        "$SCRIPT --bogus -- uptime" \
        assert_exit_code 1

    run_test_case "Exit 1 on unknown short option" \
        "$SCRIPT -z -- uptime" \
        assert_exit_code 1

    # Accepted options
    run_test_case "Accept --known-hosts" \
        "$SCRIPT --ssh-timeout 1 --hosts '10.0.0.1' --known-hosts /tmp/eh_validation_kh --dry-run -- uptime" \
        assert_exit_code 0

    run_test_case "Accept -j" \
        "$SCRIPT --ssh-timeout 1 --hosts '10.0.0.1' -j 4 --dry-run -- uptime" \
        assert_exit_code 0

    run_test_case "Accept --ssh-timeout" \
        "$SCRIPT --hosts '10.0.0.1' --ssh-timeout 10 --dry-run -- uptime" \
        assert_exit_code 0

    run_test_case "Accept multiple --hosts" \
        "$SCRIPT --ssh-timeout 1 --hosts '10.0.0.1' --hosts '10.0.0.2' --dry-run -- uptime" \
        assert_exit_code 0
}
