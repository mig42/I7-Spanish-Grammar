#!/usr/bin/env bash
#
# run-baseline.sh - M0 baseline runner for the Spanish language of syntax.
#
# Usage:
#   tools/run-baseline.sh [--workspace DIR] [--build-dir DIR] [--keep]
#
# The repository root is derived from this script's location. --workspace is
# the Inform workspace containing inform/ and I7-Spanish-Grammar/; it defaults
# to the parent of this repository.
#
# The runner:
#   * verifies grammar/english-10.2.preform against the SHA-256 in BASELINE.md;
#   * runs the compiler inflections regression suite (seven cases);
#   * builds the frozen English control and every Spanish corpus case;
#   * reports passed, expected-failed, and unexpected results.
#
# Fixture builds are made from disposable copies under the build directory, so
# the versioned fixtures are never built in place. The default build directory
# is a temporary directory removed after a successful run; it is kept on
# failure. Use --keep or --build-dir DIR to inspect logs and build products.
#
# Success detection does not trust the process exit code. A translation
# succeeds only when the console reports "Translation succeeded:" and a
# non-empty Build/output.ulx exists. Inbuild has printed "Build failed" while
# exiting 0.
#
# An expected failure must be a normal source-level translation failure: exit
# code 0, "Translation failed:" in the console, a source-linked problem in
# Problems.html, no non-empty story file, and no infrastructure signature.
# Missing resources, Preform language-definition errors, crashes, and Inform
# internal errors fail the run. The known non-fatal missing Spanish Index.txt
# localisation warning is counted and ignored; any other localisation load
# failure fails the run.
#
# Requires a bootstrapped Inform workspace, Bash, Make, and python3 (the M0
# corpus manifest is JSON).

set -uo pipefail

REPO_ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)
WORKSPACE=$(cd "$REPO_ROOT/.." && pwd -P)
BUILD_DIR=""
KEEP=0
TMP_CREATED=0

usage() {
  cat <<'EOF'
Usage: tools/run-baseline.sh [--workspace DIR] [--build-dir DIR] [--keep]

Run the M0 baseline: compiler regression tests, the English control fixture,
and every Spanish expected-outcome case.

Options:
  --workspace DIR   Inform workspace containing inform/ (default: parent of
                    this repository)
  --build-dir DIR   use an empty directory for disposable copies and logs
                    (default: a temporary directory)
  --keep            keep the default temporary build directory after success
  -h, --help        show this help
EOF
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    --workspace)
      [ "$#" -ge 2 ] || { echo "run-baseline: --workspace needs a directory" >&2; exit 2; }
      WORKSPACE=$2
      shift 2
      ;;
    --workspace=*)
      WORKSPACE=${1#*=}
      shift
      ;;
    --build-dir)
      [ "$#" -ge 2 ] || { echo "run-baseline: --build-dir needs a directory" >&2; exit 2; }
      BUILD_DIR=$2
      shift 2
      ;;
    --build-dir=*)
      BUILD_DIR=${1#*=}
      shift
      ;;
    --keep)
      KEEP=1
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "run-baseline: unknown argument: $1" >&2
      usage >&2
      exit 2
      ;;
  esac
done

preflight() {
  echo "run-baseline: $*" >&2
  exit 2
}

[ -d "$WORKSPACE" ] || preflight "workspace not found: $WORKSPACE"
WORKSPACE=$(cd "$WORKSPACE" && pwd -P)

INFORM_DIR="$WORKSPACE/inform"
INBUILD="$INFORM_DIR/inbuild/Tangled/inbuild"
INTERNAL="$INFORM_DIR/inform7/Internal"
INFLECTIONS_MK="$INFORM_DIR/services/inflections-test/inflections-test.mk"
CONTROL_PROJECT="$REPO_ROOT/tests/controls/english-basic/english-basic.inform"
CORPUS_DIR="$REPO_ROOT/tests/corpus/spanish-m0"
MANIFEST="$CORPUS_DIR/manifest.json"
BASELINE="$REPO_ROOT/BASELINE.md"
REFERENCE="$REPO_ROOT/grammar/english-10.2.preform"
BUNDLE="$REPO_ROOT/I7-materials/Languages"

