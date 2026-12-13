# ReWear AI v2.0

**AI Wardrobe & Outfit Assistant**

ReWear AI는 사용자가 보유한 옷을 효율적으로 관리하고, 날씨 정보를 참고하여 새로운 코디를 쉽게 구성할 수 있도록 돕는 옷장 관리 및 코디 추천 앱이다.

## 1. 프로젝트 소개

### 문제 정의

옷이 많아도 매일 어떤 옷을 함께 입을지 결정하는 것은 쉽지 않다. 특히 외출 전에는 옷의 조합뿐 아니라 날씨까지 고려해야 한다.

ReWear AI는 이러한 불편함을 줄이기 위해 옷장 관리, 코디 구성, 날씨 확인 기능을 하나의 앱에서 제공한다.

### 프로젝트 목표

- 보유한 옷을 한곳에서 관리한다.
- 기존 옷을 조합하여 새로운 코디를 만든다.
- 날씨 정보를 확인하고 외출에 적합한 옷을 선택한다.
- 사용자가 이미 가지고 있는 옷을 더 다양하게 활용하도록 돕는다.

## 2. 주요 기능

| 화면 | 주요 기능 |
|---|---|
| My Wardrobe | 옷 목록 조회, 검색, 카테고리별 필터링, 즐겨찾기 |
| Clothing Detail | 옷의 상세 정보 확인 |
| Clothing Management | 옷 추가 및 수정 |
| Outfit Creator | 상의, 하의, 신발을 선택하여 코디 구성 및 저장 |
| Today & My Page | 날씨 정보, 오늘의 코디 관련 정보, 개인 옷장 및 코디 통계 확인 |

### 옷장 관리

- 20개의 의류 및 패션 아이템 데이터 제공
- 상의, 하의, 신발, 아우터, 가방, 액세서리 카테고리 지원
- 옷 정보 추가 및 수정
- 검색 및 카테고리별 필터링
- 즐겨찾기 기능

### 코디 구성

- 보유한 옷을 조합하여 코디 구성
- 완성한 코디 저장
- 저장된 코디를 마이페이지에서 확인

### 날씨 정보

- Open-Meteo Weather API 연동
- 현재 날씨 정보 확인
- 날씨 정보를 참고한 코디 선택 지원

## 3. 화면 구성

1. **My Wardrobe** — 사용자가 보유한 옷을 확인하고 관리하는 화면
2. **Clothing Detail** — 선택한 옷의 상세 정보를 확인하는 화면
3. **Clothing Management** — 옷을 추가하거나 기존 정보를 수정하는 화면
4. **Outfit Creator** — 여러 의류 아이템을 조합하여 코디를 만드는 화면
5. **Today & My Page** — 날씨 정보와 개인 옷장 및 코디 정보를 확인하는 화면

## 4. 기술 스택

| 영역 | 기술 |
|---|---|
| Frontend | Flutter, Dart |
| UI | Material 3, Custom Theme |
| State Management | Provider, ChangeNotifier |
| HTTP Communication | http, async/await |
| Backend | json-server |
| External API | Open-Meteo Weather API |
| Data Format | JSON |

### 주요 기술 구현

- **Provider:** 옷장과 코디 데이터를 여러 화면에서 공유한다.
- **Future / async / await:** 서버 및 외부 API의 비동기 데이터를 처리한다.
- **Form Validation:** 옷 추가 및 수정 과정에서 입력값을 검증한다.
- **REST API:** json-server를 통해 옷과 코디 데이터를 조회하고 저장한다.
- **Local Assets:** 의류 이미지를 앱 내부 assets 폴더에서 불러온다.

## 5. 데이터 구조

json-server를 사용하여 데이터를 관리한다.

주요 리소스:

- `GET /clothes` — 옷 목록 조회
- `POST /clothes` — 새 옷 추가
- `PATCH /clothes/:id` — 옷 정보 수정
- `GET /outfits` — 저장된 코디 조회
- `POST /outfits` — 새 코디 저장

초기 의류 데이터는 `server/db.seed.json`에 저장되어 있다.

## 6. 디자인 방향

ReWear AI는 한국적인 미니멀 디자인을 바탕으로 크림과 베이지 계열의 색상을 사용한다.

- Cream Background
- Warm Beige
- Soft Brown
- Minimal Layout
- Product-focused Clothing Images

사용자가 의류 이미지와 코디 정보를 직관적으로 확인할 수 있도록 화면을 구성했다.

## 7. 실행 방법

### 사전 준비

- Flutter SDK
- Dart SDK
- Node.js

### 1) 프로젝트 다운로드

```bash
git clone https://github.com/tracertong5689-ops/ReWear-AI-Final.git
cd ReWear-AI-Final
```

### 2) 패키지 설치

```bash
flutter pub get
```

### 3) json-server 실행

새 터미널 창에서 다음 명령어를 실행한다.

```bash
cd server
npm install
npm run mock
```

서버는 기본적으로 `http://localhost:3000`에서 실행된다.

### 4) Flutter 앱 실행

프로젝트 루트 폴더에서 실행한다.

```bash
flutter run -d chrome
```

## 8. 테스트 및 빌드

다음 명령어를 통해 프로젝트를 확인할 수 있다.

```bash
flutter analyze
flutter test
flutter build web
```

## 9. 향후 개선 방향

- 실제 AI 기반 개인화 코디 추천 기능 도입
- 사용자별 옷장 데이터 관리 기능 확장
- 코디 추천 알고리즘 개선
- 이미지 기반 의류 등록 기능 추가
- 다양한 날씨 및 계절 조건을 반영한 추천 기능 개선

## 10. 프로젝트 정보

- Project: ReWear AI v2.0
- Course: GAI3008
- Framework: Flutter
- Repository: https://github.com/tracertong5689-ops/ReWear-AI-Final
