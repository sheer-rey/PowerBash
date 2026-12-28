# PowerBash

PowerBash is a comprehensive, user-scoped environment configuration suite that supercharges your
command-line productivity. It provides a highly customized Bash shell, advanced Git integration,
a powerful tmux setup, and a feature-rich Vim environment with pre-configured plugins, all designed
for convenience, clarity, and efficiency.


## Features

### 🖥️ Enhanced Bash Environment

- **Custom PS1 Prompt:**  
  - Shows command return code status (`x` for failure, `o` for success).
  - Displays the current Git branch (with `⎇` symbol) if inside a Git repository.
  - Presents a complete and informative present working directory (PWD) path.
  - Distinguishes root (`#`) and normal user (`$`) prompts.
- **Clipboard Integration:**  
  - Includes the `osc_yank` function for copying text to the system clipboard via OSC52 escape
    sequences, supporting xterm, tmux, and screen.
- **Ownership Repair:**  
  - Includes the `fix_owner` function to recursively change the owner and group of one or more
    directories to the current user, automatically using `sudo` when necessary.
  - Accepts multiple directories (defaults to `$HOME`), supports `--dereference` /
    `--no-dereference` for symlink handling, and reports per-directory errors.
- **Improved History and Usability:**  
  - Appends to history, ignores duplicates, and sets sensible history sizes.
  - Enables useful shell options: `globstar`, `checkwinsize`, `autoindent`, and more.
- **Colorful and Informative:**  
  - Color support for prompt, `ls`, `grep`, and GCC output.
  - Handy aliases for `ls`, `grep`, and more.
  - Syntax highlighting for `man` pages, supported by `bat`.
- **Automatic Sourcing:**  
  - Loads additional aliases from `~/.bash_aliases` if present.
  - Enables programmable completion if available.
- **Bash Completion:**  
  - Provides tab completion for the exported functions (`osc_yank`, `fix_owner`) and nicetools
    scripts (`ArchiveToRDN`, `CreateSSHTunnel`, `SyncToHosts`, `ExecOnHosts`, `OpenWithEdge`).
  - Completions are loaded automatically from `~/.nicetools/completions/powerbash-completions.bash`.

### 🛠️ User-Scoped Git Configuration

- **Custom `.gitconfig`:**  
  - Useful aliases for submodule management (commands like `git sclone`, `git supdate`, etc.).
  - Pretty log formatting (commands like `git lg`).
  - Sets Vim as the default editor and uses a custom commit message template.
  - Enables colored output and credential storage.
- **`.gitignore`:**  
  - Ignores build artifacts, tags, cscope files, and visual studio code editor folders.
- **Commit Message Template:**  
  - Enforces a consistent, emoji-based commit message style with clear scopes and change types.

### 🖥️ Custom tmux Configuration

- **User-level `.tmux.conf`:**  
  - Enables mouse support, sets a modern status line, and configures useful key bindings.
  - Sets up history limits, color schemes, and other usability tweaks.
- **Width-Adaptive System Metrics Status Bar** (requires tmux >= 3.3):  
  - A `/proc`-based helper (`~/.tmux/status-metrics.sh`) renders CPU (bar + percent), MEM, DISK,
    1-minute load, uptime, and date/time in the status line, refreshed every second at negligible cost.
  - Three layout tiers (wide/mid/narrow) are picked automatically from the client width; narrowing
    drops bars and auxiliary values, never the emoji segment icons (an empty icon knob hides the
    icon and its space).
  - Values are tinted green/orange/red by severity; the severity/segment colours, the icons, and a
    demo mode are plain variables at the top of the script.

### 📝 Advanced Vim Environment

- **Custom `.vimrc`:**  
  - Enables syntax highlighting, color schemes (Dracula), and improved UI elements.
  - Sets up filetype detection, indentation, and encoding options.
  - Defines convenient key mappings for window navigation, quickfix, and more.
  - Integrates cscope support for code navigation.
  - Adds OSC52 yank support for copying text from remote to the local system clipboard.
