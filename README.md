# Did Connecticut's Tax Cap Cut Casino Bonuses?

Monthly regulator data for Connecticut's online casino market, Nov 2021 – Oct 2026. SQL in BigQuery, dashboard in Tableau.

🔗 **[Dashboard on Tableau Public](https://public.tableau.com/app/profile/anastasiia.bzhelenko/viz/CT_online_casino_promo_business/Dashboard)**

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
5. **Put a price on the cap:** tax paid minus the tax that would be paid if all promo were deductible.
6. **Built the dashboard** in Tableau from the monthly series.

## Findings

- **The cap cost the two operators $42M in extra tax** over five years: $29.6M for MPI, $12.5M for Mohegan. That's about 10% of all the tax they paid.
- **MPI gave out more in bonuses than it won in the first year:** $1.18 of promo per $1 of GGR. Then $0.38, then $0.19, about a 6× drop. Not all of it is cutting: monthly promo fell from $15.3M to $5.4M (2.8×) while monthly GGR grew from $13.0M to $27.8M (2.1×).
- **But the cut didn't come with the cap change.** The cap dropped to 20% in Oct 2022. MPI kept spending $11.9–22.1M a month through December, then went down to $3.4M in January 2023. My guess is that the launch promotions ended, but aggregated data can't prove that.
- **Mohegan didn't cut its bonuses. The cap did all the work.** It stayed at $0.14–0.22 per $1 of GGR, and in dollars it gave more every period ($1.2M → $2.9M → $5.8M a month). In the first year 100% of its promo was deductible. By the 15% period only 70% is.
- **Why Mohegan didn't cut: the cap made bonuses only a little more expensive.** Only the part above 15% of GGR is taxed, about 7 cents per $1 of GGR, so the cap costs it about 1.2% of GGR. A bonus dollar above the cap costs $1.18 instead of $1. If bonuses bring in more than 18% extra, cutting them would lose money. MPI also ended up at the same ~$0.20, which looks like the market level. That part is my reasoning, not something the data proves.
- **Both operators now sit above the cap almost every month** (35 and 36 of the last 37). That makes the tax rate predictable: 18% × (1 − 15%) ≈ 15.3% of GGR. The real rate is 15.4% for both.
- **MPI's win didn't fall after the cut:** $16.7M in Dec 2022, $17.0M in Jan 2023, $19.0M in Mar 2023.

## Recommendations

For an operator in this market:
1. **Budget bonuses on after-tax cost.** Above the cap a bonus dollar costs $1.18, and from October 2026 (tax goes to 20%) it costs $1.20.
2. **Test bonuses with a holdout before scaling them.** MPI cut most of its bonuses and its GGR kept growing, so part of the launch spend probably wasn't needed.
3. **Don't cut just because the cap tightened.** For Mohegan the cap costs about 1.2% of GGR. Cutting only makes sense if the extra bonus dollar returns less than 18%.

## What Went Wrong First

- **I started from the wrong rule.** My first plan said the cap was *removed* in Oct 2022. The footnotes say it was *tightened* twice. Now I read the footnotes before I write the question.
- **My first headline was "the cap made MPI cut bonuses."** Then I looked at the monthly rows, and the drop came three months later. That gap became the main finding.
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
- **Brands aren't in the data.** Industry sources link MPI to DraftKings and Mohegan Digital to FanDuel, but that's an outside mapping.
- **It's unclear whether bonus bets are counted in wagers,** and that affects hold.
- **Promo is taken at face value** in the money numbers. The real cost of a bonus to the operator can be lower.

## Next Steps

- **Connecticut sports betting** has the same operators and the same cap. If MPI's sports promo also dropped in January 2023, it was a company decision, not a reaction to the casino cap.
- **Other states (NJ, PA, MI) in the same months.** If MPI cut bonuses everywhere, the cap had nothing to do with it.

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
