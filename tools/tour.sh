#!/usr/bin/env bash
# Play every mood and weather on the device: tools/tour.sh [seconds each=6]
set -euo pipefail
source "$(dirname "$0")/env.sh"
HOST="${CUBIC_HOST:?Set CUBIC_HOST in .env (copy from .env.example) or the environment}"
B="http://$HOST/clawd-cubic/api/show"; N="${1:-6}"
play() { echo "$1"; curl -fsS -m 5 -o /dev/null -X POST "$B" -d "{\"page\":1,\"preview\":{\"kind\":\"$2\",\"mood\":\"$3\",\"hour\":$4,\"seconds\":$((N + 3))}}" || exit 1; sleep "$N"; }
trap 'curl -sS -m 5 -o /dev/null -X POST "$B" -d "{\"preview\":false}"' EXIT
play "晴天待机" clear idle 14; play "思考" clear thinking 14; play "下雨干活" rain working 14; play "等你确认" clear waiting 14
play "完成" clear done 14; play "出错" clear error 14; play "下雪" snow idle 14; play "雷雨" storm idle 14; play "深夜睡觉" clear sleeping 23