- **Pre-configured Plugins (via Pathogen):**
  - **a.vim** Swtich between source files and header files quickly.
  - **ack.vim:** Fast code pattern searching (configured to use `ag` if available).
  - **auto-pairs:** Automatic insertion of matching brackets and quotes.
  - **dracula.vim:** Dracula color scheme.
  - **indentline:** Visual indentation guides.
  - **leaderf:** Fuzzy file and tag finder.
  - **lightline.vim:** Lightweight, customizable statusline.
  - **minibufexpl.vim:** Buffer explorer.
  - **NERDTree:** File explorer sidebar.
  - **nerdtree-git-plugin:** Git status integration for NERDTree.
  - **OmniCppComplete:** C++ code completion.
  - **rainbow:** Rainbow parentheses for better code readability.
  - **taglist.vim:** Source code tag browser.
  - **vim-auto-popmenu:** Improved completion popup.
  - **vim-commentary:** Easy commenting.
  - **vim-cppman:** C++ manual integration.
  - **vim-dict:** Dictionary support for Vim.
  - **vim-gitbranch:** Git branch info for statuslines.
  - **vim-gitgutter:** Git diff indicators in the sign column.
  - **vim-gutentags:** Automatic tag file management.
  - **vim-plugin-AnsiEsc:** ANSI escape sequence highlighting.
  - **vim-polyglot:** Language pack for Vim.
  - **xterm-color-table.vim:** Color table utility.

### 🧩 Neovim Configuration

- **Modern Lua-based Config:**  
  - Entry point at `~/.config/nvim/init.lua`, organized into `core/` (options, keymaps, autocmds, utils)
    and `plugins/` modules.
  - Uses **lazy.nvim** as the plugin manager, bootstrapped automatically on first launch.
- **Pre-configured Plugins (via lazy.nvim):**
  - **dracula:** Dracula color scheme.
  - **lualine:** Lightweight, customizable statusline.
  - **bufferline:** Buffer tabs.
  - **nvimtree:** File explorer sidebar.
  - **telescope:** Fuzzy finder for files, buffers, and more.
  - **treesitter:** Advanced syntax highlighting and text objects.
  - **lsp:** Language Server Protocol integration.
  - **cmp:** Auto-completion engine.
  - **gitsigns:** Git diff indicators in the sign column.
  - **indentline:** Visual indentation guides.
  - **autopairs:** Automatic insertion of matching brackets and quotes.
  - **comment:** Easy commenting.
  - **aerial:** Symbol outline.
  - **legacy:** Vim plugins kept for compatibility.

### 🎨 Code Formatting & LSP

- **`.clang-format`:**  
  - Google-based style with 4-space indentation, 100-column limit, and Doxygen comment formatting.
- **`.config/clangd/config.yaml`:**  
  - Global clangd configuration with Doxygen comment format.

### 🔌 Nicetools Package Management

- **Integrated Nicetools:**  
  - Provides predefined scripts and functions for common tasks.
  - Supports automatic PATH configuration for installed tools using `POWERBASH_ADD_BIN_PATH=1`.

- **`predefined` Library:**  
  - A shared bash library (`~/.nicetools/predefined`) providing:
    - ANSI font/color formatting variables (`font_*`).
    - Logging functions: `PrintError`, `PrintWarning`, `PrintInfo`, `PrintDebug`.
    - Configurable log level via `SC_LOG_LEVEL` (`quiet`, `error`, `warning`, `info`, `debug`).

- **`host_discovery` Library:**  
  - A shared host-discovery module (`~/.nicetools/host_discovery`) sourced by the
    multi-host scripts (`SyncToHosts`, `ExecOnHosts`).
  - Provides SSH config parsing, wildcard/IP/`user@host` host pattern resolution,
    config-file host lists and deduplicated host-list building.

