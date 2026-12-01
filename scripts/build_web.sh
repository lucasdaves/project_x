#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'EOF'
Usage: scripts/build_web.sh --output <new-directory>

Build a local release Web preview with the Flutter version pinned in .fvmrc.
The output directory must not exist and its parent directory must exist.
The build runs in a temporary copy of project inputs, outside the checkout.
EOF
}

fail() {
  local status="$1"
  shift
  printf 'build_web: %s\n' "$*" >&2
  exit "$status"
}

if [[ "$#" -eq 1 && ( "$1" == -h || "$1" == --help || "$1" == help ) ]]; then
  usage
  exit 0
fi
if [[ "$#" -ne 2 || "$1" != --output || -z "$2" ]]; then
  usage >&2
  fail 2 'provide exactly one --output <new-directory>'
fi

script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
project_root="$(cd -- "$script_dir/.." && pwd -P)"
requested_output="$2"
if [[ "$requested_output" != /* ]]; then
  requested_output="$PWD/$requested_output"
fi
output_parent="$(dirname -- "$requested_output")"
output_name="$(basename -- "$requested_output")"
[[ -d "$output_parent" ]] || fail 2 "output parent does not exist: $output_parent"
[[ "$output_name" != . && "$output_name" != .. && -n "$output_name" ]] || fail 2 'output must name a new directory'
output_parent="$(cd -- "$output_parent" && pwd -P)"
output_path="$output_parent/$output_name"
[[ ! -e "$output_path" && ! -L "$output_path" ]] || fail 1 "output already exists: $output_path"
case "$output_path/" in
  "$project_root/"|"$project_root"/*) fail 1 'output must be outside the project checkout' ;;
esac

command -v fvm >/dev/null 2>&1 || fail 127 'FVM is required; install it and select the Flutter SDK from .fvmrc'
expected_version="$(sed -n 's/^[[:space:]]*"flutter"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' "$project_root/.fvmrc" | head -n 1)"
[[ -n "$expected_version" ]] || fail 1 'could not read the pinned Flutter version from .fvmrc'

temp_root="$(mktemp -d "${TMPDIR:-/tmp}/project-x-web.XXXXXX")"
stage_path=''
cleanup() {
  rm -rf -- "$temp_root"
  if [[ -n "$stage_path" ]]; then rm -rf -- "$stage_path"; fi
}
trap cleanup EXIT
source_copy="$temp_root/project"
mkdir -p "$source_copy"
for file in .fvmrc pubspec.yaml pubspec.lock; do
  [[ ! -L "$project_root/$file" ]] || fail 1 "refusing symlink project input: $file"
  [[ -f "$project_root/$file" ]] || fail 1 "required project input is missing: $file"
  cp -- "$project_root/$file" "$source_copy/$file"
done
for file in l10n.yaml analysis_options.yaml .metadata; do
  if [[ -e "$project_root/$file" || -L "$project_root/$file" ]]; then
    [[ ! -L "$project_root/$file" && -f "$project_root/$file" ]] || fail 1 "refusing non-regular project input: $file"
    cp -- "$project_root/$file" "$source_copy/$file"
  fi
done
for dir in lib web assets; do
  [[ ! -L "$project_root/$dir" && -d "$project_root/$dir" ]] || fail 1 "required project directory is missing or a symlink: $dir"
  symlink_input="$(find "$project_root/$dir" -type l -print -quit)"
  [[ -z "$symlink_input" ]] || fail 1 "refusing symlink inside project input: ${symlink_input#"$project_root/"}"
  cp -R -- "$project_root/$dir" "$source_copy/$dir"
done

cd "$source_copy"
if version_output="$(fvm flutter --version --machine)"; then
  :
else
  status="$?"
  fail "$status" 'FVM could not report the selected Flutter version'
fi
actual_version="$(printf '%s\n' "$version_output" | sed -n 's/^[[:space:]]*"frameworkVersion"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | head -n 1)"
[[ -n "$actual_version" ]] || fail 1 'FVM returned version data without frameworkVersion'
[[ "$actual_version" == "$expected_version" ]] || fail 1 "Flutter version mismatch: expected $expected_version from .fvmrc, got $actual_version"
printf 'Flutter %s via FVM (.fvmrc)\n' "$actual_version"
printf '\n== Flutter package resolution in isolated copy ==\n'
if fvm flutter pub get; then :; else status="$?"; fail "$status" 'Flutter pub get failed'; fi
printf '\n== Flutter Web release build in isolated copy ==\n'
if fvm flutter build web --release --no-pub; then :; else status="$?"; fail "$status" 'Flutter Web release build failed'; fi
[[ -d "$source_copy/build/web" ]] || fail 1 'Flutter build completed without producing build/web'

stage_path="$(mktemp -d "$output_parent/.${output_name}.stage.XXXXXX")"
cp -R -- "$source_copy/build/web/." "$stage_path/"
if ! mkdir -- "$output_path"; then
  fail 1 "output appeared during build; refusing to overwrite: $output_path"
fi
incomplete_marker="$output_path/.build-incomplete"
: >"$incomplete_marker"
if cp -R -- "$stage_path/." "$output_path/"; then
  rm -f -- "$incomplete_marker"
else
  status="$?"
  fail "$status" "could not copy staged files; partial output is marked at $incomplete_marker"
fi
rm -rf -- "$stage_path"
stage_path=''
printf '\nWeb build written to %s\n' "$output_path"
