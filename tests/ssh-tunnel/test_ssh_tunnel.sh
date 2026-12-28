#!/bin/bash
# ============================================================================
# test_ssh_tunnel.sh — Verify SSH tunnel configuration behavior.
# ============================================================================

run_tests() {
    local script="$ROOT_DIR/HOME/.nicetools/bin/CreateSSHTunnel"
    local configure_function
    configure_function=$(awk '
        /^function ConfigureSSHTunnelService \{/ { capture = 1 }
        /^function DoInstall \{/ { if (capture) exit }
        capture { print }
    ' "$ROOT_DIR/PowerBash")
    local profile_function
    profile_function=$(sed -n '/^function IsSSHProfileDefined {/,/^}/p' "$ROOT_DIR/PowerBash")
    configure_function="$profile_function"$'\n'"$configure_function"

    print_section_header "SSH Tunnel Port Files"

    local port_function
    port_function=$(sed -n '/^function GeneratePortFile {/,/^}/p' "$script")
    eval "$port_function"

    remote_ip_and_port="10.2.3.5:8080"
    jump_user="tunnel"
    jump_host="192.0.2.20"
    jump_profile=""
    local_port=925
    jump_port=22
    local first_port_file
    first_port_file=$(GeneratePortFile)

    local_port=10081
    local second_port_file
    second_port_file=$(GeneratePortFile)
    assert_not_contains "$first_port_file" "$second_port_file" \
        "Different local ports produce different port-file paths"

    jump_port=2222
    local third_port_file
    third_port_file=$(GeneratePortFile)
    assert_not_contains "$second_port_file" "$third_port_file" \
        "Different jump ports produce different port-file paths"

    print_section_header "PowerBash Print Calls"

    local broken_print_calls
    broken_print_calls=$(awk '
        /^[[:space:]]*(PrintWarning|PrintInfo|PrintError|PrintDebug)[[:space:]]/ {
            start = NR
            stmt = $0
            while (stmt ~ /\\[[:space:]]*$/) {
                if (getline nxt <= 0) break
                stmt = stmt " " nxt
            }
            if (match(stmt, /"[^"]*"/)) {
                first = substr(stmt, RSTART + 1, RLENGTH - 2)
                rest = substr(stmt, RSTART + RLENGTH)
                if (first !~ /%[-+ #0-9.*]*[a-zA-Z%]/ && rest ~ /"[^"]*"/) {
                    print start ": " stmt
                }
            }
        }
    ' "$ROOT_DIR/PowerBash")
    assert_eq "$broken_print_calls" "" "Print calls pass complete messages as a single argument"
    local overlong_lines
    overlong_lines=$(awk 'length > 100 { print FNR ":" length }' "$ROOT_DIR/PowerBash")
    assert_eq "$overlong_lines" "" "PowerBash lines stay within 100 columns"

    print_section_header "SSH Tunnel Installer"

    local test_root
    test_root=$(mktemp -d)
    local repository="$test_root/repository"
    local install_path="$test_root/install"
    local home="$test_root/home"
    local fake_bin="$test_root/bin"
    local service_relative_path=".nicetools/doc/ssh_tunnel/ssh-tunnel.service"
    local script_relative_path=".nicetools/bin/CreateSSHTunnel"
    local service_source="$repository/HOME/$service_relative_path"
    local script_source="$repository/HOME/$script_relative_path"
    local service_file="$install_path/$service_relative_path"
    mkdir -p "$(dirname "$service_source")" "$(dirname "$script_source")" \
        "$(dirname "$service_file")" "$(dirname "$install_path/$script_relative_path")" \
        "$home/.ssh" "$fake_bin"
    cat > "$service_source" <<'EOF'
ExecStart=/bin/bash {{NICETOOLS_PATH}}/bin/CreateSSHTunnel {{HOST}}:{{PORT}} {{SCRIPT_PARAMS}}
EOF
    printf 'Host safe.profile\n' > "$home/.ssh/config"
    cp "$service_source" "$service_file"
    printf '#!/bin/bash\n' > "$install_path/$script_relative_path"
    printf '#!/bin/bash\n' > "$script_source"
    cat > "$fake_bin/ssh" <<'EOF'
#!/bin/bash
printf '%s\n' "$@" > "$SSH_ARGUMENTS_FILE"
EOF
    chmod +x "$fake_bin/ssh"

    _reset_unit() {
        cp "$service_source" "$service_file"
        rm -f "$test_root/ssh-args"
    }

    _ssh_args() {
        [ -f "$test_root/ssh-args" ] && cat "$test_root/ssh-args"
        return 0
    }

    _run_configure() {
        local target="$1"
        local jump="$2"
        local local_port="${3-}"
        printf '%s\n%s\n%s\n' "$target" "$local_port" "$jump" | \
            HOME="$home" PATH="$fake_bin:$PATH" SSH_ARGUMENTS_FILE="$test_root/ssh-args" \
            INSTALL_PATH="$install_path" POWERBASH_ROOT="$repository" \
            bash -c "$configure_function
PrintInfo() { :; }
PrintDebug() { :; }
PrintWarning() { printf \"\$1\\n\" \"\${@:2}\" >&2; }
font_magenta= font_green= font_reset=
install_path=\"\$INSTALL_PATH\"
powerbash_root=\"\$POWERBASH_ROOT\"
ssh_tunnel_service_file=ssh-tunnel.service
ssh_tunnel_script_file=CreateSSHTunnel
ConfigureSSHTunnelService" 2>&1
    }

    local installer_output
    local ssh_arguments
    local installed_unit

    _reset_unit
    installer_output=$(_run_configure "10.2.3.5:8080" "safe.profile")
    ssh_arguments=$(_ssh_args)
    installed_unit=$(cat "$service_file")
    assert_not_contains "$ssh_arguments" "StrictHostKeyChecking=no" \
        "Installer does not disable host-key verification"
    assert_not_contains "$ssh_arguments" "UserKnownHostsFile=/dev/null" \
        "Installer uses the user's known_hosts file"
    assert_contains "$installed_unit" "-F safe.profile" \
        "SSH profile is passed as one safe unit argument"
    assert_not_contains "$installed_unit" "-p " \
        "Empty local port leaves -p unset"

    printf 'Host safexprofile\n' > "$home/.ssh/config"
    _reset_unit
    installer_output=$(_run_configure "10.2.3.5:8080" "safe.profile")
    assert_contains "$installer_output" \
        "SSH profile 'safe.profile' not found in '$home/.ssh/config', skipping SSH tunnel service configuration!" \
        "SSH profile lookup matches a complete alias and prints the full warning"
    installed_unit=$(cat "$service_file")
    assert_contains "$installed_unit" "{{SCRIPT_PARAMS}}" \
        "Unknown SSH profile does not modify the service template"

    printf 'Host unsafe&profile\n' >> "$home/.ssh/config"
    _reset_unit
    installer_output=$(_run_configure "10.2.3.5:8080" "unsafe&profile")
    assert_contains "$installer_output" \
        "Invalid SSH profile name 'unsafe&profile', skipping SSH tunnel service configuration!" \
        "Installer rejects unsafe SSH profile names with the full warning"
    installed_unit=$(cat "$service_file")
    assert_contains "$installed_unit" "{{SCRIPT_PARAMS}}" \
        "Rejected profile input does not modify the service template"

    _reset_unit
    installer_output=$(_run_configure "bad" "safe.profile")
    assert_contains "$installer_output" \
        "Invalid host:port format 'bad', skipping SSH tunnel service configuration!" \
        "Invalid host:port prints the full warning"

    printf 'Host safe.profile\r\n\tHostName 192.0.2.40\r\n' > "$home/.ssh/config"
    _reset_unit
    installer_output=$(_run_configure "192.0.2.10:8080" "safe.profile")
    installed_unit=$(cat "$service_file")
    assert_not_contains "$installer_output" "not found" \
        "CRLF SSH config accepts the profile"
    assert_contains "$installed_unit" "-F safe.profile" \
        "CRLF SSH config configures the service unit"

    printf 'Host=safe.profile\n' > "$home/.ssh/config"
    _reset_unit
    installer_output=$(_run_configure "10.2.3.5:8080" "safe.profile")
    installed_unit=$(cat "$service_file")
    assert_contains "$installed_unit" "-F safe.profile" \
        "Host= syntax in SSH config is recognized"

    rm -rf "$home/.ssh/conf.d"
    mkdir -p "$home/.ssh/conf.d"
    printf 'Include conf.d/*.conf\n' > "$home/.ssh/config"
    printf 'Host included.profile\n' > "$home/.ssh/conf.d/jump.conf"
    _reset_unit
    installer_output=$(_run_configure "10.2.3.5:8080" "included.profile")
    installed_unit=$(cat "$service_file")
    assert_contains "$installed_unit" "-F included.profile" \
        "SSH profiles pulled in through Include are recognized"

    printf 'Host *.example.com\n' > "$home/.ssh/config"
    _reset_unit
    installer_output=$(_run_configure "10.2.3.5:8080" "jump.example.com")
    installed_unit=$(cat "$service_file")
    assert_contains "$installed_unit" "-F jump.example.com" \
        "Wildcard Host patterns are recognized"

    printf 'Host safe.profile\n' > "$home/.ssh/config"
    _reset_unit
    installer_output=$(_run_configure "1.2.3.5:8080" "tunnel@1.2.3.4")
    ssh_arguments=$(_ssh_args)
    installed_unit=$(cat "$service_file")
    assert_contains "$installed_unit" "-U tunnel -H 1.2.3.4" \
        "user@ip input configures jump user and host"
    assert_not_contains "$installed_unit" "-P " \
        "user@ip input without a port leaves jump port unset"
    assert_contains "$ssh_arguments" "tunnel@1.2.3.4" \
        "user@ip connectivity check targets the jump host"

    _reset_unit
    installer_output=$(_run_configure "1.2.3.5:8080" "tunnel@1.2.3.4:2222")
    ssh_arguments=$(_ssh_args)
    installed_unit=$(cat "$service_file")
    assert_contains "$installed_unit" "-U tunnel -H 1.2.3.4" \
        "user@ip:port input configures jump host"
    assert_contains "$installed_unit" "-P 2222" \
        "user@ip:port input configures jump port"
    assert_contains "$ssh_arguments" "-p" \
        "user@ip:port connectivity check passes the jump port"

    _reset_unit
    installer_output=$(_run_configure "1.2.3.5:8080" "tunnel@1.2.3.4:70000")
    assert_contains "$installer_output" \
        "Invalid SSH jump port '70000', skipping SSH tunnel service configuration!" \
        "Out-of-range jump port is rejected with the full warning"
    installed_unit=$(cat "$service_file")
    assert_contains "$installed_unit" "{{SCRIPT_PARAMS}}" \
        "Out-of-range jump port does not modify the service template"

    _reset_unit
    installer_output=$(_run_configure "1.2.3.5:8080" "tunnel@1.2.3.4:123456")
    assert_contains "$installer_output" \
        "Invalid SSH jump port '123456', skipping SSH tunnel service configuration!" \
        "Oversized jump port reports an invalid jump port"
    installed_unit=$(cat "$service_file")
    assert_contains "$installed_unit" "{{SCRIPT_PARAMS}}" \
        "Oversized jump port does not modify the service template"

    _reset_unit
    installer_output=$(_run_configure "1.2.3.5:8080" "tunnel@jump.example.com")
    assert_contains "$installer_output" \
        "Invalid SSH jump host 'jump.example.com', skipping SSH tunnel service configuration!" \
        "Non-IPv4 jump host reports an invalid jump host"
    installed_unit=$(cat "$service_file")
    assert_contains "$installed_unit" "{{SCRIPT_PARAMS}}" \
        "Invalid jump host does not modify the service template"

    _reset_unit
    installer_output=$(_run_configure "1.2.3.5:8080" "-tunnel@1.2.3.4")
    ssh_arguments=$(_ssh_args)
    assert_contains "$installer_output" \
        "Invalid SSH jump user '-tunnel', skipping SSH tunnel service configuration!" \
        "Leading-hyphen jump user is rejected"
    assert_eq "$ssh_arguments" "" "Rejected jump user is not passed to ssh"
    installed_unit=$(cat "$service_file")
    assert_contains "$installed_unit" "{{SCRIPT_PARAMS}}" \
        "Rejected jump user does not modify the service template"

    _reset_unit
    installer_output=$(_run_configure "1.2.3.5:8080" "tunnel@1.2.3.4@extra")
    assert_contains "$installer_output" \
        "Invalid user@host format 'tunnel@1.2.3.4@extra', skipping SSH tunnel service configuration!" \
        "Malformed user@host input reports an invalid format"
    installed_unit=$(cat "$service_file")
    assert_contains "$installed_unit" "{{SCRIPT_PARAMS}}" \
        "Malformed user@host input does not modify the service template"

    _reset_unit
    installer_output=$(_run_configure "1.2.3.5:8080" "safe.profile" "10080")
    installed_unit=$(cat "$service_file")
    assert_contains "$installed_unit" "1.2.3.5:8080 -p 10080 -F safe.profile" \
        "Explicit local port follows target host:port before profile option"

    _reset_unit
    installer_output=$(_run_configure "1.2.3.5:8080" "tunnel@1.2.3.4:2222" "10080")
    installed_unit=$(cat "$service_file")
    assert_contains "$installed_unit" "1.2.3.5:8080 -p 10080 -U tunnel -H 1.2.3.4 -P 2222" \
        "Explicit local port follows target host:port before user@ip jump params"

    _reset_unit
    installer_output=$(_run_configure "1.2.3.5:8080" "safe.profile" "abc")
    assert_contains "$installer_output" \
        "Invalid local port 'abc', skipping SSH tunnel service configuration!" \
        "Non-numeric local port is rejected with the full warning"
    assert_eq "$(_ssh_args)" "" "Rejected local port does not run SSH validation"
    installed_unit=$(cat "$service_file")
    assert_contains "$installed_unit" "{{SCRIPT_PARAMS}}" \
        "Rejected local port does not modify the service template"

    _reset_unit
    installer_output=$(_run_configure "1.2.3.5:8080" "safe.profile" "70000")
    assert_contains "$installer_output" \
        "Invalid local port '70000', skipping SSH tunnel service configuration!" \
        "Out-of-range local port is rejected with the full warning"
    assert_eq "$(_ssh_args)" "" "Out-of-range local port does not run SSH validation"
    installed_unit=$(cat "$service_file")
    assert_contains "$installed_unit" "{{SCRIPT_PARAMS}}" \
        "Out-of-range local port does not modify the service template"

    print_section_header "SSH Tunnel Runtime"

    local run_bin="$test_root/run-bin"
    local run_home="$test_root/run-home"
    mkdir -p "$run_bin" "$run_home"
    cat > "$run_bin/ssh" <<'EOF'
#!/bin/bash
printf '%s\n' "$@" > "$FAKE_SSH_ARGS_FILE"
sleep 0.2
exit 0
EOF
    chmod +x "$run_bin/ssh"
    cat > "$run_bin/ss" <<'EOF'
#!/bin/bash
if [ "${FAKE_SS_FAIL:-0}" = "1" ]; then
    echo "ss: simulated failure" >&2
    exit 1
fi
exit 0
EOF
    chmod +x "$run_bin/ss"

    _run_tunnel() {
        local tunnel_home="$1"
        local ss_fail="$2"
        shift 2
        HOME="$tunnel_home" PATH="$run_bin:$PATH" FAKE_SS_FAIL="$ss_fail" \
            FAKE_SSH_ARGS_FILE="$test_root/runtime-ssh-args" \
            bash "$script" "$@" 2>&1
    }

    local tunnel_output
    local tunnel_status
    local lock_file="/run/lock/ssh_tunnel.lock"

    rm -f "$lock_file"
    tunnel_output=$(_run_tunnel "$run_home" 0 "192.0.2.10:8080" \
        -U tunnel -H 192.0.2.20 -p 10080)
    tunnel_status=$?
    assert_eq "$([ -f "$lock_file" ] && echo exists || echo missing)" "exists" \
        "CreateSSHTunnel locks the shared file under /run/lock"
    assert_eq "$tunnel_status" "0" "CreateSSHTunnel exits with the ssh process status"
    rm -f "$lock_file"
    local victim_file="$test_root/victim.txt"
    printf 'precious\n' > "$victim_file"
    ln -s "$victim_file" "$lock_file"
    tunnel_output=$(_run_tunnel "$run_home" 0 "192.0.2.10:8080" \
        -U tunnel -H 192.0.2.20 -p 10080)
    assert_eq "$(cat "$victim_file")" "precious" \
        "Shared lock open does not truncate a pre-existing symlink target"
    rm -f "$lock_file"

    tunnel_output=$(_run_tunnel "$run_home" 0 "192.0.2.10:8080" \
        -U tunnel -H 192.0.2.20 -p abc)
    tunnel_status=$?
    assert_contains "$tunnel_output" "invalid local port 'abc'" \
        "Non-numeric local port is rejected"
    assert_not_contains "$tunnel_output" "Using specified local port" \
        "Non-numeric local port does not start a tunnel"
    assert_eq "$tunnel_status" "1" "Invalid local port exits with status 1"

    tunnel_output=$(_run_tunnel "$run_home" 0 "192.0.2.10:8080" \
        -U tunnel -H 192.0.2.20 -p 70000)
    tunnel_status=$?
    assert_contains "$tunnel_output" "invalid local port '70000'" \
        "Out-of-range local port is rejected"
    assert_eq "$tunnel_status" "1" "Out-of-range local port exits with status 1"

    tunnel_output=$(_run_tunnel "$run_home" 1 "192.0.2.10:8080" \
        -U tunnel -H 192.0.2.20 -p 10080)
    tunnel_status=$?
    assert_contains "$tunnel_output" "Failed to query local port 10080" \
        "Failed ss probe on specified port aborts instead of assuming it is free"
    assert_not_contains "$tunnel_output" "Using specified local port" \
        "Failed ss probe on specified port does not start a tunnel"
    assert_eq "$([ "$tunnel_status" -ne 0 ] && echo nonzero || echo zero)" "nonzero" \
        "Failed ss probe on specified port exits non-zero"

    tunnel_output=$(_run_tunnel "$run_home" 1 "192.0.2.10:8080" \
        -U tunnel -H 192.0.2.20)
    tunnel_status=$?
    assert_contains "$tunnel_output" "Failed to query local port 8080" \
        "Failed ss probe while scanning ports aborts instead of picking a port"
    assert_not_contains "$tunnel_output" "Selected local port" \
        "Failed ss probe while scanning does not start a tunnel"
    assert_eq "$([ "$tunnel_status" -ne 0 ] && echo nonzero || echo zero)" "nonzero" \
        "Failed ss probe while scanning exits non-zero"

    rm -rf "$test_root"
}
