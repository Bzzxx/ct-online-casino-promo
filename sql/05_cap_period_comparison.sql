-- BigQuery
-- One row per licensee per cap period, two main licensees only (~99.7% of total win).
-- Ratios are SUM/SUM, not averages of monthly ratios (small-win months would distort them).
SELECT
  licensee,
  cap_period,
  COUNT(*)                                              AS months,
  SUM(wagers)                                           AS wagers,
  SUM(win)                                              AS win,
  SAFE_DIVIDE(SUM(win), SUM(wagers))                    AS hold_pct,
  SAFE_DIVIDE(SUM(promo_wagered), SUM(win))             AS promo_intensity,
  SAFE_DIVIDE(SUM(promo_wagered_adj), SUM(win))         AS promo_intensity_adj,
  SAFE_DIVIDE(SUM(promo_deduction), SUM(promo_wagered)) AS share_promo_deducted,
  SAFE_DIVIDE(SUM(tax_payment), SUM(win))               AS effective_tax_rate,
  COUNTIF(promo_wagered > promo_cap_pct * win)          AS months_at_cap
FROM `ct-gaming.ct_gaming.operator_month_metrics`
WHERE licensee IN ('MPI Master Wagering License CT, LLC', 'Mohegan Digital, LLC')
  AND month_end > DATE '2021-10-31'          -- Oct 2021 is a partial month (launch on Oct 12)
GROUP BY licensee, cap_period
ORDER BY licensee, MIN(month_end);
