-- BigQuery
-- One row per licensee per month, two main licensees, for the Tableau chart
-- (promo per $1 of win by month, with the cap shown as a step by cap_period).
SELECT
  licensee,
  month_end,
  cap_period,
  win,
  promo_wagered,
  promo_deduction,
  promo_intensity,
  hold_pct
FROM `ct-gaming.ct_gaming.operator_month_metrics`
WHERE licensee IN ('MPI Master Wagering License CT, LLC', 'Mohegan Digital, LLC')
ORDER BY licensee, month_end;
