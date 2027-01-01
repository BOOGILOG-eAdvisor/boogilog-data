# v2 시안 가짜 데이터 (#12)

## 실행 순서
기존 순서(01 → 02 → demo_seed → 04 → 05) 다음에 실행

1. `07_v2_tables_draft.sql`: 새 테이블·컬럼 확정 (#10)
2. `08_v2_seed.sql`: 가짜 데이터
3. `09_v2_verify.sql`: 개수 확인

다시 만들기: `python demo_seed/v2/gen_v2_seed.py`

## 들어간 것
| 테이블 | 행 | 내용 |
| --- | --- | --- |
| questions | 11 | 질문함 Q/A (답변 전 4) |
| notifications | 12 | 헤더 알림 (1번 김한성 7개, 안 읽음 3) |
| goals | 8 | 목표·마감일·진행률 |
| academic_calendar | 7 | 2027-01 ~ 02 학사일정 |
| extracurricular_programs | +2 | 5P 영상 프로그램 F001, F002 |
| career_assessments | +9 | HS진로개발진단 T점수 5, 고용24 흥미유형 4 |

## 바뀐 것
- 관리자 계정 추가: admin@example.com / demo1234 (users 100번, role ADMIN)
- roadmap_badges 테이블 초안 추가 (관리자 추천 로드맵 표시)
- users 이름 시안과 맞춤: 1 김한성, 2 이도윤, 3 최지우, 4 강태오, 6 정하린, 7 윤서아
- student_profiles: 16명 성별·흥미유형·소개, 일부 BGM
- user_privacy_settings: 1번 항목별 공개, 5·9·11번 별명 표시
- extracurricular_programs 방식: 이름에 '온라인' 들어간 것 ONLINE, 시안에 나오는 8개는 방식·모집 기간·정원 입력, 나머지 NULL(미확인)

## 확인
- MariaDB 10.11에서 01 ~ 09 전부 실행 확인 (collation만 바꿔서)
- 실제 MySQL 8 서버 실행은 아직 안 함
- 비교과 전체 355 → 357 (03_verify 기대값 달라짐)

## 주의
- 전부 시연용 가상 데이터
- 학사일정 날짜, 비교과 모집 기간·정원은 학교 공지 확인 전 값


## 2027-01-01 Railway 검증
- MySQL 8 복제 DB 및 운영 DB에서 07, 08, 09 실행 성공
- 진행률, 날짜, 공개 설정 및 비교과 데이터 제약조건 추가
- 미확인 알림 조회 인덱스 추가
- 배포용 관리자 비밀번호는 별도로 생성하고 저장소에 포함하지 않음
