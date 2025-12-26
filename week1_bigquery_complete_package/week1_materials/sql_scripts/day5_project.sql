-- ===============================================
-- D+5 (12/27): 종합 실습 Day
-- 프로젝트 1: 고객 서비스 데이터 분석
-- ===============================================

-- 📋 프로젝트 개요
-- 목표: 고객 서비스 데이터를 분석하여 고객 만족도 향상 방안 도출
-- 데이터: customer_service_tickets, customers, agents
-- 시간: 7시간 (오전 3시간 + 오후 4시간)
-- 형식: 팀 프로젝트 (2-3인 1팀)


-- ========== 오전 세션 (3시간): 데이터 적재 ==========

-- STEP 1: 데이터셋 확인 및 검증 (30분)
-- 1-1. 모든 테이블이 정상 적재되었는지 확인
SELECT 
  'tickets' as table_name, 
  COUNT(*) as row_count 
FROM `customer_service_analysis.tickets`
UNION ALL
SELECT 
  'customers', 
  COUNT(*) 
FROM `customer_service_analysis.customers`
UNION ALL
SELECT 
  'agents', 
  COUNT(*) 
FROM `customer_service_analysis.agents`;

-- 1-2. 데이터 품질 체크
-- NULL 값 확인
SELECT 
  COUNTIF(ticket_id IS NULL) as null_ticket_id,
  COUNTIF(customer_id IS NULL) as null_customer_id,
  COUNTIF(agent_id IS NULL) as null_agent_id,
  COUNTIF(resolved_at IS NULL) as null_resolved_at,
  COUNT(*) as total_rows
FROM `customer_service_analysis.tickets`;

-- 1-3. JOIN 테스트 (관계 확인)
SELECT 
  COUNT(DISTINCT t.ticket_id) as total_tickets,
  COUNT(DISTINCT t.customer_id) as unique_customers_in_tickets,
  COUNT(DISTINCT c.customer_id) as unique_customers_in_master,
  COUNT(DISTINCT t.agent_id) as unique_agents_in_tickets,
  COUNT(DISTINCT a.agent_id) as unique_agents_in_master
FROM `customer_service_analysis.tickets` t
LEFT JOIN `customer_service_analysis.customers` c
  ON t.customer_id = c.customer_id
LEFT JOIN `customer_service_analysis.agents` a
  ON t.agent_id = a.agent_id;


-- STEP 2: 파티션 테이블 생성 (30분)
-- 2-1. 최적화된 티켓 테이블 생성
CREATE OR REPLACE TABLE `customer_service_analysis.tickets_partitioned`
PARTITION BY DATE(created_at)
CLUSTER BY category, priority, agent_id
AS
SELECT * FROM `customer_service_analysis.tickets`;

-- 2-2. 성능 비교
-- 원본 테이블 쿼리
SELECT category, COUNT(*) 
FROM `customer_service_analysis.tickets`
WHERE DATE(created_at) = '2024-03-15'
GROUP BY category;

-- 최적화 테이블 쿼리 (스캔량 확인!)
SELECT category, COUNT(*) 
FROM `customer_service_analysis.tickets_partitioned`
WHERE DATE(created_at) = '2024-03-15'
GROUP BY category;


-- STEP 3: 기본 통계 파악 (90분)
-- 3-1. 전체 현황 대시보드용 쿼리
WITH overview_stats AS (
  SELECT 
    COUNT(*) as total_tickets,
    COUNT(DISTINCT customer_id) as unique_customers,
    COUNT(DISTINCT agent_id) as active_agents,
    COUNTIF(status = 'Resolved') as resolved_tickets,
    COUNTIF(status = 'Pending') as pending_tickets,
    AVG(response_time_hours) as avg_response_time,
    AVG(CASE WHEN resolved_at IS NOT NULL 
        THEN resolution_time_hours END) as avg_resolution_time,
    AVG(customer_satisfaction) as avg_satisfaction
  FROM `customer_service_analysis.tickets_partitioned`
)
SELECT * FROM overview_stats;

-- 3-2. 카테고리별 상세 분석
SELECT 
  category,
  COUNT(*) as ticket_count,
  ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) as pct_of_total,
  AVG(response_time_hours) as avg_response_time,
  AVG(resolution_time_hours) as avg_resolution_time,
  AVG(customer_satisfaction) as avg_satisfaction,
  COUNTIF(reopened = 'Yes') as reopened_count,
  ROUND(COUNTIF(reopened = 'Yes') * 100.0 / COUNT(*), 2) as reopen_rate
FROM `customer_service_analysis.tickets_partitioned`
GROUP BY category
ORDER BY ticket_count DESC;

