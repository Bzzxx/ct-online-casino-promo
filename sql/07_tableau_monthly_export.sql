-- BigQuery
-- One row per licensee per month, two main licensees, for the Tableau chart
-- (promo intensity over time with lines at Oct 2022 and Oct 2023 cap changes).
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
