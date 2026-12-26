# Dev Environment Installation Report

- Date: 2026-12-09
- Machine: athul's Omarchy laptop (Arch Linux + Hyprland), user `athul`
- Hardware: Intel Kaby Lake-R (UHD Graphics 620, integrated only), 23.2 GiB RAM
- Scope: VS Code, Python, C, C++, Rust, existing local AI integration

> Path note: the requested project path `/home/firefly/Projects/dev-environment/`
> does not exist on this machine (`/home` contains only `athul` and `opencode`).
> This report and `PROGRESS.md` live at `~/Projects/dev-environment/` instead.

## Summary

The toolchains were already largely installed (by earlier work on this machine).
This session verified everything, completed the VS Code configuration, and
added only the missing pieces. No duplicate installations were made, no large
models were downloaded, and no cloud AI was used.

## What was already present (not reinstalled)

| Area | Present |
|------|---------|
| VS Code | visual-studio-code-bin 1.149.1 (Omarchy repo) |
| Python | python 3.14.10, uv 0.13.12, python-pip 26.2.2 |
| C/C++ | gcc/g++ 16.2.1, clang/clang++ 23.1.5, clangd, cmake 4.5.1, make 4.4.1, gdb 18.1, ninja 1.13.2, lldb 23.1.5 |
| Rust | rust 1.100.1 (rustc, cargo, clippy, rustfmt), rust-analyzer 20260907 |
| VS Code extensions | ms-python.python, pylance, debugpy, python-envs, ms-vscode.cpptools, ms-vscode.cmake-tools, charliermarsh.ruff, tamasfe.even-better-toml, continue.continue |
| Local AI | Ollama 0.40.19 (user service, CPU), Omarchy models framework; Continue extension |

`rustup` was intentionally NOT installed: Rust comes from pacman, and rustup
would duplicate the toolchain (same for `mise`-managed Python).

## Changes made

1. **VS Code `argv.json`**: backed up (`~/.vscode/argv.json.bak.1796791239`) and
   merged `"password-store": "gnome-libsecret"` (Omarchy default), preserving
   the existing crash-reporter settings.
2. **VS Code user settings** (`~/.config/Code/User/settings.json`): backed up,
   then applied the prior session's `vscode/settings.proposed.json` merged with
   `python.defaultInterpreterPath: /usr/bin/python3`, `update.mode: none`,
   `telemetry.telemetryLevel: off`. Omarchy theme applied afterwards
   (`workbench.colorTheme: "Omarchy"`). Final file: 137 settings, valid JSONC.
3. **VS Code extensions added** (no AI/cloud extensions): rust-lang.rust-analyzer,
   vadimcn.vscode-lldb, llvm-vs-code-extensions.vscode-clangd, redhat.vscode-yaml,
   foxundermoon.shell-format.
4. **Privileged package step**: one batched `pkexec pacman -S --needed
   visual-studio-code-bin ninja lldb python-pip rust-analyzer` - pacman reported
   every package already up to date, so nothing was installed.

## Verification (23/23 checks passed)

Script: `~/Projects/dev-environment/verify.sh` (real builds, not just versions).

| Check | Result |
|-------|--------|
| python3 3.14.10, pip 26.2.2, uv 0.13.12 | PASS |
| venv creation, interpreter and pip inside venv | PASS |
| C: gcc 16 compile + run | PASS |
| C: clang 23.1.5 compile + run | PASS |
| C++: g++ compile + run (C++20) | PASS |
| C++: clang++ compile + run (C++20) | PASS |
| CMake 4.5.1 + Ninja 1.13.2 configure/build/run | PASS |
| gdb 18.1, lldb 23.1.5 | PASS |
| Rust: cargo new/build/test/run (offline, 1.100.1) | PASS |
| rust-analyzer, clippy, rustfmt | PASS |
| VS Code 1.149.1 | PASS |
| VS Code extensions: python, cpptools, rust-analyzer, CodeLLDB | PASS |
| `omarchy models status` reachable; `omarchy local ai` present | PASS |

Result: `RESULT: 23 passed, 0 failed`.

## Local AI integration

- **Omarchy models**: catalog lists 23 recipes (11 text). 0 are installed.
  Every text recipe reports `available: false` with "No supported GPU found on
  this machine" - the Intel UHD 620 is not a supported accelerator. Nothing was
  downloaded.
- **Ollama** 0.40.19 runs as a user service on CPU; `ollama list` is empty
  (model store ~12 KiB). No model was pulled.
- **Continue** (VS Code) is configured for local-only use: Ollama provider at
  `http://127.0.0.1:11434` with `AUTODETECT`, anonymous telemetry disabled.
  It will show no models until one is pulled.
- Any model download (e.g. `ollama pull qwen2.5-coder:1.5b`) needs explicit
  user approval and was not performed.

## Backups

- `~/.vscode/argv.json.bak.1796791239`
- `~/.config/Code/User/settings.json.bak.1796791494`
- `~/Projects/dev-environment/vscode/` - backups and the proposed settings kept
  from the prior work (argv.json.backup, extensions.json.backup, settings.proposed.json)

## Notes / open items

- A second OpenCode agent session running the same task was active in parallel
  while this one ran; its artifacts (proposed settings, Ollama install, Continue
  config) were integrated rather than overwritten. Its last writes may still
  change files after this report.
- A VS Code instance launched from an agent shell uses
  `~/opencode/config/Code` (XDG override) as user-data dir; the canonical user
  config is `~/.config/Code`, which is what this report configured.
- Future optional step (needs approval): pull a small CPU-friendly Ollama model
  to activate Continue's local AI integration.
