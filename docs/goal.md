
# ReWear AI v2.0 — 기말 프로젝트 계획

## 1. 앱 이름 / 한 줄 목적

- 앱 이름: ReWear AI (리웨어 AI)
- 한 줄 목적: 사용자가 자신의 옷장에 있는 옷과 날씨를 한곳에서 확인하고, 기존에 가지고 있는 옷으로 쉽고 효율적으로 새로운 코디를 구성하도록 돕는 앱이다.

## 2. 문제 정의와 근거

- 누구: 여러 벌의 옷을 가지고 있지만 매일 코디를 선택하는 데 어려움을 느끼는 사용자
- 어떤 순간: 외출 전에 상의, 하의, 신발을 조합하고 날씨까지 확인해야 하는 순간
- 근거: 옷이 많아도 어떤 옷을 함께 입을지 바로 결정하기 어렵고, 날씨에 맞는 옷을 고르기 위해 여러 정보를 따로 확인해야 한다. 이는 초기 문제 가설이며, 실제 사용자 테스트를 통해 검증할 예정이다.

## 3. 이뤘는지 판단하는 기준

- [x] 옷 추가 및 수정 기능을 통해 데이터를 저장하고, 앱을 다시 실행해도 서버에서 해당 데이터를 확인할 수 있다.
- [x] 상의, 하의, 신발을 선택하여 코디를 만들고 저장할 수 있으며, 저장한 코디가 내 페이지에 표시된다.

## 4. 화면 5개 흐름 (3개 이상 실제 동작)

| # | 화면 | 동작 여부 | 쓰는 기술 |
|---|---|---|---|
| 1 | 내 옷장 (My Wardrobe) | 실제 동작 | GET, FutureBuilder 4상태, Provider |
| 2 | 옷 상세 (Clothing Detail) | 실제 동작 | Provider, Hero, Navigator |
| 3 | 옷 관리 (Clothing Management) | 실제 동작 | Form, Validator, POST, PATCH |
| 4 | 코디 만들기 (Outfit Creator) | 실제 동작 | Provider, POST, async/await |
| 5 | 오늘의 날씨 및 마이페이지 (Today & My Page) | 실제 동작 | Weather API, GET, Provider |

## 5. 데이터 (json-server)

- 리소스 이름: `/clothes`, `/outfits`
- Clothes 필드: id, title, subtitle, image, tags, category, color
- Outfits 필드: id, name, topId, bottomId, shoesId, createdAt
- 쓰기:
  - POST `/clothes`: 새 옷 추가
  - PATCH `/clothes/:id`: 옷 정보 수정
  - POST `/outfits`: 코디 저장

- 날씨 데이터: Open-Meteo Weather API를 통해 외부에서 가져온다.

## 6. 공유 상태 (Provider)

- ViewModel: ClothingViewModel + OutfitViewModel (ChangeNotifier)
- 같이 보는 화면:
  - 내 옷장과 옷 상세 화면: 즐겨찾기 상태를 공유한다.
  - 코디 만들기와 마이페이지: 저장된 코디와 코디 개수를 공유한다.

## 7. 애니메이션 및 접근성

- 애니메이션: 옷장 목록에서 옷 상세 화면으로 이동할 때 옷 이미지에 Hero 애니메이션을 적용한다.
- 적용 이유: 목록에서 선택한 옷이 상세 화면으로 자연스럽게 이어지도록 하여 화면 사이의 시각적 맥락을 유지한다.
- Reduce Motion: 시스템의 MediaQuery.disableAnimations 설정을 확인하고, Today & My Page에 제공하는 '애니메이션 줄이기' 스위치로도 애니메이션을 줄일 수 있다.
- 사용자가 Reduce Motion을 켜면 Hero 이미지 애니메이션이 비활성화된다.

## 8. 다크패턴 1개 (6유형 중)

- 유형: 미리 체크된 선택(Preselected Checkbox)
- 어디에: Clothing Management 화면의 다크패턴 비교 예시
- 다크패턴 버전: 광고 및 제휴사 정보 수신 동의 항목이 기본적으로 체크된 상태로 표시된다.
- 정직한 버전: 선택 항목을 기본적으로 체크하지 않고, 사용자가 직접 선택하도록 한다.
- 두 버전 모두 학습용 예시이며, 체크 상태는 저장되거나 외부로 전송되지 않는다.

## 9. AI 기능 (선택)

- 무엇을: 사용자가 선택한 옷과 날씨 정보를 바탕으로 미리 준비한 코디 제안 문구를 보여준다.
- 구현: 실제 LLM API 대신 Mock 응답을 사용한다.
- 표시: AI 생성 예시(모의 응답)임을 사용자에게 명확하게 표시한다.

## 10. 멘토링에서 받은 조언

- 교수님이 제공한 기말 템플릿의 화면 → ViewModel → Repository 구조를 유지한다.
- 실제 구현과 테스트 결과에 따라 추가 피드백을 기록한다.
