-- ===============================================
-- D+3 (12/24): SQL과 BigQuery SQL
-- 실습 3: SQL 기본 & BigQuery 특화 함수
-- ===============================================

-- ========== PART 1: SQL 기본 복습 ==========

-- 1. SELECT 기본
SELECT 
  ticket_id,
  category,
  priority,
  status
FROM `customer_service_analysis.tickets`
LIMIT 20;


-- 2. WHERE 조건 필터링
-- 2-1. 단일 조건
SELECT *
FROM `customer_service_analysis.tickets`
WHERE priority = 'Critical';

-- 2-2. 다중 조건 (AND)
SELECT *
FROM `customer_service_analysis.tickets`
WHERE priority = 'Critical' 
  AND status = 'Pending';

-- 2-3. 다중 조건 (OR)
SELECT *
FROM `customer_service_analysis.tickets`
WHERE category = 'Technical' 
  OR category = 'Billing';

-- 2-4. IN 연산자
SELECT *
FROM `customer_service_analysis.tickets`
WHERE category IN ('Technical', 'Billing', 'Account');


-- 3. GROUP BY 집계
-- 3-1. 카테고리별 평균 응답시간
SELECT 
  category,
  AVG(response_time_hours) as avg_response_time,
  COUNT(*) as ticket_count
FROM `customer_service_analysis.tickets`
GROUP BY category
ORDER BY avg_response_time DESC;

-- 3-2. 담당자별 처리 티켓 수
SELECT 
  agent_id,
  COUNT(*) as tickets_handled,
  AVG(customer_satisfaction) as avg_satisfaction
FROM `customer_service_analysis.tickets`
WHERE customer_satisfaction IS NOT NULL
GROUP BY agent_id
ORDER BY tickets_handled DESC;


-- 4. HAVING (집계 결과 필터링)
-- 티켓을 20개 이상 처리한 담당자만
SELECT 
  agent_id,
  COUNT(*) as tickets_handled
FROM `customer_service_analysis.tickets`
GROUP BY agent_id
HAVING COUNT(*) >= 20
ORDER BY tickets_handled DESC;


-- 5. JOIN (테이블 결합)
-- 5-1. 티켓과 고객 정보 결합
SELECT 
  t.ticket_id,
  t.category,
  c.customer_name,
  c.industry,
  c.tier
FROM `customer_service_analysis.tickets` t
JOIN `customer_service_analysis.customers` c
  ON t.customer_id = c.customer_id
LIMIT 100;

-- 5-2. 담당자 정보 포함
SELECT 
  t.ticket_id,
  t.category,
  a.agent_name,
  a.team,
  t.response_time_hours
FROM `customer_service_analysis.tickets` t
JOIN `customer_service_analysis.agents` a
  ON t.agent_id = a.agent_id
WHERE t.response_time_hours > 24
ORDER BY t.response_time_hours DESC;


-- ========== PART 2: BigQuery 특화 함수 ==========

-- 6. DATE 함수
-- 6-1. DATE_TRUNC (날짜 단위로 자르기)
SELECT 
  DATE_TRUNC(DATE(created_at), MONTH) as month,
  COUNT(*) as monthly_tickets
FROM `customer_service_analysis.tickets`
GROUP BY month
ORDER BY month DESC;

-- 6-2. DATE_DIFF (날짜 차이 계산)
SELECT 
  ticket_id,
  DATE(created_at) as created_date,
  DATE(resolved_at) as resolved_date,
  DATE_DIFF(DATE(resolved_at), DATE(created_at), DAY) as days_to_resolve
FROM `customer_service_analysis.tickets`
WHERE resolved_at IS NOT NULL
ORDER BY days_to_resolve DESC
LIMIT 20;

-- 6-3. FORMAT_DATE (날짜 포맷팅)
SELECT 
  FORMAT_DATE('%Y-%m', DATE(created_at)) as year_month,
  FORMAT_DATE('%B %Y', DATE(created_at)) as month_name,
  COUNT(*) as tickets
FROM `customer_service_analysis.tickets`
GROUP BY year_month, month_name
ORDER BY year_month DESC;


-- 7. STRING 함수
-- 7-1. CONCAT (문자열 결합)
SELECT 
  ticket_id,
  CONCAT(category, ' - ', priority) as ticket_type,
  status
FROM `customer_service_analysis.tickets`
LIMIT 20;

