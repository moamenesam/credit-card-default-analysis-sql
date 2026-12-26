/* ============================================================
   Credit Card Default Risk Analysis
   03 - Analysis queries
   Run 01_create_database.sql then 02_load_data.sql first.
   ============================================================ */

/* Q1. What is the portfolio's default rate? */
SELECT COUNT(*) AS accounts,
       SUM(default_flag) AS defaults,
       CAST(SUM(default_flag) * 100.0 / COUNT(*) AS DECIMAL(10,2)) AS default_rate_pct
FROM dbo.credit_clients;

/* Q2. Does the most recent repayment status predict default?
       -2 = no consumption, -1 = paid in full, 0 = revolving credit,
       1..9 = months of payment delay. */
SELECT CASE WHEN status_sep <= 0 THEN '1. up to date'
            WHEN status_sep = 1 THEN '2. one month late'
            WHEN status_sep = 2 THEN '3. two months late'
            ELSE '4. three or more months late' END AS repayment_status,
       COUNT(*) AS accounts,
       SUM(default_flag) AS defaults,
       CAST(SUM(default_flag) * 100.0 / COUNT(*) AS DECIMAL(10,2)) AS default_rate_pct
FROM dbo.credit_clients
GROUP BY CASE WHEN status_sep <= 0 THEN '1. up to date'
              WHEN status_sep = 1 THEN '2. one month late'
              WHEN status_sep = 2 THEN '3. two months late'
              ELSE '4. three or more months late' END
ORDER BY repayment_status;

/* Q3. Is a single late month enough, or does the count of late months matter? */
SELECT CASE WHEN late_months = 0 THEN '0 late months'
            WHEN late_months = 1 THEN '1 late month'
            WHEN late_months = 2 THEN '2 late months'
            ELSE '3 or more late months' END AS late_months_in_six,
       COUNT(*) AS accounts,
       SUM(default_flag) AS defaults,
       CAST(SUM(default_flag) * 100.0 / COUNT(*) AS DECIMAL(10,2)) AS default_rate_pct
FROM (
    SELECT default_flag,
           CASE WHEN status_sep > 0 THEN 1 ELSE 0 END
         + CASE WHEN status_aug > 0 THEN 1 ELSE 0 END
         + CASE WHEN status_jul > 0 THEN 1 ELSE 0 END
         + CASE WHEN status_jun > 0 THEN 1 ELSE 0 END
         + CASE WHEN status_may > 0 THEN 1 ELSE 0 END
         + CASE WHEN status_apr > 0 THEN 1 ELSE 0 END AS late_months
    FROM dbo.credit_clients
) t
GROUP BY CASE WHEN late_months = 0 THEN '0 late months'
              WHEN late_months = 1 THEN '1 late month'
              WHEN late_months = 2 THEN '2 late months'
              ELSE '3 or more late months' END
ORDER BY late_months_in_six;

/* Q4. Do smaller credit limits carry more risk? */
SELECT CASE WHEN credit_limit <= 50000 THEN '1. up to 50k'
            WHEN credit_limit <= 100000 THEN '2. 50k-100k'
            WHEN credit_limit <= 200000 THEN '3. 100k-200k'
            WHEN credit_limit <= 400000 THEN '4. 200k-400k'
            ELSE '5. over 400k' END AS credit_limit_band,
       COUNT(*) AS accounts,
       SUM(default_flag) AS defaults,
       CAST(SUM(default_flag) * 100.0 / COUNT(*) AS DECIMAL(10,2)) AS default_rate_pct
FROM dbo.credit_clients
GROUP BY CASE WHEN credit_limit <= 50000 THEN '1. up to 50k'
              WHEN credit_limit <= 100000 THEN '2. 50k-100k'
              WHEN credit_limit <= 200000 THEN '3. 100k-200k'
              WHEN credit_limit <= 400000 THEN '4. 200k-400k'
              ELSE '5. over 400k' END
ORDER BY credit_limit_band;

/* Q5. Default rate by age band. */
SELECT CASE WHEN age <= 25 THEN '1. up to 25'
            WHEN age <= 30 THEN '2. 26-30'
            WHEN age <= 35 THEN '3. 31-35'
            WHEN age <= 40 THEN '4. 36-40'
            WHEN age <= 50 THEN '5. 41-50'
            ELSE '6. over 50' END AS age_band,
       COUNT(*) AS accounts,
       SUM(default_flag) AS defaults,
       CAST(SUM(default_flag) * 100.0 / COUNT(*) AS DECIMAL(10,2)) AS default_rate_pct
FROM dbo.credit_clients
GROUP BY CASE WHEN age <= 25 THEN '1. up to 25'
              WHEN age <= 30 THEN '2. 26-30'
              WHEN age <= 35 THEN '3. 31-35'
              WHEN age <= 40 THEN '4. 36-40'
              WHEN age <= 50 THEN '5. 41-50'
              ELSE '6. over 50' END
