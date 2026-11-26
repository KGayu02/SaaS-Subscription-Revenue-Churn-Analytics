-- ============================================================================
-- SAAS SUBSCRIPTION, REVENUE & CUSTOMER CHURN ANALYTICS
-- Complete BigQuery (GoogleSQL) practice project
-- Project: dsml-sql-488211
-- Dataset: saas_analytics (location: asia-south1)
-- IMPORTANT: The invoice table is named `invoice` (singular).
--
-- HOW TO USE:
-- 1. Execute one query at a time in BigQuery (highlight the query first).
-- 2. Save your results/observations separately; this script does not assume them.
-- 3. First run the profiling queries to confirm values such as status labels.
-- 4. For revenue/churn queries, review the business definitions in comments.
-- 5. Do not delete or modify source rows just because a check flags them.
-- ============================================================================

-- TABLE REFERENCES
-- `dsml-sql-488211.saas_analytics.accounts`
-- `dsml-sql-488211.saas_analytics.subscriptions`
-- `dsml-sql-488211.saas_analytics.plans`
-- `dsml-sql-488211.saas_analytics.invoice`
-- `dsml-sql-488211.saas_analytics.payments`


-- ============================================================================
-- STEP 01. DATABASE / TABLE EXPLORATION
-- ============================================================================

-- 1.1 List tables in the dataset
SELECT table_name
FROM `dsml-sql-488211.saas_analytics.INFORMATION_SCHEMA.TABLES`
WHERE table_type = 'BASE TABLE'
ORDER BY table_name;

-- 1.2 Inspect columns and data types
SELECT table_name, column_name, data_type, ordinal_position
FROM `dsml-sql-488211.saas_analytics.INFORMATION_SCHEMA.COLUMNS`
ORDER BY table_name, ordinal_position;

-- 1.3 Preview accounts
SELECT * FROM `dsml-sql-488211.saas_analytics.accounts` LIMIT 10;

-- 1.4 Preview subscriptions
SELECT * FROM `dsml-sql-488211.saas_analytics.subscriptions` LIMIT 10;

-- 1.5 Preview plans
SELECT * FROM `dsml-sql-488211.saas_analytics.plans` LIMIT 10;

-- 1.6 Preview invoice (singular table name)
SELECT * FROM `dsml-sql-488211.saas_analytics.invoice` LIMIT 10;

-- 1.7 Preview payments
SELECT * FROM `dsml-sql-488211.saas_analytics.payments` LIMIT 10;


-- ============================================================================
-- STEP 02. RECORD COUNTS
-- ============================================================================

SELECT 'accounts' AS table_name, COUNT(*) AS total_records
FROM `dsml-sql-488211.saas_analytics.accounts`
UNION ALL
SELECT 'subscriptions', COUNT(*)
FROM `dsml-sql-488211.saas_analytics.subscriptions`
UNION ALL
SELECT 'plans', COUNT(*)
FROM `dsml-sql-488211.saas_analytics.plans`
UNION ALL
SELECT 'invoice', COUNT(*)
FROM `dsml-sql-488211.saas_analytics.invoice`
UNION ALL
SELECT 'payments', COUNT(*)
FROM `dsml-sql-488211.saas_analytics.payments`;


-- ============================================================================
-- STEP 03. ACCOUNTS PRIMARY KEY CHECK (account_id)
-- ============================================================================

SELECT
  COUNT(*) AS total_records,
  COUNT(DISTINCT account_id) AS unique_accounts,
  COUNTIF(account_id IS NULL) AS null_account_ids
FROM `dsml-sql-488211.saas_analytics.accounts`;

SELECT account_id, COUNT(*) AS occurrence_count
FROM `dsml-sql-488211.saas_analytics.accounts`
WHERE account_id IS NOT NULL
GROUP BY account_id
HAVING COUNT(*) > 1;


-- ============================================================================
-- STEP 04. PRIMARY ID UNIQUENESS CHECKS FOR OTHER TABLES
-- Completed earlier by the project owner; queries retained for reproducibility.
-- ============================================================================

SELECT 'subscriptions' AS table_name, COUNT(*) AS total_records,
       COUNT(DISTINCT subscription_id) AS unique_ids,
       COUNTIF(subscription_id IS NULL) AS null_ids
FROM `dsml-sql-488211.saas_analytics.subscriptions`
UNION ALL
SELECT 'plans', COUNT(*), COUNT(DISTINCT plan_id), COUNTIF(plan_id IS NULL)
FROM `dsml-sql-488211.saas_analytics.plans`
UNION ALL
SELECT 'invoice', COUNT(*), COUNT(DISTINCT invoice_id), COUNTIF(invoice_id IS NULL)
FROM `dsml-sql-488211.saas_analytics.invoice`
UNION ALL
SELECT 'payments', COUNT(*), COUNT(DISTINCT payment_id), COUNTIF(payment_id IS NULL)
FROM `dsml-sql-488211.saas_analytics.payments`;

-- Duplicate-ID detail checks. Empty result means no repeated non-null ID.
SELECT subscription_id, COUNT(*) AS occurrence_count
FROM `dsml-sql-488211.saas_analytics.subscriptions`
WHERE subscription_id IS NOT NULL
GROUP BY subscription_id HAVING COUNT(*) > 1;

