# ReWear AI v2.0

**AI Wardrobe & Outfit Assistant**

ReWear AI는 사용자가 보유한 옷을 효율적으로 관리하고, 날씨 정보를 참고하여 새로운 코디를 구성할 수 있도록 돕는 옷장 관리 및 코디 추천 앱이다.

---

## 1. 프로젝트 소개

### 1.1 문제 정의

옷이 많아도 매일 어떤 옷을 함께 입을지 결정하는 것은 쉽지 않다. 외출 전에는 옷의 조합뿐 아니라 날씨까지 고려해야 하므로 여러 정보를 따로 확인해야 하는 불편함이 있다.

ReWear AI는 이러한 문제를 해결하기 위해 옷장 관리, 코디 구성, 날씨 확인 기능을 하나의 앱에 통합했다.

현재 문제 정의는 초기 사용자 문제 가설을 바탕으로 하며, 실제 사용자 피드백을 통해 추가 검증할 필요가 있다.

### 1.2 프로젝트 목표

- 보유한 옷을 한곳에서 관리한다.
- 기존 옷을 조합하여 새로운 코디를 구성하고 저장한다.
- 날씨 정보를 확인하여 외출에 적합한 옷을 선택하도록 돕는다.
- 사용자가 이미 가지고 있는 옷을 더 다양하게 활용하도록 지원한다.

### 1.3 주요 화면

| 화면 | 주요 기능 |
|---|---|
| My Wardrobe | 옷 목록 조회, 검색, 카테고리 필터링, 즐겨찾기 |
| Clothing Detail | 옷 상세 정보 확인 |
| Clothing Management | 옷 추가, 수정 및 삭제 |
| Outfit Creator | 상의, 하의, 신발을 조합하여 코디 구성 및 저장 |
| Today & My Page | 날씨 정보, 옷장 통계, 코디 정보 및 애니메이션 설정 |

## 2. 기술 스택

| 영역 | 기술 |
|---|---|
| Framework | Flutter |
| Language | Dart |
| UI | Material 3, Custom Theme |
| State Management | Provider, ChangeNotifier |
| Networking | http, Future, async/await |
| Backend | Node.js, json-server |
| External API | Open-Meteo Weather API |
| Image Processing | image_picker, image |
| Data Format | JSON, Base64 |
| Testing | flutter_test |

### 주요 기술 구현

- **Provider / ChangeNotifier:** 옷장, 코디, 설정 상태를 관리하고 여러 화면에서 공유한다.
- **Repository Pattern:** 데이터 요청과 화면 로직을 분리한다.
- **REST API:** HTTP GET, POST, PATCH, DELETE를 사용하여 옷과 코디 데이터를 조회하고 관리한다.
- **Form Validation:** 옷 추가 및 수정 과정에서 입력값을 검증한다.
- **Future / async / await:** 서버 및 외부 API의 비동기 데이터를 처리한다.
- **Image Picker:** 기기에서 의류 이미지를 선택할 수 있도록 구현했다.
- **Image Processing:** 선택한 이미지를 리사이즈하고 JPEG 형식으로 압축한다.
- **Hero Animation:** 옷장 목록에서 상세 화면으로 이동할 때 이미지 전환 효과를 제공한다.

## 3. 시스템 아키텍처

### 3.1 프로젝트 구조

ReWear AI는 화면, ViewModel, Repository를 분리하는 구조로 구현했다.

```text
lib/
├── main.dart
├── config.dart
│
├── models/
│   ├── clothing.dart
│   ├── outfit.dart
│   └── place.dart
│
├── screens/
│   ├── main_navigation_screen.dart
│   ├── wardrobe_screen.dart
│   ├── clothing_form_screen.dart
│   ├── outfit_creator_screen.dart
│   ├── today_my_page_screen.dart
│   └── 기타 수업 템플릿 화면
│
├── viewmodels/
│   ├── clothing_view_model.dart
│   ├── outfit_view_model.dart
│   ├── settings_view_model.dart
│   └── place_view_model.dart
│
├── data/
│   ├── clothing_repository.dart
│   ├── outfit_repository.dart
│   ├── place_repository.dart
│   └── memory_place_repository.dart
│
├── services/
│   └── weather_service.dart
│
├── widgets/
│   ├── clothing_image.dart
│   ├── outfit_ai_suggestion_card.dart
│   ├── rewear_dark_pattern_demo.dart
│   ├── dark_pattern_demo.dart
│   ├── motion.dart
│   └── state_views.dart
│
└── theme/
    └── app_theme.dart
```

※ 기존 수업 템플릿의 Place 관련 파일 일부는 호환성 및 학습 목적으로 저장소에 남아 있다. 실제 ReWear AI의 주요 화면과 데이터 처리는 Clothing 및 Outfit 구조를 중심으로 구현했다.

