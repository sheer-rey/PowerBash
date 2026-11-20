#!/bin/bash
# ============================================================================
# test_host_keys.sh — Verify automatic handling of the two host-key exceptions:
#   1. First connection -> StrictHostKeyChecking=accept-new (no "yes" prompt)
#   2. Changed key      -> stale known_hosts entry auto-removed + retry
# ============================================================================

SCRIPT="$ROOT_DIR/HOME/.nicetools/bin/ExecOnHosts"

run_tests() {
    local tmpdir
    tmpdir=$(mktemp -d)

    print_section_header "Host Keys: First connection (auto-accept)"

    run_test_case "ssh command uses StrictHostKeyChecking=accept-new" \
        "$SCRIPT --ssh-timeout 1 --hosts '10.0.0.1' --dry-run -- uptime 2>&1" \
        assert_contains "StrictHostKeyChecking=accept-new"

    run_test_case "ssh command pins UserKnownHostsFile with --known-hosts" \
        "$SCRIPT --ssh-timeout 1 --hosts '10.0.0.1' --known-hosts '$tmpdir/kh' --dry-run -- uptime 2>&1" \
        assert_contains "UserKnownHostsFile=$tmpdir/kh"

    run_test_case "No UserKnownHostsFile when --known-hosts is omitted" \
        "$SCRIPT --ssh-timeout 1 --hosts '10.0.0.1' --dry-run -- uptime 2>&1" \
        assert_not_contains "UserKnownHostsFile"

    # Verbose note: unknown host → first-connection hint (real ssh-keygen -F
    # against an empty known_hosts file, no network involved)
    : > "$tmpdir/kh"
    run_test_case "-v notes first connection for unknown host" \
        "$SCRIPT --ssh-timeout 1 --hosts 'zz-unique-first-conn-host' --known-hosts '$tmpdir/kh' --dry-run -v -- uptime 2>&1" \
        assert_contains "auto-accepted on first connection"

    print_section_header "Host Keys: Changed key (auto-update known_hosts + retry)"

    # Stub ssh: on the FIRST call it replays ssh's host-key-change failure
    # (exit 255 + banner on stderr); later calls succeed. This drives the full
    # remediation path with the REAL ssh-keygen against a temp known_hosts
    # file — no network involved.
    local stub="$tmpdir/stub"
    mkdir -p "$stub"
    cat > "$stub/ssh" <<'STUB'
#!/bin/bash
# Fake ssh: first call behaves like ssh hitting a changed host key
# (banner on stderr + exit 255); later calls succeed.
n=$(cat "$EXEC_TEST_COUNTER" 2>/dev/null || echo 0)
n=$((n + 1)); echo "$n" > "$EXEC_TEST_COUNTER"
if [[ $n -eq 1 ]]; then
    echo "@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@" >&2
    echo "@    WARNING: REMOTE HOST IDENTIFICATION HAS CHANGED!     @" >&2
    echo "@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@" >&2
    echo "Host key verification failed." >&2
    exit 255
fi
echo "retry-command-output-42"
exit 0
STUB
    chmod +x "$stub/ssh"

    # known_hosts containing a stale entry for the host
    printf 'keytest-host ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAFakeStaleKey stale@old\n' > "$tmpdir/kh_changed"
    echo 0 > "$tmpdir/counter"

    local out
    # --show-output is needed so the retried command output appears on stdout
    # (per-host output is hidden by default).
    out=$(PATH="$stub:$PATH" EXEC_TEST_COUNTER="$tmpdir/counter" \
        "$SCRIPT" --ssh-timeout 1 --hosts 'keytest-host' --known-hosts "$tmpdir/kh_changed" \
        --serial --show-output -v -- uptime 2>&1)

    assert_contains "$out" "has CHANGED; removing the stale known_hosts entry" "changed key triggers remediation warning"
    assert_contains "$out" "Removed stale host key entry" "removal is reported (verbose)"
    assert_contains "$out" "retry-command-output-42" "command retried after remediation"
    assert_contains "$out" "[OK] keytest-host" "remediated host reported as OK"
    assert_contains "$out" "OK: 1" "summary counts remediated host as OK"
    assert_not_contains "$out" "REMOTE HOST IDENTIFICATION HAS CHANGED" "first-attempt banner is discarded on success"

    # The stale entry must be gone from the known_hosts file itself.
    assert_eq "$(cat "$tmpdir/kh_changed")" "" "stale entry removed from known_hosts file"

    # The counter proves the command actually ran twice (refused + retried).
    assert_eq "$(cat "$tmpdir/counter")" "2" "ssh was invoked exactly twice (refused + retried)"

    rm -rf "$tmpdir"
}
