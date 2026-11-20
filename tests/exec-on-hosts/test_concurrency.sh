#!/bin/bash
# ============================================================================
# test_concurrency.sh — Verify concurrent job control (stub ssh, no network)
# ============================================================================

SCRIPT="$ROOT_DIR/HOME/.nicetools/bin/ExecOnHosts"

run_tests() {
    local tmpdir stub
    tmpdir=$(mktemp -d)
    stub="$tmpdir/stub"
    mkdir -p "$stub"

    # Stub ssh: succeeds immediately so parallel runs finish instantly.
    cat > "$stub/ssh" <<'STUB'
#!/bin/bash
exit 0
STUB
    chmod +x "$stub/ssh"

    print_section_header "Concurrency"

    local out
    # -vv: "Launching exec job" is a debug-level message
    out=$(PATH="$stub:$PATH" "$SCRIPT" --ssh-timeout 1 --hosts '10.0.0.1,10.0.0.2,10.0.0.3' -vv -j 2 -- uptime 2>&1)
    assert_contains "$out" "Parallel (2 concurrent jobs)" "plan reports job limit"
    assert_contains "$out" "Launching exec job for 10.0.0.1" "job launched for host 1"
    assert_contains "$out" "Launching exec job for 10.0.0.2" "job launched for host 2"
    assert_contains "$out" "Launching exec job for 10.0.0.3" "job launched for host 3"
    assert_contains "$out" "OK: 3" "all parallel hosts report OK"

    out=$(PATH="$stub:$PATH" "$SCRIPT" --ssh-timeout 1 --hosts '10.0.0.1,10.0.0.2' -v -j 1 -- uptime 2>&1)
    assert_contains "$out" "Parallel (1 concurrent jobs)" "-j 1 serializes the parallel queue"
    assert_contains "$out" "Waiting for all exec jobs" "queue reports waiting"
    assert_contains "$out" "OK: 2" "both queued hosts complete OK"

    # Parallel dry-run is impossible (--dry-run forces serial); confirm that.
    out=$("$SCRIPT" --ssh-timeout 1 --hosts '10.0.0.1,10.0.0.2' --dry-run -- uptime 2>&1)
    assert_contains "$out" "Mode:        Serial" "dry-run stays serial"

    rm -rf "$tmpdir"
}
