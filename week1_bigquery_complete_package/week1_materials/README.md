# 1주차 BigQuery 실습 자료 패키지

## 📦 패키지 구성

이 패키지는 **BigQuery 데이터 웨어하우스와 데이터 마트 기초** 1주차 과정의 완전한 실습 자료입니다.

### 📂 폴더 구조

```
week1_materials/
│
├── README.md                           # 이 파일
│
├── datasets/                           # 실습 데이터셋
│   ├── customer_service_tickets.csv   # 고객 서비스 티켓 (500 rows)
│   ├── customers.csv                  # 고객 정보 (150 rows)
│   └── agents.csv                     # 담당자 정보 (15 rows)
│
├── sql_scripts/                       # 일자별 SQL 실습 스크립트
│   ├── day1_bigdata_basics.sql       # D+1: BI와 빅데이터 이해
│   ├── day2_bigquery_setup.sql       # D+2: BigQuery 환경 구축
│   ├── day3_sql_advanced.sql         # D+3: SQL & 윈도우 함수
│   ├── day4_optimization.sql         # D+4: 쿼리 최적화
│   └── day5_project.sql              # D+5: 종합 프로젝트
│
└── guides/                            # 실습 가이드 문서
    └── week1_hands_on_guide.md       # 상세 실습 가이드
```

---

## 🚀 빠른 시작 가이드