command -v python3 >/dev/null 2>&1 || preflight "python3 is required"
[ -x "$INBUILD" ] || preflight "inbuild not built: $INBUILD"
[ -d "$INTERNAL" ] || preflight "internal Inform directory missing: $INTERNAL"
[ -f "$INFLECTIONS_MK" ] || preflight "inflections-test makefile missing: $INFLECTIONS_MK"
[ -f "$MANIFEST" ] || preflight "corpus manifest missing: $MANIFEST"
[ -f "$BASELINE" ] || preflight "baseline manifest missing: $BASELINE"
[ -f "$REFERENCE" ] || preflight "English grammar reference missing: $REFERENCE"
[ -f "$BUNDLE/Spanish/Syntax.preform" ] || preflight "Spanish Syntax.preform missing from the language bundle"
[ -f "$BUNDLE/Spanish/language_metadata.json" ] || preflight "Spanish language_metadata.json missing from the language bundle"

EXPECTED_HASH=$(python3 - "$BASELINE" <<'PY'
import re
import sys

for line in open(sys.argv[1], encoding="utf-8"):
    if "English grammar reference" in line:
        match = re.search(r"\b[0-9a-f]{64}\b", line)
        if match:
            print(match.group(0))
            break
PY
)
[ -n "$EXPECTED_HASH" ] || preflight "could not read the English grammar SHA-256 from $BASELINE"
ACTUAL_HASH=$(sha256sum "$REFERENCE" | awk '{print $1}')

if [ "$EXPECTED_HASH" != "$ACTUAL_HASH" ]; then
  echo "FAIL  English grammar reference hash mismatch" >&2
  echo "      BASELINE.md: $EXPECTED_HASH" >&2
  echo "      actual:      $ACTUAL_HASH" >&2
  exit 1
fi

echo "PASS  English grammar reference hash ($ACTUAL_HASH)"
echo

if [ -n "$BUILD_DIR" ]; then
  if [ -e "$BUILD_DIR" ]; then
    [ -d "$BUILD_DIR" ] || preflight "--build-dir is not a directory: $BUILD_DIR"
    [ -z "$(ls -A "$BUILD_DIR" 2>/dev/null)" ] || preflight "--build-dir must be empty: $BUILD_DIR"
  fi
  mkdir -p -- "$BUILD_DIR" || preflight "could not create build directory: $BUILD_DIR"
else
  BUILD_DIR=$(mktemp -d "${TMPDIR:-/tmp}/inform-spanish-baseline.XXXXXX") || preflight "could not create a temporary build directory"
  TMP_CREATED=1
fi
BUILD_DIR=$(cd "$BUILD_DIR" && pwd -P)

cleanup() {
  status=$?
  if [ "$TMP_CREATED" -eq 1 ]; then
    if [ "$KEEP" -eq 1 ] || [ "$status" -ne 0 ]; then
      echo "Build directory kept: $BUILD_DIR"
    else
      rm -rf -- "$BUILD_DIR"
    fi
  else
    echo "Build directory: $BUILD_DIR"
  fi
}
trap cleanup EXIT

echo "Workspace: $WORKSPACE"
echo "Repository: $REPO_ROOT"
echo "Build directory: $BUILD_DIR"
echo

MANIFEST_TSV="$BUILD_DIR/manifest.tsv"
if ! python3 - "$MANIFEST" > "$MANIFEST_TSV" <<'PY'
import json
import os
import re
import sys

path = sys.argv[1]
try:
    data = json.load(open(path, encoding="utf-8"))
except Exception as exc:
    print(f"cannot read {path}: {exc}", file=sys.stderr)
    sys.exit(1)

cases = data.get("cases")
if not isinstance(cases, list) or not cases:
    print("manifest has no cases list, or the list is empty", file=sys.stderr)
    sys.exit(1)