- **`job_control` Library:**  
  - A shared parallel job-control module (`~/.nicetools/job_control`) sourced by the
    multi-host scripts (`SyncToHosts`, `ExecOnHosts`).
  - Provides concurrency auto-detection/limits (`-j`), a parallel job launcher, wait,
    temp-file cleanup and interrupt handling; behavior is configured per script via
    the `JOB_LABEL`, `JOB_TMP_PREFIX`, `JOB_WORK_FUNC` and `JOB_REPLAY_DETAIL` globals.

- **`ArchiveToRDN`:**  
  - Archive files and transfer them to a remote server via SFTP.
  - Supports custom host/user, working directory, transfer, and cleanup options.

- **`CreateSSHTunnel`:**  
  - Create an SSH tunnel to a remote server, optionally through a jump host.
  - Supports SSH config profiles (`-F`), jump user/host/port (`-U`, `-H`, `-P`), local port, and verbose output.

- **`OpenWithEdge`:**  
  - Open files, paths or URLs with the Windows Microsoft Edge browser from WSL.
  - WSL/Windows local paths are translated to `file://` URIs via `wslpath`; `http(s)://` URLs pass through.
  - Multiple targets are opened as separate tabs; with no arguments the Edge start page is opened.
  - Supports `--dry-run` to preview the resolved launch command without opening Edge.
  - Only works inside WSL; exits with an error on non-WSL environments.

- **Multi-Host Synchronization (SyncToHosts):**  
  - **Universal Multi-Host Sync Tool:** A powerful script for synchronizing files/directories to multiple remote hosts simultaneously.
  - **Parallel Sync by Default:** Auto-detects concurrency based on CPU cores and host count (configurable via `-j`/`--jobs`).
  - **Flexible Host Resolution:** Supports wildcards matching SSH config (`--hosts "Hygon-*"`), direct IPs, `user@host` format, and mixed patterns.
  - **Dual Sync Engines:** Choose between `rsync` (default with smart excludes) and `scp`.
  - **Delete Mirror:** `--delete` mirrors rsync's `--delete` (removes extraneous remote files);
    rsync only, ignored (with a warning) under `scp`.
  - **Enhanced Visibility:** Supports verbose modes (`-v`, `-vv`, `-vvv`) and segmented output per host.
  - **Run Logs:** `--log <FILE>` writes a plain-text combined log (per-host status + full transfer
    output) after the run.
  - **Safe Operation:** Includes `--dry-run` mode for testing and `--serial` mode for sequential sync.
  - **Config File Support:** Read host lists from YAML-style config files.
  - **Tested:** extensive unit tests covering all major functionality.
  - **Location:** `~/.nicetools/bin/SyncToHosts`

- **Multi-Host Command Execution (ExecOnHosts):**  
  - **Universal Multi-Host Command Runner:** Executes a command on multiple remote hosts via SSH
    in one shot (parallel by default, `--serial` available).
  - **Auto Host-Key Handling:** First connections auto-accept and store new host keys
    (`StrictHostKeyChecking=accept-new`, no interactive "yes"); changed host keys are auto-remediated
    (stale entry removed via `ssh-keygen -R`) and the command is retried once.
  - **No Password Prompts:** BatchMode disables interactive password prompts; hosts without a
    matching private key are reported as SKIP with a notice instead of blocking.
  - **Flexible Host Resolution:** Same patterns as `SyncToHosts`: SSH config wildcards
    (`--hosts "Hygon-*"`), direct IPs, `user@host`, `--all`, and `--config` files.
  - **Output Control:** Status lines always shown; per-host command output hidden by default
    (`--show-output` reveals it). `--log <FILE>` writes a plain-text combined log — every host's
    status + full output, plus the summary — after the run, even when the terminal stays quiet.
  - **Per-Host Status:** OK / SKIP (ssh-level failure, exit 255) / FAIL (non-zero command exit).
  - **Isolated Trust Stores:** `--known-hosts <FILE>` reads/updates a dedicated known_hosts file.
  - **Safe Operation:** `--dry-run` prints the exact `ssh` command without connecting.
  - **Tested:** extensive unit tests, including end-to-end host-key remediation and `--log` capture
    with a stubbed `ssh`.
  - **Location:** `~/.nicetools/bin/ExecOnHosts`

