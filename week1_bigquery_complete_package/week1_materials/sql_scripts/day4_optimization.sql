-- ===============================================
-- D+4 (12/26): 처리 성능 향상을 위한 SQL
-- 실습 4: 쿼리 최적화 & 비용 절감
-- ===============================================

-- ========== PART 1: 쿼리 최적화 기초 ==========

-- 1. 나쁜 쿼리 vs 좋은 쿼리
-- ❌ BAD: SELECT * 사용 (모든 컬럼 스캔)
SELECT *
FROM `customer_service_analysis.tickets`
WHERE category = 'Technical';

-- ✅ GOOD: 필요한 컬럼만 선택
SELECT 
  ticket_id,
  category,
  priority,
  response_time_hours
FROM `customer_service_analysis.tickets`
WHERE category = 'Technical';

-- 💰 비용 차이: SELECT * 는 약 2-3배 더 많은 데이터 스캔!


-- 2. WHERE 절 최적화
-- ❌ BAD: 함수를 컬럼에 적용 (인덱스 활용 불가)
SELECT *
FROM `customer_service_analysis.tickets`
WHERE DATE(created_at) = '2024-03-15';

-- ✅ GOOD: 범위 조건 사용
SELECT *
FROM `customer_service_analysis.tickets`
WHERE created_at >= '2024-03-15 00:00:00'
  AND created_at < '2024-03-16 00:00:00';


-- 3. LIMIT 활용으로 불필요한 데이터 스캔 방지
-- ❌ BAD: 모든 데이터 스캔 후 애플리케이션에서 제한
SELECT *
FROM `customer_service_analysis.tickets`
ORDER BY created_at DESC;

-- ✅ GOOD: BigQuery에서 LIMIT 적용
SELECT *
FROM `customer_service_analysis.tickets`
ORDER BY created_at DESC
LIMIT 100;


-- ========== PART 2: 파티셔닝 & 클러스터링 ==========

-- 4. 파티션 테이블 생성
-- 4-1. 날짜 파티션 테이블 생성 (콘솔 또는 DDL)
CREATE TABLE `customer_service_analysis.tickets_partitioned`
PARTITION BY DATE(created_at)
AS
SELECT * FROM `customer_service_analysis.tickets`;

-- 4-2. 파티션 테이블 활용 (특정 날짜만 스캔)
-- ✅ 파티션 필터링으로 스캔량 대폭 감소
SELECT 
  ticket_id,
  category,
  response_time_hours
FROM `customer_service_analysis.tickets_partitioned`
WHERE DATE(created_at) = '2024-03-15';

-- 💡 스캔량 확인: 쿼리 실행 전 우측에 예상 데이터 표시
-- 파티션 없이: 전체 테이블 스캔
-- 파티션 적용: 해당 날짜만 스캔 (10-100배 차이!)


-- 5. 클러스터링 테이블
-- 5-1. 파티션 + 클러스터링 (최고의 성능)
CREATE TABLE `customer_service_analysis.tickets_optimized`
PARTITION BY DATE(created_at)
CLUSTER BY category, priority
AS
SELECT * FROM `customer_service_analysis.tickets`;

-- 5-2. 클러스터 컬럼으로 필터링 시 성능 향상
SELECT 
  ticket_id,
  category,
  priority,
  response_time_hours
FROM `customer_service_analysis.tickets_optimized`
WHERE DATE(created_at) BETWEEN '2024-01-01' AND '2024-03-31'
  AND category = 'Technical'
  AND priority = 'High';

-- 💡 클러스터링 효과:
-- - 자주 필터링하는 컬럼을 클러스터 키로 지정
-- - 같은 값끼리 물리적으로 가깝게 저장
-- - WHERE 절에 클러스터 컬럼 사용 시 스캔량 감소


-- ========== PART 3: WITH절 (CTE) 활용 ==========

-- 6. WITH절로 쿼리 가독성 향상
-- ❌ BAD: 중첩 서브쿼리 (읽기 어려움)
SELECT 
  category,
  avg_response,
  overall_avg
FROM (
  SELECT 
    category,
    AVG(response_time_hours) as avg_response,
    (SELECT AVG(response_time_hours) FROM `customer_service_analysis.tickets`) as overall_avg
  FROM `customer_service_analysis.tickets`
  GROUP BY category
)
ORDER BY avg_response DESC;

-- ✅ GOOD: WITH절 사용 (명확한 구조)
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


-- 7. WITH절 재사용으로 중복 계산 제거
WITH daily_metrics AS (
  SELECT 
    DATE(created_at) as date,
    COUNT(*) as daily_tickets,
    AVG(response_time_hours) as avg_response_time,
    COUNTIF(status = 'Resolved') as resolved_count
  FROM `customer_service_analysis.tickets`
  GROUP BY date
)
SELECT 
  date,
  daily_tickets,
  avg_response_time,
  resolved_count,
  ROUND(resolved_count * 100.0 / daily_tickets, 2) as resolution_rate
