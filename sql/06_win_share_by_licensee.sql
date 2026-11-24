-- BigQuery
-- One row per licensee: share of total win, months reported, months with negative win.
-- Justifies focusing on the two main licensees.
SELECT
  licensee,
  COUNT(*)                                   AS months,
  COUNTIF(win < 0)                           AS months_negative_win,
  SUM(win)                                   AS win,
  SAFE_DIVIDE(SUM(win), SUM(SUM(win)) OVER ()) AS win_share
FROM `ct-gaming.ct_gaming.online_casino_clean`
GROUP BY licensee
ORDER BY win DESC;
