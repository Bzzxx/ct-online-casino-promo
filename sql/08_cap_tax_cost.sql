-- BigQuery
-- What the deduction cap cost in money, per licensee and cap period.
-- extra_tax_from_cap = tax actually paid minus the tax that would be paid
-- if all promo could be deducted (regulator's formula, footnotes 4-5). That no-cap tax
-- is floored at $0 per month: tax can't go negative, so months where promo is bigger
-- than win don't overstate the cost. Without the floor the total would be $52.4M, not $42.1M.
-- approx_ngr = win - promo - tax: a rough company-style NGR (promo at face value).
WITH monthly AS (
  -- one row per licensee per month
  SELECT
    licensee,
    cap_period,
    month_end,
    win,
    promo_wagered,
    promo_deduction,
    tax_payment,
    IF(month_end <= DATE '2026-09-30', 0.18, 0.20) AS tax_rate
  FROM `ct-gaming.ct_gaming.operator_month_metrics`
  WHERE licensee IN ('MPI Master Wagering License CT, LLC', 'Mohegan Digital, LLC')
    AND month_end > DATE '2021-10-31'          -- Oct 2021 is a partial month
)
SELECT
  licensee,
  cap_period,
  COUNT(*)                                                       AS months,
  ROUND(SUM(promo_wagered) / COUNT(*))                           AS promo_per_month,
  ROUND(SUM(win) / COUNT(*))                                     AS win_per_month,
  SUM(promo_wagered - promo_deduction)                           AS promo_above_cap,
  ROUND(SUM(tax_payment - tax_rate * GREATEST(0, win - promo_wagered))) AS extra_tax_from_cap,
  SUM(win - promo_wagered - tax_payment)                         AS approx_ngr,
  SAFE_DIVIDE(SUM(win - promo_wagered - tax_payment), SUM(win))  AS approx_ngr_margin
FROM monthly
GROUP BY licensee, cap_period
ORDER BY licensee, MIN(month_end);