FROM daily_metrics
ORDER BY date DESC
LIMIT 30;


-- ========== PART 4: 쿼리 실행 계획 분석 ==========

-- 8. 쿼리 실행 계획 확인
-- BigQuery 콘솔에서 쿼리 실행 후:
-- 1. "실행 세부정보" 탭 클릭
-- 2. 단계별 실행 시간 확인
-- 3. 병목 구간 식별

-- 예제: 복잡한 쿼리의 실행 계획 확인
SELECT 
  t.category,
  t.priority,
  COUNT(*) as ticket_count,
  AVG(t.response_time_hours) as avg_response,
  c.industry,
  COUNT(DISTINCT t.customer_id) as unique_customers
FROM `customer_service_analysis.tickets` t
JOIN `customer_service_analysis.customers` c
  ON t.customer_id = c.customer_id
GROUP BY t.category, t.priority, c.industry
HAVING COUNT(*) >= 5
ORDER BY ticket_count DESC;

-- 실행 계획에서 확인할 사항:
-- - 가장 오래 걸린 단계 (Stage)
-- - 스캔한 데이터 양
-- - Shuffle/Sort 작업 시간


-- ========== PART 5: 비용 최적화 실전 ==========

-- 9. 비용 계산 이해
-- BigQuery 비용: $5 per TB (처리된 데이터 기준)
-- 예시: 100GB 스캔 = $0.50

-- 9-1. 스캔량 비교 실습
-- Case 1: 전체 컬럼 스캔
SELECT *
FROM `customer_service_analysis.tickets`
WHERE category = 'Technical';
-- 예상 스캔: ~500KB

-- Case 2: 2개 컬럼만 선택
SELECT ticket_id, category
FROM `customer_service_analysis.tickets`
WHERE category = 'Technical';
-- 예상 스캔: ~100KB (80% 절감!)


-- 10. 비용 절감 베스트 프랙티스
-- 10-1. 중복 쿼리 제거 (WITH절 또는 임시 테이블)
-- ❌ BAD: 같은 집계를 여러 번 실행
SELECT AVG(response_time_hours) FROM `customer_service_analysis.tickets`;
SELECT MAX(response_time_hours) FROM `customer_service_analysis.tickets`;
SELECT MIN(response_time_hours) FROM `customer_service_analysis.tickets`;
-- 총 스캔: 3배

-- ✅ GOOD: 한 번에 집계
SELECT 
  AVG(response_time_hours) as avg_time,
  MAX(response_time_hours) as max_time,
  MIN(response_time_hours) as min_time
FROM `customer_service_analysis.tickets`;
-- 총 스캔: 1배


-- 10-2. WHERE 절로 불필요한 데이터 미리 제거
-- ❌ BAD: 전체 데이터 스캔 후 필터링
WITH all_tickets AS (
  SELECT * FROM `customer_service_analysis.tickets`
)
SELECT * FROM all_tickets WHERE category = 'Technical';

-- ✅ GOOD: WHERE 절을 최대한 일찍 적용
WITH technical_tickets AS (
  SELECT * FROM `customer_service_analysis.tickets`
  WHERE category = 'Technical'
)
SELECT * FROM technical_tickets;


-- ===============================================
-- 🎯 실습 과제
-- ===============================================

-- 과제 1: 파티션+클러스터 테이블 생성
-- - 파티션: created_at (날짜)
-- - 클러스터: agent_id, category
-- 성능 비교: 원본 테이블 vs 최적화 테이블

-- 과제 2: WITH절을 사용하여 다음 분석 수행
-- - 월별 티켓 수
-- - 월별 평균 해결시간
-- - 전월 대비 증감률
-- 힌트: LAG() 윈도우 함수 활용

-- 과제 3: 쿼리 최적화 실습
-- 아래 쿼리를 최적화하고 스캔량 차이를 확인하세요
/*
SELECT *
FROM `customer_service_analysis.tickets`
WHERE EXTRACT(YEAR FROM created_at) = 2024
  AND EXTRACT(MONTH FROM created_at) = 3;
*/


-- ===============================================
-- 💰 비용 절감 체크리스트
-- ===============================================
-- ✅ SELECT * 대신 필요한 컬럼만 선택
-- ✅ WHERE 절로 데이터 사전 필터링
-- ✅ 파티션 테이블 사용 (날짜 컬럼)
-- ✅ 클러스터링 적용 (자주 필터링하는 컬럼)
-- ✅ LIMIT으로 결과 제한
-- ✅ WITH절로 중복 계산 제거
-- ✅ 쿼리 실행 전 예상 비용 확인
-- ✅ 필요한 경우에만 ORDER BY 사용
