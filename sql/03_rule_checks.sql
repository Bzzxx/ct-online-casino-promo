-- BigQuery
-- Checks that reported figures follow the regulator's own rules (dataset footnotes 4 and 5).
-- Tolerance $1-2 = rounding in the source.
-- Expected: all four counts = 0
WITH rules AS (
  -- one row per licensee per month
  SELECT
    *,
    CASE
      WHEN month_end <= DATE '2022-09-30' THEN 0.25
      WHEN month_end <= DATE '2023-09-30' THEN 0.20
      ELSE 0.15
    END                                            AS promo_cap_pct,
    IF(month_end <= DATE '2026-09-30', 0.18, 0.20) AS tax_rate
  FROM `ct-gaming.ct_gaming.online_casino_clean`
)
SELECT
  COUNTIF(ABS(wagers - patron_winnings - cancelled_wagers - win) > 1)                         AS bad_win,
  COUNTIF(ABS(win - promo_deduction - taxable_ggr) > 1)                                       AS bad_taxable_ggr,
  COUNTIF(ABS(promo_deduction - GREATEST(0, LEAST(promo_wagered, promo_cap_pct * win))) > 2) AS bad_deduction,
  COUNTIF(ABS(tax_payment - GREATEST(0, taxable_ggr) * tax_rate) > 2)                         AS bad_tax
FROM rules;
