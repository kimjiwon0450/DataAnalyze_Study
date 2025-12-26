-- ===============================================
-- D+1 (12/22): BI획득을 위한 빅데이터 이해
-- 실습 1: BigQuery 퍼블릭 데이터 탐색
-- ===============================================

-- 1. 샘플 데이터셋 확인하기
-- BigQuery의 공개 데이터셋 중 하나를 탐색합니다

-- 1-1. USA Names 데이터셋 미리보기 (상위 10개)
SELECT 
  name,
  gender,
  number,
  year
FROM `bigquery-public-data.usa_names.usa_1910_current`
LIMIT 10;

-- 1-2. 데이터 규모 파악하기
SELECT 
  COUNT(*) as total_records,
  MIN(year) as earliest_year,
  MAX(year) as latest_year,
  COUNT(DISTINCT name) as unique_names
FROM `bigquery-public-data.usa_names.usa_1910_current`;

-- 예상 결과: 약 600만+ 레코드, 1910년부터 현재까지


-- 2. 간단한 집계 분석
-- 2-1. 연도별 출생아 수 추이
SELECT 
  year,
  SUM(number) as total_births
FROM `bigquery-public-data.usa_names.usa_1910_current`
WHERE year >= 2000
GROUP BY year
ORDER BY year DESC
LIMIT 20;

-- 2-2. 가장 인기있는 이름 TOP 10 (전체 기간)
SELECT 
  name,
  gender,
  SUM(number) as total_count
FROM `bigquery-public-data.usa_names.usa_1910_current`
GROUP BY name, gender
ORDER BY total_count DESC
LIMIT 10;


-- 3. 비즈니스 인사이트 도출 연습
-- 3-1. 2020년대 트렌드 분석
SELECT 
  name,
  gender,
  SUM(number) as births_2020s
FROM `bigquery-public-data.usa_names.usa_1910_current`
WHERE year BETWEEN 2020 AND 2024
GROUP BY name, gender
ORDER BY births_2020s DESC
LIMIT 20;

-- 💡 학습 포인트:
-- - 대용량 데이터도 빠르게 처리 (수백만 행을 초 단위로 스캔)
-- - 집계 함수로 의미있는 인사이트 도출
-- - 실제 비즈니스 질문을 SQL로 변환하는 연습


-- 4. 데이터 품질 체크 (BI의 기본)
-- 4-1. NULL 값 확인
SELECT 
  COUNTIF(name IS NULL) as null_names,
  COUNTIF(gender IS NULL) as null_genders,
  COUNTIF(number IS NULL) as null_numbers,
  COUNTIF(year IS NULL) as null_years,
  COUNT(*) as total_rows
FROM `bigquery-public-data.usa_names.usa_1910_current`;

-- 4-2. 데이터 분포 확인
SELECT 
  gender,
  COUNT(*) as record_count,
  SUM(number) as total_births,
  AVG(number) as avg_per_record
FROM `bigquery-public-data.usa_names.usa_1910_current`
GROUP BY gender;


-- ===============================================
-- 🎯 실습 과제
-- ===============================================
-- 1. 자신의 이름이 있는지 검색해보세요
-- 2. 특정 년도(예: 1990년)에 가장 인기있던 이름 TOP 5를 찾아보세요
-- 3. 남자/여자 이름의 다양성이 어떻게 변화했는지 분석해보세요 (연도별 DISTINCT name 수)

-- 과제 1 예시:
-- SELECT * FROM `bigquery-public-data.usa_names.usa_1910_current`
-- WHERE name = 'YourName' ORDER BY year;

-- 과제 2 예시:
-- SELECT name, gender, number 
-- FROM `bigquery-public-data.usa_names.usa_1910_current`
-- WHERE year = 1990 
-- ORDER BY number DESC LIMIT 5;