-- 7-2. UPPER/LOWER (대소문자 변환)
SELECT 
  UPPER(category) as category_upper,
  LOWER(status) as status_lower
FROM `customer_service_analysis.tickets`
LIMIT 10;

-- 7-3. LENGTH (문자열 길이)
SELECT 
  ticket_id,
  LENGTH(ticket_id) as id_length
FROM `customer_service_analysis.tickets`
LIMIT 10;


-- 8. 집계 함수 심화
-- 8-1. COUNTIF (조건부 카운트)
SELECT 
  category,
  COUNT(*) as total_tickets,
  COUNTIF(status = 'Resolved') as resolved_tickets,
  COUNTIF(status = 'Pending') as pending_tickets,
  COUNTIF(reopened = 'Yes') as reopened_tickets
FROM `customer_service_analysis.tickets`
GROUP BY category;

-- 8-2. AVG, MIN, MAX
SELECT 
  category,
  AVG(response_time_hours) as avg_response,
  MIN(response_time_hours) as min_response,
  MAX(response_time_hours) as max_response,
  STDDEV(response_time_hours) as stddev_response
FROM `customer_service_analysis.tickets`
GROUP BY category;


-- ========== PART 3: 윈도우 함수 ==========

-- 9. ROW_NUMBER (행 번호 부여)
SELECT 
  ticket_id,
  category,
  response_time_hours,
  ROW_NUMBER() OVER (PARTITION BY category ORDER BY response_time_hours) as row_num
FROM `customer_service_analysis.tickets`
LIMIT 50;

-- 9-1. 카테고리별 TOP 3 느린 응답
SELECT *
FROM (
  SELECT 
    ticket_id,
    category,
    response_time_hours,
    ROW_NUMBER() OVER (PARTITION BY category ORDER BY response_time_hours DESC) as rank
  FROM `customer_service_analysis.tickets`
)
WHERE rank <= 3;


-- 10. RANK (동일 순위 고려)
SELECT 
  agent_id,
  COUNT(*) as tickets_handled,
  RANK() OVER (ORDER BY COUNT(*) DESC) as agent_rank
FROM `customer_service_analysis.tickets`
GROUP BY agent_id;


-- 11. 이동 평균 (분석 고급)
SELECT 
  DATE(created_at) as date,
  COUNT(*) as daily_tickets,
  AVG(COUNT(*)) OVER (
    ORDER BY DATE(created_at) 
    ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
  ) as rolling_7day_avg
FROM `customer_service_analysis.tickets`
GROUP BY date
ORDER BY date DESC
LIMIT 30;


-- 12. LAG/LEAD (이전/다음 행 참조)
SELECT 
  DATE(created_at) as date,
  COUNT(*) as daily_tickets,
  LAG(COUNT(*)) OVER (ORDER BY DATE(created_at)) as prev_day_tickets,
  COUNT(*) - LAG(COUNT(*)) OVER (ORDER BY DATE(created_at)) as day_over_day_change
FROM `customer_service_analysis.tickets`
GROUP BY date
ORDER BY date DESC
LIMIT 30;


-- ===============================================
-- 🎯 실습 과제
-- ===============================================

-- 과제 1: 각 카테고리별로 고객 만족도가 가장 높은 티켓 TOP 5 찾기
-- 힌트: ROW_NUMBER() OVER (PARTITION BY category ORDER BY customer_satisfaction DESC)

-- 과제 2: 주간 티켓 발생 트렌드 분석 (주 단위로 집계)
-- 힌트: DATE_TRUNC(DATE(created_at), WEEK)

-- 과제 3: 담당자별 평균 해결시간과 전체 평균 비교
-- 힌트: AVG() OVER () 사용

-- 예시 답안:
/*
-- 과제 1
SELECT *
FROM (
  SELECT 
    ticket_id,
    category,
    customer_satisfaction,
    ROW_NUMBER() OVER (PARTITION BY category ORDER BY customer_satisfaction DESC) as rank
  FROM `customer_service_analysis.tickets`
  WHERE customer_satisfaction IS NOT NULL
)
WHERE rank <= 5;
*/


-- ===============================================
-- 💡 학습 포인트
-- ===============================================
-- ✅ 표준 SQL과 BigQuery SQL의 차이점 이해
-- ✅ DATE 함수로 시계열 분석 수행
-- ✅ 윈도우 함수로 고급 순위/이동평균 계산
-- ✅ COUNTIF로 조건부 집계 간소화
-- ✅ JOIN으로 다중 테이블 분석
