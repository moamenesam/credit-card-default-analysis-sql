/* ============================================================
   Credit Card Default Risk Analysis
   01 - Create the database and the table
   Target: SQL Server 2016 or later (run in SSMS or Azure Data Studio)
   ============================================================ */

IF DB_ID('CreditRisk') IS NULL
    CREATE DATABASE CreditRisk;
GO

USE CreditRisk;
GO

IF OBJECT_ID('dbo.credit_clients', 'U') IS NOT NULL
    DROP TABLE dbo.credit_clients;
GO

/* One row per credit card client.
   Repayment status codes: -2 = no consumption that month, -1 = paid in full,
   0 = revolving credit used, 1..9 = payment delayed by that many months.
   Bill and payment columns run from September (1) back to April (6) 2005. */
CREATE TABLE dbo.credit_clients
(
    client_id       INT NOT NULL PRIMARY KEY,
    credit_limit    INT NOT NULL,
    sex             INT NOT NULL,          -- 1 = male, 2 = female
    education       INT NOT NULL,          -- 1 graduate, 2 university, 3 high school, 4 others, 0/5/6 unknown
    marital_status  INT NOT NULL,          -- 1 married, 2 single, 3 others, 0 unknown
    age             INT NOT NULL,
    status_sep      INT NOT NULL,          -- repayment status, September 2005
    status_aug      INT NOT NULL,
    status_jul      INT NOT NULL,
    status_jun      INT NOT NULL,
    status_may      INT NOT NULL,
    status_apr      INT NOT NULL,
    bill_sep        INT NOT NULL,          -- bill statement amount, September 2005
    bill_aug        INT NOT NULL,
    bill_jul        INT NOT NULL,
    bill_jun        INT NOT NULL,
    bill_may        INT NOT NULL,
    bill_apr        INT NOT NULL,
    paid_sep        INT NOT NULL,          -- amount paid, September 2005
    paid_aug        INT NOT NULL,
    paid_jul        INT NOT NULL,
    paid_jun        INT NOT NULL,
    paid_may        INT NOT NULL,
    paid_apr        INT NOT NULL,
    default_flag    INT NOT NULL           -- 1 = defaulted on the next month's payment
);
GO

SELECT COUNT(*) AS row_count FROM dbo.credit_clients;
GO