-- 3-3. 우선순위별 SLA 준수율 분석
-- 가정: Critical(4h), High(8h), Medium(24h), Low(48h)
SELECT 
  priority,
  COUNT(*) as total_tickets,
  COUNTIF(
    CASE priority
      WHEN 'Critical' THEN response_time_hours <= 4
      WHEN 'High' THEN response_time_hours <= 8
      WHEN 'Medium' THEN response_time_hours <= 24
      WHEN 'Low' THEN response_time_hours <= 48
    END
  ) as sla_met,
  ROUND(
    COUNTIF(
      CASE priority
        WHEN 'Critical' THEN response_time_hours <= 4
        WHEN 'High' THEN response_time_hours <= 8
        WHEN 'Medium' THEN response_time_hours <= 24
        WHEN 'Low' THEN response_time_hours <= 48
      END
    ) * 100.0 / COUNT(*), 2
  ) as sla_compliance_rate
FROM `customer_service_analysis.tickets_partitioned`
GROUP BY priority
ORDER BY 
  CASE priority
    WHEN 'Critical' THEN 1
    WHEN 'High' THEN 2
    WHEN 'Medium' THEN 3
    WHEN 'Low' THEN 4
  END;


-- ========== 오후 세션 (4시간): 심층 분석 ==========

-- STEP 4: 분석 과제 수행 (90분)

-- 📊 과제 1: 응답시간이 가장 긴 카테고리는?
SELECT 
  category,
  AVG(response_time_hours) as avg_response,
  PERCENTILE_CONT(response_time_hours, 0.5) OVER (PARTITION BY category) as median_response,
  MAX(response_time_hours) as max_response,
  COUNT(*) as ticket_count
FROM `customer_service_analysis.tickets_partitioned`
GROUP BY category
ORDER BY avg_response DESC;

-- 💡 인사이트 힌트:
-- - 평균이 높은 카테고리 식별
-- - Median과 비교하여 이상치 파악
-- - 개선이 필요한 영역 도출


-- 📊 과제 2: 고객 만족도가 낮은 구간 분석
WITH satisfaction_analysis AS (
  SELECT 
    customer_satisfaction,
    COUNT(*) as count,
    AVG(response_time_hours) as avg_response_time,
    AVG(resolution_time_hours) as avg_resolution_time,
    COUNTIF(reopened = 'Yes') as reopened_count
  FROM `customer_service_analysis.tickets_partitioned`
  WHERE customer_satisfaction IS NOT NULL
  GROUP BY customer_satisfaction
)
SELECT 
  customer_satisfaction,
  count,
  ROUND(count * 100.0 / SUM(count) OVER (), 2) as pct_of_total,
  ROUND(avg_response_time, 2) as avg_response_time,
  ROUND(avg_resolution_time, 2) as avg_resolution_time,
  reopened_count,
  ROUND(reopened_count * 100.0 / count, 2) as reopen_rate
FROM satisfaction_analysis
ORDER BY customer_satisfaction;

-- 💡 분석 포인트:
-- - 만족도 1-2점의 특징 (응답시간, 재문의율)
-- - 만족도 4-5점과의 차이점
-- - 개선 가능한 요인 식별


-- 📊 과제 3: 시간대별 티켓 발생 패턴
SELECT 
  EXTRACT(HOUR FROM created_at) as hour,
  COUNT(*) as ticket_count,
  AVG(response_time_hours) as avg_response_time,
  ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) as pct_of_total
FROM `customer_service_analysis.tickets_partitioned`
GROUP BY hour
ORDER BY hour;

-- 💡 활용 방안:
-- - 피크 시간대 인력 배치 최적화
-- - 비업무시간 자동 응답 시스템 도입 검토
-- - 고객 행동 패턴 이해


-- 📊 과제 4: 재문의가 많은 문제 유형
SELECT 
  category,
  priority,
  COUNT(*) as total_tickets,
  COUNTIF(reopened = 'Yes') as reopened_tickets,
  ROUND(COUNTIF(reopened = 'Yes') * 100.0 / COUNT(*), 2) as reopen_rate,
  AVG(CASE WHEN reopened = 'Yes' THEN response_time_hours END) as avg_response_reopened
FROM `customer_service_analysis.tickets_partitioned`
GROUP BY category, priority
HAVING COUNT(*) >= 10
ORDER BY reopen_rate DESC
LIMIT 20;


-- STEP 5: 담당자 및 팀 성과 분석 (60분)

-- 5-1. 담당자 성과 종합
SELECT 
  a.agent_id,
  a.agent_name,
  a.team,
  a.specialization,
  COUNT(*) as tickets_handled,
  AVG(t.response_time_hours) as avg_response_time,
  AVG(t.resolution_time_hours) as avg_resolution_time,
  AVG(t.customer_satisfaction) as avg_satisfaction,
  COUNTIF(t.reopened = 'Yes') as reopened_count,
  ROUND(COUNTIF(t.reopened = 'Yes') * 100.0 / COUNT(*), 2) as reopen_rate
