#!/usr/bin/env bash
# Checks every example: crates under pass/ must build (all proof obligations discharged); crates under
# fail/ must be rejected, and for the reason named in their EXPECT_GOAL file. Proofs are never skipped.
# Usage: scripts/check.sh      (needs `bazel` and a Rattle toolchain configured, e.g. via setup-rattle)
set -uo pipefail
cd "$(dirname "$0")/.." || exit 1
failures=0
ok()  { printf 'PASS %s\n' "$*"; }
bad() { printf 'FAIL %s\n' "$*"; failures=$((failures + 1)); }

echo "== pass/: must build"
for dir in pass/*/; do
  name=$(basename "$dir")
  if bazel build "//pass/$name:all" >/tmp/rattle-ex.log 2>&1; then ok "pass/$name"; else bad "pass/$name"; tail -30 /tmp/rattle-ex.log; fi
done

echo "== pass/hello: output"
out=$(bazel run //pass/hello:hello 2>/dev/null)
[ "$out" = "Hello from Rattle" ] && ok "pass/hello prints expected output" || bad "pass/hello output: $out"

echo "== fail/: must be rejected for the intended goal"
for dir in fail/*/; do
  name=$(basename "$dir")
  goal=$(tr -d '[:space:]' < "$dir/EXPECT_GOAL")
  log=$(mktemp)
  if bazel build "//fail/$name:all" >"$log" 2>&1; then
    bad "fail/$name unexpectedly built (proof checking not effective)"
  elif ! grep -q "has goals that its tactic doesn't prove" "$log"; then
    bad "fail/$name failed, but not on an unproved goal"; tail -20 "$log"
  elif ! grep -Eq "goal ${goal}[ ,]" "$log"; then
    bad "fail/$name failed on a different goal than '$goal'"; grep -E "^\s+goal " "$log"
  else
    ok "fail/$name rejected on goal '$goal'"
  fi
  rm -f "$log"
done

echo "failures: $failures"
exit "$failures"