ORDER BY age_band;

/* Q6. How much of the credit line is being used, and does that matter?
       Utilisation = September bill / credit limit. */
SELECT CASE WHEN bill_sep * 1.0 / credit_limit <= 0 THEN '1. zero or negative'
            WHEN bill_sep * 1.0 / credit_limit <= 0.30 THEN '2. up to 30%'
            WHEN bill_sep * 1.0 / credit_limit <= 0.60 THEN '3. 30-60%'
            WHEN bill_sep * 1.0 / credit_limit <= 0.90 THEN '4. 60-90%'
            ELSE '5. over 90%' END AS utilisation_band,
       COUNT(*) AS accounts,
       SUM(default_flag) AS defaults,
       CAST(SUM(default_flag) * 100.0 / COUNT(*) AS DECIMAL(10,2)) AS default_rate_pct
FROM dbo.credit_clients
GROUP BY CASE WHEN bill_sep * 1.0 / credit_limit <= 0 THEN '1. zero or negative'
              WHEN bill_sep * 1.0 / credit_limit <= 0.30 THEN '2. up to 30%'
              WHEN bill_sep * 1.0 / credit_limit <= 0.60 THEN '3. 30-60%'
              WHEN bill_sep * 1.0 / credit_limit <= 0.90 THEN '4. 60-90%'
              ELSE '5. over 90%' END
ORDER BY utilisation_band;

/* Q7. Does the size of the payment made in September relate to default?
       Payment ratio = September payment / September bill. */
SELECT CASE WHEN bill_sep <= 0 THEN '1. nothing owed'
            WHEN paid_sep = 0 THEN '2. paid nothing'
            WHEN paid_sep * 1.0 / bill_sep < 0.10 THEN '3. paid under 10%'
            WHEN paid_sep * 1.0 / bill_sep < 0.50 THEN '4. paid 10-50%'
            ELSE '5. paid 50% or more' END AS payment_behaviour,
       COUNT(*) AS accounts,
       SUM(default_flag) AS defaults,
       CAST(SUM(default_flag) * 100.0 / COUNT(*) AS DECIMAL(10,2)) AS default_rate_pct
FROM dbo.credit_clients
GROUP BY CASE WHEN bill_sep <= 0 THEN '1. nothing owed'
              WHEN paid_sep = 0 THEN '2. paid nothing'
              WHEN paid_sep * 1.0 / bill_sep < 0.10 THEN '3. paid under 10%'
              WHEN paid_sep * 1.0 / bill_sep < 0.50 THEN '4. paid 10-50%'
              ELSE '5. paid 50% or more' END
ORDER BY payment_behaviour;

/* Q8. Where is the exposure? Accounts, outstanding balance and the balance
       that actually defaulted, by number of late months. */
WITH t AS (
    SELECT default_flag, bill_sep,
           CASE WHEN status_sep > 0 THEN 1 ELSE 0 END
         + CASE WHEN status_aug > 0 THEN 1 ELSE 0 END
         + CASE WHEN status_jul > 0 THEN 1 ELSE 0 END
         + CASE WHEN status_jun > 0 THEN 1 ELSE 0 END
         + CASE WHEN status_may > 0 THEN 1 ELSE 0 END
         + CASE WHEN status_apr > 0 THEN 1 ELSE 0 END AS late_months
    FROM dbo.credit_clients
)
SELECT CASE WHEN late_months = 0 THEN '0 late months'
            WHEN late_months = 1 THEN '1 late month'
            WHEN late_months = 2 THEN '2 late months'
            ELSE '3 or more late months' END AS late_months_in_six,
       COUNT(*) AS accounts,
       SUM(bill_sep) AS outstanding_balance,
       CAST(SUM(bill_sep) * 100.0 / SUM(SUM(bill_sep)) OVER () AS DECIMAL(10,2)) AS pct_of_balance,
       SUM(CASE WHEN default_flag = 1 THEN bill_sep ELSE 0 END) AS defaulted_balance,
       CAST(SUM(CASE WHEN default_flag = 1 THEN bill_sep ELSE 0 END) * 100.0
            / SUM(SUM(CASE WHEN default_flag = 1 THEN bill_sep ELSE 0 END)) OVER () AS DECIMAL(10,2)) AS pct_of_defaulted_balance
FROM t
GROUP BY CASE WHEN late_months = 0 THEN '0 late months'
              WHEN late_months = 1 THEN '1 late month'
              WHEN late_months = 2 THEN '2 late months'
              ELSE '3 or more late months' END
ORDER BY late_months_in_six;

/* Q9. Profile fields: education, marital status and sex. */
SELECT 'education' AS profile_field,
       CASE WHEN education = 1 THEN 'graduate'
            WHEN education = 2 THEN 'university'
            WHEN education = 3 THEN 'high school'
            WHEN education = 4 THEN 'others'
            ELSE 'unknown' END AS profile_value,
       COUNT(*) AS accounts,
       CAST(SUM(default_flag) * 100.0 / COUNT(*) AS DECIMAL(10,2)) AS default_rate_pct
