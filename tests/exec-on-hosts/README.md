# ExecOnHosts Tests

Tests for `HOME/.nicetools/bin/ExecOnHosts`.

## Test Files

| File | Description |
|------|-------------|
| `test_syntax.sh` | Script syntax validation and host-key machinery presence |
| `test_help.sh` | Help output correctness |
| `test_validation.sh` | Argument validation (missing command/hosts, `--` separator) |
| `test_host_resolution.sh` | Host discovery: IP, user@host, wildcards, mixed, `--all` |
| `test_config_file.sh` | Config file reading |
| `test_modes.sh` | Parallel/serial/dry-run modes, summary, quiet mode, status mapping |
| `test_verbose.sh` | Verbosity levels |
| `test_concurrency.sh` | Concurrent job control (`-j` limits, queued completion) |
| `test_host_keys.sh` | Auto host-key handling: first-connection `accept-new` and changed-key `ssh-keygen -R` + retry |
| `test_log.sh` | `--log <FILE>`: combined plain-text log capture (default output hidden, `--show-output`, parallel, dry-run, SKIP, unwritable path) |

## Notes

- Tests that must not touch the network use a stub `ssh` binary prepended to
  `PATH` (deterministic, fast). The changed-key test drives the real
  `ssh-keygen -R` against a temp `known_hosts` file.
- Tests that intentionally fail a real connection use `--ssh-timeout 1`
  against non-routable `10.0.0.x` addresses (fails in ~1 s).
- Concurrency and host resolution live in the shared modules
  `~/.nicetools/job_control` and `~/.nicetools/host_discovery`, shared with
  `SyncToHosts`; `test_syntax.sh` asserts both scripts still source them.

## Running

```bash
# From repo root:
./tests/run_tests.sh exec-on-hosts

# Or directly:
bash tests/exec-on-hosts/test_syntax.sh
```