### 3.2 데이터 흐름

```mermaid
flowchart TD
    A[User Interaction] --> B[Flutter Screen]
    B --> C[ViewModel]
    C --> D[Repository]
    D --> E[HTTP Request]
    E --> F[json-server]
    F --> G[JSON Response]
    G --> D
    D --> C
    C --> H[notifyListeners]
    H --> B
```

### 3.3 주요 구성 요소

- **Screen:** 사용자에게 화면을 표시하고 입력을 받는다.
- **ViewModel:** 화면 상태와 사용자 동작을 관리한다.
- **Repository:** 서버 데이터 요청 및 응답 처리를 담당한다.
- **json-server:** 의류 및 코디 데이터를 저장하고 제공한다.
- **WeatherService:** Open-Meteo API에서 날씨 데이터를 가져온다.
- **ClothingImage:** 의류 이미지의 표시 및 이미지 유형별 처리를 담당한다.

## 4. 데이터 및 API 구현

### 4.1 데이터 리소스

| 리소스 | HTTP Method | 기능 |
|---|---|---|
| `/clothes` | GET | 전체 옷 목록 조회 |
| `/clothes` | POST | 새로운 옷 추가 |
| `/clothes/:id` | PATCH | 기존 옷 정보 수정 |
| `/clothes/:id` | DELETE | 옷 삭제 |
| `/outfits` | GET | 저장된 코디 조회 |
| `/outfits` | POST | 새로운 코디 저장 |

### 4.2 데이터 구조

**Clothing**

- id
- title
- subtitle
- image
- tags
- category
- color

**Outfit**

- id
- name
- topId
- bottomId
- shoesId
- createdAt

초기 데이터는 `server/db.seed.json`을 통해 제공한다.

### 4.3 이미지 처리

기기에서 선택한 의류 이미지는 다음 과정을 거쳐 처리한다.

1. `image_picker`를 이용하여 이미지를 선택한다.
2. `image` 패키지를 이용하여 이미지 크기를 조정하고 압축한다.
3. 압축한 이미지를 JPEG 형식으로 변환한다.
4. Base64 문자열로 인코딩하여 데이터에 저장한다.
5. `ClothingImage` 위젯을 통해 화면에 표시한다.

이미지 데이터는 실제 이미지 파일을 별도 클라우드 저장소에 업로드하는 방식이 아니라 JSON 데이터에 Base64 문자열로 저장하는 방식이다.

### 4.4 외부 날씨 API

Open-Meteo Weather API를 사용하여 다음 정보를 가져온다.

- 현재 기온
- 체감 온도
- 상대 습도
- 풍속
- 날씨 코드

날씨 데이터는 `WeatherService`에서 비동기 방식으로 요청한다. 현재는 서울의 고정 좌표를 기준으로 날씨 정보를 가져온다.

## 5. 주요 기능 및 추가 구현

### 5.1 옷장 관리

- 20개의 의류 및 패션 아이템 데이터 제공
- 상의, 하의, 신발, 아우터, 가방, 액세서리 카테고리 지원
- 옷 정보 추가 및 수정
- 옷 삭제
- 검색 및 카테고리별 필터링
- 즐겨찾기 기능
- 기기에서 의류 이미지 선택 및 등록

### 5.2 코디 구성

- 상의, 하의, 신발 선택
- 선택한 옷을 조합하여 코디 미리보기
- 코디 이름 입력 및 저장
- 저장된 코디 데이터 조회

### 5.3 AI 코디 제안 (Mock)

사용자가 선택한 옷의 정보와 색상 등을 바탕으로 코디 제안 예시를 보여준다.

- 실제 LLM API가 아닌 사전 준비된 Mock 응답을 사용한다.
- 추천 결과를 표시하기 전에 로딩 과정을 제공한다.
- 선택한 옷이 변경되면 기존 추천 결과를 초기화한다.
- 실제 AI가 생성한 결과가 아니라는 점을 화면에 명확하게 표시한다.

### 5.4 애니메이션 및 접근성

- 옷장 목록에서 상세 화면으로 이동할 때 Hero 애니메이션을 적용한다.
- 화면 전환 시 선택한 의류 이미지의 시각적 연결성을 유지한다.
- 시스템의 Reduce Motion 설정을 존중한다.
- Today & My Page에서 제공하는 '애니메이션 줄이기' 설정을 통해 애니메이션을 비활성화할 수 있다.

### 5.5 Dark Pattern 비교

**유형: 미리 체크된 선택 (Preselected Checkbox)**

Clothing Management 화면에서 다크패턴과 정직한 선택 방식을 비교할 수 있도록 구현했다.