### 🌐 SSH Tunnel Systemd Service

- **Automatic SSH Tunnel Setup:**  
  - Configures SSH tunnel systemd service for automatic tunnel creation.
  - Supports jump server connection with direct user@ip or SSH profile.
  - Validates connectivity before configuring the service.
  - Provides interactive prompts for configuration during installation.
  - Review `$INSTALL_PATH/.nicetools/doc/ssh_tunnel/README.md` for more details.

### 🧪 Testing

- **Automated Test Suite:** Comprehensive test coverage for `SyncToHosts` (134 unit tests) and
  `ExecOnHosts` (129 unit tests).
- **Location:** `tests/` directory contains test infrastructure and component-specific tests.
- **Running Tests:** `bash tests/run_tests.sh` - runs all tests and produces detailed output.
- **Features Tested:** Host resolution, parallel/serial modes, concurrency control, argument
  validation, automatic host-key handling (first-connection accept and changed-key remediation),
  combined `--log` file capture, and more.
- **Components:** `sync-to-hosts`, `exec-on-hosts`, `completions` (bash completion bindings and option
  completion) and `open-with-edge` (WSL gate and target resolution via `--dry-run`).

> **Quoting reminder:** Arguments to `SyncToHosts` that contain shell wildcards (`*`, `?`)
> must be quoted so the shell does not expand them into local filenames before the script
> receives them. For example, use `--hosts "Hygon-*"` and `--file "id_rsa*"`.

## Installation

1. **Clone the repository with submodules:**
    ```bash
    git clone --recurse-submodules https://github.com/sheer-rey/PowerBash.git
    ```

2. **Install the configuration files by running the installer script:**
    ```bash
    cd PowerBash
    ./PowerBash -i
    ```
    By default, this installs to your `$HOME` directory. See `./PowerBash -h` for more information.

3. **Optional: Install with SSH Tunnel Service:**
    ```bash
    ./PowerBash -i --enable-ssh-tunnel-service
    ```
    This will prompt for SSH tunnel configuration during installation.

4. **Optional: Configure Nicetools PATH:**
    ```bash
    POWERBASH_ADD_BIN_PATH=1 ./PowerBash -i
    ```
    This will add nicetools bin directories to your PATH environment variable.

5. **Start the new bash environment or re-source your .bashrc to make configuration changes take effect in your shell:**
    ```bash
    source ~/.bashrc
    ```

6. **Start a new tmux session to enjoy tmux with the enhanced configuration:**
    ```bash
    tmux
    ```

7. **Open Vim to enjoy the enhanced environment:**
    ```bash
    vim
    ```

8. **Open Neovim to enjoy the modern Lua-based environment:**
    ```bash
    nvim
    ```
    On first launch, lazy.nvim will bootstrap and install all configured plugins automatically.


## Uninstallation

To uninstall PowerBash and revert to your previous configurations, run the uninstaller script:
```bash
cd PowerBash
./PowerBash -u
```
This will remove the installed configuration files from your `$HOME` directory.


## Examples && Usage

### Bash

- Enjoy a prompt that shows command status, Git branch, and full PWD.  
  <img src="./Examples/bash.png" width="800" alt="PowerBash Prompt">
- Use `osc_yank` to copy text to your clipboard from the terminal.
- Use `fix_owner` to recursively repair directory ownership:
  ```bash
  fix_owner                        # fix $HOME ownership
  fix_owner /path/to/dir           # fix a specific directory
  fix_owner /dir1 /dir2            # fix multiple directories
  fix_owner --no-dereference /dir  # change symlinks themselves, not their targets
  ```
- Use handy aliases like `ll`, `la`, and `alert`.  

### Git

- Use aliases like `git lg`, `git sclone`, `git supdate`, `git sfetch`, `git spull`, `git spush`, etc.  
  <img src="./Examples/git_lg.png" width="800" alt="Git Log Example">

