# 1주차 실습 가이드
## BigQuery 데이터 웨어하우스와 데이터 마트 - 기초

---

## 📚 목차
1. [사전 준비사항](#사전-준비사항)
2. [D+1 실습: BI획득을 위한 빅데이터 이해](#d1-실습)
3. [D+2 실습: 빅쿼리 환경 구축](#d2-실습)
4. [D+3 실습: SQL과 BigQuery SQL](#d3-실습)
5. [D+4 실습: 쿼리 최적화](#d4-실습)
6. [D+5 실습: 종합 프로젝트](#d5-실습)
7. [참고자료 및 Q&A](#참고자료)

---

## 사전 준비사항

### 1.1 GCP 계정 설정

**✅ 단계:**
1. Google 계정으로 [GCP Console](https://console.cloud.google.com) 접속
2. 새 프로젝트 생성 (예: `my-bigquery-project`)
3. BigQuery API 활성화
4. 무료 크레딧 $300 활성화 (신규 사용자)

### 1.2 필수 도구
- **웹 브라우저:** Chrome 또는 Edge 권장
- **텍스트 에디터:** VS Code, Sublime Text 등 (선택사항)
- **SQL 지식:** 기본 SELECT, WHERE, JOIN 이해

### 1.3 실습 데이터 다운로드

**제공 파일:**
- `customer_service_tickets.csv` (500 rows)
- `customers.csv` (150 rows)
- `agents.csv` (15 rows)

**다운로드 위치:** `datasets/` 폴더

---

## D+1 실습

### 2.1 학습 목표
- 빅데이터의 5V (Volume, Velocity, Variety, Veracity, Value) 이해
- BI의 개념과 중요성 파악
- 데이터 기반 의사결정 프로세스 체험

### 2.2 실습 과정

#### STEP 1: BigQuery 퍼블릭 데이터 탐색
USA Names 데이터셋을 사용하여 대용량 데이터 처리 경험

**실습 예제:**
```sql
SELECT 
  name, 
  gender, 
  SUM(number) as total
FROM `bigquery-public-data.usa_names.usa_1910_current`
WHERE year >= 2000
GROUP BY name, gender
ORDER BY total DESC
LIMIT 10;
```

#### STEP 2: 데이터 품질 체크
- NULL 값 확인
- 데이터 분포 분석
- 이상치 탐지

#### STEP 3: 비즈니스 질문을 SQL로 변환
예: "가장 인기있는 이름은?" → GROUP BY 쿼리

### 2.3 실습 과제
1. 자신의 이름이 데이터에 있는지 검색
2. 특정 년도 (예: 1990년) TOP 5 인기 이름 찾기
3. 연도별 이름 다양성 변화 분석 (DISTINCT count)

**실습 스크립트:** `sql_scripts/day1_bigdata_basics.sql`

---

## D+2 실습

### 3.1 데이터셋 생성

**콘솔에서 작업:**
1. 좌측 메뉴에서 프로젝트명 클릭
2. "데이터 세트 만들기" 클릭
3. 데이터 세트 ID: `customer_service_analysis`
4. 위치: US
5. "데이터 세트 만들기" 클릭

### 3.2 CSV 파일 업로드

**tickets 테이블 생성:**
1. 데이터 세트 클릭 → "테이블 만들기"
2. 소스: "업로드" 선택
3. 파일: `customer_service_tickets.csv` 선택
4. 테이블 이름: `tickets`
5. 스키마: "자동 감지" 체크
6. "테이블 만들기" 클릭

💡 **TIP:** `customers.csv`와 `agents.csv`도 동일한 방법으로 업로드하세요.

### 3.3 첫 번째 쿼리 실행

```sql
SELECT COUNT(*) as total_tickets
FROM `customer_service_analysis.tickets`;
```

**예상 결과:** 500 rows

### 3.4 데이터 탐색

**카테고리별 티켓 분포:**
```sql
SELECT 
  category,
  COUNT(*) as ticket_count,
  ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM `customer_service_analysis.tickets`), 2) as percentage
FROM `customer_service_analysis.tickets`
GROUP BY category
ORDER BY ticket_count DESC;
```

**실습 스크립트:** `sql_scripts/day2_bigquery_setup.sql`

---

## D+3 실습

### 4.1 SQL 기본 복습
SELECT, WHERE, GROUP BY, JOIN 실습

**예제: 카테고리별 평균 응답시간**
```sql
SELECT 
  category, 
  AVG(response_time_hours) as avg_time,
  COUNT(*) as ticket_count
FROM `customer_service_analysis.tickets`
GROUP BY category
ORDER BY avg_time DESC;
```

### 4.2 BigQuery 특화 함수

#### DATE 함수
- `DATE_TRUNC`: 날짜 단위로 자르기
- `DATE_DIFF`: 날짜 차이 계산
- `FORMAT_DATE`: 날짜 포맷팅

**예제: 월별 티켓 수**
```sql
SELECT 
  DATE_TRUNC(DATE(created_at), MONTH) as month,
  COUNT(*) as monthly_tickets
FROM `customer_service_analysis.tickets`
GROUP BY month
ORDER BY month DESC;
```

#### STRING 함수
- `CONCAT`: 문자열 결합
- `UPPER/LOWER`: 대소문자 변환
- `LENGTH`: 문자열 길이

#### 집계 함수 심화
- `COUNTIF`: 조건부 카운트
- `PERCENTILE_CONT`: 백분위수

### 4.3 윈도우 함수

**ROW_NUMBER: 행 번호 부여**
```sql
SELECT *
FROM (
  SELECT 
    ticket_id, 
    category, 
    response_time_hours,
    ROW_NUMBER() OVER (PARTITION BY category 
                       ORDER BY response_time_hours DESC) as rank
  FROM `customer_service_analysis.tickets`
)
WHERE rank <= 3;
```

**이동 평균 계산:**
```sql
SELECT 
  DATE(created_at) as date,
  COUNT(*) as daily_tickets,
  AVG(COUNT(*)) OVER (
    ORDER BY DATE(created_at) 
    ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
  ) as rolling_7day_avg
FROM `customer_service_analysis.tickets`
GROUP BY date
ORDER BY date DESC;
```

**실습 스크립트:** `sql_scripts/day3_sql_advanced.sql`

---

## D+4 실습

### 5.1 파티션 테이블 생성

```sql
CREATE TABLE `customer_service_analysis.tickets_partitioned`
PARTITION BY DATE(created_at)
CLUSTER BY category, priority
AS
SELECT * FROM `customer_service_analysis.tickets`;
```

**효과:** 스캔 데이터량 10-100배 감소!

### 5.2 WITH절 (CTE) 활용

**명확한 구조로 복잡한 쿼리 작성:**
```sql
WITH category_stats AS (
  SELECT 
    category,
    AVG(response_time_hours) as avg_response
  FROM `customer_service_analysis.tickets`
  GROUP BY category
),
overall_stats AS (
  SELECT AVG(response_time_hours) as overall_avg
  FROM `customer_service_analysis.tickets`
)
SELECT 
  cs.category,
  cs.avg_response,
  os.overall_avg,
  cs.avg_response - os.overall_avg as diff_from_avg
FROM category_stats cs
CROSS JOIN overall_stats os
ORDER BY cs.avg_response DESC;
```

### 5.3 쿼리 최적화 체크리스트
- ✅ SELECT * 대신 필요한 컬럼만 선택
- ✅ WHERE 절로 데이터 필터링
- ✅ 파티션 테이블 사용
- ✅ 클러스터링 적용
- ✅ WITH절로 중복 계산 제거
- ✅ 쿼리 실행 전 예상 비용 확인
- ✅ LIMIT으로 결과 제한

**실습 스크립트:** `sql_scripts/day4_optimization.sql`

---

## D+5 실습

### 6.1 프로젝트 개요
- **목표:** 고객 서비스 데이터 분석을 통한 만족도 향상 방안 도출
- **시간:** 7시간 (오전 3h + 오후 4h)
- **형식:** 팀 프로젝트 (2-3인 1팀)

### 6.2 오전 세션 (3시간): 데이터 적재

1. **데이터 검증** (30분)
   - 모든 테이블 정상 적재 확인
   - NULL 값 체크
   - JOIN 테스트

2. **파티션 테이블 생성** (30분)
   - 최적화된 티켓 테이블 생성
   - 성능 비교

3. **기본 통계 파악** (90분)
   - 전체 현황 대시보드
   - 카테고리별 분석
   - SLA 준수율 분석

### 6.3 오후 세션 (4시간): 심층 분석

#### 분석 과제

**📊 과제 1: 응답시간이 가장 긴 카테고리는?**
- 평균, 중앙값, 최대값 비교
- 이상치 파악
- 개선 영역 도출

**📊 과제 2: 고객 만족도가 낮은 구간 분석**
- 만족도 1-2점의 특징
- 응답시간, 재문의율 상관관계
- 개선 요인 식별

**📊 과제 3: 시간대별 티켓 발생 패턴**
- 피크 시간대 식별
- 인력 배치 최적화 방안
- 고객 행동 패턴 이해

**📊 과제 4: 재문의가 많은 문제 유형**
- 카테고리-우선순위별 재문의율
- 근본 원인 분석
- 프로세스 개선 제안

### 6.4 발표 구성 (30분)

**발표 시간:** 5분

**구성:**
1. 데이터 개요 (30초)
2. 주요 발견사항 (2분)
3. 인사이트 및 제안 (2분)
4. 사용한 SQL 기법 공유 (30초)

**평가 기준:**
- ✅ 데이터 이해도
- ✅ SQL 활용도
- ✅ 인사이트 품질
- ✅ 실행 가능성

**실습 스크립트:** `sql_scripts/day5_project.sql`

---

## 참고자료

### 7.1 공식 문서
- [BigQuery 문서](https://cloud.google.com/bigquery/docs)
- [SQL 레퍼런스](https://cloud.google.com/bigquery/docs/reference/standard-sql)
- [샘플 데이터셋](https://console.cloud.google.com/marketplace/browse?filter=solution-type:dataset)

### 7.2 문제 해결

**Q: 쿼리가 너무 느려요**  
A: 파티션 테이블 사용, WHERE 절로 데이터 필터링, 필요한 컬럼만 선택

**Q: 비용이 걱정돼요**  
A: 쿼리 실행 전 예상 비용 확인, SELECT * 자제, LIMIT 활용

**Q: 에러가 발생해요**  
A: 테이블명에 백틱(`) 사용, 컬럼명 확인, 데이터 타입 확인

**Q: JOIN이 안 돼요**  
A: JOIN 키 컬럼의 데이터 타입 일치 확인, NULL 값 체크

### 7.3 연락처
- **강사 이메일:** instructor@example.com
- **Slack 채널:** #week1-bigquery
- **오피스 아워:** 매주 금요일 14:00-15:00

---

## 📁 폴더 구조

```
week1_materials/
├── datasets/                    # 실습 데이터
│   ├── customer_service_tickets.csv
│   ├── customers.csv
│   └── agents.csv
├── sql_scripts/                 # SQL 실습 스크립트
│   ├── day1_bigdata_basics.sql
│   ├── day2_bigquery_setup.sql
│   ├── day3_sql_advanced.sql
│   ├── day4_optimization.sql
│   └── day5_project.sql
└── guides/                      # 가이드 문서
    └── week1_hands_on_guide.md
```

---

## 💡 학습 팁

1. **실습 우선:** 이론보다 직접 쿼리를 작성해보는 것이 중요합니다
2. **에러 환영:** 에러 메시지를 읽고 이해하는 것이 학습의 지름길입니다
3. **비용 관리:** 쿼리 실행 전 예상 비용을 항상 확인하세요
4. **문서 활용:** 공식 문서는 최고의 학습 자료입니다
5. **질문하기:** 막히면 바로 질문하세요 (Slack 채널 활용)

---

## ⚠️ 주의사항

1. **개인 정보:** 실습 데이터는 가상 데이터입니다. 실제 개인정보를 업로드하지 마세요
2. **비용 관리:** 무료 크레딧을 초과하지 않도록 주의하세요
3. **데이터 백업:** 중요한 쿼리는 항상 저장해두세요
4. **프로젝트 삭제:** 실습 종료 후 프로젝트를 삭제하여 비용 발생을 방지하세요

---

**Happy Learning! 🚀**
