#!/usr/bin/env bash
set -euo pipefail

PASS=0
FAIL=0

check() {
  local label="$1"
  local cmd="$2"
  if eval "$cmd" >/dev/null 2>&1; then
    echo "[PASS] $label"
    PASS=$((PASS + 1))
  else
    echo "[FAIL] $label"
    FAIL=$((FAIL + 1))
  fi
}

echo "=== Metaskills Day 1 Environment Verification ==="
check "1. Git installed" "git --version"
check "2. uv installed" "uv --version"
check "3. Python virtual env synced (.venv exists)" "[ -d .venv ]"
check "4. Docker daemon running" "docker info"
check "5. Floci CLI installed" "floci --version"
check "6. AWS CLI v2 installed" "aws --version"
check "7. AWS CLI region set to ap-southeast-1" "[ \"\$(aws configure get region)\" = \"ap-southeast-1\" ]"
check "8. AWS Caller Identity active (SSO or Floci)" "aws sts get-caller-identity"

echo "------------------------------------------------"
echo "Result: $PASS PASS / $FAIL FAIL"
[ "$FAIL" -eq 0 ]