- Commit messages will use the provided template for clarity and consistency.  
  <img src="./Examples/git_message.png" width="800" alt="Git Commit Example">

### tmux

- Use mouse support, modern status line, and improved navigation out of the box.  
  <img src="./Examples/tmux.png" width="800" alt="tmux Example">

- Commonly used tmux shortcuts

  | Keys | Action | Notes |
  |------|--------|-------|
  | `Prefix c` | Create new window | Opens a new tmux window |
  | `Prefix &` | Kill current window | Prompts for confirmation |
  | `Prefix n` | Next window | Cycle to the next window |
  | `Prefix p` | Previous window | Cycle to the previous window |
  | `Prefix <Num>` | Choose window | |
  | `Prefix ,` | Rename window | Prompts for a new window name |
  | `Prefix .` | Move window | Prompt for destination index |
  | `Prefix %` | Split pane vertically | Creates a vertical split |
  | `Prefix "` | Split pane horizontally | Creates a horizontal split |
  | `Prefix o` | Select next pane | Cycle focus to the next pane |
  | `Prefix ;` | Select previous pane | Cycle focus to the previous pane |
  | `Prefix z` | Toggle pane zoom | Zooms the current pane |
  | `Prefix x` | Kill current pane | Closes the active pane |
  | `Prefix {` | Swap pane left/up | Swap current pane with previous |
  | `Prefix }` | Swap pane right/down | Swap current pane with next |
  | `Prefix [` | Enter copy mode | Navigate and copy text in history |
  | `Prefix ]` | Paste buffer | Paste the tmux buffer into pane |
  | `Prefix r` | Reload config | Reload `~/.tmux.conf` without restarting |
  | `Prefix d` | Detach session | Detach from the current tmux session |
  | `Prefix s` | Choose session | Interactive session switcher |
  | `Prefix ?` | Show key bindings | Displays configured tmux shortcuts |

> Notes:  
  Default Prefix is `Ctrl+B`, configured Prefix is `Alt+E`.  
  If a mapping conflicts with your terminal, ensure your terminal emulator sends Alt/Meta keys or remap the prefix.  

### Vim

- Use `<Leader>n` to toggle NERDTree, `<Leader>y` to yank to clipboard, `<Leader>m` to toggle taglist, and more.
- Enjoy enhanced code navigation, completion, and syntax highlighting.
- All plugins are managed via Pathogen and are ready to use.  
  <img src="./Examples/vim.png" width="800" alt="Vim Example">