corpus_dir = os.path.dirname(os.path.abspath(path))
seen = set()
rows = []
listed_projects = set()
for case in cases:
    if not isinstance(case, dict):
        print("a case entry is not an object", file=sys.stderr)
        sys.exit(1)
    for key in ("id", "project", "expected_outcome", "target_milestone", "note"):
        value = case.get(key)
        if not isinstance(value, str) or not value:
            print(f"a case is missing required field {key}", file=sys.stderr)
            sys.exit(1)
    expected = case["expected_outcome"]
    if expected not in ("pass", "fail"):
        print(f"case {case['id']}: expected_outcome must be pass or fail", file=sys.stderr)
        sys.exit(1)
    case_id = case["id"]
    if not re.fullmatch(r"[A-Za-z0-9._-]+", case_id) or case_id in (".", ".."):
        print(f"case {case_id}: id must be a safe single path component", file=sys.stderr)
        sys.exit(1)
    if case_id == "english-control":
        print(f"case {case_id}: id is reserved for the English control", file=sys.stderr)
        sys.exit(1)
    category = case.get("failure_category", "")
    if expected == "fail" and (not isinstance(category, str) or not category):
        print(f"case {case['id']}: failing case needs failure_category", file=sys.stderr)
        sys.exit(1)
    if category is None:
        category = ""
    raw_project = case["project"]
    if raw_project.startswith("/") or ".." in raw_project.split("/"):
        print(f"case {case['id']}: project path must be relative and stay in the corpus", file=sys.stderr)
        sys.exit(1)
    project = os.path.normpath(raw_project)
    if project.startswith("/") or ".." in project.split("/") or not project.endswith(".inform"):
        print(f"case {case['id']}: project path must name a .inform project in the corpus", file=sys.stderr)
        sys.exit(1)
    if not os.path.isdir(os.path.join(corpus_dir, project)):
        print(f"case {case_id}: project directory not found: {project}", file=sys.stderr)
        sys.exit(1)
    if case_id in seen:
        print(f"duplicate case id: {case_id}", file=sys.stderr)
        sys.exit(1)
    seen.add(case_id)
    listed_projects.add(project)
    fields = [case_id, project, expected, category or "-", case["target_milestone"]]
    if any("\t" in field or "\n" in field for field in fields):
        print(f"case {case_id}: field contains a tab or newline", file=sys.stderr)
        sys.exit(1)
    rows.append(fields)

supported = data.get("supported")
if not isinstance(supported, list) or any(not isinstance(item, str) or not item for item in supported):
    print("manifest supported must be a list of case ids", file=sys.stderr)
    sys.exit(1)
if len(set(supported)) != len(supported):
    print("manifest supported contains duplicate ids", file=sys.stderr)
    sys.exit(1)
pass_ids = {case["id"] for case in cases if case["expected_outcome"] == "pass"}
if set(supported) != pass_ids:
    print("manifest supported must equal the ids of cases expected to pass", file=sys.stderr)
    sys.exit(1)

unlisted = sorted(
    name for name in os.listdir(corpus_dir)
    if name.endswith(".inform")
    and os.path.isdir(os.path.join(corpus_dir, name))
    and name not in listed_projects
)
if unlisted:
    print("corpus has unlisted projects: " + ", ".join(unlisted), file=sys.stderr)
    sys.exit(1)

for fields in rows:
    print("\t".join(fields))
PY
then
  preflight "corpus manifest is invalid: $MANIFEST"
fi

INFRA_PATTERN="An error occurred with the Preform syntax|not provided for this language|seem not to be provided|one of the checks Inform carries out internally|Segmentation fault|core dumped|Trace/breakpoint trap|Aborted|Fatal error|can't find the extension|can't find the kit|can't find the language"

PASSED=0
EXPECTED_FAILED=0
UNEXPECTED=0
KNOWN_WARNINGS=0