SELECT plan_id, COUNT(*) AS occurrence_count
FROM `dsml-sql-488211.saas_analytics.plans`
WHERE plan_id IS NOT NULL
GROUP BY plan_id HAVING COUNT(*) > 1;

SELECT invoice_id, COUNT(*) AS occurrence_count
FROM `dsml-sql-488211.saas_analytics.invoice`
WHERE invoice_id IS NOT NULL
GROUP BY invoice_id HAVING COUNT(*) > 1;

SELECT payment_id, COUNT(*) AS occurrence_count
FROM `dsml-sql-488211.saas_analytics.payments`
WHERE payment_id IS NOT NULL
GROUP BY payment_id HAVING COUNT(*) > 1;


-- ============================================================================
-- STEP 05. NULL / MISSING VALUE CHECKS
-- NULL ended_at may be expected for subscriptions that have not ended.
-- ============================================================================

-- 5.1 Accounts
SELECT COUNT(*) AS total_records,
       COUNTIF(account_id IS NULL) AS null_account_id,
       COUNTIF(created_at IS NULL) AS null_created_at,
       COUNTIF(region IS NULL) AS null_region,
       COUNTIF(segment IS NULL) AS null_segment,
       COUNTIF(acquisition_channel IS NULL) AS null_acquisition_channel
FROM `dsml-sql-488211.saas_analytics.accounts`;

-- 5.2 Subscriptions
SELECT COUNT(*) AS total_records,
       COUNTIF(subscription_id IS NULL) AS null_subscription_id,
       COUNTIF(account_id IS NULL) AS null_account_id,
       COUNTIF(plan_id IS NULL) AS null_plan_id,
       COUNTIF(started_at IS NULL) AS null_started_at,
       COUNTIF(ended_at IS NULL) AS null_ended_at,
       COUNTIF(status IS NULL) AS null_status,
       COUNTIF(seats IS NULL) AS null_seats,
       COUNTIF(mrr IS NULL) AS null_mrr
FROM `dsml-sql-488211.saas_analytics.subscriptions`;

-- 5.3 Plans
SELECT COUNT(*) AS total_records,
       COUNTIF(plan_id IS NULL) AS null_plan_id,
       COUNTIF(plan_name IS NULL) AS null_plan_name,
       COUNTIF(monthly_price IS NULL) AS null_monthly_price,
       COUNTIF(included_seats IS NULL) AS null_included_seats
FROM `dsml-sql-488211.saas_analytics.plans`;

-- 5.4 Invoice
SELECT COUNT(*) AS total_records,
       COUNTIF(invoice_id IS NULL) AS null_invoice_id,
       COUNTIF(subscription_id IS NULL) AS null_subscription_id,
       COUNTIF(invoice_date IS NULL) AS null_invoice_date,
       COUNTIF(due_date IS NULL) AS null_due_date,
       COUNTIF(amount_due IS NULL) AS null_amount_due,
       COUNTIF(invoice_status IS NULL) AS null_invoice_status
FROM `dsml-sql-488211.saas_analytics.invoice`;

-- 5.5 Payments
SELECT COUNT(*) AS total_records,
       COUNTIF(payment_id IS NULL) AS null_payment_id,
       COUNTIF(invoice_id IS NULL) AS null_invoice_id,
       COUNTIF(attempted_at IS NULL) AS null_attempted_at,
       COUNTIF(payment_status IS NULL) AS null_payment_status,
       COUNTIF(amount IS NULL) AS null_amount
FROM `dsml-sql-488211.saas_analytics.payments`;


-- ============================================================================
-- STEP 06. CATEGORY / STATUS VALUE PROFILING
-- Use the exact labels returned here in later status-based queries.
-- ============================================================================

SELECT status, COUNT(*) AS records
FROM `dsml-sql-488211.saas_analytics.subscriptions`
GROUP BY status ORDER BY records DESC;

SELECT invoice_status, COUNT(*) AS records
FROM `dsml-sql-488211.saas_analytics.invoice`
GROUP BY invoice_status ORDER BY records DESC;

SELECT payment_status, COUNT(*) AS records
FROM `dsml-sql-488211.saas_analytics.payments`
GROUP BY payment_status ORDER BY records DESC;

SELECT region, COUNT(*) AS accounts
FROM `dsml-sql-488211.saas_analytics.accounts`
GROUP BY region ORDER BY accounts DESC;

SELECT segment, COUNT(*) AS accounts
FROM `dsml-sql-488211.saas_analytics.accounts`
GROUP BY segment ORDER BY accounts DESC;

SELECT acquisition_channel, COUNT(*) AS accounts
FROM `dsml-sql-488211.saas_analytics.accounts`
GROUP BY acquisition_channel ORDER BY accounts DESC;


-- ============================================================================
-- STEP 07. DATE RANGE / COVERAGE CHECKS
-- ============================================================================

SELECT 'accounts.created_at' AS date_field, MIN(created_at) AS min_date,
       MAX(created_at) AS max_date
