# Credit Card Default Risk Analysis (SQL Server)

A risk analysis of 30,000 credit card accounts, written in T-SQL and run in SQL Server. The question: **which accounts will default next month, and where is the money actually exposed?**

## Business question

A card issuer wants to know where its credit risk sits before the next billing cycle:

1. What is the portfolio default rate?
2. Does recent repayment behaviour predict default better than the customer profile?
3. How much of the outstanding balance sits in the risky group?
4. What single rule would catch most of the defaults, and what would it cost in false alarms?

## Data

- **Source:** UCI Machine Learning Repository, *Default of Credit Card Clients* (Yeh and Lien, 2009) - <https://archive.ics.uci.edu/dataset/350/default+of+credit+card+clients>
- **File used:** `data/credit_card_clients.csv` - 30,000 rows, 25 columns. The original archive file is an .xls; it is saved here as CSV with the columns renamed for readability (mapping below). No values were changed.
- **What it is:** one row per credit card client in a Taiwanese bank, April to September 2005. Each row has six months of repayment status, bill amounts and payment amounts, and the target: did the client default on the next month's payment.
- **Target column:** `default_flag` (1 = defaulted next month)

Column mapping from the original file:

| Original | Here |
| --- | --- |
| LIMIT_BAL | credit_limit |
| SEX, EDUCATION, MARRIAGE, AGE | sex, education, marital_status, age |
| PAY_0 ... PAY_6 | status_sep ... status_apr (September back to April) |
| BILL_AMT1 ... BILL_AMT6 | bill_sep ... bill_apr |
| PAY_AMT1 ... PAY_AMT6 | paid_sep ... paid_apr |
| default payment next month | default_flag |

Repayment status codes: `-2` no consumption that month, `-1` paid in full, `0` revolving credit used, `1..9` payment delayed by that many months. Education: 1 graduate, 2 university, 3 high school, 4 others, 0/5/6 unknown. Marital status: 1 married, 2 single, 3 others, 0 unknown.

## How to run it

1. Open SQL Server Management Studio (or Azure Data Studio).
2. Run `sql/01_create_database.sql` - creates the `CreditRisk` database and `dbo.credit_clients`.
3. Run `sql/02_load_data.sql` - inserts all 30,000 rows.
4. Run `sql/03_analysis_queries.sql` - eleven queries, each labelled with its question.

Expected row count after step 3: `30000`.

## What the analysis found

**1. 22.12% of the portfolio defaulted.** 6,636 of 30,000 accounts.

**2. The last month's repayment status is the strongest predictor in the data.**

| Repayment status in September | Accounts | Defaults | Default rate |
| --- | --- | --- | --- |
| Up to date | 23,182 | 3,207 | 13.83% |
| One month late | 3,688 | 1,252 | 33.95% |
| Two months late | 2,667 | 1,844 | **69.14%** |
| Three or more months late | 463 | 333 | **71.92%** |

Two months late is not a warning sign, it is the outcome: 69% of those accounts defaulted.

**3. Counting late months across the six months is just as clear.**

| Late months in the last six | Accounts | Default rate |
| --- | --- | --- |
| 0 | 19,931 | 11.71% |
| 1 | 4,426 | 29.82% |
| 2 | 1,899 | 38.76% |
| 3 or more | 3,744 | **59.99%** |

**4. Small limits carry the highest risk.** Accounts under 50k NT dollars default at 31.79%; accounts over 400k default at 12.03%. The defaulters' average credit limit is 130,110 NT dollars against 178,100 for the accounts that paid.

**5. Age has a U-shape, not a straight line.** Under 25 defaults at 26.66%, 31-35 is the safest band at 19.43%, and over 50 climbs back to 25.43%.

**6. Utilisation adds a little, payment behaviour adds more.** Accounts using under 30% of their line default at 16.93%, those using 60-90% at 27.59%. Accounts that paid nothing in September default at 39.77%; accounts that paid 50% or more of the bill default at 14.94%.

**7. The risk is concentrated in accounts, not in balance.** Outstanding balance in September was 1.537 billion NT dollars, of which 321.9 million (20.9%) defaulted.

| Late months | Accounts | % of balance | Defaulted balance | % of defaulted balance |
| --- | --- | --- | --- | --- |
| 0 | 19,931 | 72.46% | 117,630,763 | 36.54% |
| 1 | 4,426 | 9.05% | 50,445,978 | 15.67% |
| 2 | 1,899 | 6.11% | 37,093,118 | 11.52% |
| 3 or more | 3,744 | 12.38% | 116,736,942 | **36.26%** |

The 3+ late group is 12.48% of accounts and 12.38% of balance, but 36.26% of everything that defaulted. The best-risk accounts (no late month) still hold 72% of the balance, so cutting them off would be the wrong move - that is where the interest income is.

**8. The best segment to act on is late accounts with mid-range utilisation.** Two or more late months with 30-60% of the line used: 1,142 accounts, 56.74% default rate. Two or more late months with 60%+ used: 2,869 accounts, 54.06%.

**9. One rule catches most of the problem.** "At least one late month in the last six" selects 10,069 accounts (33.56% of the portfolio), holds 4,302 of the 6,636 defaults, and converts the default rate of the working list from 22.12% to 42.73%.

## Recommendations

1. **Review on repayment behaviour, not demographics.** Education, marital status and sex move the rate by a few points; repayment status moves it from 13.83% to 71.92%.
2. **Trigger a manual review at the first late month**, not the second. A first late month already triples the default rate to 29.82%, and by the second it is 69.14%.
3. **Watch the low-limit book.** Under 50k NT dollars is the highest-rate band at 31.79% and 7,676 accounts.
4. **Treat "paid nothing" as a red flag.** It is a bigger signal (39.77%) than utilisation alone.
5. **Do not cut the clean book.** Accounts with no late month hold 72% of the balance at an 11.71% rate; that is the profitable core.

## Limitations

- Six months of history only. A model built on this cannot see seasonality or longer cycles.
- The target is next-month default, not loss given default, so no recovery or provisioning figure is implied.
- Amounts are in New Taiwan dollars of 2005 and are not adjusted for inflation.
- This is descriptive analysis, not a predictive model: every rate here is in-sample.
- Segments in the ranking query are limited to combinations with at least 200 accounts.

## Files

```
credit-card-default-analysis-sql/
├── data/
│   └── credit_card_clients.csv    30,000 accounts, renamed columns
├── sql/
│   ├── 01_create_database.sql     database and table
│   ├── 02_load_data.sql           all 30,000 rows as INSERT statements
│   └── 03_analysis_queries.sql    the eleven analysis queries
└── README.md
```
