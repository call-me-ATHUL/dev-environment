#!/bin/bash
# Dev environment verification - runs real builds, reports PASS/FAIL per check.
set -u
tmp="$HOME/opencode/tmp/dev-env-verify"
rm -rf "$tmp"; mkdir -p "$tmp"
pass=0; fail=0
ok()   { echo "PASS: $*"; pass=$((pass+1)); }
bad()  { echo "FAIL: $*"; fail=$((fail+1)); }

# ---------- Python ----------
python3 --version >/dev/null 2>&1 && ok "python3 ($(python3 --version 2>&1))" || bad "python3"
pip --version >/dev/null 2>&1 && ok "pip ($(pip --version 2>&1 | cut -d' ' -f1-2))" || bad "pip"
uv --version >/dev/null 2>&1 && ok "uv ($(uv --version))" || bad "uv"
if python3 -m venv "$tmp/venv" >/dev/null 2>&1 && "$tmp/venv/bin/python" -c 'import sys; assert sys.version_info >= (3, 10)' 2>/dev/null; then
  ok "venv creation + interpreter"
else
  bad "venv creation"
fi
if "$tmp/venv/bin/pip" --version >/dev/null 2>&1; then ok "venv pip"; else bad "venv pip"; fi

# ---------- C ----------
cat > "$tmp/hello.c" <<'EOF'
#include <stdio.h>
int main(void) { printf("hello-c %d\n", 40 + 2); return 0; }
EOF
if gcc -O2 -Wall -Wextra -o "$tmp/hello-gcc" "$tmp/hello.c" && [[ $("$tmp/hello-gcc") == "hello-c 42" ]]; then
  ok "C: gcc compile + run ($(gcc -dumpversion))"
else bad "C: gcc"; fi
if clang -O2 -Wall -Wextra -o "$tmp/hello-clang" "$tmp/hello.c" && [[ $("$tmp/hello-clang") == "hello-c 42" ]]; then
  ok "C: clang compile + run ($(clang --version | head -1 | awk '{print $3}'))"
else bad "C: clang"; fi

# ---------- C++ ----------
cat > "$tmp/hello.cpp" <<'EOF'
#include <iostream>
#include <vector>
#include <numeric>
int main() {
  std::vector<int> v{1, 2, 3, 4};
  std::cout << "hello-cpp " << std::accumulate(v.begin(), v.end(), 0) << "\n";
  return 0;
}
EOF
if g++ -std=c++20 -O2 -Wall -Wextra -o "$tmp/hello-gpp" "$tmp/hello.cpp" && [[ $("$tmp/hello-gpp") == "hello-cpp 10" ]]; then
  ok "C++: g++ compile + run"
else bad "C++: g++"; fi
if clang++ -std=c++20 -O2 -Wall -Wextra -o "$tmp/hello-clangpp" "$tmp/hello.cpp" && [[ $("$tmp/hello-clangpp") == "hello-cpp 10" ]]; then
  ok "C++: clang++ compile + run"
else bad "C++: clang++"; fi

# ---------- CMake + Ninja ----------
mkdir -p "$tmp/cmake/src"
cat > "$tmp/cmake/CMakeLists.txt" <<'EOF'
cmake_minimum_required(VERSION 3.20)
project(verify CXX)
set(CMAKE_CXX_STANDARD 20)
add_executable(verify src/main.cpp)
EOF
cp "$tmp/hello.cpp" "$tmp/cmake/src/main.cpp"
if cmake -S "$tmp/cmake" -B "$tmp/cmake/build" -G Ninja >/dev/null 2>&1 &&
   cmake --build "$tmp/cmake/build" >/dev/null 2>&1 &&
   [[ $("$tmp/cmake/build/verify") == "hello-cpp 10" ]]; then
  ok "CMake $(cmake --version | head -1 | awk '{print $3}') + Ninja $(ninja --version) configure/build/run"
else bad "CMake + Ninja"; fi

# ---------- Debuggers ----------
gdb --version >/dev/null 2>&1 && ok "gdb ($(gdb --version | head -1 | awk '{print $4}'))" || bad "gdb"
lldb --version >/dev/null 2>&1 && ok "lldb ($(lldb --version | head -1 | awk '{print $3}'))" || bad "lldb"

# ---------- Rust ----------
if (cd "$tmp" && CARGO_NET_OFFLINE=true cargo new --bin hello-rs >/dev/null 2>&1); then
  cat >> "$tmp/hello-rs/src/main.rs" <<'EOF'

#[cfg(test)]
mod tests {
    #[test]
    fn it_works() { assert_eq!(2 + 2, 4); }
}
EOF
  if (cd "$tmp/hello-rs" && CARGO_NET_OFFLINE=true cargo build >/dev/null 2>&1 &&
      CARGO_NET_OFFLINE=true cargo test >/dev/null 2>&1 &&
      [[ $(./target/debug/hello-rs) == "Hello, world!" ]]); then
    ok "Rust: cargo new/build/test/run ($(rustc --version | awk '{print $2}'))"
  else bad "Rust: cargo build/test"; fi
else bad "Rust: cargo new"; fi
rust-analyzer --version >/dev/null 2>&1 && ok "rust-analyzer ($(rust-analyzer --version | awk '{print $2}'))" || bad "rust-analyzer"
cargo-clippy --version >/dev/null 2>&1 && ok "clippy" || bad "clippy"
rustfmt --version >/dev/null 2>&1 && ok "rustfmt" || bad "rustfmt"

# ---------- VS Code ----------
code --version >/dev/null 2>&1 && ok "VS Code ($(code --version | head -1))" || bad "VS Code"
exts=$(code --list-extensions 2>/dev/null)
for e in ms-python.python ms-vscode.cpptools rust-lang.rust-analyzer vadimcn.vscode-lldb; do
  grep -qix "$e" <<<"$exts" && ok "VS Code extension $e" || bad "VS Code extension $e"
done

# ---------- Local AI integration (no downloads) ----------
if omarchy models status --json >/dev/null 2>&1; then
  ok "omarchy models status reachable ($(omarchy models status --json | python3 -c 'import json,sys; d=json.load(sys.stdin); print(f"installed={len(d.get(\"models\",{}))}, ram={d.get(\"ram_total_gib\")}GiB")' 2>/dev/null))"
else bad "omarchy models status"; fi
[[ -x $(command -v omarchy-local-ai) ]] && ok "omarchy local ai command present" || bad "omarchy local ai command"

echo "----------------------------------------"
echo "RESULT: $pass passed, $fail failed"
exit $(( fail > 0 ))
