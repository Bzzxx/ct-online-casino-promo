# Dataset footnotes (copied from data.ct.gov, 2026-11-22)

Source: Connecticut Department of Consumer Protection, "Selected Online Casino Gaming Data", https://data.ct.gov/d/imqd-at3c

(1) Monthly payments are due to the State by the 15th of the following month.
(2) The operation of the online casino gaming began on October 12, 2021.
(3) This amount shall only include coupons and credits issued for use for gaming in the state and redeemed in the State of Connecticut.
(4) Per Public Act 21-23, from October 2021 – September 2022 the promotional deduction is limited to the lesser of 25% of online casino gaming Win/Loss, or actual promotional coupons or credits wagered. From October 2022 – September 2023 this limit drops to 20%, and to 15% thereafter.
(5) Payment rate is 18% of Gross Gaming Revenue until September 2026; 20% for all subsequent periods. Monthly payment is the greater of the calculated payment or $0 (if calculated payment is negative).
(6) MPTN began on-reservation online casino gaming on December 7, 2021, the Mohegan Tribe began on-reservation online casino gaming on May 6, 2022.
(7) In July 2024, Mohegan Digital, LLC's online gaming operator identified and reported data latency issues that caused errors in the May 2024 payment calculations submitted to the State of Connecticut. Mohegan Digital, LLC amended their May 2024 return, which resulted in a decrease of $679 in both Wagers and Win/(loss) and a decrease of $104 in Payment. Amended figures are shown above.
(8) In June 2025, the MPI Master Wagering License CT, LLC online gaming operator revised an issue with backend changes with how free credits are categorized and amended March and April 2025 returns and reduced Promotional Coupons by $4,973,493 and $5,123,114 respectively. No other originally reported amounts were effected. Corrected amounts are shown here.

## Original column names → names used in this project

| Original (CSV) | Raw table (BigQuery) | Project name |
|---|---|---|
| Licensee | licensee | licensee |
| Fiscal Year | fiscal_year | fiscal_year |
| Month Ending | month_ending | month_end (DATE) |
| Wagers | wagers | wagers |
| Patron Winnings | patron_winnings | patron_winnings |
| Cancelled Wagers | cancelled_wagers | cancelled_wagers |
| Online Casino Gaming Win/(Loss) | online_casino_gaming_win | win |
| Promotional Coupons or Credits Wagered (3) | promotional_coupons_or_credits | promo_wagered |
| Promotional Deduction (4) | promotional_deduction | promo_deduction |
| Total Gross Gaming Revenue | total_gross_gaming_revenue | taxable_ggr |
| Payment (5) | tax_payment | tax_payment |
| Notes | notes | notes |