FROM `dsml-sql-488211.saas_analytics.accounts`
UNION ALL
SELECT 'subscriptions.started_at', MIN(started_at), MAX(started_at)
FROM `dsml-sql-488211.saas_analytics.subscriptions`
UNION ALL
SELECT 'subscriptions.ended_at', MIN(ended_at), MAX(ended_at)
FROM `dsml-sql-488211.saas_analytics.subscriptions`
UNION ALL
SELECT 'invoice.invoice_date', MIN(invoice_date), MAX(invoice_date)
FROM `dsml-sql-488211.saas_analytics.invoice`
UNION ALL
SELECT 'invoice.due_date', MIN(due_date), MAX(due_date)
FROM `dsml-sql-488211.saas_analytics.invoice`
UNION ALL
SELECT 'payments.attempted_at', MIN(attempted_at), MAX(attempted_at)
FROM `dsml-sql-488211.saas_analytics.payments`;


-- ============================================================================
-- STEP 08. DATE LOGIC VALIDATION
-- ============================================================================

-- Subscriptions ending before they start
SELECT subscription_id, started_at, ended_at, status
FROM `dsml-sql-488211.saas_analytics.subscriptions`
WHERE ended_at IS NOT NULL AND started_at > ended_at;

-- Invoices due before invoice date
SELECT invoice_id, invoice_date, due_date
FROM `dsml-sql-488211.saas_analytics.invoice`
WHERE due_date < invoice_date;

-- Payment attempt dates before invoice date
SELECT p.payment_id, p.invoice_id, p.attempted_at, i.invoice_date
FROM `dsml-sql-488211.saas_analytics.payments` p
JOIN `dsml-sql-488211.saas_analytics.invoice` i USING (invoice_id)
WHERE DATE(p.attempted_at) < i.invoice_date;


-- ============================================================================
-- STEP 09. NUMERIC / BUSINESS VALUE VALIDATION
-- ============================================================================

-- Negative or zero subscription values; inspect rather than delete
SELECT subscription_id, seats, mrr, status
FROM `dsml-sql-488211.saas_analytics.subscriptions`
WHERE seats <= 0 OR mrr < 0;

-- Negative or zero plan prices / seat limits
SELECT plan_id, plan_name, monthly_price, included_seats
FROM `dsml-sql-488211.saas_analytics.plans`
WHERE monthly_price < 0 OR included_seats <= 0;

-- Negative invoice amounts
SELECT invoice_id, amount_due, invoice_status
FROM `dsml-sql-488211.saas_analytics.invoice`
WHERE amount_due < 0;

-- Negative payment amounts
SELECT payment_id, invoice_id, amount, payment_status
FROM `dsml-sql-488211.saas_analytics.payments`
WHERE amount < 0;

-- Distribution summary for important numeric fields
SELECT 'subscription_mrr' AS metric, MIN(mrr) AS min_value,
       APPROX_QUANTILES(mrr, 100)[OFFSET(50)] AS median_value,
       MAX(mrr) AS max_value, AVG(mrr) AS average_value
FROM `dsml-sql-488211.saas_analytics.subscriptions`
UNION ALL
SELECT 'invoice_amount_due', MIN(amount_due),
       APPROX_QUANTILES(amount_due, 100)[OFFSET(50)],
       MAX(amount_due), AVG(amount_due)
FROM `dsml-sql-488211.saas_analytics.invoice`
UNION ALL
SELECT 'payment_amount', MIN(amount),
       APPROX_QUANTILES(amount, 100)[OFFSET(50)],
       MAX(amount), AVG(amount)
FROM `dsml-sql-488211.saas_analytics.payments`;


-- ============================================================================
-- STEP 10. REFERENTIAL INTEGRITY / ORPHAN FOREIGN KEY CHECKS
-- An orphan is a child-table key with no matching parent row.
-- ============================================================================

-- Subscriptions with missing account
SELECT s.subscription_id, s.account_id
FROM `dsml-sql-488211.saas_analytics.subscriptions` s
LEFT JOIN `dsml-sql-488211.saas_analytics.accounts` a USING (account_id)
WHERE a.account_id IS NULL;

-- Subscriptions with missing plan
SELECT s.subscription_id, s.plan_id
FROM `dsml-sql-488211.saas_analytics.subscriptions` s
LEFT JOIN `dsml-sql-488211.saas_analytics.plans` p USING (plan_id)
WHERE p.plan_id IS NULL;

-- Invoices with missing subscription
SELECT i.invoice_id, i.subscription_id
FROM `dsml-sql-488211.saas_analytics.invoice` i
LEFT JOIN `dsml-sql-488211.saas_analytics.subscriptions` s USING (subscription_id)
WHERE s.subscription_id IS NULL;

-- Payments with missing invoice
SELECT p.payment_id, p.invoice_id
FROM `dsml-sql-488211.saas_analytics.payments` p
LEFT JOIN `dsml-sql-488211.saas_analytics.invoice` i USING (invoice_id)
WHERE i.invoice_id IS NULL;


-- ============================================================================
-- STEP 11. FULL-ROW DUPLICATE CHECKS
-- Primary-ID checks passed earlier; this checks repeated entire row contents.
-- ============================================================================

SELECT TO_JSON_STRING(t) AS row_json, COUNT(*) AS duplicate_count
FROM `dsml-sql-488211.saas_analytics.accounts` t
GROUP BY row_json HAVING COUNT(*) > 1;

SELECT TO_JSON_STRING(t) AS row_json, COUNT(*) AS duplicate_count
FROM `dsml-sql-488211.saas_analytics.subscriptions` t
GROUP BY row_json HAVING COUNT(*) > 1;

SELECT TO_JSON_STRING(t) AS row_json, COUNT(*) AS duplicate_count
FROM `dsml-sql-488211.saas_analytics.plans` t
GROUP BY row_json HAVING COUNT(*) > 1;