run_case() {
  local label=$1
  local project_dir=$2
  local expected=$3
  local category=$4
  local milestone=$5

  local project_base case_name materials_dir work copied log story problems debug
  project_base=$(basename "$project_dir")
  case_name=${project_base%.inform}
  materials_dir="$(dirname "$project_dir")/$case_name.materials"
  work="$BUILD_DIR/cases/$label"
  log="$BUILD_DIR/logs/$label.log"

  if ! mkdir -p -- "$work" "$BUILD_DIR/logs"; then
    UNEXPECTED=$((UNEXPECTED + 1))
    printf 'UNEXPECTED    %-36s could not create build directory\n' "$label"
    return
  fi

  if [ ! -f "$project_dir/Source/story.ni" ] || [ ! -f "$project_dir/uuid.txt" ]; then
    UNEXPECTED=$((UNEXPECTED + 1))
    printf 'UNEXPECTED    %-36s missing source story or project UID\n' "$label"
    return
  fi

  if [ ! -L "$materials_dir/Languages" ]; then
    UNEXPECTED=$((UNEXPECTED + 1))
    printf 'UNEXPECTED    %-36s missing materials Languages link\n' "$label"
    return
  fi

  local bundle_target link_target
  bundle_target=$(cd "$BUNDLE" 2>/dev/null && pwd -P) || bundle_target=""
  link_target=$(cd "$materials_dir/Languages" 2>/dev/null && pwd -P) || link_target=""
  if [ -z "$bundle_target" ] || [ "$link_target" != "$bundle_target" ]; then
    UNEXPECTED=$((UNEXPECTED + 1))
    printf 'UNEXPECTED    %-36s materials Languages link does not resolve to the Spanish bundle\n' "$label"
    return
  fi

  if ! cp -R -- "$project_dir" "$work/"; then
    UNEXPECTED=$((UNEXPECTED + 1))
    printf 'UNEXPECTED    %-36s could not copy the project into the disposable build directory\n' "$label"
    return
  fi
  copied="$work/$project_base"
  rm -rf -- "$copied/Build" "$copied/Index" "$copied/manifest.plist" "$copied/Metadata.iFiction" "$copied/notes.rtf" "$copied/Release.blurb"
  if ! mkdir -p -- "$work/$case_name.materials" || ! ln -s "$bundle_target" "$work/$case_name.materials/Languages"; then
    UNEXPECTED=$((UNEXPECTED + 1))
    printf 'UNEXPECTED    %-36s could not prepare the disposable materials link\n' "$label"
    return
  fi

  ( cd "$work" && "$INBUILD" -project "$project_base" -internal "$INTERNAL" -build ) > "$log" 2>&1
  local exit_code=$?

  story="$copied/Build/output.ulx"
  problems="$copied/Build/Problems.html"
  debug="$copied/Build/Debug log.txt"

  local succeeded=0 failed=0 infra=0 source_problem=0 reason other_console_loc
  if grep -Fq 'Translation succeeded:' "$log" && [ -s "$story" ]; then
    succeeded=1
  fi
  if grep -Fq 'Translation failed:' "$log"; then
    failed=1
  fi
  if [ "$exit_code" -ne 0 ]; then
    infra=1
  fi
  if grep -Eq "$INFRA_PATTERN" "$log"; then
    infra=1
  fi
  other_console_loc=$(grep -F 'Failed to load' "$log" | grep -Fv 'Languages/Spanish/Index.txt' || true)
  if [ -n "$other_console_loc" ]; then
    infra=1
  fi

  if [ ! -f "$problems" ]; then
    infra=1
  else
    if grep -Fq 'Report on Translation: Failed' "$problems"; then
      infra=1
    fi
    if grep -Fq '<b>Problem.</b>' "$problems" && grep -Fq 'source:story.ni' "$problems"; then
      source_problem=1
    fi
  fi

  if [ ! -f "$debug" ]; then
    infra=1
  else
    local other_loc known_loc
    other_loc=$(grep -F 'Failed to load localisation file' "$debug" | grep -Fv 'Languages/Spanish/Index.txt' || true)
    if [ -n "$other_loc" ]; then
      infra=1
    fi
    known_loc=$(grep -F 'Failed to load localisation file' "$debug" | grep -Fc 'Languages/Spanish/Index.txt' || true)
    KNOWN_WARNINGS=$((KNOWN_WARNINGS + known_loc))
    if grep -Fq 'An error occurred with the Preform syntax' "$debug"; then
      infra=1
    fi
    if grep -Fq 'one of the checks Inform carries out internally' "$debug"; then
      infra=1
    fi
  fi

  if [ "$expected" = "pass" ]; then
    if [ "$succeeded" -eq 1 ] && [ "$infra" -eq 0 ]; then
      PASSED=$((PASSED + 1))
      printf 'PASS          %-36s expected pass\n' "$label"
    else
      UNEXPECTED=$((UNEXPECTED + 1))
      reason="no successful translation"
      if [ "$infra" -eq 1 ]; then
        reason="infrastructure failure"
      elif [ "$failed" -eq 1 ]; then
        reason="translation failed"
      fi
      printf 'UNEXPECTED    %-36s expected pass but %s (log: %s)\n' "$label" "$reason" "$log"
    fi
    return
  fi

  if [ "$succeeded" -eq 1 ]; then
    UNEXPECTED=$((UNEXPECTED + 1))
    printf 'UNEXPECTED    %-36s expected fail but translation succeeded (expectation outdated)\n' "$label"
  elif [ "$infra" -eq 1 ]; then
    UNEXPECTED=$((UNEXPECTED + 1))
    printf 'UNEXPECTED    %-36s expected fail but infrastructure failure detected (exit=%s; log: %s)\n' "$label" "$exit_code" "$log"
  elif [ "$failed" -eq 1 ] && [ "$source_problem" -eq 1 ] && [ ! -s "$story" ]; then
    EXPECTED_FAILED=$((EXPECTED_FAILED + 1))
    printf 'EXPECTED-FAIL %-36s target=%-3s category=%s\n' "$label" "$milestone" "$category"
  else
    UNEXPECTED=$((UNEXPECTED + 1))
    printf 'UNEXPECTED    %-36s expected fail but the failure was not a clean source-level translation failure (exit=%s; log: %s)\n' "$label" "$exit_code" "$log"
  fi
}

