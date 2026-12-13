# menu.md — 고른 확장 · 이유 · 뺀 것

> 필수 요소 외에 추가한 기능과 의도적으로 제외한 기능을 정리한다.

## 고른 확장

| 확장 | 이유 (어떤 문제 · 근거와 연결되나) | 어디에 (파일 · 화면) |
|---|---|---|
| Open-Meteo 날씨 API 연동 | 외출 전에 날씨를 별도로 확인해야 하는 불편을 줄이고, 날씨에 맞는 옷을 선택할 수 있도록 돕기 위해 추가했다. | Today & My Page, WeatherService |
| 옷장 카테고리 및 의류 이미지 확장 | 상의, 하의, 신발뿐 아니라 아우터, 가방, 액세서리까지 관리할 수 있도록 하여 실제 옷장에 가까운 사용 경험을 제공한다. | My Wardrobe, Clothing 모델, assets/images/clothes |
| 코디 직접 구성 및 저장 | 사용자가 이미 가지고 있는 옷을 조합하여 새로운 코디를 만들고 다시 확인할 수 있도록 했다. | Outfit Creator, OutfitViewModel, OutfitRepository |
| 즐겨찾기 상태 공유 | 옷장 목록과 상세 화면에서 동일한 즐겨찾기 상태를 확인할 수 있도록 하여 화면 간 일관성을 높였다. | ClothingViewModel, My Wardrobe, Clothing Detail |
| 옷 데이터 추가 및 수정 | 사용자가 자신의 옷장에 새로운 옷을 등록하고 기존 정보를 수정할 수 있도록 했다. | Clothing Management, ClothingRepository |

## 뺀 것

| 뺀 것 | 왜 뺐나 |
|---|---|
| 실제 LLM 기반 AI 코디 추천 | 외부 AI API 연동과 추가적인 데이터 처리까지 구현하기에는 프로젝트 범위와 시간이 제한적이어서 제외했다. 현재는 미리 준비한 Mock 응답을 사용하며, AI 생성 예시임을 표시한다. |
| 회원가입 및 로그인 | 개인 계정과 인증 서버를 별도로 구축해야 하므로 이번 프로젝트의 핵심 기능인 옷장 관리와 코디 구성에 집중하기 위해 제외했다. |
| 결제 및 유료 구독 | 옷장 관리와 코디 구성이라는 핵심 목적과 직접적인 관련이 없어 제외했다. |
| Firebase 기반 백엔드 | 수업의 기술 요구사항에 따라 json-server를 사용했으며, Firebase는 사용하지 않았다. |

## 시작 템플릿에서 바꾼 것

- [x] 도메인 이름 변경: Place 중심의 기본 템플릿을 Clothing 및 Outfit 중심으로 변경
- [x] server/db.json 데이터 변경: 의류와 코디 데이터를 사용하는 구조로 변경
- [x] 화면 4 · 5 변경: Outfit Creator 및 Today & My Page 구현
- [x] 다크패턴 예시 유형 변경: 미리 체크된 선택(Preselected Checkbox) 사례와 정직한 버전 비교
- [x] AI 기능 답변 변경: 실제 LLM API 대신 Mock 응답을 사용하는 방식으로 구현
