#!/bin/bash
# ============================================================================
# test_log.sh — Verify ExecOnHosts --log writes a plain-text combined log
# containing every host's status and full output, regardless of whether
# --show-output is set on the terminal.
# ============================================================================

SCRIPT="$ROOT_DIR/HOME/.nicetools/bin/ExecOnHosts"

# Assert a file contains a substring.
# Usage: assert_file_contains <file> <needle> "<test-name>"
assert_file_contains() {
    local file="$1" needle="$2" name="$3"
    local content
    content=$(cat "$file" 2>/dev/null)
    assert_contains "$content" "$needle" "$name"
}

run_tests() {
    local tmpdir stub logf out
    tmpdir=$(mktemp -d)
    stub="$tmpdir/stub"; mkdir -p "$stub"
    logf="$tmpdir/run.log"

    cat > "$stub/ssh" <<'STUB'
#!/bin/bash
echo "log-marker-output"
exit 0
STUB
    chmod +x "$stub/ssh"

    print_section_header "Log: default terminal (quiet) + --log"

    out=$(PATH="$stub:$PATH" "$SCRIPT" --ssh-timeout 1 --hosts '10.0.0.1' --serial --log "$logf" -- uptime 2>&1)
    assert_not_contains "$out" "log-marker-output" "stdout stays quiet by default even with --log"
    assert_file_contains "$logf" "# ExecOnHosts log -" "log file starts with a header"
    assert_file_contains "$logf" "[OK] 10.0.0.1 - Succeeded" "log file contains the status header"
    assert_file_contains "$logf" "log-marker-output" "log file contains the command output"
    assert_file_contains "$logf" "Exec Summary:" "log file contains the summary"

    print_section_header "Log: terminal --show-output + --log"

    out=$(PATH="$stub:$PATH" "$SCRIPT" --ssh-timeout 1 --hosts '10.0.0.1' --serial --log "$logf" --show-output -- uptime 2>&1)
    assert_contains "$out" "log-marker-output" "--show-output + --log: output on stdout too"
    assert_file_contains "$logf" "[OK] 10.0.0.1 - Succeeded" "log file still records the block"

    print_section_header "Log: parallel mode"

    out=$(PATH="$stub:$PATH" "$SCRIPT" --ssh-timeout 1 --hosts '10.0.0.1,10.0.0.2' -j 2 --log "$logf" -- uptime 2>&1)
    assert_file_contains "$logf" "[OK] 10.0.0.1" "parallel: host 1 block logged"
    assert_file_contains "$logf" "[OK] 10.0.0.2" "parallel: host 2 block logged"

    print_section_header "Log: dry-run"

    rm -f "$logf"
    out=$("$SCRIPT" --ssh-timeout 1 --hosts '10.0.0.1' --dry-run --log "$logf" -- uptime 2>&1)
    assert_file_contains "$logf" "[DRY-RUN] 10.0.0.1" "dry-run block logged"
    assert_file_contains "$logf" "Command: ssh" "dry-run command logged"

    print_section_header "Log: unreachable host"

    rm -f "$logf"
    out=$("$SCRIPT" --ssh-timeout 1 --hosts '10.0.0.1' --serial --log "$logf" -- uptime 2>&1)
    assert_file_contains "$logf" "[SKIP] 10.0.0.1" "unreachable host logged as SKIP"

    print_section_header "Log: unwritable path"

    run_test_case "--log with unwritable path exits 1" \
        "$SCRIPT --ssh-timeout 1 --hosts '10.0.0.1' --dry-run --log '/nonexistent-parent-dir/x.log' -- uptime" \
        assert_exit_code 1

    rm -rf "$tmpdir"
}