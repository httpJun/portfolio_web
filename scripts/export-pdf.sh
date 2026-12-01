#!/usr/bin/env bash
# 포트폴리오 사이트(메인 + 프로젝트 상세 2개)를 A4 PDF 한 파일로 만듭니다.
# 필요: Google Chrome, qpdf (brew install qpdf)
#
# 사용법: ./scripts/export-pdf.sh [출력파일]
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="${1:-$ROOT/한준희_포트폴리오.pdf}"
CHROME="${CHROME:-/Applications/Google Chrome.app/Contents/MacOS/Google Chrome}"
PORT="${PORT:-8765}"
PAGES=(index project1 project2)

TMP="$(mktemp -d)"
# 원본 site/ 는 그대로 두고, 임시 복사본에만 인쇄 스타일(pdf/*.css)과 주소 줄을 넣습니다.
cp -R "$ROOT/site" "$TMP/site"
cp "$ROOT"/pdf/*.css "$TMP/site/"
python3 "$ROOT/pdf/inject.py" "$TMP/site"

python3 -m http.server "$PORT" --bind 127.0.0.1 --directory "$TMP/site" >/dev/null 2>&1 &
SERVER=$!
trap 'kill $SERVER 2>/dev/null || true; rm -rf "$TMP"' EXIT
sleep 1

for p in "${PAGES[@]}"; do
  echo "• $p.html"
  # 별도 프로필로 실행해 평소 쓰는 Chrome 설정·로그인에는 손대지 않음
  "$CHROME" --headless=new --disable-gpu --no-first-run --no-default-browser-check \
    --user-data-dir="$TMP/profile" \
    --no-pdf-header-footer --virtual-time-budget=8000 \
    --print-to-pdf="$TMP/$p.pdf" "http://127.0.0.1:$PORT/$p.html" >/dev/null 2>&1
  test -s "$TMP/$p.pdf"
done

FILES=()
for p in "${PAGES[@]}"; do FILES+=("$TMP/$p.pdf"); done
qpdf --empty --pages "${FILES[@]}" -- "$OUT"

echo "완료: $OUT ($(qpdf --show-npages "$OUT")쪽)"
