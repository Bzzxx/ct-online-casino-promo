-- BigQuery
-- SAFE_CAST returns NULL instead of failing, so every parsed column is checked here.
-- Run this BEFORE 03_rule_checks.sql: a NULL makes a rule check silently pass.
-- Expected: row_count = 235, every null_* = 0
SELECT
  COUNT(*)                          AS row_count,
  COUNTIF(month_end IS NULL)        AS null_month,
  COUNTIF(wagers IS NULL)           AS null_wagers,
  COUNTIF(patron_winnings IS NULL)  AS null_winnings,
  COUNTIF(cancelled_wagers IS NULL) AS null_cancelled,
  COUNTIF(win IS NULL)              AS null_win,
  COUNTIF(promo_wagered IS NULL)    AS null_promo,
  COUNTIF(promo_deduction IS NULL)  AS null_deduction,
  COUNTIF(taxable_ggr IS NULL)      AS null_taxable_ggr,
  COUNTIF(tax_payment IS NULL)      AS null_tax
FROM `ct-gaming.ct_gaming.online_casino_clean`;

-- Duplicate check: one row per licensee per month expected.
-- Expected: no rows returned
SELECT licensee, month_end, COUNT(*) AS rows_per_key
FROM `ct-gaming.ct_gaming.online_casino_clean`
GROUP BY licensee, month_end
HAVING COUNT(*) > 1;
