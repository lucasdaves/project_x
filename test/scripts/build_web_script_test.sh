#!/usr/bin/env bash
set -euo pipefail

PROJECT_ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd -P)"
BUILD_SCRIPT="$PROJECT_ROOT/scripts/build_web.sh"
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

if [[ "${FAKE_COPY_CHECK:-0}" == 1 ]]; then
  [[ -f .fvmrc && -f pubspec.yaml && -f pubspec.lock && -d lib && -d web && -d assets ]]
  [[ ! -e .git && ! -e .dart_tool && ! -e build && ! -e .env && ! -e .env.local ]]
fi

if [[ "${2:-}" == pub && "${3:-}" == get ]]; then
  exit "${FAKE_PUB_GET_EXIT:-0}"
fi

if [[ "${2:-}" == build && "${3:-}" == web ]]; then
  status="${FAKE_BUILD_EXIT:-0}"
  if [[ "$status" -eq 0 ]]; then
    if [[ -n "${FAKE_RACE_OUTPUT:-}" ]]; then
      mkdir -p "$FAKE_RACE_OUTPUT"
      printf 'created during build\n' >"$FAKE_RACE_OUTPUT/owner.txt"
    fi
    mkdir -p build/web
    printf '%s\n' "${FAKE_BUILD_CONTENT:-fake web build}" >build/web/index.html
  fi
  exit "$status"
fi

exit 99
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

run_build() {
  local output="$1" log="$2"; shift 2
  (cd "$TEMP_DIR/working directory" && \
    PATH="$TEMP_DIR/bin:$PATH" \
    FAKE_FVM_LOG="$log" \
    FAKE_FVM_PWD_LOG="$TEMP_DIR/pwd.log" \
    FAKE_COPY_CHECK=1 \
    "$BUILD_SCRIPT" --output "$output" "$@") >"$TEMP_DIR/stdout" 2>"$TEMP_DIR/stderr"
}

if PATH="$TEMP_DIR/bin:$PATH" "$BUILD_SCRIPT" --help >"$TEMP_DIR/stdout" 2>"$TEMP_DIR/stderr"; then
  :
else
  fail 'help should succeed'
fi
grep -q 'Usage:' "$TEMP_DIR/stdout" || fail 'help should print usage'

assert_status 2 env PATH="$TEMP_DIR/bin:$PATH" "$BUILD_SCRIPT"
assert_status 2 env PATH="$TEMP_DIR/bin:$PATH" "$BUILD_SCRIPT" --unknown
assert_status 2 env PATH="$TEMP_DIR/bin:$PATH" "$BUILD_SCRIPT" --output
assert_status 2 env PATH="$TEMP_DIR/bin:$PATH" "$BUILD_SCRIPT" --output one --output two

collision="$TEMP_DIR/working directory/existing output"
mkdir "$collision"
printf 'keep this file\n' >"$collision/index.html"
assert_status 1 env \
  PATH="$TEMP_DIR/bin:$PATH" \
  FAKE_FVM_LOG="$TEMP_DIR/collision.log" \
  "$BUILD_SCRIPT" --output "$collision"
[[ "$(cat "$collision/index.html")" == 'keep this file' ]] || fail 'collision must preserve existing output'
[[ ! -e "$TEMP_DIR/collision.log" ]] || fail 'collision should be rejected before invoking FVM'

symlink_output="$TEMP_DIR/working directory/output symlink"
ln -s "$collision" "$symlink_output"
assert_status 1 env PATH="$TEMP_DIR/bin:$PATH" "$BUILD_SCRIPT" --output "$symlink_output"
[[ -L "$symlink_output" && "$(cat "$collision/index.html")" == 'keep this file' ]] || fail 'symlink output must be rejected and preserved'

inside_checkout="$PROJECT_ROOT/.web-script-test-output"
assert_status 1 env PATH="$TEMP_DIR/bin:$PATH" "$BUILD_SCRIPT" --output "$inside_checkout"
[[ ! -e "$inside_checkout" ]] || fail 'build destination inside checkout must not be created'

missing_parent="$TEMP_DIR/missing parent/output"
assert_status 2 env PATH="$TEMP_DIR/bin:$PATH" "$BUILD_SCRIPT" --output "$missing_parent"
[[ ! -e "$TEMP_DIR/missing parent" ]] || fail 'missing output parent must not be created'

