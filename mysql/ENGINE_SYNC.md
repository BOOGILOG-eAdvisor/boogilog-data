# 2026-12-26 배포 전 학교 시드 동기화 (#6)

검증 기준: API develop `488820c0158dc1c68a598e30a3cfd94e3b60e384`, data main `75b7fd60baf78931c9aa91dd23b9f53dbcc8e8ac`.
기존 README의 초기 검증 수치/실행 순서는 이 문서로 보완한다.

## 변경된 시드
- 2026 개설 이력: 1,093 → 1,329건. 기존 대비 추가 254건, 제외 18건. 교육과정 과목 중 두 학기 개설 기록이 모두 누락된 119과목 포함.
- 분반 있음 또는 학기비교 O + 대응표 전용 제외라는 현행 엔진 기준 적용. 분반이 확인되지 않은 기록은 기존 원천 검수 정보를 그대로 보존한다. 2027년 개설 보장이 아니다.
- UX/UI 디자인트랙 T031 연결 23행. 전선(상호) 1행도 엔진 기준 전선으로 정규화.
- 졸업요건 13 → 24행. 심화전공 78학점(3/15/60)과 창의융합대학 T046/T047/T048 예외(3/21/54), 성적 우수 최소 15학점 조건.
- 카탈로그: API 1,298개와 이름/상태까지 일치. 원천 및 시연 FK 보존을 위해 별도 41개 원천 코드 유지(엔진 개설 이력에는 미포함).
- 학교 확인 전 전기·전필 초과분이나 중복 전공기초 인정 규칙을 확정하지 않음. 교필 학번별 규칙 PENDING, 선수과목 0건 유지. 영상엔터테인먼트학과 미확인 15개 코드는 생성하지 않음.

학교 공식 근거: https://www.hansung.ac.kr/hansung/6217/subview.do (130/31/78/800), https://www.hansung.ac.kr/hansung/6218/subview.do (융합 및 심화전공).

## 새 DB 초기화
기존 데이터베이스를 DROP하거나 school_seed를 중복 실행하지 않는다. 새로운 비어 있는 테스트 DB에만 아래 순서대로 실행:
1. mysql/01_schema.sql
2. mysql/02_school_seed.sql
3. demo_seed/boogilog_demo_seed.sql
4. mysql/04_align_api_types.sql
5. mysql/05_hompy_columns.sql (data #8의 별도 PR 승인/병합 필요)
6. mysql/03_verify.sql 및 mysql/06_verify_engine_sync.sql

예상: 34 테이블, 65 학과/트랙, 1339 카탈로그, 1401 원천 기록, 1329 개설, 597 교육과정, T031 23행, 355 비교과, 24 규칙, 가상 계정 16명, 게시글 52개, 로드맵 16개, 블록 1051개, 고아 개설 0. 선수과목 0.

## 재생성 및 비교
저장소 루트에서:
```powershell
py -m pip install openpyxl
py mysql/generate_mysql.py
py mysql/check_engine_parity.py ../boogilog-api/src/main/resources/data.sql
```
검수본 및 시연 데이터 SQLite 관계 검증 통과. API 6개 학교 테이블의 정책 필드 비교 통과. 원천 row 번호/메타데이터와 카탈로그 확장 41개를 제외한다. 실제 MySQL 8.0에서의 실행 및 최신 Spring Boot validate/로그인 테스트는 별도로 필요하다.
