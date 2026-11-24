# Shared helpers for verify scripts.
pass=0; fail=0
check() { # check "description" command...
  local desc=$1; shift
  if "$@" >/dev/null 2>&1; then echo "  PASS  $desc"; pass=$((pass+1)); else echo "  FAIL  $desc"; fail=$((fail+1)); fi
}
summary() {
  echo "-----"
  echo "$pass passed, $fail failed"
  [ "$fail" -eq 0 ] && echo "RESULT: PASS" || echo "RESULT: FAIL"
  [ "$fail" -eq 0 ]
}
