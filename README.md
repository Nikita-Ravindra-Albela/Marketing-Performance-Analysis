# Marketing Campaign Performance Analysis

End-to-end analysis of ~2,000 marketing campaigns: data cleaning in **SQL Server**, metric definitions in **Power BI (DAX)**, and a two-page dashboard covering spend, funnel metrics and acquisition cost by channel.

> **Headline finding:** after cleaning, the channels are almost indistinguishable on efficiency (CPA ≈ $9.2–$10.4, CPC ≈ $1.2–$1.3). An apparent "Email and Facebook are expensive" pattern in the raw data came from five `$500,000` spend values and an inconsistent CPA calculation, not from real channel performance. See [Key findings](#key-findings).

![Dashboard overview](images/dashboard_overview.png)
<!-- [Add screenshots of both pages to /images] -->

## Dataset

- **Source:** [Kaggle:Marketing Campaign Data (Messy)] (https://www.kaggle.com/datasets/govindsingh9447/marketing-campaign-data-messy). Licence: MIT.
- **Size:** 2,020 raw rows, 12 columns (one row per campaign).
- **Period:** campaign start dates from 2023-01-01 to 2024-01-01.
- **Columns:** `Campaign_ID`, `Campaign_Name`, `Start_Date`, `End_Date`, `Channel`, `Impressions`, `Clicks`, `Spend`, `Conversions`, `Active`, `Campaign_Tag`.
- Raw file: `data/marketing_campaign_data_messy.csv`

## Tools

SQL Server (cleaning and validation), Power BI (data model, DAX measures, dashboard), Python/pandas (initial EDA).

## Data cleaning (SQL Server)

The raw file is deliberately messy. Each issue below was found by profiling the data in SQL, and the script for each fix is in `sql/`. Raw values are kept in the staging table; cleaned values are written to separate columns.

1. **Campaign type extracted from `Campaign_Name`.** Campaign type is not a column in the raw data, so it was parsed out of the name (e.g. `Q3_Winter_CMP-00003` → Winter), giving four types: Winter, Launch, BlackFriday, Summer. The quarter in the name matches the real start-date quarter only about 25% of the time (chance level), so campaign type is used as a label, not as evidence of seasonality.

2. **Mixed date formats in `Start_Date`.** The column mixed ISO dates (1,835 rows, with and without a timestamp) and British `dd/mm/yyyy` dates (185 rows). My initial Python EDA did not surface this pattern; SQL pattern checks did. All values were converted to ISO to match `End_Date`, which was already ISO. Because 67 British dates are ambiguous (day ≤ 12), the day-first reading was sanity-checked: 97% of those rows give a plausible campaign duration vs 7% if read month-first.

3. **Duplicate `Clicks` column removed.** A second `Clicks` column (40 values) was a parsing artefact. Its values exceeded `Impressions` in every row (e.g. 86,385 clicks vs 86,305 impressions), violating the business rule that clicks cannot exceed impressions. The column was dropped entirely and the valid `Clicks` column kept.

4. **Duplicate campaigns removed.** 20 campaigns appeared twice with identical records, and the duplicates were dropped (2,020 → 2,000 rows). For one campaign the two records differed only in `Campaign_Tag` (a parsing issue); the correct tag was recovered from the record that had it.

5. **`Spend` standardised.** Spend was stored as mixed text (317 rows carried a `$` prefix). The symbol was removed (`REPLACE(LTRIM(RTRIM(Spend)), '$', '')`) and the column converted to `DECIMAL(18,2)`, after checking that every value converted cleanly and none had more than two decimals. Two further problems were found:
   - **19 campaigns (0.95%) with negative spend** (−$19.3K in total). Because this is a Kaggle dataset, these were **converted to positive with `ABS(Spend)`**, treating them as funded campaigns: each row has its own impressions and clicks, and the absolute values imply normal CPCs ($0.59–$1.83 vs $0.53–$1.96 for the rest). The change is flagged in `spend_sign_corrected` and the original values remain in the raw staging table. **In a real project, I would confirm these with the accounting team** to establish whether they are accounting adjustments or entry errors before deciding how to treat them. Sensitivity: flipping, excluding or leaving them as is moves CPA by at most about $0.10 ($10.04 flipped or excluded, $9.94 left as is) and CPC by about $0.01. Flipping raised total spend by $38.6K (about 0.6%).
   - **5 campaigns at exactly $500,000** (next-highest value $8,922; 99th percentile $7,183). [Decision: excluded as placeholder/invalid, or otherwise. Document your choice.]

6. **Missing `Conversions` (200 of 2,000, 10%).** Left as NULL in SQL, not filled. See [Missing conversions](#missing-conversions).

7. **`Active` standardised.** The column mixed representations of the same value (`True`/`False`, `Yes`/`No`, `Y`, `1`/`0`) and was converted to a single boolean.

**Also handled** [confirm these match your SQL]:
- Channel typos (`E-mail`, `Insta_gram`, `Tik_Tok`, `Gogle`, `Facebok`) standardised to five channel names.
- 100 campaigns with no channel (no pattern by date, size or type; all carry an invalid tag, `XX` or `INVALID`) labelled `Unknown`, since the dataset gives no way to recover the value.
- Header whitespace trimmed (`' Campaign_ID '`, `'Clicks '`).
- 78 campaigns have `End_Date` before `Start_Date`. [Describe: flagged / excluded / kept.]

## Metric definitions

All metrics are ratios of **totals**, not averages of per-campaign ratios.

| Metric | Definition |
|---|---|
| CTR | Σ clicks ÷ Σ impressions |
| CPC | Σ spend ÷ Σ clicks |
| Conversion rate | Σ conversions ÷ Σ clicks, over campaigns with known conversions |
| CPA | Σ spend ÷ Σ conversions, over campaigns with known conversions |

CPA = CPC ÷ conversion rate, so a CPA difference between channels must come from CPC, conversion rate, or both.

```DAX
Spend (Known Conv) =
CALCULATE ( SUM ( Fact_Campaign[Spend] ), NOT ISBLANK ( Fact_Campaign[Conversions] ) )

CPA = DIVIDE ( [Spend (Known Conv)], SUM ( Fact_Campaign[Conversions] ) )

Clicks (Known Conv) =
CALCULATE ( SUM ( Fact_Campaign[Clicks] ), NOT ISBLANK ( Fact_Campaign[Conversions] ) )

Conversion Rate = DIVIDE ( SUM ( Fact_Campaign[Conversions] ), [Clicks (Known Conv)] )
```

## Key findings

*Cleaned data: 1,995 campaigns, $3.75M spend, CTR 3.01%, CPC $1.25. CPA and conversion rate use the 1,796 campaigns with known conversions.* [Confirm these after re-running the SQL.]

| Channel | Spend share | CPC | CPA | Conversion rate |
|---|---|---|---|---|
| Facebook | 20.9% | $1.27 | $10.01 | 12.6% |
| TikTok | 20.6% | $1.25 | $10.21 | 12.3% |
| Email | 18.6% | $1.26 | $10.41 | 12.2% |
| Google Ads | 18.3% | $1.29 | $10.31 | 12.6% |
| Instagram | 16.9% | $1.23 | $9.47 | 12.9% |
| Unknown | 4.7% | $1.16 | $9.17 | 12.7% |

1. **No channel is meaningfully more efficient.** CPA ranges from $9.47 to $10.41 across named channels, and CPC from $1.23 to $1.29. Differences this small should not drive budget decisions.
2. **The raw data told a misleading story.** On uncleaned data, Email showed a $35 CPA and 35% of spend. Three of its campaigns carried $500,000 each, which is $1.5M of Email's $2.2M "spend". Removing five rows changes the conclusion.
3. **Inconsistent CPA inputs bias the metric.** Dividing all spend by only the known conversions overstates CPA by about 12% on the cleaned data ($11.23 vs $10.04).
4. **Spend is spread evenly.** No channel takes more than about 21% of the budget.

# Recommendations

1. Hold the budget mix for now. The CPA gap between the best and worst named channels is under $1 ($9.47 Instagram vs $10.41 Email). That is too small to justify a reallocation on cost alone.
2. Run one controlled test. Shift ~10% of Email spend to Instagram for 6 weeks. Success means CPA stays at or below ~$10 and conversions don't fall. The upside is modest (well under 1% more conversions), so only scale it if revenue per customer holds up.
3. Measure value, not just cost. Add revenue and retention data and compare ROAS and CLV by channel. Email may reach existing customers, which could justify a similar CPA.
4. Close the tracking gaps. 5% of campaigns have no channel and 10% have no recorded conversions. Enforce channel tagging and conversion tracking at source before the next budget cycle.

## Limitations

- No revenue, customer or retention data, so CLV and ROAS cannot be calculated.
- Channel is missing for 5% of campaigns and cannot be recovered.
- The dataset appears synthetic (uniform conversion and click-through rates, random campaign naming), so findings illustrate method, not real-world performance.
- The treatment of spend anomalies is an assumption; results should be re-run if that decision changes.
- Conversions are credited to the channel recorded in the file; multi-touch attribution is not possible.

## Lessons

- Validate data before computing metrics: five rows changed the headline finding.
- When values are missing, numerator and denominator must use matching rows.
- Check formats explicitly. Python EDA read the mixed date formats without error; SQL pattern checks exposed them.

## Repository structure

```
├── data/        raw CSV
├── sql/         cleaning and validation scripts
├── powerbi/     .pbix file
├── images/      dashboard screenshots
└── README.md
```

## Next steps

- Add spend-share and CPC-by-channel views, plus a monthly trend using `DimDate`.
- Fix the mislabeled and duplicate dashboard charts.
- With revenue data, extend to ROAS and CLV before any budget recommendation.

## Author

[Nikita Ravindra Albela] · [LinkedIn](www.linkedin.com/in/nikita-albela

) · [Email](nikitaalbela@31gmail.com