SELECT TO_JSON_STRING(t) AS row_json, COUNT(*) AS duplicate_count
FROM `dsml-sql-488211.saas_analytics.invoice` t
GROUP BY row_json HAVING COUNT(*) > 1;

SELECT TO_JSON_STRING(t) AS row_json, COUNT(*) AS duplicate_count
FROM `dsml-sql-488211.saas_analytics.payments` t
GROUP BY row_json HAVING COUNT(*) > 1;


-- ============================================================================
-- STEP 12. JOIN / RELATIONSHIP GRAIN CHECKS
-- ============================================================================

-- Number of subscriptions per account
SELECT account_id, COUNT(*) AS subscription_count
FROM `dsml-sql-488211.saas_analytics.subscriptions`
GROUP BY account_id ORDER BY subscription_count DESC;

-- Number of invoices per subscription
SELECT subscription_id, COUNT(*) AS invoice_count
FROM `dsml-sql-488211.saas_analytics.invoice`
GROUP BY subscription_id ORDER BY invoice_count DESC;

-- Number of payment attempts per invoice
SELECT invoice_id, COUNT(*) AS payment_attempts
FROM `dsml-sql-488211.saas_analytics.payments`
GROUP BY invoice_id ORDER BY payment_attempts DESC;

-- Compare row counts before/after joins; joins can multiply rows
SELECT
  (SELECT COUNT(*) FROM `dsml-sql-488211.saas_analytics.invoice`) AS invoice_rows,
  (SELECT COUNT(*) FROM `dsml-sql-488211.saas_analytics.invoice` i
   JOIN `dsml-sql-488211.saas_analytics.payments` p USING (invoice_id)) AS invoice_payment_join_rows;


-- ============================================================================
-- STEP 13. REVENUE METRICS: CURRENT ACTIVE MRR / ARR / ARPA
-- Confirm status spelling from Step 06. If active status label differs, adjust.
-- MRR is subscription recurring value, not cash collected or invoice total.
-- ============================================================================

-- Current MRR and annualized run rate
SELECT
  COUNT(DISTINCT account_id) AS active_accounts,
  COUNT(*) AS active_subscriptions,
  SUM(mrr) AS current_mrr,
  SUM(mrr) * 12 AS annualized_arr,
  SAFE_DIVIDE(SUM(mrr), COUNT(DISTINCT account_id)) AS mrr_per_active_account
FROM `dsml-sql-488211.saas_analytics.subscriptions`
WHERE LOWER(status) = 'active';

-- Active MRR and subscription count by plan
SELECT p.plan_name,
       COUNT(*) AS active_subscriptions,
       SUM(s.mrr) AS plan_mrr,
       SAFE_DIVIDE(SUM(s.mrr), SUM(SUM(s.mrr)) OVER()) AS mrr_share
FROM `dsml-sql-488211.saas_analytics.subscriptions` s
JOIN `dsml-sql-488211.saas_analytics.plans` p USING (plan_id)
WHERE LOWER(s.status) = 'active'
GROUP BY p.plan_name
ORDER BY plan_mrr DESC;

-- Active MRR by region
SELECT a.region, COUNT(DISTINCT s.account_id) AS active_accounts,
       SUM(s.mrr) AS active_mrr
FROM `dsml-sql-488211.saas_analytics.subscriptions` s
JOIN `dsml-sql-488211.saas_analytics.accounts` a USING (account_id)
WHERE LOWER(s.status) = 'active'
GROUP BY a.region ORDER BY active_mrr DESC;

-- Active MRR by customer segment
SELECT a.segment, COUNT(DISTINCT s.account_id) AS active_accounts,
       SUM(s.mrr) AS active_mrr,
       SAFE_DIVIDE(SUM(s.mrr), COUNT(DISTINCT s.account_id)) AS mrr_per_account
FROM `dsml-sql-488211.saas_analytics.subscriptions` s
JOIN `dsml-sql-488211.saas_analytics.accounts` a USING (account_id)
WHERE LOWER(s.status) = 'active'
GROUP BY a.segment ORDER BY active_mrr DESC;

-- Active MRR by acquisition channel
SELECT a.acquisition_channel,
       COUNT(DISTINCT s.account_id) AS active_accounts,
       SUM(s.mrr) AS active_mrr
FROM `dsml-sql-488211.saas_analytics.subscriptions` s
JOIN `dsml-sql-488211.saas_analytics.accounts` a USING (account_id)
WHERE LOWER(s.status) = 'active'
GROUP BY a.acquisition_channel ORDER BY active_mrr DESC;


-- ============================================================================
-- STEP 14. MONTHLY INVOICED REVENUE / INVOICE TREND
-- amount_due is billed/invoiced amount, not necessarily collected cash.
-- ============================================================================

SELECT DATE_TRUNC(invoice_date, MONTH) AS invoice_month,
       COUNT(*) AS invoice_count,
       SUM(amount_due) AS total_invoiced,
       AVG(amount_due) AS average_invoice_amount
FROM `dsml-sql-488211.saas_analytics.invoice`
GROUP BY invoice_month ORDER BY invoice_month;