echo "== Compiler regression tests"
COMPILER_LOG="$BUILD_DIR/compiler-tests.log"
if make -C "$INFORM_DIR" -f services/inflections-test/inflections-test.mk test > "$COMPILER_LOG" 2>&1 &&
   grep -Fq 'All 7 tests succeeded' "$COMPILER_LOG"; then
  COMPILER_STATUS="PASS"
  printf 'PASS          %-36s 7 cases\n' "compiler/inflections-test"
else
  COMPILER_STATUS="FAIL"
  printf 'FAIL          %-36s see %s\n' "compiler/inflections-test" "$COMPILER_LOG"
fi
echo

echo "== English control"
run_case "english-control" "$CONTROL_PROJECT" "pass" "-" "-"
echo

echo "== Spanish corpus"
CASE_COUNT=$(wc -l < "$MANIFEST_TSV" | tr -d '[:space:]')
while IFS=$'\t' read -r id project expected category milestone; do
  run_case "$id" "$CORPUS_DIR/$project" "$expected" "$category" "$milestone"
done < "$MANIFEST_TSV"
echo

echo "== Summary"
printf '  corpus cases:     %s\n' "$CASE_COUNT"
printf '  compiler tests:   %s\n' "$COMPILER_STATUS"
printf '  passed:           %s\n' "$PASSED"
printf '  expected-failed:  %s\n' "$EXPECTED_FAILED"
printf '  unexpected:       %s\n' "$UNEXPECTED"
printf '  known Spanish Index.txt warnings: %s\n' "$KNOWN_WARNINGS"

if [ "$COMPILER_STATUS" = "PASS" ] && [ "$UNEXPECTED" -eq 0 ]; then
  echo "  result:           PASS"
  exit 0
fi
echo "  result:           FAIL"
exit 1
