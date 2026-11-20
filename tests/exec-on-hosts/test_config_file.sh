#!/bin/bash
# ============================================================================
# test_config_file.sh — Verify host list reading from config files
# ============================================================================

SCRIPT="$ROOT_DIR/HOME/.nicetools/bin/ExecOnHosts"

run_tests() {
    print_section_header "Config File"

    local tmpconf
    tmpconf=$(mktemp)

    # Plain hosts, one per line, with comments and blank lines
    cat > "$tmpconf" <<'EOF'
# inventory of test machines
10.0.0.1

10.0.0.2   # inline comment
10.0.0.3
EOF

    run_test_case "Config file resolves 3 hosts (comments/blanks skipped)" \
        "$SCRIPT --ssh-timeout 1 -c '$tmpconf' --dry-run -- uptime 2>&1" \
        assert_contains "Hosts:       3"

    # user@host entries in config
    cat > "$tmpconf" <<'EOF'
deploy@10.0.0.1
root@10.0.0.2
EOF

    run_test_case "Config file accepts user@host entries" \
        "$SCRIPT --ssh-timeout 1 -c '$tmpconf' --dry-run -- uptime 2>&1" \
        assert_contains "Hosts:       2"

    # Missing config file
    run_test_case "Missing config file exits 1" \
        "$SCRIPT --ssh-timeout 1 -c '/nonexistent/hosts.conf' --dry-run -- uptime" \
        assert_exit_code 1

    # --hosts and --config combined (deduplicated)
    run_test_case "Config + --hosts combined" \
        "$SCRIPT --ssh-timeout 1 -c '$tmpconf' --hosts 'deploy@10.0.0.1,10.0.0.9' --dry-run -- uptime 2>&1" \
        assert_contains "Hosts:       3"

    rm -f "$tmpconf"
}