-- Monthly invoiced revenue with month-over-month change
WITH monthly AS (
  SELECT DATE_TRUNC(invoice_date, MONTH) AS invoice_month,
         SUM(amount_due) AS invoiced_amount
  FROM `dsml-sql-488211.saas_analytics.invoice`
  GROUP BY invoice_month
)
SELECT invoice_month, invoiced_amount,
       LAG(invoiced_amount) OVER (ORDER BY invoice_month) AS previous_month_amount,
       invoiced_amount - LAG(invoiced_amount) OVER (ORDER BY invoice_month) AS mom_change,
       SAFE_DIVIDE(invoiced_amount - LAG(invoiced_amount) OVER (ORDER BY invoice_month),
                  LAG(invoiced_amount) OVER (ORDER BY invoice_month)) * 100 AS mom_growth_pct
FROM monthly ORDER BY invoice_month;

-- Invoice amount by plan (subscription -> plan)
SELECT pl.plan_name, COUNT(*) AS invoice_count,
       SUM(i.amount_due) AS total_invoiced
FROM `dsml-sql-488211.saas_analytics.invoice` i
JOIN `dsml-sql-488211.saas_analytics.subscriptions` s USING (subscription_id)
JOIN `dsml-sql-488211.saas_analytics.plans` pl USING (plan_id)
GROUP BY pl.plan_name ORDER BY total_invoiced DESC;


-- ============================================================================
-- STEP 15. HISTORICAL MONTH-END MRR SNAPSHOT
-- Uses subscription start/end dates. This is a reconstructed snapshot, not
-- necessarily an audited historical MRR ledger. Review status/date semantics.
-- ============================================================================

WITH bounds AS (
  SELECT
    DATE_TRUNC((SELECT MIN(started_at)
               FROM `dsml-sql-488211.saas_analytics.subscriptions`), MONTH) AS first_month,
    DATE_TRUNC(GREATEST(
      (SELECT MAX(invoice_date) FROM `dsml-sql-488211.saas_analytics.invoice`),
      (SELECT MAX(started_at) FROM `dsml-sql-488211.saas_analytics.subscriptions`),
      (SELECT MAX(ended_at) FROM `dsml-sql-488211.saas_analytics.subscriptions`)
    ), MONTH) AS last_month
), months AS (
  SELECT month_start
  FROM bounds,
  UNNEST(GENERATE_DATE_ARRAY(first_month, last_month, INTERVAL 1 MONTH)) AS month_start
)
SELECT m.month_start,
       SUM(s.mrr) AS month_end_mrr,
       COUNT(DISTINCT s.subscription_id) AS active_subscriptions,
       COUNT(DISTINCT s.account_id) AS active_accounts
FROM months m
JOIN `dsml-sql-488211.saas_analytics.subscriptions` s
  ON s.started_at < DATE_ADD(m.month_start, INTERVAL 1 MONTH)
 AND (s.ended_at IS NULL OR s.ended_at >= DATE_ADD(m.month_start, INTERVAL 1 MONTH))
GROUP BY m.month_start ORDER BY m.month_start;


-- ============================================================================
-- STEP 16. CUSTOMER / SUBSCRIPTION CHURN
-- Define churn using ended_at. Confirm this matches the dataset's business rule.
-- ============================================================================

-- Monthly subscriptions ended
SELECT DATE_TRUNC(ended_at, MONTH) AS churn_month,
       COUNT(*) AS churned_subscriptions,
       COUNT(DISTINCT account_id) AS accounts_with_ended_subscriptions
FROM `dsml-sql-488211.saas_analytics.subscriptions`
WHERE ended_at IS NOT NULL
GROUP BY churn_month ORDER BY churn_month;

-- Subscription churn rate: subscriptions active at month start that ended during month
WITH month_starts AS (
  SELECT month_start
  FROM UNNEST(GENERATE_DATE_ARRAY(
    DATE_TRUNC((SELECT MIN(started_at) FROM `dsml-sql-488211.saas_analytics.subscriptions`), MONTH),
    DATE_TRUNC((SELECT MAX(COALESCE(ended_at, CURRENT_DATE())) FROM `dsml-sql-488211.saas_analytics.subscriptions`), MONTH),
    INTERVAL 1 MONTH)) AS month_start
), monthly_counts AS (
  SELECT m.month_start,
         COUNTIF(s.started_at < m.month_start
                 AND (s.ended_at IS NULL OR s.ended_at >= m.month_start)) AS active_at_start,
         COUNTIF(s.started_at < m.month_start
                 AND s.ended_at >= m.month_start
                 AND s.ended_at < DATE_ADD(m.month_start, INTERVAL 1 MONTH)) AS ended_in_month
  FROM month_starts m
  CROSS JOIN `dsml-sql-488211.saas_analytics.subscriptions` s
  GROUP BY m.month_start
)
SELECT month_start, active_at_start, ended_in_month,
       SAFE_DIVIDE(ended_in_month, active_at_start) * 100 AS subscription_churn_pct
FROM monthly_counts ORDER BY month_start;

-- Churn by plan
SELECT p.plan_name, COUNT(*) AS ended_subscriptions,
       SUM(s.mrr) AS mrr_associated_with_ended_subscriptions
FROM `dsml-sql-488211.saas_analytics.subscriptions` s
JOIN `dsml-sql-488211.saas_analytics.plans` p USING (plan_id)
WHERE s.ended_at IS NOT NULL
GROUP BY p.plan_name ORDER BY ended_subscriptions DESC;

