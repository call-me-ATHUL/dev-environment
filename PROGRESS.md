# Dev Environment Setup - Progress

Machine: athul's Omarchy laptop (Arch Linux + Hyprland), user `athul`
Started: 2026-12-09 - Status: **COMPLETE**

> Note: the requested progress path `/home/firefly/Projects/dev-environment/` does not
> exist on this machine (`/home` contains only `athul` and `opencode`). This project
> continues at `~/Projects/dev-environment/` instead.

## Baseline audit (2026-12-09)

| Area | Already present | Missing |
|------|-----------------|---------|
| VS Code | - | `code` (visual-studio-code-bin, omarchy repo) |
| Python | python 3.14.10, uv 0.13.12, venv | pip (python-pip) |
| C/C++ | gcc/g++ 16.2.1, clang/clang++ 23.1.5, clangd, cmake 4.5.1, make, gdb 18.1 | ninja, lldb |
| Rust | rustc/cargo 1.100.1 (pacman) | rust-analyzer (rustup intentionally skipped: would duplicate pacman rust) |
| Local AI | omarchy models framework (`~/.local/state/omarchy/agent-local`), no models installed, no ollama/llama.cpp/GGUF files | (no model downloads without approval) |

Correction after deeper inspection: VS Code, ninja, lldb, python-pip and
rust-analyzer were in fact already installed (the first PATH probe was stale);
nothing needed reinstallation.

## Tasks

- [x] Audit filesystem and toolchains
- [x] Install missing packages (one batched privileged check - all up to date)
- [x] Configure VS Code (merged 137 settings, argv password-store, 5 extensions added, Omarchy theme)
- [x] Verify Python (pip, venv, uv)
- [x] Verify C/C++ (gcc, clang, cmake, ninja, gdb, lldb)
- [x] Verify Rust (cargo build/test offline, rust-analyzer, clippy, rustfmt)
- [x] Verify local AI integration (no downloads)
- [x] Final report (`installation-report.md`)

## Final state

- Verification: `verify.sh` -> 23 passed, 0 failed.
- VS Code: 1.149.1, user settings at `~/.config/Code/User/settings.json`,
  15 extensions (Python, C/C++ via cpptools+clangd, Rust via rust-analyzer+CodeLLDB,
  Continue, Ruff, TOML, YAML, shell-format, Omarchy theme).
- Python 3.14.10 + pip + uv; GCC 16 / Clang 23 / CMake 4.5 / Ninja / GDB / LLDB;
  Rust 1.100.1 + rust-analyzer.
- Local AI: Ollama 0.40.19 running (CPU, zero models), Continue configured
  local-only (telemetry off). Omarchy model catalog can't run on this GPU-less
  machine; no models downloaded without approval.

## Backups

- `~/.vscode/argv.json.bak.1796791239`
- `~/.config/Code/User/settings.json.bak.1796791494`
- `~/Projects/dev-environment/vscode/` (prior session's backups + proposal)

See `installation-report.md` for details.
