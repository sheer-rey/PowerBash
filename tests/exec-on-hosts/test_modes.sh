#!/bin/bash
# ============================================================================
# test_modes.sh — Verify serial/parallel/dry-run modes, summary and quiet mode
# ============================================================================

SCRIPT="$ROOT_DIR/HOME/.nicetools/bin/ExecOnHosts"

run_tests() {
    print_section_header "Mode: Serial"

    run_test_case "--serial mode" \
        "$SCRIPT --ssh-timeout 1 --hosts '10.0.0.1,10.0.0.2' --dry-run --serial -- uptime 2>&1" \
        assert_contains "Mode:        Serial"

    run_test_case "Serial with -v" \
        "$SCRIPT --ssh-timeout 1 --hosts '10.0.0.1,10.0.0.2' --dry-run --serial -v -- uptime 2>&1" \
        assert_contains "Mode:        Serial"

    print_section_header "Mode: Parallel (default)"

    # --dry-run auto-enables serial, so test parallel mode detection without
    # --dry-run (hosts are unreachable, ssh times out after 1s in parallel).
    run_test_case "Parallel mode (default, no --serial)" \
        "$SCRIPT --ssh-timeout 1 --hosts '10.0.0.1,10.0.0.2' -v -- uptime 2>&1" \
        assert_contains "Mode:        Parallel"

    run_test_case "Parallel with -j 1" \
        "$SCRIPT --ssh-timeout 1 --hosts '10.0.0.1,10.0.0.2' -v -j 1 -- uptime 2>&1" \
        assert_contains "Parallel (1 concurrent jobs)"

    run_test_case "Parallel with -j 2" \
        "$SCRIPT --ssh-timeout 1 --hosts '10.0.0.1,10.0.0.2' -v -j 2 -- uptime 2>&1" \
        assert_contains "Parallel (2 concurrent jobs)"

    print_section_header "Mode: Dry-run"

    run_test_case "--dry-run auto-enables serial for cleaner output" \
        "$SCRIPT --ssh-timeout 1 --hosts '10.0.0.1,10.0.0.2' --dry-run -- uptime 2>&1" \
        assert_contains "Mode:        Serial"

    run_test_case "Dry-run shows '[DRY-RUN]'" \
        "$SCRIPT --ssh-timeout 1 --hosts '10.0.0.1' --dry-run -- uptime 2>&1" \
        assert_contains "[DRY-RUN]"

    run_test_case "Dry-run shows the ssh command" \
        "$SCRIPT --ssh-timeout 1 --hosts '10.0.0.1' --dry-run -- uptime 2>&1" \
        assert_contains "Command: ssh"

    run_test_case "Dry-run shows plan" \
        "$SCRIPT --ssh-timeout 1 --hosts '10.0.0.1' --dry-run -- uptime 2>&1" \
        assert_contains "DRY-RUN MODE"

    print_section_header "Mode: Summary Output"

    run_test_case "Summary header" \
        "$SCRIPT --ssh-timeout 1 --hosts '10.0.0.1' --dry-run -- uptime 2>&1" \
        assert_contains "Exec Summary"

    run_test_case "Summary shows Total" \
        "$SCRIPT --ssh-timeout 1 --hosts '10.0.0.1,10.0.0.2' --dry-run -- uptime 2>&1" \
        assert_contains "Total: 2"

    run_test_case "Summary shows OK count" \
        "$SCRIPT --ssh-timeout 1 --hosts '10.0.0.1' --dry-run -- uptime 2>&1" \
        assert_contains "OK: 1"

    run_test_case "Summary shows SKIP count" \
        "$SCRIPT --ssh-timeout 1 --hosts '10.0.0.1' --dry-run -- uptime 2>&1" \
        assert_contains "SKIP: 0"

    print_section_header "Mode: Unreachable host reported as SKIP"

    # Real ssh connection to a non-routable IP fails with exit 255 (ssh-level
    # failure) → reported as SKIP, not FAIL.
    run_test_case "Unreachable host → [SKIP]" \
        "$SCRIPT --ssh-timeout 1 --hosts '10.0.0.1' --serial -- uptime 2>&1" \
        assert_contains "[SKIP]"

    run_test_case "Unreachable host → summary SKIP: 1" \
        "$SCRIPT --ssh-timeout 1 --hosts '10.0.0.1' --serial -- uptime 2>&1" \
        assert_contains "SKIP: 1"

    print_section_header "Mode: Output visibility (stub ssh)"

    # Stub ssh: succeeds and prints a marker. Serial + real ssh-keygen-free
    # path — the stub short-circuits any network use.
    local tmpdir stub
    tmpdir=$(mktemp -d)
    stub="$tmpdir/stub"
    mkdir -p "$stub"
    cat > "$stub/ssh" <<'STUB'
#!/bin/bash
echo "exec-output-marker"
exit 0
STUB
    chmod +x "$stub/ssh"

    local out
    out=$(PATH="$stub:$PATH" "$SCRIPT" --ssh-timeout 1 --hosts '10.0.0.1' --serial -- uptime 2>&1)
    assert_not_contains "$out" "exec-output-marker" "command output hidden by default"
    assert_contains "$out" "[OK] 10.0.0.1" "stubbed success reported as OK"

    out=$(PATH="$stub:$PATH" "$SCRIPT" --ssh-timeout 1 --hosts '10.0.0.1' --serial --show-output -- uptime 2>&1)
    assert_contains "$out" "exec-output-marker" "--show-output prints command output"
    assert_contains "$out" "[OK] 10.0.0.1" "--show-output still shows status line"

    print_section_header "Mode: Command failure reported as FAIL (stub ssh)"

    cat > "$stub/ssh" <<'STUB'
#!/bin/bash
exit 3
STUB
    chmod +x "$stub/ssh"

    out=$(PATH="$stub:$PATH" "$SCRIPT" --ssh-timeout 1 --hosts '10.0.0.1' --serial -- false 2>&1)
    assert_contains "$out" "[FAIL] 10.0.0.1" "non-zero exit reported as FAIL"
    assert_contains "$out" "exit code: 3" "FAIL message carries the command exit code"
    assert_contains "$out" "FAIL: 1" "summary counts the failure"

    rm -rf "$tmpdir"
}