### 1단계: 사전 준비
1. [GCP Console](https://console.cloud.google.com)에서 계정 생성
2. 새 프로젝트 생성
3. BigQuery API 활성화

### 2단계: 데이터 업로드
1. BigQuery에서 `customer_service_analysis` 데이터셋 생성
2. `datasets/` 폴더의 CSV 파일 3개를 차례로 업로드
   - customer_service_tickets.csv → tickets 테이블
   - customers.csv → customers 테이블
   - agents.csv → agents 테이블

### 3단계: SQL 실습 시작
- 각 일자별로 `sql_scripts/` 폴더의 스크립트를 따라가세요
- BigQuery 콘솔의 쿼리 에디터에서 실행

### 4단계: 상세 가이드 참고
- `guides/week1_hands_on_guide.md`에서 단계별 상세 설명 확인

---

## 📊 데이터셋 설명

### customer_service_tickets.csv
고객 서비스 티켓 데이터 (500 rows)

| 컬럼명 | 타입 | 설명 |
|--------|------|------|
| ticket_id | STRING | 티켓 고유 ID |
| customer_id | STRING | 고객 ID |
| category | STRING | 티켓 카테고리 (Technical, Billing 등) |
| priority | STRING | 우선순위 (Critical, High, Medium, Low) |
| status | STRING | 처리 상태 (Resolved, Pending, Escalated) |
| agent_id | STRING | 담당자 ID |
| created_at | TIMESTAMP | 생성 일시 |
| first_response_at | TIMESTAMP | 첫 응답 일시 |
| resolved_at | TIMESTAMP | 해결 일시 |
| response_time_hours | INTEGER | 응답 소요 시간 (시간) |
| resolution_time_hours | INTEGER | 해결 소요 시간 (시간) |
| customer_satisfaction | INTEGER | 고객 만족도 (1-5점) |
| reopened | STRING | 재문의 여부 (Yes/No) |

### customers.csv
고객 기본 정보 (150 rows)

| 컬럼명 | 타입 | 설명 |
|--------|------|------|
| customer_id | STRING | 고객 ID |
| customer_name | STRING | 고객사명 |
| industry | STRING | 산업군 |
| tier | STRING | 고객 등급 (Bronze, Silver, Gold, Platinum) |
| region | STRING | 지역 |
| signup_date | DATE | 가입일 |
| monthly_value | INTEGER | 월 구독료 |

### agents.csv
담당자 정보 (15 rows)

| 컬럼명 | 타입 | 설명 |
|--------|------|------|
| agent_id | STRING | 담당자 ID |
| agent_name | STRING | 담당자명 |
| team | STRING | 소속 팀 |
| specialization | STRING | 전문 분야 |
| hire_date | DATE | 입사일 |
| avg_satisfaction_score | FLOAT | 평균 만족도 점수 |

---

## 📅 5일 학습 로드맵

### D+1 (12/22): BI획득을 위한 빅데이터 이해
- 빅데이터 5V 학습
- BigQuery 퍼블릭 데이터 탐색
- 데이터 품질 체크
- **실습 파일:** `day1_bigdata_basics.sql`

### D+2 (12/23): 빅쿼리 환경 구축
- GCP 프로젝트 설정
- 데이터셋 및 테이블 생성
- CSV 파일 업로드
- 기본 쿼리 작성
- **실습 파일:** `day2_bigquery_setup.sql`

### D+3 (12/24): SQL과 BigQuery SQL
- SQL 기본 복습
- BigQuery 특화 함수 (DATE, STRING, ARRAY)
- 윈도우 함수 (ROW_NUMBER, RANK, LAG/LEAD)
- 이동 평균 계산
- **실습 파일:** `day3_sql_advanced.sql`

### D+4 (12/26): 쿼리 최적화
- 파티셔닝과 클러스터링
- WITH절 (CTE) 활용
- 쿼리 실행 계획 분석
- 비용 최적화 기법
- **실습 파일:** `day4_optimization.sql`

### D+5 (12/27): 종합 프로젝트 ⭐
- 고객 서비스 데이터 심층 분석
- 4가지 분석 과제 수행
- 인사이트 도출
- 팀 발표 (5분)
- **실습 파일:** `day5_project.sql`

---

## 💡 학습 팁

1. **단계적 학습:** 각 일자별로 순서대로 진행하세요
2. **직접 실습:** 예제 코드를 복사-붙여넣기만 하지 말고 직접 타이핑해보세요
3. **에러 경험:** 에러를 두려워하지 말고 다양하게 시도해보세요
4. **비용 확인:** 쿼리 실행 전 항상 예상 비용을 확인하세요
5. **공식 문서:** 막히면 BigQuery 공식 문서를 참고하세요

---

## ⚠️ 주의사항

### 비용 관리
- 무료 크레딧 $300 내에서 실습 가능
- 쿼리 실행 전 예상 비용 확인 (콘솔 우측 상단)
- SELECT * 대신 필요한 컬럼만 선택
- LIMIT으로 결과 제한

### 데이터 보안
- 제공된 데이터는 모두 가상 데이터
- 실제 개인정보나 회사 데이터 업로드 금지
- 실습 종료 후 프로젝트 삭제 권장

---

## 🤝 도움말

### 문제 해결
- **쿼리 에러:** 에러 메시지를 자세히 읽어보세요 (테이블명, 컬럼명 오타 확인)
- **느린 성능:** 파티션 테이블 사용, WHERE 절 추가
- **비용 초과 우려:** LIMIT 사용, SELECT * 자제

### 추가 자료
- [BigQuery 공식 문서](https://cloud.google.com/bigquery/docs)
- [SQL 레퍼런스](https://cloud.google.com/bigquery/docs/reference/standard-sql)
- [샘플 쿼리 모음](https://github.com/GoogleCloudPlatform/bigquery-utils)

### 연락처
- **강사:** instructor@example.com
- **Slack:** #week1-bigquery
- **오피스 아워:** 매주 금요일 14:00-15:00

---

## 📈 학습 목표 달성 체크리스트

### 이론 이해
- [ ] 빅데이터 5V 설명 가능
- [ ] BI와 데이터 웨어하우스 차이 이해
- [ ] BigQuery 아키텍처 이해

### 실습 역량
- [ ] GCP 프로젝트 및 BigQuery 환경 구축
- [ ] CSV 파일 업로드 및 테이블 생성
- [ ] 기본 SQL 쿼리 작성 (SELECT, WHERE, GROUP BY, JOIN)
- [ ] BigQuery 특화 함수 활용 (DATE, STRING)
- [ ] 윈도우 함수 사용 (ROW_NUMBER, RANK)
- [ ] 파티션 테이블 생성 및 활용
- [ ] 쿼리 최적화 기법 적용

### 프로젝트
- [ ] 데이터 분석 과제 4개 완료
- [ ] 인사이트 도출 및 문서화
- [ ] 발표 자료 준비 및 발표

---

## 📜 라이센스

이 실습 자료는 교육 목적으로만 사용 가능합니다.
상업적 사용 시 사전 승인이 필요합니다.

---

**Happy Learning! 🚀**

1주차 과정을 성공적으로 마치시길 바랍니다!
