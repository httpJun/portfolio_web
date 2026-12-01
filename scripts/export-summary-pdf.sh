#!/usr/bin/env bash
# 제출용 요약 포트폴리오(pdf/summary.html, A4 5쪽)를 PDF로 만듭니다. 사이트(site/)와는 별개입니다.
# 필요: Google Chrome
#
# 사용법: ./scripts/export-summary-pdf.sh [출력파일]
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="${1:-$ROOT/한준희_포트폴리오_요약.pdf}"
CHROME="${CHROME:-/Applications/Google Chrome.app/Contents/MacOS/Google Chrome}"
PORT="${PORT:-8766}"
URL="http://127.0.0.1:$PORT/summary.html"

TMP="$(mktemp -d)"
python3 -m http.server "$PORT" --bind 127.0.0.1 --directory "$ROOT/pdf" >/dev/null 2>&1 &
SERVER=$!
trap 'kill $SERVER 2>/dev/null || true; rm -rf "$TMP"' EXIT
sleep 1

run_chrome() {
  # 별도 프로필로 실행해 평소 쓰는 Chrome 설정·로그인에는 손대지 않음
  "$CHROME" --headless=new --disable-gpu --no-first-run --no-default-browser-check \
    --user-data-dir="$TMP/profile" --virtual-time-budget=8000 "$@" 2>/dev/null
}

# 내용이 쪽을 넘치면 잘린 채로 인쇄되므로 먼저 검사
OVER="$(run_chrome --dump-dom "$URL" | grep -o 'data-overflow="[^"]*"' || true)"
if [[ "$OVER" != 'data-overflow="none"' ]]; then
  echo "내용이 넘친 쪽이 있습니다: ${OVER:-검사 실패}" >&2
  exit 1
fi

run_chrome --no-pdf-header-footer --print-to-pdf="$OUT" "$URL" >/dev/null
echo "완료: $OUT"
