# 로컬 MySQL 8.0 초기화 (boogilog-data #6)

**2026-12-26 이후 실행 순서 및 검증 수치는 [ENGINE_SYNC.md](ENGINE_SYNC.md)를 우선한다.** 아래 내용은 최초 초기화 당시 기록이다.

**새로운 테스트용 DB에만 실행한다. 기존 boogilog DB나 공유 서버에 실행하지 않는다.**
기존에 생성한 7개 학교 데이터 테이블을 삭제하거나 덮어쓰지 않아도 된다.

## Workbench 실행 순서
1. 기존 MySQL80 연결을 열어 새 스키마 생성: `CREATE DATABASE boogilog_dev CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;`
   이미 존재한다면 실행 중지하고 다른 새 DB 이름을 사용한다.
2. Schemas에서 boogilog_dev를 더블 클릭해 기본 스키마로 설정한다. `SELECT DATABASE();`로 확인한다.
3. File > Open SQL Script로 아래 SQL 파일을 차례로 열고 전체 실행(오류 발생 시 다음 단계 진행 금지).
   - mysql/01_schema.sql
   - mysql/02_school_seed.sql
   - demo_seed/boogilog_demo_seed.sql (기존 Git 저장소 파일)
   - mysql/03_verify.sql
   - mysql/05_hompy_columns.sql (api #19의 게시글 칸 5개 추가. 안 하면 mysql 프로필에서 서버가 안 켜짐. 이미 만든 DB에도 이것만 한 번 실행하면 됨)
4. 예상: 테이블 34개, 외래키 52개, 학과/트랙 65개, 교과 카탈로그 1,339개, 실제 분반 확인 개설 1,093건, 비교과 355건, 가상 학생 16명, 게시글 52개, 로드맵 16개, 블록 1,051개. 조건부 선수과목은 0건(후보 자동 적재 안 함).

## 생성 근거 및 검증
- 01_schema.sql은 기존 docs/erd/BOOGILOG_ERD_v1.dbml을 자동 변환했다. 테이블 생성 후 FK 제약을 추가한다.
- 02_school_seed.sql은 수정된 raw/BOOGILOG_2026_school_data.xlsx에서 생성했다. 강의시간표 분반 '있음'만 course_offerings에 적재해 API 기존 학기비교 기반 후보 기록보다 보수적이다. 대응표의 명칭 미확인 코드 및 15개 미매핑 교육과정 과목에 임의 이름·코드를 생성하지 않는다.
- 명칭 충돌은 needs_review, 단순 공백 변형은 spacing_variant. 원천 기록은 유지한다. 명칭 미확인 행 5개는 reported_name NOT NULL 때문에 학교 원본에만 남긴다.
- graduation_requirements는 API develop의 13개 규칙을 반영하되 학번별 교양필수 PENDING 유지. 성적 우수 21학점은 추가 조건(직전학기 15학점 이상 취득, F 없음)이 있으므로 엔진 검증 필요.
- 생성 시 SQLite 메모리 DB에서 PK/UNIQUE/FK 활성화 후 학교 데이터와 기존 demo_seed 전체 적재 성공. validation.json에 검증 수치 저장. **실제 MySQL 서버에서의 실행, varchar 길이/문자열 collation 및 Hibernate 스키마 검증은 아직 하지 않았다.**
- posts.tag는 확정 태그 18종 및 기존 52건 매핑이 없으므로 추가하지 않았다.
- demo_seed는 테스트 전용 공개 가상 계정이므로 실제 사용자 정보나 운영 DB와 섞지 않는다.

재생성: 저장소 루트에서 `py -m pip install openpyxl` 후 `py mysql/generate_mysql.py` (기존 ERD/시드/수정 엑셀 필요).
