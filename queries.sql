-- HR Attrition Analysis: SQLite queries (employees table)
-- 1. Overall attrition rate
SELECT COUNT(*) AS employees, ROUND(100.0*AVG(left_company),1) AS attrition_pct FROM employees;
-- 2. Attrition by overtime
SELECT overtime, COUNT(*) AS employees, ROUND(100.0*AVG(left_company),1) AS attrition_pct FROM employees GROUP BY overtime;
-- 3. Attrition by satisfaction score
SELECT satisfaction, COUNT(*) AS employees, ROUND(100.0*AVG(left_company),1) AS attrition_pct FROM employees GROUP BY satisfaction ORDER BY satisfaction;
-- 4. Attrition by department, highest first
SELECT department, COUNT(*) AS employees, ROUND(100.0*AVG(left_company),1) AS attrition_pct FROM employees GROUP BY department ORDER BY attrition_pct DESC;
-- 5. Attrition by tenure band
SELECT CASE WHEN tenure_years<1 THEN '<1 yr' WHEN tenure_years<3 THEN '1-3 yrs' WHEN tenure_years<6 THEN '3-6 yrs' ELSE '6+ yrs' END AS tenure_band,
       COUNT(*) AS employees, ROUND(100.0*AVG(left_company),1) AS attrition_pct FROM employees GROUP BY tenure_band;
-- 6. Pay vs level median: are leavers paid less than peers? (CTE + window function)
WITH m AS (SELECT *, AVG(monthly_salary_egp) OVER (PARTITION BY job_level) AS level_avg FROM employees)
SELECT left_company, ROUND(AVG(monthly_salary_egp/level_avg),3) AS pay_ratio_to_level_avg FROM m GROUP BY left_company;
-- 7. High-risk group: overtime AND satisfaction <= 2
SELECT COUNT(*) AS employees, ROUND(100.0*AVG(left_company),1) AS attrition_pct FROM employees WHERE overtime='Yes' AND satisfaction<=2;
-- 8. Cost of leavers: salary run-rate lost, by department
SELECT department, SUM(monthly_salary_egp)*12 AS annual_salary_of_leavers FROM employees WHERE left_company=1 GROUP BY department ORDER BY 2 DESC;