-- Churn by region
SELECT a.region, COUNT(*) AS ended_subscriptions,
       COUNT(DISTINCT s.account_id) AS churned_accounts
FROM `dsml-sql-488211.saas_analytics.subscriptions` s
JOIN `dsml-sql-488211.saas_analytics.accounts` a USING (account_id)
WHERE s.ended_at IS NOT NULL
GROUP BY a.region ORDER BY ended_subscriptions DESC;

-- Churn by segment
SELECT a.segment, COUNT(*) AS ended_subscriptions,
       COUNT(DISTINCT s.account_id) AS churned_accounts
FROM `dsml-sql-488211.saas_analytics.subscriptions` s
JOIN `dsml-sql-488211.saas_analytics.accounts` a USING (account_id)
WHERE s.ended_at IS NOT NULL
GROUP BY a.segment ORDER BY ended_subscriptions DESC;

-- Churn by acquisition channel
SELECT a.acquisition_channel, COUNT(*) AS ended_subscriptions,
       COUNT(DISTINCT s.account_id) AS churned_accounts
FROM `dsml-sql-488211.saas_analytics.subscriptions` s
JOIN `dsml-sql-488211.saas_analytics.accounts` a USING (account_id)
WHERE s.ended_at IS NOT NULL
GROUP BY a.acquisition_channel ORDER BY ended_subscriptions DESC;


-- ============================================================================
-- STEP 17. SUBSCRIPTION TENURE / LIFETIME
-- ============================================================================

SELECT
  status,
  COUNT(*) AS subscription_count,
  AVG(DATE_DIFF(COALESCE(ended_at, CURRENT_DATE()), started_at, DAY)) AS avg_duration_days,
  APPROX_QUANTILES(DATE_DIFF(COALESCE(ended_at, CURRENT_DATE()), started_at, DAY), 100)[OFFSET(50)] AS median_duration_days
FROM `dsml-sql-488211.saas_analytics.subscriptions`
WHERE started_at IS NOT NULL
GROUP BY status ORDER BY subscription_count DESC;

-- Duration bands
WITH durations AS (
  SELECT subscription_id, account_id,
         DATE_DIFF(COALESCE(ended_at, CURRENT_DATE()), started_at, DAY) AS duration_days
  FROM `dsml-sql-488211.saas_analytics.subscriptions`
  WHERE started_at IS NOT NULL
)
SELECT CASE
         WHEN duration_days < 30 THEN '0-29 days'
         WHEN duration_days < 90 THEN '30-89 days'
         WHEN duration_days < 180 THEN '90-179 days'
         WHEN duration_days < 365 THEN '180-364 days'
         ELSE '365+ days'
       END AS tenure_band,
       COUNT(*) AS subscriptions
FROM durations
GROUP BY tenure_band ORDER BY MIN(duration_days);


-- ============================================================================
-- STEP 18. COHORT RETENTION ANALYSIS
-- Account cohort = month account was created.
-- Activity = account has a subscription active at the end of a month.
-- This is account retention by created cohort, not necessarily paid retention.
-- ============================================================================

WITH account_cohorts AS (
  SELECT account_id, DATE_TRUNC(created_at, MONTH) AS cohort_month
  FROM `dsml-sql-488211.saas_analytics.accounts`
), month_spine AS (
  SELECT month_start
  FROM UNNEST(GENERATE_DATE_ARRAY(
    (SELECT MIN(cohort_month) FROM account_cohorts),
    DATE_TRUNC((SELECT MAX(invoice_date) FROM `dsml-sql-488211.saas_analytics.invoice`), MONTH),
    INTERVAL 1 MONTH)) AS month_start
), cohort_sizes AS (
  SELECT cohort_month, COUNT(DISTINCT account_id) AS cohort_size
  FROM account_cohorts GROUP BY cohort_month
), active_by_month AS (
  SELECT c.cohort_month, m.month_start,
         COUNT(DISTINCT s.account_id) AS active_accounts
  FROM account_cohorts c
  JOIN `dsml-sql-488211.saas_analytics.subscriptions` s USING (account_id)
  JOIN month_spine m
    ON m.month_start >= c.cohort_month
   AND s.started_at < DATE_ADD(m.month_start, INTERVAL 1 MONTH)
   AND (s.ended_at IS NULL OR s.ended_at >= DATE_ADD(m.month_start, INTERVAL 1 MONTH))
  GROUP BY c.cohort_month, m.month_start
)
SELECT a.cohort_month, a.month_start,
       DATE_DIFF(a.month_start, a.cohort_month, MONTH) AS cohort_age_month,
       cs.cohort_size, a.active_accounts,
       SAFE_DIVIDE(a.active_accounts, cs.cohort_size) * 100 AS retention_pct
FROM active_by_month a
JOIN cohort_sizes cs USING (cohort_month)
ORDER BY a.cohort_month, a.month_start;


-- ============================================================================
-- STEP 19. ADVANCED SQL: RANKING / TOP PLANS
-- ============================================================================

WITH plan_revenue AS (
  SELECT p.plan_name, SUM(i.amount_due) AS invoiced_revenue
  FROM `dsml-sql-488211.saas_analytics.invoice` i
  JOIN `dsml-sql-488211.saas_analytics.subscriptions` s USING (subscription_id)
  JOIN `dsml-sql-488211.saas_analytics.plans` p USING (plan_id)
  GROUP BY p.plan_name
)
SELECT plan_name, invoiced_revenue,
       RANK() OVER (ORDER BY invoiced_revenue DESC) AS revenue_rank,
       DENSE_RANK() OVER (ORDER BY invoiced_revenue DESC) AS dense_revenue_rank