FROM `customer_service_analysis.tickets_partitioned` t
JOIN `customer_service_analysis.agents` a
  ON t.agent_id = a.agent_id
WHERE t.customer_satisfaction IS NOT NULL
GROUP BY 
  a.agent_id, 
  a.agent_name, 
  a.team, 
  a.specialization
HAVING COUNT(*) >= 10
ORDER BY avg_satisfaction DESC;

-- 5-2. 팀별 비교
SELECT 
  a.team,
  COUNT(DISTINCT a.agent_id) as agent_count,
  COUNT(*) as total_tickets,
  AVG(t.response_time_hours) as avg_response_time,
  AVG(t.customer_satisfaction) as avg_satisfaction
FROM `customer_service_analysis.tickets_partitioned` t
JOIN `customer_service_analysis.agents` a
  ON t.agent_id = a.agent_id
GROUP BY a.team
ORDER BY avg_satisfaction DESC;


-- STEP 6: 고객 세그먼트별 분석 (60분)

-- 6-1. 고객 등급(Tier)별 서비스 품질
SELECT 
  c.tier,
  COUNT(DISTINCT c.customer_id) as customer_count,
  COUNT(*) as total_tickets,
  ROUND(COUNT(*) * 1.0 / COUNT(DISTINCT c.customer_id), 2) as tickets_per_customer,
  AVG(t.response_time_hours) as avg_response_time,
  AVG(t.customer_satisfaction) as avg_satisfaction
FROM `customer_service_analysis.tickets_partitioned` t
JOIN `customer_service_analysis.customers` c
  ON t.customer_id = c.customer_id
GROUP BY c.tier
ORDER BY 
  CASE c.tier
    WHEN 'Platinum' THEN 1
    WHEN 'Gold' THEN 2
    WHEN 'Silver' THEN 3
    WHEN 'Bronze' THEN 4
  END;

-- 6-2. 산업별 문제 유형 패턴
SELECT 
  c.industry,
  t.category,
  COUNT(*) as ticket_count,
  AVG(t.response_time_hours) as avg_response_time
FROM `customer_service_analysis.tickets_partitioned` t
JOIN `customer_service_analysis.customers` c
  ON t.customer_id = c.customer_id
GROUP BY c.industry, t.category
HAVING COUNT(*) >= 5
ORDER BY c.industry, ticket_count DESC;


-- STEP 7: 최종 인사이트 정리 및 발표 준비 (60분)

-- 7-1. Executive Summary용 핵심 지표
WITH key_metrics AS (
  SELECT 
    'Total Tickets' as metric,
    CAST(COUNT(*) AS STRING) as value
  FROM `customer_service_analysis.tickets_partitioned`
  
  UNION ALL
  
  SELECT 
    'Avg Response Time (hours)',
    CAST(ROUND(AVG(response_time_hours), 2) AS STRING)
  FROM `customer_service_analysis.tickets_partitioned`
  
  UNION ALL
  
  SELECT 
    'Resolution Rate (%)',
    CAST(ROUND(COUNTIF(status = 'Resolved') * 100.0 / COUNT(*), 2) AS STRING)
  FROM `customer_service_analysis.tickets_partitioned`
  
  UNION ALL
  
  SELECT 
    'Avg Customer Satisfaction',
    CAST(ROUND(AVG(customer_satisfaction), 2) AS STRING)
  FROM `customer_service_analysis.tickets_partitioned`
  WHERE customer_satisfaction IS NOT NULL
)
SELECT * FROM key_metrics;


-- ===============================================
-- 📊 발표 자료 구성 가이드
-- ===============================================
-- 1. 데이터 개요 (30초)
--    - 티켓 수, 고객 수, 기간
-- 2. 주요 발견사항 (2분)
--    - 응답시간 분석 결과
--    - 고객 만족도 인사이트
--    - 문제 영역 식별
-- 3. 개선 제안 (2분)
--    - 데이터 기반 액션 아이템
--    - 예상 효과
--    - 우선순위
-- 4. 사용한 SQL 기법 공유 (30초)


-- ===============================================
-- ✅ 평가 체크리스트
-- ===============================================
-- □ 데이터를 정확히 이해했는가?
-- □ SQL 쿼리가 효율적으로 작성되었는가?
-- □ 분석 결과가 비즈니스 질문에 답하는가?
-- □ 인사이트가 실행 가능한가?
-- □ 발표가 명확하고 간결한가?