FROM dbo.credit_clients
GROUP BY CASE WHEN education = 1 THEN 'graduate'
              WHEN education = 2 THEN 'university'
              WHEN education = 3 THEN 'high school'
              WHEN education = 4 THEN 'others'
              ELSE 'unknown' END
UNION ALL
SELECT 'marital status',
       CASE WHEN marital_status = 1 THEN 'married'
            WHEN marital_status = 2 THEN 'single'
            WHEN marital_status = 3 THEN 'others'
            ELSE 'unknown' END,
       COUNT(*),
       CAST(SUM(default_flag) * 100.0 / COUNT(*) AS DECIMAL(10,2))
FROM dbo.credit_clients
GROUP BY CASE WHEN marital_status = 1 THEN 'married'
              WHEN marital_status = 2 THEN 'single'
              WHEN marital_status = 3 THEN 'others'
              ELSE 'unknown' END
UNION ALL
SELECT 'sex',
       CASE WHEN sex = 1 THEN 'male' ELSE 'female' END,
       COUNT(*),
       CAST(SUM(default_flag) * 100.0 / COUNT(*) AS DECIMAL(10,2))
FROM dbo.credit_clients
GROUP BY CASE WHEN sex = 1 THEN 'male' ELSE 'female' END;

/* Q10. Rank the combinations of late months and utilisation that are
        large enough to act on (at least 200 accounts). */
WITH t AS (
    SELECT default_flag,
           CASE WHEN status_sep > 0 THEN 1 ELSE 0 END
         + CASE WHEN status_aug > 0 THEN 1 ELSE 0 END
         + CASE WHEN status_jul > 0 THEN 1 ELSE 0 END
         + CASE WHEN status_jun > 0 THEN 1 ELSE 0 END
         + CASE WHEN status_may > 0 THEN 1 ELSE 0 END
         + CASE WHEN status_apr > 0 THEN 1 ELSE 0 END AS late_months,
           bill_sep * 1.0 / credit_limit AS utilisation
    FROM dbo.credit_clients
), seg AS (
    SELECT CASE WHEN late_months = 0 THEN '0 late months'
                WHEN late_months = 1 THEN '1 late month'
                ELSE '2 or more late months' END AS late_band,
           CASE WHEN utilisation < 0.30 THEN 'under 30% used'
                WHEN utilisation < 0.60 THEN '30-60% used'
                ELSE '60% or more used' END AS utilisation_band,
           COUNT(*) AS accounts,
           SUM(default_flag) AS defaults
    FROM t
    GROUP BY CASE WHEN late_months = 0 THEN '0 late months'
                  WHEN late_months = 1 THEN '1 late month'
                  ELSE '2 or more late months' END,
             CASE WHEN utilisation < 0.30 THEN 'under 30% used'
                  WHEN utilisation < 0.60 THEN '30-60% used'
                  ELSE '60% or more used' END
    HAVING COUNT(*) >= 200
)
SELECT ROW_NUMBER() OVER (ORDER BY seg.defaults * 1.0 / seg.accounts DESC) AS segment_rank,
       seg.late_band, seg.utilisation_band, seg.accounts, seg.defaults,
       CAST(seg.defaults * 100.0 / seg.accounts AS DECIMAL(10,2)) AS default_rate_pct
FROM seg
ORDER BY segment_rank;

/* Q11. How much of the default book would a single rule catch?
        Rule: at least one late month in the last six. */
SELECT 'All accounts' AS rule, COUNT(*) AS accounts, SUM(default_flag) AS defaults,
       CAST(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM dbo.credit_clients) AS DECIMAL(10,2)) AS pct_of_accounts,
       CAST(SUM(default_flag) * 100.0 / (SELECT SUM(default_flag) FROM dbo.credit_clients) AS DECIMAL(10,2)) AS pct_of_defaults,
       CAST(SUM(default_flag) * 100.0 / COUNT(*) AS DECIMAL(10,2)) AS default_rate_pct
FROM dbo.credit_clients
UNION ALL
SELECT 'At least one late month in six',
       COUNT(*), SUM(default_flag),
       CAST(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM dbo.credit_clients) AS DECIMAL(10,2)),
       CAST(SUM(default_flag) * 100.0 / (SELECT SUM(default_flag) FROM dbo.credit_clients) AS DECIMAL(10,2)),
       CAST(SUM(default_flag) * 100.0 / COUNT(*) AS DECIMAL(10,2))
FROM dbo.credit_clients
WHERE status_sep > 0 OR status_aug > 0 OR status_jul > 0
   OR status_jun > 0 OR status_may > 0 OR status_apr > 0;