- Commonly used vim commands and key mappings (Configured <Leader> is `;` in this setup)
  | Command | Description | Provided by |
  |---------|-------------|-------------|
  | `:w<CR>` | Save current file | Built-in |
  | `:q<CR>` | Quit current window | Built-in |
  | `:e {file}<CR>` | Open/edit a file | Built-in |
  | `:split<CR>` | Split window horizontally | Built-in |
  | `:vsplit<CR>` | Split window vertically | Built-in |
  | `:ls<CR>` | List opened buffers | Built-in |
  | `:bnext<CR>` | Jump to next buffer | Built-in |
  | `:bprev<CR>` | Jump to previous buffer | Built-in |
  | `:CscopeReload<CR>` | Try to find cscope database in `pwd` and reload it | Project-configured |
  | `:Helptags<CR>` | Generate vim help documents for installed plugins | pathogen.vim |
  | `:Ack {pattern}<CR>` | Fast project search (uses `ag` if available) | ack.vim |
  | `:LeaderfFiles<CR>` | Open fuzzy file finder | ctrlp / leaderf |
  | `:LeaderfBuffer<CR>` | Open fuzzy buffer finder | ctrlp / leaderf |
  | `:LeaderfFunction<CR>` | Open fuzzy function finder for current buffer | leaderf |
  | `:LeaderfFunctionAll<CR>` | Open fuzzy function finder for all loaded buffers | leaderf |
  | `:Cppman! {symbol}<CR>` | Open C manual for symbol | vim-cppman |
  | `:Cppman {symbol}<CR>` | Open C++ manual for symbol | vim-cppman |

  ---

  | Key Mapping | Description | Provided by |
  |-------------|-------------|-------------|
  | `<C-W> h` | Jump to the window left | Built-in |
  | `<C-W> j` | Jump to the window below | Built-in |
  | `<C-W> k` | Jump to the window above | Built-in |
  | `<C-W> l` | Jump to the window right | Built-in |
  | `<C-P>` | Open fuzzy file finder | ctrlp / leaderf |
  | `<C-X><C-O>` | Trigger omni-completion (C/C++ via OmniCppComplete) | OmniCppComplete |

  ---

  | Key Mapping without prefix | Description | Provided by |
  |----------------------------|-------------|-------------|
  | `gc` | Toggle comment on selected lines | vim-commentary |
  | `gcc` | Toggle comment on current line | vim-commentary |
  | `]c` | Jump to next git change | vim-gitgutter |
  | `[c` | Jump to previous git change | vim-gitgutter |
  | `K` | Open C/C++ manual page for symbol under the cursor | vim-cppman |

  ---

  | Key Mapping with <Leader> key | Description | Provided by |
  |-------------------------------|-------------|-------------|
  | `<Leader>h` | Jump to the window left | Project-configured |
  | `<Leader>j` | Jump to the window below | Project-configured |
  | `<Leader>k` | Jump to the window above | Project-configured |
  | `<Leader>l` | Jump to the window right | Project-configured |
  | `<Leader>s` | Split window horizontally and explore current file's directory | Project-configured |
  | `<Leader>v` | Split window vertically and explore current file's directory | Project-configured |
  | `<Leader>y` | Yank selection to local clipboard via OSC52 | Project-configured |
  | `<Leader>co` | Open quickfix window | Project-configured |
  | `<Leader>cc` | Close quickfix window | Project-configured |
  | `<Leader>cn` | Jump to next result of quickfix window | Project-configured |
  | `<Leader>cp` | Jump to previous result of quickfix window | Project-configured |
  | `<Leader>cl` | Show result list in quickfix window | Project-configured |
  | `<Leader>a` | Switch between source/header file (C/C++) | a.vim |
  | `<Leader>n` | Toggle file explorer sidebar | NERDTree |
  | `<Leader>m` | Toggle source tag browser | taglist.vim |
  | `<Leader>ff` | Open fuzzy file finder | ctrlp / leaderf |
  | `<Leader>fb` | Open fuzzy buffer finder | ctrlp / leaderf |
  | `<Leader>fm` | Open fuzzy function finder for current buffer | leaderf |
  | `<Leader>fam` | Open fuzzy function finder for all loaded buffers | leaderf |
  | `<Leader>fr` | Launch leaderf to use rg interactively | leaderf |

> Notes:  
  Built-in commands work in any Vim. Plugin-provided commands may require the plugin to be installed and loaded (they are included in this project).  
  To find exact commands for a plugin, open its docs under ~/.vim/bundle/{plugin}/doc or use `:Helptags` after installing bundles.  
  If Python support is not available in Vim or Vim version is below 7.4.1126, Leaderf plugin is inactive and CtrlP plugin is fallback to active, otherwise CtrlP plugin is disabled.  
  Check Python support with `:echo has('python')` or `:echo has('python3')` in Vim command mode.  
  Check Vim version with `:version` in Vim command mode.

## Requirements

In order to make PowerBash works properly, ensure you have the following tools installed:
- `git`
- `tmux` (3.3 or above **required** — the status bar format uses the `e|` arithmetic operator
  (tmux 3.2) and `allow-passthrough` (tmux 3.3); 3.4 and above recommended)
- `vim` (almost versions is compatible, but 8.1 and above recommended)
- `nvim` (for the Neovim configuration)
- `python2/3` (for various Vim plugins)

