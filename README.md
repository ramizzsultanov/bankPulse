# BankPulse: Bank Telemarketing Conversion Analysis

An end-to-end analysis of a bank's telemarketing campaign: raw data in **MySQL**, aggregations in **SQL**, and a four-page interactive **Power BI** dashboard (DAX) that shows who subscribes to a term deposit, how the calls perform, and how history and the economy affect the result.

![Overview](screenshots/overview.png)

## Business question

Which customers, channels and conditions lead to a term-deposit subscription, and where should the call center focus its effort?

## Dataset

- **Source:** UCI Machine Learning Repository, *Bank Marketing* (`bank-additional-full`). Original paper: Moro, Cortez, Rita (2014), *A Data-Driven Approach to Predict the Success of Bank Telemarketing*. Please check the dataset page for its license terms.
- **Size:** 41,188 contacts, 4,640 subscriptions (conversion rate **11.27%**).
- **Target:** `subscription` (1 = the customer opened a term deposit).
- **Prepared columns:** `age_group`, `duration_group`, `campaign_frequency`, `previous_contact_status`, `previous_campaign_outcome`, `month_number`.
- **Data quality:** nulls, duplicates and `unknown` values are checked in `sql/01_prepare_data.sql`. The data has no nulls and 12 exact duplicate rows; they are reported but kept, so all 41,188 rows are used.

## Tools

| Step | Tool |
|---|---|
| Storage and aggregation | MySQL 8 (CTE, window functions, conditional aggregation) |
| Dashboard | Power BI Desktop, DAX measures, custom page backgrounds |
| Design | Custom light theme, dynamic highlight colors via DAX |

## Dashboard

| Page | What it answers |
|---|---|
| **Overview** | Headline KPIs and conversion by call duration, month, contact type, number of calls and weekday |
| **Customers** | Who converts: job x age heatmap, education, marital status |
| **Campaign** | How calls perform: decomposition tree of conversion drivers, call length, loans, duration summary |
| **Economy** | Context: previous campaign outcome, Euribor, employment variation rate |

![Customers](screenshots/customers.png)
![Campaign](screenshots/campaign.png)
![Economy](screenshots/economy.png)

## Key findings

| Finding | Number |
|---|---|
| Overall conversion | **11.27%** (4,640 of 41,188) |
| Calls longer than 10 minutes | **48.61%** (calls under 1 minute: 0.02%) |
| Previous campaign was successful | **65.11%** (1,373 customers) |
| Previously contacted vs. never contacted | 63.83% vs. 9.26% |
| Euribor below 2% vs. 2% and above | **24.46%** vs. about 5% |
| Cellular vs. telephone | **14.74%** vs. 5.23% |
| 1 call vs. 7+ calls | 13.04% vs. 4.61% |
| Students / retired | 31.43% / 25.23% |
| Age 17-25 | 20.95% (age 36-45: 8.51%) |
| Housing or personal loan | Differences under 1 percentage point |

Two details worth noting:

- Customers with no earlier campaign (`nonexistent`) convert at only 8.83%, but they bring **67.69% of all subscriptions** because the group is so large. The 3% of customers with a successful earlier campaign bring 19.27%.
- May holds **33% of all contacts** but converts at only 6.43%.

## Recommendations

1. **Prioritize warm leads.** Customers with a successful earlier campaign or an earlier contact convert at about 64-65%.
2. **Prefer the cellular channel** where possible (14.7% vs. 5.2%).
3. **Limit repeat calls** to the same customer and track their results; conversion falls from 13.0% at one call to 4.6% at seven or more.
4. **Test shifting effort away from May** with an A/B test, since it takes a third of the volume at a 6.4% rate.
5. **Target students, retirees and younger customers** with tailored offers.
6. **Use call duration as a quality signal** (coaching, scripts), not as a targeting variable.

## Limitations

- **Call duration** is known only after the call, so it describes a good conversation, not a predictor of who to call.
- **Economic indicators** (Euribor, employment variation rate) move together with time. They show the campaign context, not a proven cause.
- **Number of calls:** customers who say yes stop being called, so a high call count partly reflects customers who did not convert.
- **Small groups:** SQL queries exclude groups under 100 customers. The job x age heatmap still contains small cells that can look extreme.
- Observational data from a Portuguese bank (2008-2010); results may not transfer to other markets or periods.

## Repository structure

```
.
├── README.md
├── dashboard/
│   └── BankPulse.pbix
├── screenshots/
│   ├── overview.png
│   ├── customers.png
│   ├── campaign.png
│   └── economy.png
├── sql/
│   ├── 01_prepare_data.sql
│   └── 02_analysis.sql
└── data/
    ├── bank_additional.csv
    ├── bank_marketing_clean.csv
    └── aggregation/
```

## How to reproduce

1. Load `data/bank_additional.csv` (semicolon-separated) into a MySQL table named `bank_additional`.
2. Run `sql/01_prepare_data.sql` to run the data quality checks and create the `bank_marketing_clean` view.
3. Run `sql/02_analysis.sql` (MySQL 8.0+). It contains 18 queries: KPIs, customer profile, campaign behavior, history and economy, and advanced queries (job x age matrix, `RANK()` window function, CTE).
4. Open `dashboard/BankPulse.pbix` in Power BI Desktop. The report was built with data imported from MySQL; to refresh it, point the data source to your own MySQL server and database.

## Next steps

- Build a predictive model (for example logistic regression in R) **without** `duration` to avoid leakage, and evaluate it with ROC/AUC and a lift curve.
- Validate the recommendations with an A/B test.
- Automate the monthly refresh of the dashboard.

## Author

**Ramiz Sultanov**, Data Analyst | Business Analytics
LinkedIn: [https://www.linkedin.com/in/ramiz-sultanov/]

