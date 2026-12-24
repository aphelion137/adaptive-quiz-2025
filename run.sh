#!/usr/bin/env bash
# 가상환경을 만들고 의존성을 설치한 뒤 앱을 띄운다. 추가 인자는 streamlit에 그대로 넘긴다.
set -euo pipefail
cd "$(dirname "$0")"

supported() { "$1" -c 'import sys; raise SystemExit(not (3, 11) <= sys.version_info < (3, 14))' 2>/dev/null; }

if [ ! -x .venv/bin/python ]; then
  PY=""
  for c in python3.13 python3.12 python3.11 python3 python; do
    if command -v "$c" >/dev/null 2>&1 && supported "$c"; then PY="$c"; break; fi
  done
  if [ -z "$PY" ]; then
    echo "Python 3.11 ~ 3.13이 필요합니다." >&2
    exit 1
  fi
  "$PY" -m venv .venv
fi

.venv/bin/python -m pip install --quiet --disable-pip-version-check -r requirements.txt

echo "브라우저에서 http://localhost:8501 을 여세요. 끝내려면 Ctrl+C."
# 본인 확인이 없는 앱이라 이 컴퓨터에서만 열리게 한다. headless는 첫 실행의 이메일 질문을 건너뛴다.
exec .venv/bin/python -m streamlit run app.py \
  --server.address localhost \
  --server.headless true \
  --browser.gatherUsageStats false \
  "$@"
