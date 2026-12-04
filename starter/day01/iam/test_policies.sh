#!/usr/bin/env bash
set -euo pipefail

PORTAL_POLICY="${1:-portal-app-policy.json}"
REPORT_POLICY="${2:-nightly-report-policy.json}"
PASS=0
FAIL=0

check() {
  local desc="$1"
  local cond="$2"
  if eval "$cond"; then
    echo "[PASS] $desc"
    PASS=$((PASS + 1))
  else
    echo "[FAIL] $desc"
    FAIL=$((FAIL + 1))
  fi
}

check "1. portal-app-policy.json exists and is valid JSON" "python3 -m json.tool \"$PORTAL_POLICY\" >/dev/null 2>&1"
check "2. nightly-report-policy.json exists and is valid JSON" "python3 -m json.tool \"$REPORT_POLICY\" >/dev/null 2>&1"
check "3. Portal policy contains no s3:* wildcard" "! grep -q '\"s3:\*\"' \"$PORTAL_POLICY\""
check "4. Report policy contains no s3:* wildcard" "! grep -q '\"s3:\*\"' \"$REPORT_POLICY\""
check "5. Portal policy contains no Resource: *" "! grep -q '\"Resource\": \"\*\"' \"$PORTAL_POLICY\""
check "6. Report policy contains no Resource: *" "! grep -q '\"Resource\": \"\*\"' \"$REPORT_POLICY\""
check "7. Neither policy grants iam:PassRole or ec2:*" "! grep -qE 'iam:PassRole|ec2:\*' \"$PORTAL_POLICY\" \"$REPORT_POLICY\""
check "8. Portal policy scoped to facilities-portal-uploads bucket" "grep -q 'facilities-portal-uploads' \"$PORTAL_POLICY\""
check "9. Portal policy cannot access facilities-nightly-reports bucket" "! grep -q 'facilities-nightly-reports' \"$PORTAL_POLICY\""
check "10. Portal policy allows s3:GetObject and s3:PutObject" "grep -q 's3:GetObject' \"$PORTAL_POLICY\" && grep -q 's3:PutObject' \"$PORTAL_POLICY\""
check "11. Portal policy omits s3:DeleteBucket" "! grep -q 's3:DeleteBucket' \"$PORTAL_POLICY\""
check "12. Report policy scoped to facilities-nightly-reports bucket" "grep -q 'facilities-nightly-reports' \"$REPORT_POLICY\""
check "13. Report policy cannot access facilities-portal-uploads bucket" "! grep -q 'facilities-portal-uploads' \"$REPORT_POLICY\""
check "14. Report policy allows s3:PutObject" "grep -q 's3:PutObject' \"$REPORT_POLICY\""

echo "----------------------------------------"
echo "Summary: $PASS PASS / $FAIL FAIL"
[ "$FAIL" -eq 0 ]
