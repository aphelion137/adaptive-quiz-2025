# 트러블슈팅

커밋 기록에서 확인되는 문제만 적었다. 1 ~ 4는 2025년 6월 개발 중의 것이고, 5 · 6은 2026년 12월에 저장소를 다시 정리하며 찾아 고친 것이다. 1 ~ 3의 옛 동작은 2026년 12월에 해당 커밋을 [Streamlit AppTest](https://docs.streamlit.io/develop/api-reference/app-testing)로 다시 돌려 확인했다.

## 2025-06 개발 중

### 1. 두 판의 코드가 한 파일에 겹쳐 실행되지 않음

- **상황**: 도형 퀴즈와 단어 암기를 더한 커밋에서 `app.py`가 926줄이 되었고, 10번째 줄에서 문법 오류가 났다.

  ```python
  import streamlit as staimport os
  ```

- **원인**: `import streamlit as st`를 쓰던 줄 중간에 새 판 전체가 끼어 들어가, 새 판과 옛 판이 한 파일에 이어 붙었다.
- **해결**: 겹친 부분을 지워 한 판만 남겼다.
- **결과**: 926줄이 526줄이 되고 컴파일된다.
- **커밋**: 생긴 곳 [`a726b3f`](https://github.com/aphelion137/adaptive-quiz-platform/commit/a726b3f), 고친 곳 [`340ceab`](https://github.com/aphelion137/adaptive-quiz-platform/commit/340ceab)

### 2. 결과 화면의 [다시 하기]가 동작하지 않음

- **상황**: 첫 판의 수학 · 단어 퀴즈에서 결과 화면의 [다시 하기]를 누르면 초기화되지 않고 대시보드로 넘어갔다. 다시 퀴즈 메뉴를 고르면 같은 문제가 남아 있었다.
- **원인**: 결과 화면을 `if st.button("제출"):` 블록 안에서 그렸다. Streamlit의 버튼은 누른 직후의 실행에서만 `True`다. [다시 하기]를 누른 실행에서는 이 블록에 들어가지 않으므로 그 버튼의 처리 코드가 실행되지 않는다.
- **해결**: 제출 버튼은 상태만 남기고 다시 실행하게 하고, 결과는 그 상태를 보고 그린다.

  ```python
  # 전
  if st.button("제출", key="math_submit"):
      check_and_show_result(...)

  # 후
  if st.session_state.get("math_submitted"):
      check_and_show_result(...)
      return
  ...
  if st.button("제출", key="math_submit"):
      st.session_state.math_submitted = True
      st.rerun()
  ```

- **결과**: 결과 화면의 버튼이 동작한다. 버튼은 [완료하기]로 바꾸고 누르면 대시보드로 가게 했다. 이 방식이 [6번](#6-퀴즈-결과가-두-번씩-저장됨)의 원인이 되었다.
- **커밋**: 첫 판 [`ebbcce5`](https://github.com/aphelion137/adaptive-quiz-platform/commit/ebbcce5), 고친 곳 [`340ceab`](https://github.com/aphelion137/adaptive-quiz-platform/commit/340ceab)

### 3. 퀴즈를 푸는 도중 대시보드로 빠짐

- **상황**: 받아쓰기에서 다섯 번째 [다음]을 누르면 대시보드가 나왔다. 10문제 시험은 중간에 끊기고, 5문제 시험은 결과 화면이 바로 보이지 않았다.
- **원인**: 메뉴 잠금을 풀 조건에 문제 수 5가 그대로 박혀 있었다. 잠금이 풀리면 사이드바 메뉴가 새로 그려지고 첫 항목인 대시보드가 선택된다.

  ```python
  st.session_state.get("dict_active") and st.session_state.get("dict_idx", 0) >= 5
  ```

- **해결**: 푼 문제 수나 제출 여부로 잠금을 풀지 않고, [완료하기]를 누를 때까지 잠근다.
- **결과**: 문제 수와 관계없이 마지막 문제와 결과 화면까지 이어진다.
- **커밋**: 첫 판 [`ebbcce5`](https://github.com/aphelion137/adaptive-quiz-platform/commit/ebbcce5), 고친 곳 [`340ceab`](https://github.com/aphelion137/adaptive-quiz-platform/commit/340ceab)

### 4. 기록 시각에 모양만 같은 하이픈이 섞임

- **상황**: 저장한 시각의 날짜 구분자가 `-`가 아니라 모양이 같은 다른 문자(U+2011, 줄 바꿈 없는 하이픈)였다. 읽는 쪽에서 바꿔 넣어야 날짜로 해석할 수 있었다.
- **원인**: 저장할 때의 날짜 서식 문자열 `"%Y‑%m‑%d"` 안에 U+2011이 들어 있었다. 눈으로는 구분되지 않는다.
- **해결**: 서식 문자열을 일반 하이픈으로 바꿨다. 이미 저장된 기록을 위해 읽는 쪽의 치환은 남겼다.
- **결과**: 새 기록은 표준 형식으로 저장된다.
- **커밋**: 첫 판 [`ebbcce5`](https://github.com/aphelion137/adaptive-quiz-platform/commit/ebbcce5), 고친 곳 [`a726b3f`](https://github.com/aphelion137/adaptive-quiz-platform/commit/a726b3f)

## 2026-12 정리

### 5. 새 환경에서 설치가 되지 않음

- **상황**: `pip install -r requirements.txt`가 중간에 실패했다.
- **원인**: 코드에서 쓰지 않는 `playsound==1.3.0`의 빌드가 실패했다. 코드가 쓰는 `matplotlib`은 목록에 없었다.
- **해결**: `playsound`를 빼고 `matplotlib`과 그 의존성을 판까지 적었다.
- **결과**: 빈 가상환경에서 설치와 실행이 된다.
- **커밋**: [`c3a46dc`](https://github.com/aphelion137/adaptive-quiz-platform/commit/c3a46dc)

### 6. 퀴즈 결과가 두 번씩 저장됨

- **상황**: 시험을 한 번 봤는데 기록에 두 줄이 남았다. 개발 당시의 [성적표 화면](images/15-dashboard-history.jpeg)에도 보인다.
- **원인**: 결과 화면은 상태를 보고 그린다. 받아쓰기는 처음부터, 나머지는 [2번](#2-결과-화면의-다시-하기가-동작하지-않음)을 고치면서 그렇게 되었다. 저장 코드가 그 안에 있어 화면을 그릴 때마다 실행되었다. [완료하기]를 누르면 스크립트가 다시 실행되어 한 번 더 저장한 뒤에 버튼을 처리한다.
- **해결**: 응시 한 번에 한 번만 저장하도록 표시를 두고, 퀴즈 상태를 지울 때 함께 지운다.

  ```python
  if not st.session_state.get("result_saved"):
      st.session_state.result_saved = True
      ...
      save_json(DATA_FILE, USERS)
  ```

- **결과**: 같은 시험 스크립트로 고치기 전에는 네 퀴즈 모두 1회 응시에 2건, 고친 뒤에는 5회 응시에 5건이 남았다.
- **커밋**: [`41d4dc2`](https://github.com/aphelion137/adaptive-quiz-platform/commit/41d4dc2)

## 그 밖의 작은 수정 (2026-12)

- 기록 파일을 UTF-8로 저장 [`10821ac`](https://github.com/aphelion137/adaptive-quiz-platform/commit/10821ac)
- 도형 문제 번호가 마크다운 목록 문법으로 사라지던 것 [`c736313`](https://github.com/aphelion137/adaptive-quiz-platform/commit/c736313)
