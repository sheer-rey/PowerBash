#!/bin/bash
# ============================================================================
# test_log.sh — Verify SyncToHosts --log writes a plain-text combined log
# containing every host's status and full transfer output.
# ============================================================================

SCRIPT="$ROOT_DIR/HOME/.nicetools/bin/SyncToHosts"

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
exit 0
STUB
    cat > "$stub/rsync" <<'STUB'
#!/bin/bash
echo "sync-log-marker"
exit 0
STUB
    chmod +x "$stub/ssh" "$stub/rsync"

    print_section_header "Log: basic capture (stub rsync)"

    out=$(PATH="$stub:$PATH" "$SCRIPT" --hosts '10.0.0.1' -s /tmp -d /tmp --log "$logf" 2>&1)
    assert_file_contains "$logf" "# SyncToHosts log -" "log file starts with a header"
    assert_file_contains "$logf" "[OK] 10.0.0.1 - Succeeded" "log file contains the status header"
    assert_file_contains "$logf" "sync-log-marker" "log file contains the transfer output"
    assert_file_contains "$logf" "Sync Summary:" "log file contains the summary"

    print_section_header "Log: parallel mode"

    out=$(PATH="$stub:$PATH" "$SCRIPT" --hosts '10.0.0.1,10.0.0.2' -s /tmp -d /tmp -j 2 --log "$logf" 2>&1)
    assert_file_contains "$logf" "[OK] 10.0.0.1" "parallel: host 1 block logged"
    assert_file_contains "$logf" "[OK] 10.0.0.2" "parallel: host 2 block logged"

    print_section_header "Log: dry-run"

    # SyncToHosts dry-run still runs the connection test first (by design), so
    # a reachable host is needed to reach the dry-run branch: the stub ssh
    # satisfies the probe, then the planned command is printed without running.
    rm -f "$logf"
    out=$(PATH="$stub:$PATH" "$SCRIPT" --ssh-timeout 1 --hosts '10.0.0.1' -s /tmp -d /tmp --dry-run --log "$logf" 2>&1)
    assert_file_contains "$logf" "[DRY-RUN] 10.0.0.1" "dry-run block logged"
    assert_file_contains "$logf" "Command: rsync" "dry-run command logged"

    print_section_header "Log: unreachable host"

    rm -f "$logf"
    out=$("$SCRIPT" --ssh-timeout 1 --hosts '10.0.0.1' -s /tmp -d /tmp --serial --log "$logf" 2>&1)
    assert_file_contains "$logf" "[SKIP] 10.0.0.1" "unreachable host logged as SKIP"

    print_section_header "Log: unwritable path"

    run_test_case "--log with unwritable path exits 1" \
        "$SCRIPT --ssh-timeout 1 --hosts '10.0.0.1' -s /tmp -d /tmp --dry-run --log '/nonexistent-parent-dir/x.log'" \
        assert_exit_code 1

    rm -rf "$tmpdir"
}