And to make full use of all features, it's recommended to also have the following tools:
- `bat` (for syntax highlighting in `man` pages)
- `ack` or `ag` (for fast searching in Vim)
- `ctags` (for taglist and code navigation in Vim)
- `cscope` (for code navigation in Vim)
- `gtags` (for GNU Global tagging system support in Vim)
- `gtags-cscope` (for cscope database generation and code navigation in Vim)
- `rg` (ripgrep, for fuzzy finding in Vim)
- `cppman` (for C++ manual integration in Vim)
- `clangd` (for C/C++ language server in Neovim)
- `clang-format` (for C/C++ code formatting)

With Ubuntu22.04 or later, you can install these tools using:
```bash
sudo apt install -y git tmux vim neovim python3 bat ack silversearcher-ag universal-ctags cscope global ripgrep cppman clangd clang-format
```

> **tmux version note:** Ubuntu 22.04 ships tmux 3.2a via apt, which is older than the required
> 3.3 — use Ubuntu 24.04 or later (tmux 3.4), or install a newer tmux (e.g. from a PPA or built
> from source). On tmux < 3.3, sourcing this config reports `unknown option: allow-passthrough`
> and the metrics status bar does not render.


## Customization

- You can further customize any configuration file in your `HOME/` directory.
- You can further add your own aliases to `~/.bash_aliases`.
- You can further tune the tmux status bar (severity/segment colours, segment emoji icons, demo
  mode) via the knobs at the top of `HOME/.tmux/status-metrics.sh`.
- You can further extend Vim with more plugins by adding them to `HOME/.vim/bundle/`.
- You can further extend Neovim with more plugins by adding them to `HOME/.config/nvim/lua/plugins/`.
- You can further extend bash completion by adding functions to `HOME/.nicetools/completions/powerbash-completions.bash`.


## Thanks
This project is inspired by and adapted or reused from the following excellent resources:

- [PowerVim](https://github.com/youngyangyang04/PowerVim)
- [OmniCppComplete](https://github.com/vim-scripts/OmniCppComplete)
- [a.vim](https://github.com/vim-scripts/a.vim)
- [ack.vim](https://github.com/mileszs/ack.vim)
- [auto-pairs](https://github.com/jiangmiao/auto-pairs)
- [ctrlp.vim](https://github.com/ctrlpvim/ctrlp.vim)
- [dracula.vim](https://github.com/dracula/vim)
- [indentLine](https://github.com/Yggdroot/indentLine)
- [leaderF](https://github.com/Yggdroot/LeaderF)
- [lightline.vim](https://github.com/itchyny/lightline.vim)
- [minibufexpl.vim](https://github.com/fholgado/minibufexpl.vim)
- [nerdtree](https://github.com/preservim/nerdtree)
- [nerdtree-git-plugin](https://github.com/Xuyuanp/nerdtree-git-plugin)
- [rainbow](https://github.com/luochen1990/rainbow)
- [taglist.vim](https://github.com/vim-scripts/taglist.vim)
- [vim-auto-popmenu](https://github.com/skywind3000/vim-auto-popmenu)
- [vim-commentary](https://github.com/tpope/vim-commentary)
- [vim-cppman](https://github.com/skywind3000/vim-cppman)
- [vim-dict](https://github.com/skywind3000/vim-dict)
- [vim-gitbranch](https://github.com/itchyny/vim-gitbranch)
- [vim-gitgutter](https://github.com/airblade/vim-gitgutter)
- [vim-gutentags](https://github.com/ludovicchabant/vim-gutentags)
- [vim-plugin-AnsiEsc](https://github.com/powerman/vim-plugin-AnsiEsc.git)
- [vim-polyglot](https://github.com/sheerun/vim-polyglot)
- [xterm-color-table.vim](https://github.com/guns/xterm-color-table.vim)

Thanks to their authors for their contributions to the open-source community!


## License

This project is licensed under the GPL-3.0 License.

---

*Make your Bash, Git, tmux, and Vim environments more powerful and convenient with PowerBash!*
