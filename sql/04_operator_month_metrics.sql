-- BigQuery
-- One row per licensee per month, with derived metrics.
-- Monthly ratios are for charts only; period comparisons use SUM/SUM (see 05).
CREATE OR REPLACE VIEW `ct-gaming.ct_gaming.operator_month_metrics` AS
SELECT
  licensee,
  month_end,
  CASE
    WHEN month_end IS NULL THEN NULL
    WHEN month_end <= DATE '2022-09-30' THEN '25%'
    WHEN month_end <= DATE '2023-09-30' THEN '20%'
    ELSE '15%'
  END                                              AS cap_period,
  CASE
    WHEN month_end IS NULL THEN NULL
    WHEN month_end <= DATE '2022-09-30' THEN 0.25
    WHEN month_end <= DATE '2023-09-30' THEN 0.20
    ELSE 0.15
  END                                              AS promo_cap_pct,
  wagers,
  win,
  promo_wagered,
  -- Sensitivity variant for footnote 8: the footnote says MPI Mar/Apr 2025 promo was
  -- reduced and corrected figures are shown, but these two months look ~2x their neighbours.
  -- Treated as a hypothesis, not as corrected data.
  promo_wagered - CASE
    WHEN licensee = 'MPI Master Wagering License CT, LLC' AND month_end = DATE '2025-03-31' THEN 4973493
    WHEN licensee = 'MPI Master Wagering License CT, LLC' AND month_end = DATE '2025-04-30' THEN 5123114
    ELSE 0
  END                                              AS promo_wagered_adj,
  promo_deduction,
  taxable_ggr,
  tax_payment,
  SAFE_DIVIDE(win, wagers)                         AS hold_pct,
  SAFE_DIVIDE(promo_wagered, win)                  AS promo_intensity,      -- meaningless when win <= 0
  promo_wagered - promo_deduction                  AS promo_over_cap,
  SAFE_DIVIDE(tax_payment, win)                    AS effective_tax_rate    -- meaningless when win <= 0
FROM `ct-gaming.ct_gaming.online_casino_clean`;
