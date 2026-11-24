-- BigQuery
-- Raw table: all columns loaded as STRING (numbers contain thousands separators,
-- month is text like "2026 Oct 31 12:00:00 AM").
-- Output grain: one row per licensee per month
CREATE OR REPLACE TABLE `ct-gaming.ct_gaming.online_casino_clean` AS
SELECT
  licensee,
  fiscal_year,
  DATE(PARSE_DATETIME('%Y %b %d %I:%M:%S %p', month_ending))          AS month_end,
  SAFE_CAST(REPLACE(wagers, ',', '') AS INT64)                         AS wagers,
  SAFE_CAST(REPLACE(patron_winnings, ',', '') AS INT64)                AS patron_winnings,
  SAFE_CAST(REPLACE(cancelled_wagers, ',', '') AS INT64)               AS cancelled_wagers,
  SAFE_CAST(REPLACE(online_casino_gaming_win, ',', '') AS INT64)       AS win,              -- GGR in industry terms
  SAFE_CAST(REPLACE(promotional_coupons_or_credits, ',', '') AS INT64) AS promo_wagered,
  SAFE_CAST(REPLACE(promotional_deduction, ',', '') AS INT64)          AS promo_deduction,
  SAFE_CAST(REPLACE(total_gross_gaming_revenue, ',', '') AS INT64)     AS taxable_ggr,      -- regulator's "Total GGR" = win - promo_deduction
  SAFE_CAST(REPLACE(tax_payment, ',', '') AS INT64)                    AS tax_payment,
  notes
FROM `ct-gaming.ct_gaming.online_casino_raw`;
