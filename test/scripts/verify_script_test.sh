#!/usr/bin/env bash
set -euo pipefail

PROJECT_ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd -P)"
VERIFY_SCRIPT="$PROJECT_ROOT/scripts/verify.sh"
TEMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TEMP_DIR"' EXIT

mkdir -p "$TEMP_DIR/bin" "$TEMP_DIR/working directory" "$TEMP_DIR/empty-bin"
cat >"$TEMP_DIR/bin/fvm" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail

printf '%s\n' "$*" >>"$FAKE_FVM_LOG"
printf '%s\n' "$PWD" >>"$FAKE_FVM_PWD_LOG"

if [[ "$*" == 'flutter --version --machine' ]]; then
  status="${FAKE_VERSION_EXIT:-0}"
  if [[ "$status" -eq 0 ]]; then
    printf '{\n  "frameworkVersion": "%s"\n}\n' "${FAKE_FLUTTER_VERSION:-3.47.4}"
  fi
  exit "$status"
fi

case "${2:-}" in
  analyze) exit "${FAKE_ANALYZE_EXIT:-0}" ;;
  test) exit "${FAKE_TEST_EXIT:-0}" ;;
  *) exit 99 ;;
esac
EOF
chmod +x "$TEMP_DIR/bin/fvm"

fail() {
  printf 'FAIL: %s\n' "$*" >&2
  exit 1
}

assert_status() {
  local expected="$1" actual
  shift
  set +e
  "$@" >/dev/null 2>"$TEMP_DIR/stderr"
  actual="$?"
  set -e
  [[ "$actual" == "$expected" ]] || fail "expected status $expected, got $actual"
}

run_verify() {
  local log="$1"; shift
  if (cd "$TEMP_DIR/working directory" && \
    PATH="$TEMP_DIR/bin:$PATH" \
    FAKE_FVM_LOG="$log" \
    FAKE_FVM_PWD_LOG="$TEMP_DIR/pwd.log" \
    "$VERIFY_SCRIPT" "$@") >"$TEMP_DIR/stdout" 2>"$TEMP_DIR/stderr"
  then
    return 0
  else
    local status="$?"
    cat "$TEMP_DIR/stdout" "$TEMP_DIR/stderr" >&2
    return "$status"
  fi
}

run_verify "$TEMP_DIR/help.log" --help || fail 'help should succeed'
[[ ! -e "$TEMP_DIR/help.log" ]] || fail 'help must not invoke FVM'

assert_status 2 env \
  PATH="$TEMP_DIR/bin:$PATH" \
  FAKE_FVM_LOG="$TEMP_DIR/invalid.log" \
  FAKE_FVM_PWD_LOG="$TEMP_DIR/pwd.log" \
  "$VERIFY_SCRIPT" invalid
[[ ! -e "$TEMP_DIR/invalid.log" ]] || fail 'invalid arguments must not invoke FVM'
grep -q 'Usage:' "$TEMP_DIR/stderr" || fail 'invalid arguments should print usage'
assert_status 2 env \
  PATH="$TEMP_DIR/bin:$PATH" \
  FAKE_FVM_LOG="$TEMP_DIR/extra-arguments.log" \
  FAKE_FVM_PWD_LOG="$TEMP_DIR/pwd.log" \
  "$VERIFY_SCRIPT" analyze test

run_verify "$TEMP_DIR/all.log" all || fail 'all checks should succeed'
printf '%s\n' \
  'flutter --version --machine' \
  'flutter analyze --no-pub' \
  'flutter test --no-pub' >"$TEMP_DIR/expected-all.log"
cmp -s "$TEMP_DIR/expected-all.log" "$TEMP_DIR/all.log" || fail 'all should run version, analyze, then test'
grep -Fxq "$PROJECT_ROOT" "$TEMP_DIR/pwd.log" || fail 'FVM should run from the project root'
run_verify "$TEMP_DIR/default.log" || fail 'no argument should run all checks'
cmp -s "$TEMP_DIR/expected-all.log" "$TEMP_DIR/default.log" || fail 'no argument should select all checks'

run_verify "$TEMP_DIR/analyze.log" analyze || fail 'analyze selection should succeed'
printf '%s\n' 'flutter --version --machine' 'flutter analyze --no-pub' >"$TEMP_DIR/expected-analyze.log"
cmp -s "$TEMP_DIR/expected-analyze.log" "$TEMP_DIR/analyze.log" || fail 'analyze should run only the analyzer'

run_verify "$TEMP_DIR/test.log" test || fail 'test selection should succeed'
printf '%s\n' 'flutter --version --machine' 'flutter test --no-pub' >"$TEMP_DIR/expected-test.log"
cmp -s "$TEMP_DIR/expected-test.log" "$TEMP_DIR/test.log" || fail 'test should run only the test suite'

assert_status 1 env \
  PATH="$TEMP_DIR/bin:$PATH" \
  FAKE_FVM_LOG="$TEMP_DIR/version-mismatch.log" \
  FAKE_FVM_PWD_LOG="$TEMP_DIR/pwd.log" \
  FAKE_FLUTTER_VERSION=3.47.5 \
  "$VERIFY_SCRIPT" all
[[ "$(wc -l <"$TEMP_DIR/version-mismatch.log")" -eq 1 ]] || fail 'version mismatch must stop before checks'
grep -q 'expected 3.47.4' "$TEMP_DIR/stderr" || fail 'version mismatch should explain the expected SDK'

assert_status 7 env \
  PATH="$TEMP_DIR/bin:$PATH" \
  FAKE_FVM_LOG="$TEMP_DIR/version-failure.log" \
  FAKE_FVM_PWD_LOG="$TEMP_DIR/pwd.log" \
  FAKE_VERSION_EXIT=7 \
  "$VERIFY_SCRIPT" test
[[ "$(wc -l <"$TEMP_DIR/version-failure.log")" -eq 1 ]] || fail 'version command failure must stop checks'

assert_status 13 env \
  PATH="$TEMP_DIR/bin:$PATH" \
  FAKE_FVM_LOG="$TEMP_DIR/analyze-failure.log" \
  FAKE_FVM_PWD_LOG="$TEMP_DIR/pwd.log" \
  FAKE_ANALYZE_EXIT=13 \
  "$VERIFY_SCRIPT" all
[[ "$(wc -l <"$TEMP_DIR/analyze-failure.log")" -eq 2 ]] || fail 'analyze failure must stop before tests'

assert_status 17 env \
  PATH="$TEMP_DIR/bin:$PATH" \
  FAKE_FVM_LOG="$TEMP_DIR/test-failure.log" \
  FAKE_FVM_PWD_LOG="$TEMP_DIR/pwd.log" \
  FAKE_TEST_EXIT=17 \
  "$VERIFY_SCRIPT" test
[[ "$(wc -l <"$TEMP_DIR/test-failure.log")" -eq 2 ]] || fail 'test failure should propagate after version check'

assert_status 127 env PATH="$TEMP_DIR/empty-bin:/usr/bin:/bin" "$VERIFY_SCRIPT" test
grep -q 'FVM is required' "$TEMP_DIR/stderr" || fail 'missing FVM should be explained'

printf 'PASS: local verification script arguments, version, paths, and failures\n'