| 구분 | 다크패턴 예시 | 정직한 버전 |
|---|---|---|
| 기본 상태 | 선택 항목이 미리 체크됨 | 선택 항목이 체크되지 않음 |
| 사용자 선택 | 이미 동의한 것처럼 보일 수 있음 | 사용자가 직접 선택 |
| 목적 | 선택 설계의 차이를 학습 | 명확하고 자율적인 선택 제공 |

두 항목은 교육용 예시이며, 체크 상태는 저장되거나 외부로 전송되지 않는다.

## 6. 상태 관리 및 예외 처리

### 6.1 Provider 상태 관리

- `ClothingViewModel`: 옷 목록, 데이터 추가 및 수정, 삭제 및 즐겨찾기 상태 관리
- `OutfitViewModel`: 저장된 코디 목록 및 코디 추가 관리
- `SettingsViewModel`: Dark Pattern 표시 및 Reduce Motion 설정 관리

즐겨찾기는 현재 Provider 내부 메모리 상태로 관리하며, 서버에 영구 저장하지 않는다. 앱을 다시 실행하면 즐겨찾기 상태가 초기화될 수 있다.

### 6.2 비동기 화면 상태

데이터 요청 및 화면 표시 과정에서 다음 상태를 처리한다.

- **Loading:** 데이터를 불러오는 중
- **Success:** 데이터를 정상적으로 불러온 상태
- **Empty:** 조회 결과가 없는 상태
- **Error:** 데이터 요청에 실패한 상태

## 7. 테스트 및 검증

### 7.1 자동화 테스트

`flutter_test`를 사용하여 Repository 및 Widget 동작을 확인했다.

- Repository의 데이터 읽기, 추가 및 수정 동작
- 앱 화면의 데이터 표시와 사용자 동작
- 하단 내비게이션 전환
- Fake Repository 및 Memory Repository를 활용한 테스트

테스트는 Fake Repository 및 Memory Repository 중심으로 진행했다. 따라서 실제 서버와 외부 API를 대상으로 하는 통합 테스트와는 구분된다.

### 7.2 최종 검증 결과

2026년 12월 13일 최종 코드 점검 결과:

| 검증 항목 | 결과 |
|---|---|
| `flutter analyze` | 14 info, 0 warning, 0 error |
| `flutter test` | All tests passed (8 tests) |
| `flutter build web` | Build succeeded |
| Real Device Test | 주요 기능 실행 및 동작 확인 |

※ `flutter analyze`의 info는 코드 스타일 및 권장 사항 관련 안내이며, warning과 error는 발생하지 않았다.

### 7.3 화면 검증 자료

실제 Android 기기에서 실행한 화면과 주요 기능 검증 결과이다.

#### 핵심 화면

<table>
<tr>
<td width="50%">

**1. My Wardrobe**

<img src="docs/screenshots/01_wardrobe.png" width="100%" alt="My Wardrobe" />

</td>
<td width="50%">

**2. Clothing Detail**

<img src="docs/screenshots/02_clothing_detail.png" width="100%" alt="Clothing Detail" />

</td>
</tr>
<tr>
<td>

**3. Clothing Management**

<img src="docs/screenshots/03_clothing_management.png" width="100%" alt="Clothing Management" />

</td>
<td>

**4. Outfit Creator**

<img src="docs/screenshots/04_outfit_creator.png" width="100%" alt="Outfit Creator" />

</td>
</tr>
<tr>
<td>

**5. Today & My Page**

<img src="docs/screenshots/05_today_my_page.png" width="100%" alt="Today and My Page" />

</td>
<td></td>
</tr>
</table>

#### 주요 기능 및 UI 상태

<table>
<tr>
<td width="50%">

**6. Mock AI Outfit Recommendation**

<img src="docs/screenshots/06_ai_recommendation.png" width="100%" alt="Mock AI Recommendation" />

</td>
<td width="50%">

**7. Dark Pattern Example**

<img src="docs/screenshots/07_dark_pattern.png" width="100%" alt="Dark Pattern Example" />

</td>
</tr>
<tr>
<td>

**8. Honest Version**

<img src="docs/screenshots/08_honest_version.png" width="100%" alt="Honest Version" />

</td>
<td>

**9. Reduce Motion**

<img src="docs/screenshots/09_reduce_motion.png" width="100%" alt="Reduce Motion" />

</td>
</tr>
<tr>
<td>

**10. Normal State**

<img src="docs/screenshots/10_state_normal.png" width="100%" alt="Normal State" />

</td>
<td>

**11. Loading State**

<img src="docs/screenshots/11_state_loading.png" width="100%" alt="Loading State" />

</td>
</tr>
<tr>
<td>

**12. Error State**

<img src="docs/screenshots/12_state_error.png" width="100%" alt="Error State" />

</td>
<td>

**13. Empty State**

<img src="docs/screenshots/13_state_empty.png" width="100%" alt="Empty State" />

</td>
</tr>
</table>

#### API 및 실제 기기 검증

