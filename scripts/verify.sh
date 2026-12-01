#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'EOF'
Usage: scripts/verify.sh [all|analyze|test]

Run local ProjectX checks with the Flutter version pinned in .fvmrc.
With no argument, run analyze followed by the full test suite.
EOF
}

fail() {
  local status="$1"
  shift
  printf 'verify: %s\n' "$*" >&2
  exit "$status"
}

selection="${1:-all}"
if [[ "$#" -gt 1 ]]; then
  usage >&2
  fail 2 'accepts at most one argument'
fi

case "$selection" in
  -h|--help|help)
    usage
    exit 0
    ;;
  all|analyze|test) ;;
  *)
    usage >&2
    fail 2 "unknown check '$selection'"
    ;;
esac

script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
project_root="$(cd -- "$script_dir/.." && pwd -P)"
cd "$project_root"

if ! command -v fvm >/dev/null 2>&1; then
  fail 127 'FVM is required; install it and select the Flutter SDK from .fvmrc'
fi

expected_version="$(sed -n 's/^[[:space:]]*"flutter"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' .fvmrc | head -n 1)"
if [[ -z "$expected_version" ]]; then
  fail 1 'could not read the pinned Flutter version from .fvmrc'
fi

if version_output="$(fvm flutter --version --machine)"; then
  :
else
  status="$?"
  fail "$status" 'FVM could not report the selected Flutter version'
fi
actual_version="$(printf '%s\n' "$version_output" | sed -n 's/^[[:space:]]*"frameworkVersion"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | head -n 1)"
if [[ -z "$actual_version" ]]; then
  fail 1 'FVM returned version data without frameworkVersion'
fi
if [[ "$actual_version" != "$expected_version" ]]; then
  fail 1 "Flutter version mismatch: expected $expected_version from .fvmrc, got $actual_version"
fi
printf 'Flutter %s via FVM (.fvmrc)\n' "$actual_version"

run_check() {
  local name="$1" status
  shift
  printf '\n== %s ==\n' "$name"
  if fvm flutter "$@"; then
    return 0
  else
    status="$?"
    printf 'verify: %s failed with exit status %s\n' "$name" "$status" >&2
    return "$status"
  fi
}

case "$selection" in
  all)
    run_check 'Flutter analyze' analyze --no-pub
    run_check 'Flutter tests' test --no-pub
    ;;
  analyze)
    run_check 'Flutter analyze' analyze --no-pub
    ;;
  test)
    run_check 'Flutter tests' test --no-pub
    ;;
esac
