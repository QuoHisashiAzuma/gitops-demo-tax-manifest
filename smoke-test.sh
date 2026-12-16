#!/usr/bin/env bash
# デプロイ後の動作確認（CD から呼ばれる）。設計書 DES-002 の TC-A1・TC-A2・TC-A6 を、本番と同じ形で確かめる
set -euo pipefail
BASE="$1"

check() {  # 期待する HTTP ステータスと、応答に含まれるべき文字列
  local path="$1" want_status="$2" want_body="$3"
  local body status
  body=$(curl -s -w '\n%{http_code}' "$BASE$path")
  status=$(echo "$body" | tail -1)
  body=$(echo "$body" | head -n -1)
  echo "$path -> $status $body"
  [ "$status" = "$want_status" ] && echo "$body" | grep -q "$want_body"
}

check "/tax?amount=1000&category=standard" 200 '"price_with_tax": 1100'
check "/tax?amount=1000&category=reduced"  200 '"price_with_tax": 1080'
check "/tax?amount=100&category=luxury"    400 '"error"'
echo "動作確認：OK"
