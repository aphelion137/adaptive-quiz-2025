# adaptive-quiz-platform

7~10세 어린이를 위한 **학습 게임 모음**. 받아쓰기 · 수학 · 영단어 · 도형 퀴즈를 풀면 최고 점수에 따라 등급이 오르고 문제 수가 늘어난다.

2025년 1학기 대학 수업 「컴퓨팅적사고와코딩기초」의 4인 팀 프로젝트(팀 「지구최강고양이들」). Python + [Streamlit](https://streamlit.io).

## 기능

| 메뉴 | 내용 |
|---|---|
| 대시보드 | 종류별 최고 점수 · 등급 · 평균, 최근 10회 기록 |
| 받아쓰기 | 문장을 음성(gTTS)으로 듣고 그대로 입력 |
| 수학 | 한 자리 수 덧셈 · 뺄셈 |
| 단어 | 영단어를 보고 뜻 입력 |
| 도형 | 정다각형 그림을 보고 몇 각형인지 입력 |
| 단어 암기 | 영단어와 뜻이 5초마다 바뀜 |

등급은 최고 정답률로 정한다: 50% 미만 **초보**(5문제) · 90% 미만 **중수**(10문제) · 그 이상 **고수**(15문제).
퀴즈를 푸는 동안에는 다른 메뉴로 옮길 수 없다.

## 실행

Python 3.11 이상(3.12에서 확인).

```bash
python3 -m venv .venv
source .venv/bin/activate      # Windows: .venv\Scripts\activate
pip install -r requirements.txt
streamlit run app.py
```

- 받아쓰기 음성은 gTTS가 만들어 **인터넷 연결이 필요**하다.
- 소리는 브라우저가 아니라 **앱을 실행한 컴퓨터**에서 난다(macOS `afplay`, Windows 기본 플레이어, Linux는 `mpg123` 설치 필요).

## 파일

| 파일 | 내용 |
|---|---|
| `app.py` | 앱 전체 |
| `dictation_data.json` | 받아쓰기 문장(앞의 30개를 출제) |
| `vocab_data.json` | 영단어 — 뜻 |
| `user_data.json` | 이름별 점수 기록. 실행하면 생기며 커밋하지 않는다 |
| `검토필요/` | 지우지 않고 옮겨 둔 파일 |

## 알려진 한계

- 이름만 입력하면 들어가는 구조라 비밀번호 등 본인 확인은 없다.
- 단어 암기에서 [멈추기]를 누르면 페이지를 새로 고치기 전까지 다시 돌지 않는다.
- 음성 · 도형 그림의 임시 파일을 지우지 않는다.

## 화면

개발 당시(2025-06)의 실행 화면. 화면 속 이름은 예시다.

### 시작 · 대시보드

| 이름 입력 | 처음 성적표 |
|---|---|
| ![이름 입력](docs/images/01-login.jpeg) | ![처음 성적표](docs/images/02-dashboard-empty.jpeg) |

![기록이 쌓인 성적표](docs/images/15-dashboard-history.jpeg)

### 받아쓰기

| 시작 | 문제 | 결과 |
|---|---|---|
| ![받아쓰기 시작](docs/images/03-dictation-start.jpeg) | ![받아쓰기 문제](docs/images/04-dictation-question.jpeg) | ![받아쓰기 결과](docs/images/05-dictation-result.jpeg) |

### 수학

| 시작 | 문제 | 결과 |
|---|---|---|
| ![수학 시작](docs/images/06-math-start.jpeg) | ![수학 문제](docs/images/07-math-question.jpeg) | ![수학 결과](docs/images/08-math-result.jpeg) |

### 단어 · 단어 암기

| 시작 | 문제 | 결과 |
|---|---|---|
| ![단어 시작](docs/images/09-word-start.jpeg) | ![단어 문제](docs/images/10-word-question.jpeg) | ![단어 결과](docs/images/11-word-result.jpeg) |

![단어 암기](docs/images/12-flashcard.jpeg)

### 도형

| 시작 | 결과 |
|---|---|
| ![도형 시작](docs/images/13-shape-start.jpeg) | ![도형 결과](docs/images/14-shape-result.jpeg) |