<table>
<tr>
<td width="50%">

**14. API POST / PATCH**

<img src="docs/screenshots/14_api_post_patch.png" width="100%" alt="API POST and PATCH" />

</td>
<td width="50%">

**15. API DELETE**

<img src="docs/screenshots/15_api_delete.png" width="100%" alt="API DELETE" />

</td>
</tr>
<tr>
<td>

**17. Real Android Device**

<img src="docs/screenshots/17_real_device.png" width="100%" alt="Real Android Device" />

</td>
<td></td>
</tr>
</table>

**16. Hero Animation Video**

[Hero Animation 실행 영상 보기](docs/screenshots/16_hero_animation.mp4)


## 8. 디자인 방향

ReWear AI는 미니멀한 디자인을 바탕으로 크림과 베이지 계열의 색상을 사용한다.

- Cream Background
- Warm Beige
- Soft Brown
- Minimal Layout
- Product-focused Clothing Images

사용자가 의류 이미지와 코디 정보를 직관적으로 확인할 수 있도록 구성했다.

## 9. 실행 방법

### 9.1 사전 준비

- Flutter SDK
- Dart SDK
- Node.js
- Git

### 9.2 프로젝트 다운로드

```bash
git clone https://github.com/tracertong5689-ops/ReWear-AI-Final.git
cd ReWear-AI-Final
```

### 9.3 Flutter 패키지 설치

```bash
flutter pub get
```

### 9.4 json-server 실행

새 터미널 창을 열고 다음 명령어를 실행한다.

```bash
cd ReWear-AI-Final/server
npm install
npm run mock
```

서버는 기본적으로 `http://localhost:3000`에서 실행된다.

### 9.5 Flutter 앱 실행

**Chrome**

프로젝트 루트 폴더에서 실행한다.

```bash
flutter run -d chrome --dart-define=API_BASE=http://localhost:3000
```

**Android Emulator**

```bash
flutter run
```

**실제 Android 기기 (USB 연결)**

USB 연결 및 USB 디버깅을 활성화한 후 다음 명령어를 실행한다.

```bash
adb reverse tcp:3000 tcp:3000
flutter devices
```

기기 ID를 확인한 후 실행한다.

```bash
flutter run -d <DEVICE_ID> --dart-define=API_BASE=http://127.0.0.1:3000
```

### 9.6 테스트 및 빌드

```bash
flutter analyze
flutter test
flutter build web
```

## 10. 한계점 및 향후 개선 방향

### 현재 구현의 한계

- 실제 LLM 기반 AI 추천이 아닌 Mock 응답을 사용한다.
- 회원가입 및 로그인 기능은 구현하지 않았다.
- 즐겨찾기 상태는 서버에 영구 저장되지 않는다.
- 날씨 정보는 현재 설정된 서울 좌표를 기준으로 가져온다.
- 이미지 데이터는 Base64 형식으로 JSON 서버에 저장한다.
- 자동화 테스트는 Fake 및 Memory Repository 중심이며 실제 서버 통합 테스트는 별도로 진행하지 않았다.

### 향후 개선 방향

- 실제 AI 기반 개인화 코디 추천 기능 도입
- 사용자별 옷장 데이터 관리 및 인증 기능 추가
- 즐겨찾기 상태의 서버 저장 기능 구현
- 클라우드 이미지 저장 기능 도입
- 이미지 기반 의류 자동 등록 기능 추가
- 사용자 위치 및 계절에 따른 날씨 기반 추천 기능 개선

## 11. 참고 자료 및 AI 활용 기록

### 참고 자료

- Flutter 공식 문서: https://docs.flutter.dev/
- Dart 공식 문서: https://dart.dev/
- Provider 패키지: https://pub.dev/packages/provider
- Open-Meteo API: https://open-meteo.com/
- json-server: https://github.com/typicode/json-server
- image_picker 패키지: https://pub.dev/packages/image_picker

### AI 활용 기록

ChatGPT를 개발 과정에서 보조 도구로 활용했다.

- Flutter 화면 및 위젯 구현 과정에서 코드 작성과 수정 방향을 검토했다.
- Provider, Repository, REST API 및 비동기 처리 관련 오류 해결에 활용했다.
- 테스트 코드 작성과 실행 결과 분석을 보조하는 데 활용했다.
- 프로젝트 문서와 기능 설명을 정리하는 데 활용했다.

AI가 제안한 코드는 프로젝트 구조와 실제 실행 결과를 확인한 후 수정 및 적용했다. 최종 구현과 검증은 프로젝트 코드 및 테스트 결과를 기준으로 확인했다.

## 12. 프로젝트 정보

- Project: ReWear AI v2.0
- Course: GAI3008-01
- Framework: Flutter
- Language: Dart
- Repository: https://github.com/tracertong5689-ops/ReWear-AI-Final