-- =====================================================================
-- PROJECT   : Bank Transactions & Account Holders
-- FILE      : 02_data_import_guide.sql
-- PURPOSE   : Step-by-step guide to load the CSV files into the tables
--             created in 01_database_and_tables.sql, using MySQL
--             Workbench (recommended for beginners)
-- =====================================================================

-- ---------------------------------------------------------------------
-- OPTION A (RECOMMENDED FOR BEGINNERS): Table Data Import Wizard
-- ---------------------------------------------------------------------
-- 1. Run 01_database_and_tables.sql first so both empty tables exist.
-- 2. In the left Navigator panel, expand:
--       bank_transactions_db -> Tables
-- 3. Right-click on "account_holders" -> Table Data Import Wizard.
-- 4. Browse to account_holders.csv -> Next.
-- 5. Choose "Use existing table: account_holders" -> Next.
-- 6. Confirm the column mapping (source CSV column -> destination
--    column). Since the CSV headers match the table column names,
--    the wizard should auto-map every column correctly -> Next.
-- 7. Click Next again to run the import, then Finish.
-- 8. Repeat steps 3-7 for "bank_transactions" using bank_transactions.csv.
--    NOTE: Always import account_holders FIRST, then bank_transactions,
--    because bank_transactions has a foreign key that points to
--    account_holders.account_id.

-- ---------------------------------------------------------------------
-- OPTION B: LOAD DATA INFILE (faster for larger files, needs file
-- access permission on the MySQL server / local_infile enabled)
-- ---------------------------------------------------------------------
-- Enable local file loading for this session if required:
-- SET GLOBAL local_infile = 1;

-- Update the file paths below to wherever you saved the CSVs on your
-- own machine before running these two statements.

/*
LOAD DATA LOCAL INFILE 'C:/bank_project/data/account_holders.csv'
INTO TABLE account_holders
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(account_id, customer_name, gender, date_of_birth, mobile_number, email,
 city, state, account_type, customer_segment, branch_name, ifsc_code,
 account_open_date, initial_deposit, kyc_status);

LOAD DATA LOCAL INFILE 'C:/bank_project/data/bank_transactions.csv'
INTO TABLE bank_transactions
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(transaction_id, account_id, transaction_date, transaction_type,
 transaction_channel, amount, @merchant_category, transaction_status,
 balance_after_transaction, branch_name, description)
SET merchant_category = NULLIF(@merchant_category, '');
*/

-- ---------------------------------------------------------------------
-- STEP: Validate the import worked before moving to analysis
-- ---------------------------------------------------------------------
USE bank_transactions_db;

SELECT * FROM bank_transactions;
DROP TABLE bank_transactions;

SELECT COUNT(*) AS total_accounts FROM account_holders;
SELECT COUNT(*) AS total_transactions FROM bank_transactions;

-- Row counts should be approximately 1,500 accounts and 12,000+
-- transactions. If they show 0, re-check the import steps above.

-- Sanity check: every transaction should map to a real account
-- (this should return 0 rows if the import and foreign key are correct)
SELECT t.transaction_id, t.account_id
FROM bank_transactions t
LEFT JOIN account_holders a ON t.account_id = a.account_id
WHERE a.account_id IS NULL;
