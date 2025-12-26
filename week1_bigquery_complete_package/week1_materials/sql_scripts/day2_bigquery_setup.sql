-- ===============================================
-- D+2 (12/23): 빅쿼리의 이해
-- 실습 2: BigQuery 환경 구축 및 데이터 적재
-- ===============================================

-- ⚠️ 사전 준비사항:
-- 1. GCP 프로젝트 생성 (my-bigquery-project)
-- 2. BigQuery API 활성화
-- 3. 데이터셋 생성하기


-- 1. 데이터셋 생성 (콘솔에서 실행)
-- 데이터셋명: customer_service_analysis
-- 위치: US (또는 원하는 리전)
-- 기본 테이블 만료: 60일 (선택사항)


-- 2. 첫 번째 테이블 생성 및 데이터 적재
-- 2-1. 콘솔에서 CSV 파일 업로드
-- 파일: customer_service_tickets.csv
-- 테이블명: tickets
-- 스키마 자동 감지: 체크
-- OR 스키마 직접 정의:

/*
ticket_id: STRING
customer_id: STRING
category: STRING
priority: STRING
status: STRING
agent_id: STRING
created_at: TIMESTAMP
first_response_at: TIMESTAMP
resolved_at: TIMESTAMP (Nullable)
response_time_hours: INTEGER
resolution_time_hours: INTEGER (Nullable)
customer_satisfaction: INTEGER (Nullable)
reopened: STRING
*/


-- 3. 데이터 확인 기본 쿼리
-- 3-1. 테이블 전체 행 수 확인
SELECT COUNT(*) as total_tickets
FROM `customer_service_analysis.tickets`;

-- 3-2. 스키마 확인 및 샘플 데이터 조회
SELECT *
FROM `customer_service_analysis.tickets`
LIMIT 10;

-- 3-3. 각 컬럼의 데이터 타입 확인
SELECT 
  column_name,
  data_type
FROM `customer_service_analysis.INFORMATION_SCHEMA.COLUMNS`
WHERE table_name = 'tickets';


-- 4. BigQuery 아키텍처 실습
-- 4-1. 프로젝트.데이터셋.테이블 구조 이해
-- 전체 경로: `프로젝트ID.데이터셋명.테이블명`
SELECT 
  'my-bigquery-project' as project_id,
  'customer_service_analysis' as dataset_id,
  'tickets' as table_id;


-- 5. 데이터 탐색 (EDA 기초)
-- 5-1. 카테고리별 티켓 분포
SELECT 
  category,
  COUNT(*) as ticket_count,
  ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM `customer_service_analysis.tickets`), 2) as percentage
FROM `customer_service_analysis.tickets`
GROUP BY category
ORDER BY ticket_count DESC;

-- 5-2. 우선순위별 분포
SELECT 
  priority,
  COUNT(*) as count
FROM `customer_service_analysis.tickets`
GROUP BY priority
ORDER BY 
  CASE priority
    WHEN 'Critical' THEN 1
    WHEN 'High' THEN 2
    WHEN 'Medium' THEN 3
    WHEN 'Low' THEN 4
  END;

-- 5-3. 상태별 티켓 현황
SELECT 
  status,
  COUNT(*) as ticket_count
FROM `customer_service_analysis.tickets`
GROUP BY status
ORDER BY ticket_count DESC;


-- 6. 날짜/시간 데이터 다루기
-- 6-1. 일별 티켓 발생 추이
SELECT 
  DATE(created_at) as date,
  COUNT(*) as daily_tickets
FROM `customer_service_analysis.tickets`
GROUP BY date
ORDER BY date DESC
LIMIT 30;

-- 6-2. 요일별 패턴 분석
SELECT 
  FORMAT_DATE('%A', DATE(created_at)) as day_of_week,
  COUNT(*) as ticket_count
FROM `customer_service_analysis.tickets`
GROUP BY day_of_week
ORDER BY ticket_count DESC;

-- 6-3. 시간대별 티켓 발생 (업무시간 vs 비업무시간)
SELECT 
  EXTRACT(HOUR FROM created_at) as hour,
  COUNT(*) as ticket_count
FROM `customer_service_analysis.tickets`
GROUP BY hour
ORDER BY hour;


-- 7. BigQuery 성능 확인
-- 7-1. 쿼리 실행 전 예상 데이터 스캔량 확인 (콘솔 우측 상단에 표시됨)
-- 7-2. 쿼리 실행 후 실제 처리된 데이터량 확인

-- 예제: 대용량 스캔 쿼리
SELECT 
  category,
  AVG(response_time_hours) as avg_response_time
FROM `customer_service_analysis.tickets`
GROUP BY category;

-- 💡 포인트: 
-- - 처리된 바이트 수 확인
-- - 실행 시간 확인
-- - 비용 예측 (1TB당 $5 계산)


-- ===============================================
-- 🎯 실습 과제
-- ===============================================
-- 1. customers.csv와 agents.csv도 동일한 데이터셋에 적재하세요
-- 2. 월별 티켓 발생 트렌드를 분석하는 쿼리를 작성하세요
-- 3. 가장 바쁜 시간대 TOP 3를 찾아보세요

-- 과제 1 힌트: 콘솔에서 "테이블 만들기" 반복
-- 과제 2 힌트: FORMAT_DATE('%Y-%m', DATE(created_at))
-- 과제 3 힌트: EXTRACT(HOUR FROM created_at) 활용


-- ===============================================
-- 📌 BigQuery 베스트 프랙티스 (기억하세요!)
-- ===============================================
-- ✅ SELECT * 대신 필요한 컬럼만 선택
-- ✅ LIMIT으로 데이터 미리보기
-- ✅ WHERE 절로 불필요한 데이터 필터링
-- ✅ 쿼리 실행 전 예상 비용 확인
-- ✅ 테이블명은 백틱(`)으로 감싸기