FROM plan_revenue ORDER BY revenue_rank;


-- ============================================================================
-- STEP 20. ADVANCED SQL: LAG / CUMULATIVE / MOVING AVERAGE
-- ============================================================================

WITH monthly AS (
  SELECT DATE_TRUNC(invoice_date, MONTH) AS invoice_month,
         SUM(amount_due) AS monthly_invoiced
  FROM `dsml-sql-488211.saas_analytics.invoice`
  GROUP BY invoice_month
)
SELECT invoice_month, monthly_invoiced,
       LAG(monthly_invoiced) OVER (ORDER BY invoice_month) AS prior_month,
       SUM(monthly_invoiced) OVER (ORDER BY invoice_month
         ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS cumulative_invoiced,
       AVG(monthly_invoiced) OVER (ORDER BY invoice_month
         ROWS BETWEEN 2 PRECEDING AND CURRENT ROW) AS rolling_3_month_avg
FROM monthly ORDER BY invoice_month;


-- ============================================================================
-- STEP 21. ADVANCED SQL: FIRST SUBSCRIPTION / ACCOUNT HISTORY
-- ============================================================================

SELECT account_id, subscription_id, started_at, plan_id, mrr,
       ROW_NUMBER() OVER (PARTITION BY account_id ORDER BY started_at, subscription_id) AS subscription_sequence,
       FIRST_VALUE(started_at) OVER (PARTITION BY account_id ORDER BY started_at) AS first_subscription_date
FROM `dsml-sql-488211.saas_analytics.subscriptions`
ORDER BY account_id, subscription_sequence;

-- Accounts with multiple subscriptions
SELECT account_id, COUNT(*) AS subscription_count,
       MIN(started_at) AS first_start,
       MAX(started_at) AS most_recent_start
FROM `dsml-sql-488211.saas_analytics.subscriptions`
GROUP BY account_id HAVING COUNT(*) > 1
ORDER BY subscription_count DESC;


-- ============================================================================
-- STEP 22. PAYMENT ANALYSIS: ATTEMPT VOLUME / RETRIES
-- ============================================================================

-- Attempts per invoice
SELECT invoice_id, COUNT(*) AS attempt_count,
       COUNTIF(LOWER(payment_status) = 'success') AS success_attempts,
       COUNTIF(LOWER(payment_status) = 'failed') AS failed_attempts
FROM `dsml-sql-488211.saas_analytics.payments`
GROUP BY invoice_id ORDER BY attempt_count DESC;

-- Distribution of number of attempts per invoice
WITH attempts AS (
  SELECT invoice_id, COUNT(*) AS attempt_count
  FROM `dsml-sql-488211.saas_analytics.payments`
  GROUP BY invoice_id
)
SELECT attempt_count, COUNT(*) AS invoices
FROM attempts GROUP BY attempt_count ORDER BY attempt_count;


-- ============================================================================
-- STEP 23. PAYMENT ANALYSIS: SUCCESS / FAILURE RATES
-- Verify the exact payment_status labels in Step 06 before using these filters.
-- This is attempt-level success rate, not invoice-level collection rate.
-- ============================================================================

SELECT payment_status, COUNT(*) AS attempts,
       SUM(amount) AS amount_on_attempt_rows
FROM `dsml-sql-488211.saas_analytics.payments`
GROUP BY payment_status ORDER BY attempts DESC;

SELECT
  COUNT(*) AS total_attempts,
  COUNTIF(LOWER(payment_status) = 'success') AS successful_attempts,
  COUNTIF(LOWER(payment_status) = 'failed') AS failed_attempts,
  SAFE_DIVIDE(COUNTIF(LOWER(payment_status) = 'success'), COUNT(*)) * 100 AS attempt_success_rate_pct
FROM `dsml-sql-488211.saas_analytics.payments`;

-- Monthly payment attempt status trend
SELECT DATE_TRUNC(DATE(attempted_at), MONTH) AS payment_month,
       payment_status, COUNT(*) AS attempts,
       SUM(amount) AS attempt_amount_sum
FROM `dsml-sql-488211.saas_analytics.payments`
GROUP BY payment_month, payment_status
ORDER BY payment_month, payment_status;


-- ============================================================================
-- STEP 24. PAYMENT ANALYSIS: INVOICE-LEVEL COLLECTION
-- Aggregate payments to one row per invoice before joining to invoice table.
-- This prevents invoice amount_due from being duplicated by multiple attempts.
-- A successful payment status label must be confirmed from Step 06.
-- ============================================================================

WITH payment_by_invoice AS (
  SELECT invoice_id,
         COUNT(*) AS payment_attempts,
         SUM(amount) AS total_attempt_amount,
         SUM(IF(LOWER(payment_status) = 'success', amount, 0)) AS successful_payment_amount,
         COUNTIF(LOWER(payment_status) = 'success') AS successful_attempts,
         COUNTIF(LOWER(payment_status) = 'failed') AS failed_attempts
  FROM `dsml-sql-488211.saas_analytics.payments`
  GROUP BY invoice_id
)
SELECT i.invoice_id, i.amount_due, i.invoice_status,
       COALESCE(p.payment_attempts, 0) AS payment_attempts,
       COALESCE(p.total_attempt_amount, 0) AS total_attempt_amount,
       COALESCE(p.successful_payment_amount, 0) AS successful_payment_amount,
       COALESCE(p.successful_attempts, 0) AS successful_attempts,
       COALESCE(p.failed_attempts, 0) AS failed_attempts,
       i.amount_due - COALESCE(p.successful_payment_amount, 0) AS billed_minus_successful_payments
FROM `dsml-sql-488211.saas_analytics.invoice` i
LEFT JOIN payment_by_invoice p USING (invoice_id);

-- Overall billed vs successful payment amount
WITH payment_by_invoice AS (
  SELECT invoice_id,
         SUM(IF(LOWER(payment_status) = 'success', amount, 0)) AS successful_payment_amount
  FROM `dsml-sql-488211.saas_analytics.payments`
  GROUP BY invoice_id
)
SELECT SUM(i.amount_due) AS total_invoiced,
       SUM(COALESCE(p.successful_payment_amount, 0)) AS total_successful_payment_amount,
       SUM(i.amount_due) - SUM(COALESCE(p.successful_payment_amount, 0)) AS billed_payment_difference,
       SAFE_DIVIDE(SUM(COALESCE(p.successful_payment_amount, 0)), SUM(i.amount_due)) * 100 AS collection_ratio_pct
FROM `dsml-sql-488211.saas_analytics.invoice` i
LEFT JOIN payment_by_invoice p USING (invoice_id);


-- ============================================================================
-- STEP 25. FINAL BUSINESS SUMMARY TABLES FOR DASHBOARD / PORTFOLIO
-- These queries provide summary data. Interpret using actual query results.
-- ============================================================================

-- KPI summary: accounts, subscriptions, current active MRR, invoices, payments
SELECT
  (SELECT COUNT(*) FROM `dsml-sql-488211.saas_analytics.accounts`) AS total_accounts,
  (SELECT COUNT(*) FROM `dsml-sql-488211.saas_analytics.subscriptions`) AS total_subscriptions,
  (SELECT SUM(mrr) FROM `dsml-sql-488211.saas_analytics.subscriptions`
   WHERE LOWER(status) = 'active') AS current_active_mrr,
  (SELECT COUNT(*) FROM `dsml-sql-488211.saas_analytics.invoice`) AS total_invoices,
  (SELECT COUNT(*) FROM `dsml-sql-488211.saas_analytics.payments`) AS total_payment_attempts;

-- Monthly invoice dashboard dataset
SELECT DATE_TRUNC(invoice_date, MONTH) AS month,
       SUM(amount_due) AS invoiced_revenue,
       COUNT(*) AS invoice_count,
       AVG(amount_due) AS average_invoice_value
FROM `dsml-sql-488211.saas_analytics.invoice`
GROUP BY month ORDER BY month;

-- Account segment dashboard dataset
SELECT a.segment, COUNT(DISTINCT a.account_id) AS accounts,
       COUNT(DISTINCT s.subscription_id) AS subscriptions,
       SUM(IF(LOWER(s.status) = 'active', s.mrr, 0)) AS active_mrr
FROM `dsml-sql-488211.saas_analytics.accounts` a
LEFT JOIN `dsml-sql-488211.saas_analytics.subscriptions` s USING (account_id)
GROUP BY a.segment ORDER BY active_mrr DESC;

-- Plan dashboard dataset
-- Aggregate subscriptions and invoices separately to avoid invoice rows
-- multiplying subscription MRR in the joined result.
WITH subscription_by_plan AS (
  SELECT plan_id,
         COUNT(DISTINCT subscription_id) AS subscriptions,
         COUNT(DISTINCT IF(LOWER(status) = 'active', subscription_id, NULL)) AS active_subscriptions,
         SUM(IF(LOWER(status) = 'active', mrr, 0)) AS active_mrr
  FROM `dsml-sql-488211.saas_analytics.subscriptions`
  GROUP BY plan_id
), invoice_by_plan AS (
  SELECT s.plan_id, SUM(i.amount_due) AS total_invoiced
  FROM `dsml-sql-488211.saas_analytics.invoice` i
  JOIN `dsml-sql-488211.saas_analytics.subscriptions` s USING (subscription_id)
  GROUP BY s.plan_id
)
SELECT p.plan_name,
       COALESCE(s.subscriptions, 0) AS subscriptions,
       COALESCE(s.active_subscriptions, 0) AS active_subscriptions,
       COALESCE(s.active_mrr, 0) AS active_mrr,
       COALESCE(i.total_invoiced, 0) AS total_invoiced
FROM `dsml-sql-488211.saas_analytics.plans` p
LEFT JOIN subscription_by_plan s USING (plan_id)
LEFT JOIN invoice_by_plan i USING (plan_id)
ORDER BY active_mrr DESC;

-- Payment dashboard dataset: status by month
SELECT DATE_TRUNC(DATE(attempted_at), MONTH) AS month,
       payment_status, COUNT(*) AS attempts,
       SUM(amount) AS payment_attempt_amount
FROM `dsml-sql-488211.saas_analytics.payments`
GROUP BY month, payment_status ORDER BY month, payment_status;

-- END OF SQL PROJECT SCRIPT