pub_failure="$TEMP_DIR/pub failure/output"
mkdir -p "$(dirname "$pub_failure")"
assert_status 29 env \
  PATH="$TEMP_DIR/bin:$PATH" \
  FAKE_FVM_LOG="$TEMP_DIR/pub-failure.log" \
  FAKE_FVM_PWD_LOG="$TEMP_DIR/pwd.log" \
  FAKE_COPY_CHECK=1 FAKE_PUB_GET_EXIT=29 \
  "$BUILD_SCRIPT" --output "$pub_failure"
[[ "$(wc -l <"$TEMP_DIR/pub-failure.log")" -eq 2 ]] || fail 'pub get failure must stop before build'
[[ ! -e "$pub_failure" ]] || fail 'pub get failure must not create output'

build_failure="$TEMP_DIR/build failure/output"
mkdir -p "$(dirname "$build_failure")"
assert_status 31 env \
  PATH="$TEMP_DIR/bin:$PATH" \
  FAKE_FVM_LOG="$TEMP_DIR/build-failure.log" \
  FAKE_FVM_PWD_LOG="$TEMP_DIR/pwd.log" \
  FAKE_COPY_CHECK=1 FAKE_BUILD_EXIT=31 \
  "$BUILD_SCRIPT" --output "$build_failure"
[[ "$(wc -l <"$TEMP_DIR/build-failure.log")" -eq 3 ]] || fail 'build failure should follow pub get and stop'
[[ ! -e "$build_failure" ]] || fail 'build failure must not create output'

race_output="$TEMP_DIR/racing output"
assert_status 1 env \
  PATH="$TEMP_DIR/bin:$PATH" \
  FAKE_FVM_LOG="$TEMP_DIR/race.log" \
  FAKE_FVM_PWD_LOG="$TEMP_DIR/pwd.log" \
  FAKE_COPY_CHECK=1 FAKE_RACE_OUTPUT="$race_output" \
  "$BUILD_SCRIPT" --output "$race_output"
[[ "$(cat "$race_output/owner.txt")" == 'created during build' ]] || fail 'concurrent destination creator must be preserved'
[[ ! -e "$race_output/.build-incomplete" ]] || fail 'reservation failure must not touch the concurrent destination'

version_failure="$TEMP_DIR/version failure/output"
mkdir -p "$(dirname "$version_failure")"
assert_status 1 env \
  PATH="$TEMP_DIR/bin:$PATH" \
  FAKE_FVM_LOG="$TEMP_DIR/version-mismatch.log" \
  FAKE_FLUTTER_VERSION=3.47.5 \
  "$BUILD_SCRIPT" --output "$version_failure"
[[ "$(wc -l <"$TEMP_DIR/version-mismatch.log")" -eq 1 ]] || fail 'version mismatch must stop before pub get'

output="$TEMP_DIR/working directory/web preview"
success_log="$TEMP_DIR/success.log"
run_build "$output" "$success_log" || fail 'fake Web build should succeed'
[[ "$(cat "$output/index.html")" == 'fake web build' ]] || fail 'built files should be copied to the explicit destination'
[[ "$(wc -l <"$success_log")" -eq 3 ]] || fail 'successful build should run version, pub get, and build'
[[ "$(sed -n '2p' "$success_log")" == 'flutter pub get' ]] || fail 'pub get should run in the isolated copy first'
[[ "$(sed -n '3p' "$success_log")" == 'flutter build web --release --no-pub' ]] || fail 'release Web build should use explicit release/no-pub flags'
grep -Fxq "$output" "$TEMP_DIR/pwd.log" && fail 'Flutter commands must not run in the checkout or output directory'
while IFS= read -r command_dir; do
  case "$command_dir" in
    "$PROJECT_ROOT"|"$PROJECT_ROOT"/*|"$output"|"$output"/*) fail 'Flutter command ran outside the isolated copy' ;;
    */project-x-web.*/project) ;;
    *) fail "unexpected Flutter working directory: $command_dir" ;;
  esac
done <"$TEMP_DIR/pwd.log"

assert_status 1 env \
  PATH="$TEMP_DIR/bin:$PATH" \
  FAKE_FVM_LOG="$TEMP_DIR/reuse-output.log" \
  "$BUILD_SCRIPT" --output "$output"
[[ "$(cat "$output/index.html")" == 'fake web build' ]] || fail 'rejected reuse must preserve the prior output'

assert_status 127 env PATH="$TEMP_DIR/empty-bin:/usr/bin:/bin" "$BUILD_SCRIPT" --output "$TEMP_DIR/no-fvm"
grep -q 'FVM is required' "$TEMP_DIR/stderr" || fail 'missing FVM should be explained'

printf 'PASS: Web build arguments, isolation, collisions, and command failures\n'
