# Connecticut's bonus cap added $42M to two online casinos' tax in five years, but only one cut bonuses

Monthly regulator data for Connecticut's online casino market, Nov 2021 – Oct 2026. SQL in BigQuery, one-page analysis in Tableau.

🔗 **[One-page analysis on Tableau Public](https://public.tableau.com/app/profile/anastasiia.bzhelenko/viz/CT_online_casino_promo_business/Dashboard)**

![Dashboard](docs/dashboard.png)

## Question

Connecticut lets online casinos subtract bonus money from their taxable revenue, but only up to a cap. The cap shrank twice: 25% of GGR in the first year, 20% in the second, 15% after that. Every bonus dollar above the cap is taxed like revenue.

So: **when bonuses got more expensive, did operators give fewer of them?**

## Data

| | |
|---|---|
| Source | CT Department of Consumer Protection, [Selected Online Casino Gaming Data](https://data.ct.gov/d/imqd-at3c) |
| Downloaded | 22 Nov 2026 |
| Grain | one row per licensee per month, 235 rows |
| Operators | MPI Master Wagering and Mohegan Digital (99.7% of all win). Two small on-reservation licensees are left out |

The regulator's names don't match iGaming terms, and this tripped me up at first:
- **Win/(Loss)** is GGR (wagers − winnings − cancelled wagers).
- **Total Gross Gaming Revenue** in the file is *not* GGR. It's the tax base: Win minus the allowed promo deduction.
- **Promotional Coupons or Credits Wagered** is the bonus money players actually played.

Footnotes with all the rules: [`data/footnotes.md`](data/footnotes.md).

## What I Did

1. **Loaded the CSV into BigQuery as text** (numbers have commas, months are text like `2026 Oct 31 12:00:00 AM`) and cleaned it in SQL.
2. **Checked the regulator's own math.** I recomputed win, deduction, tax base and tax payment from the footnote rules for every row.
3. **Built a monthly view** with promo per $1 of GGR, hold, and the cap for each month.
4. **Compared the three cap periods** using SUM/SUM ratios, not averages of monthly ratios.
5. **Put a price on the cap:** tax actually paid minus the tax that would be paid if all promo were deductible (no cap). The no-cap tax is floored at $0 per month: in 8 months MPI's promo was larger than its GGR, and tax can't go negative. Without the floor the total would be $52.4M, not $42.1M.
6. **Built the one-page analysis** in Tableau from the monthly series.

## Findings

- **Without the cap, the two operators would have paid $42M less tax** over five years: $29.6M less for MPI, $12.5M less for Mohegan. That's about 10% of all the tax they paid. This is the cost of having a cap at all, not only of tightening it: $14.8M came in the 25% year, $6.7M in the 20% year and $20.6M in the 15% period.
- **MPI gave out more in bonuses than it won in the first year:** $1.18 of promo per $1 of GGR. Then $0.38, then $0.19, about a 6× drop. Not all of it is cutting: monthly promo fell from $15.3M to $5.4M (2.8×) while monthly GGR grew from $13.0M to $27.8M (2.1×). Mohegan's GGR grew 3.2× over the same time. MPI's share of the two operators' GGR declined about 3 pp a year (60% in 2022 → 48% in 2026) with no break at the January 2023 cut, so the data doesn't link the cut to the share loss.
- **But the cut didn't come with the cap change.** The cap dropped to 20% in Oct 2022. MPI kept spending $11.9–22.1M a month through December, then went down to $3.4M in January 2023. Its promo had already come down from the spring 2022 peaks ($32.2M in March, $30.0M in May) to $12–18M a month by the summer, before the cap changed, but the step down to today's level happened in January. My guess is that the launch promotions ended, but aggregated data can't prove that. The three-month gap alone is weak evidence, since January is also when annual budgets reset. A stronger hint: MPI was far above the cap already in the 25% year, when the cap cost it about 17% of GGR, and it didn't cut then. For an operator that far above the cap, an extra bonus dollar wasn't deductible at 25% or at 20%, so tightening the cap didn't change what that dollar cost.
- **Mohegan didn't cut its bonuses; it gave more.** Promo per $1 of GGR rose from $0.14 to $0.21, then $0.22, and in dollars it gave more every period ($1.2M → $2.9M → $5.8M a month). The share of its promo that was deductible fell from 100% in the first year to 70% in the 15% period, because the cap went down while its promo per $1 of GGR went up. At its first-year $0.14 it would still deduct everything under the 15% cap.
- **Why Mohegan may not have cut: the cap made bonuses only a little more expensive.** Only the part above 15% of GGR loses the deduction, about 7 cents per $1 of GGR, so since Oct 2023 the cap has cost it about 1.2% of GGR on average (0.7–1.8% in single months). A bonus dollar above the cap loses the 18-cent tax deduction (20 cents from Oct 2026), so the cap only flips the decision for bonuses that pay back within 18 cents of break-even. MPI also ended up at about the same level as Mohegan (~$0.20). That part is my reasoning, not something the data proves.
- **Both operators now sit above the cap almost every month** (35 and 36 of the last 37). That makes the tax rate predictable: 18% × (1 − 15%) ≈ 15.3% of GGR. The real rate is 15.4% for both. From Oct 2026 the tax is 20%, so the same math gives ≈ 17%.
- **MPI's win didn't fall after the cut:** $16.7M in Dec 2022, $17.0M in Jan 2023, $19.0M in Mar 2023.

## Recommendations

For an operator in this market:
1. **Budget bonuses on after-tax cost.** Both operators are above the cap almost every month, so every extra bonus dollar gets no deduction: it loses 18 cents of tax relief, and 20 cents from October 2026 (tax goes to 20%).
2. **Test bonuses with a holdout before scaling them.** Monthly totals can't show whether a bonus pays back; only a holdout can.
3. **Don't cut just because the cap tightened.** For Mohegan the cap has cost about 1.2% of GGR since Oct 2023. The cap only changes the decision for bonuses that pay back within 18–20 cents of break-even.

## What Went Wrong First

- **I started from the wrong rule.** My first plan said the cap was *removed* in Oct 2022. The footnotes say it was *tightened* twice. Now I read the footnotes before I write the question.
- **My first headline was "the cap made MPI cut bonuses."** Then I looked at the monthly rows, and the drop came three months later. That gap changed the story: the cut most likely wasn't about the cap.
- **The first NULL check skipped columns.** `SAFE_CAST` turns bad values into NULL, and a NULL makes a rule check pass silently. I rewrote the check to cover every column and run before the rule checks.

## Data Checks

- **235 rows in, 235 rows out.** No NULLs, no duplicate licensee × month.
- **The regulator's numbers follow its own rules:** 0 rows off by more than $2 (rounding) in any of the four checks.
- **October 2021 is a partial month** (launch on Oct 12), so it's excluded from comparisons.
- **Footnote 8 doesn't match the file.** It says MPI's Mar–Apr 2025 promo was corrected down by ~$5M a month. The file shows $10.6M and $11.0M, about twice the months around them. I ran the numbers both ways: 0.195 vs 0.185 in the 15% period, same conclusion.
- **Mohegan's May 2024 amendment** (−$679) is already in the data.

## Limitations

- **The first cap period is also the launch year.** Operators buy players with bonuses in the first months of a new market, so launch and cap effects can't be separated. This is the biggest weakness of the before/after comparison.
- **Two operators and monthly totals only.** There are no players and no games, so no retention, ARPU or game mix.
- **No control group.** The cap changed for both operators at the same time, so before/after can't prove cause.
- **It's unclear whether bonus bets are counted in wagers.** That affects hold and the absolute cost of a bonus dollar. The lost 18-cent deduction above the cap holds either way.
- **Promo is taken at face value** in the money numbers. The real cost of a bonus to the operator can be lower.

## Next Steps

- **Connecticut sports betting** has the same operators and the same cap. If MPI's sports promo also dropped in January 2023, it was more likely a company decision than a reaction to the casino cap.
- **Other states (NJ, PA, MI) in the same months.** If the same brand cut bonuses in other states too, the cap is unlikely to be the cause.

## How to Run

1. In BigQuery, create a dataset `ct_gaming` and upload the CSV as `online_casino_raw` with all columns as STRING.
2. In each SQL file, replace `ct-gaming` with your project ID.
3. Run the files in order, `01` → `08`. The output of `07` is the data for the dashboard, `08` gives the money numbers.

```
├── data/
│   ├── ct_online_casino_2026-11-22.csv
│   └── footnotes.md
├── docs/
│   └── dashboard.png
└── sql/
    ├── 01_create_clean.sql
    ├── 02_null_check.sql
    ├── 03_rule_checks.sql
    ├── 04_operator_month_metrics.sql
    ├── 05_cap_period_comparison.sql
    ├── 06_win_share_by_licensee.sql
    ├── 07_tableau_monthly_export.sql
    └── 08_cap_tax_cost.sql
```

## Stack

`SQL` | `Google BigQuery` | `Tableau`
