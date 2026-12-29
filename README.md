# Marketing Campaign Cost-Effectiveness Analysis

**Smarter budget decisions start with a closer look and a tested plan.**

SQL Server and Power BI analysis of 2,000 marketing campaigns (Kaggle dataset).

## Summary

- Five campaigns, each with a spend of exactly 500,000, make up 40% of gross spend.
- Overall cost per acquisition (CPA) is $16.02 with them and $10.04 without them.
- Without them, named channels perform similarly ($9.48 to $10.39).
- The highest-spend quarter has a higher CPA than the lowest ($11.56 vs $7.19, without the five).

**Recommendation:** verify the extreme records, test smaller budgets before scaling, and improve campaign tracking.

## Business problem

A marketing team needs to know which channels and campaign types turn spend into clicks and conversions efficiently. The raw data has duplicates, inconsistent labels, missing conversions and negative spend. There is no revenue data, so this project measures cost-effectiveness, not profit or ROI.

### Key questions

1. Which channels and campaign types deliver conversions at the lowest cost?
2. Does higher spend bring proportionally more conversions?
3. Do campaigns with high click-through rates also convert cheaply?
4. Do accounting adjustments or missing conversions change the conclusions?

## Data flow

```
CSV (2,020 rows)
  -> dbo.stg_marketing_campaign          raw table
  -> dbo.vw_marketing_campaign_cleaned   types and labels standardised
  -> dbo.vw_marketing_campaign_bands     duplicates removed, bands added
  -> Power BI
```

## Data cleaning

| Issue | Treatment |
|---|---|
| ISO and British date formats | Converted to `DATE` |
| `$` signs in spend | Removed |
| Misspelled channels | Standardised; `N/A` became `Unknown` |
| Mixed `Active` values | Converted to `TRUE` / `FALSE` |
| Campaign type inside campaign name | Extracted to its own column |
| Second, sparse clicks column (`Clicks2`) | Excluded |
| 20 extra rows for repeated campaign IDs | One row kept per campaign ID |
| Inconsistent tag on `CMP-01377` | Set to `EM` in the raw table |
| Missing conversions (200 campaigns) | Left as `NULL` |
| Negative spend (19 campaigns) | Kept, reported as adjustments |
| End date before start date (78 campaigns) | Marked `Date error` in the duration band |

### Bands

- `Click_Band`: quarters by clicks.
- `Spend_Band`: quarters by non-negative spend (S1 lowest, S4 highest); negative spend is grouped separately.
- `CTR_Band`: thirds by click-through rate.
- `Duration_Band`: 0-7, 8-14 and 15+ days.

## Metric definitions

| Metric | Definition |
|---|---|
| Gross spend | Sum of positive spend |
| Spend adjustment | Sum of negative spend |
| Net spend | Gross spend plus adjustments |
| CTR | Clicks / impressions |
| CPC | Positive spend / clicks |
| CPA | Positive spend / conversions, using only campaigns with a known conversion value |
| Conversion rate | Conversions / clicks |

Ratios are calculated from totals, not by averaging each campaign's ratio.

## Headline figures

| Measure | Value |
|---|---|
| Campaigns | 2,000 |
| Gross spend | $6,234,809.36 |
| Adjustments | -$19,288.80 |
| Net spend | $6,215,520.56 |
| CTR | 3.01% |
| CPA | $16.02 |

## Findings

### Channels

| Channel | CPA, all campaigns | CPA, without five extremes |
|---|---|---|
| Unknown | $9.17 | $9.17 |
| Instagram | $9.48 | $9.48 |
| TikTok | $10.21 | $10.21 |
| Facebook | $24.56 | $10.03 |
| Google Ads | $10.31 | $10.31 |
| Email | $26.32 | $10.39 |

### Spend level

The highest-spend quarter has a CPA of about $24.00 against $7.20 for the lowest. Without the extremes the gap is $11.56 against $7.19. This is an association, not proof that higher budgets cause higher costs.

### Campaign type

Conversion rates range from 10.78% (BlackFriday) to 11.62% (Launch), so campaign type makes little difference.

### Unknown channel

100 campaigns have no channel. Their tags are `XX` or `INVALID`, so the channel could not be recovered.

## Recommendations

1. **Verify the five extreme records** before changing Email or Facebook budgets.
2. **Test before scaling:** compare several moderate campaigns with one large one.
3. **Study the most efficient campaigns,** using audience and creative information from outside this dataset.
4. **Improve tracking:** require channel, tag and conversion values, and record a reason for negative spend.

## Dashboard

- **Page 1, Overview:** headline cards, cost by channel, and spend against conversions.
- **Page 2, Deep dive:** conversion rate by campaign type, CTR against CPA, efficient campaigns, and CPA for active campaigns.
- **Slicers:** year and month, spend flag, channel and campaign type.

<!-- Add dashboard screenshots here -->

## Assumptions and limitations

- Negative spend is **assumed** to be accounting adjustments. The data does not confirm this or give adjustment dates.
- The five extreme records cannot be verified, so results are reported with and without them.
- CPA excludes campaigns with unknown conversions.
- There is no revenue, audience or creative data.
- Findings come from a public dataset and describe associations only.

## How to reproduce

1. Create the database `marketing_campaign_data` in SQL Server (2016 SP1 or later).
2. Import the CSV as `dbo.stg_marketing_campaign`.
3. Set `Campaign_Tag` to `EM` for `CMP-01377`.
4. Run the cleaned view script, then the bands view script.
5. Check that the bands view returns 2,000 rows.
6. Open the `.pbix` file, point it to your server and refresh.
