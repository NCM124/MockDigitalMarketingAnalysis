# Mock Digital Marketing Campaign Cost Efficiency Analysis

**Links** [Tableau Dashboard](https://public.tableau.com/app/profile/nicholas.marino/viz/MockDMCampaignCostEfficiencyAnalysis/CostEfficiencyDashboard) | [Python Notebook](PythonCostEfficiency.ipynb) | [SQL Queries](SQLCostEfficiencyQueries.sql) | [Kaggle Dataset](https://www.kaggle.com/datasets/rabieelkharoua/predict-conversion-in-digital-marketing-dataset)

In this project, I analyzed the cost efficiency of a mock digital marketing campaign using a synthetic Kaggle dataset of 8,000 customers. It allowed me to showcase and apply newly developed technical skills in SQL, Python (pandas & SciPy libraries), and Tableau to determine which campaign types, channels, spend levels, and customer segments convert most efficiently.

## Limitations 

* The calculated conversion rate for this project is absurdly high, and I'm very aware of it. It is not a real-world benchmark for any digital marketing campaign, but my analytical and strategic process remains applicable to actual scenarios. I chose this specific dataset because its high usability rating meant well-documented data that I could load, query, and export across all of my tools without error.
* The dataset is simulated; its ConversionRate column did not align with its Conversion column, so I had to calculate every rate directly from Conversion. Email metrics were also inconsistent (22.2% of rows show more clicks than opens, which is impossible), so I left them out of the analysis. A quick chi-square check showed age, gender, and income were not statistically significant factors in conversion (all p > 0.05).
* There’s no revenue or date information, so I can’t assess profitability or seasonal trends.

## Process

I started in SQL (SQLite), using CTEs and window functions like RANK() and NTILE() to calculate cost per conversion and conversion rate by campaign type, channel, spend quartile, and purchase history. I then moved to Python, using pandas and SciPy in a Jupyter Notebook to validate the data, confirm my results matched the SQL output, and run chi-square tests for statistical significance. Lastly, I exported the summary tables and a customer-level file with my new segment columns to Tableau, where I built my dashboard and recommendations. I formatted percentages and currency symbols for display only so that the exported CSVs kept raw numbers that Tableau can format itself.

## Observations

* **Overall KPIs:** 8,000 customers, 87.65% conversion rate, $5,705.58 cost per conversion, $5,000.94 ad spend per customer.
* **Campaign type:** Conversion campaigns were the most efficient, with the lowest cost per conversion ($5,312.06) and the highest conversion rate (93.36%). The other types ranged from $5,797.34 to $5,924.66 at about 85.6% to 85.8%, and campaign type was significantly associated with conversion (p < 0.001).
* **Channel:** Differences were small, with cost per conversion from $5,612.07 (PPC) to $5,809.28 (Email) and no significant association with conversion (p = 0.594). Conversion campaigns were the cheapest type in every channel, and Conversion campaigns on PPC were the best combination ($5,137.65).
* **Spend tiers:** Conversion rate was nearly flat from Q1 to Q2 (82.80% to 83.25%), grew to 92.15% in Q3, and reached only 92.40% in Q4, while cost per conversion climbed from $6,756.15 in Q3 to $9,416.08 in Q4 (about $2,660 more). This suggests diminishing returns at the highest spend level.
* **Purchase history:** Customers with 3+ previous purchases converted at 89.78% to 90.95% vs 81.00% for 0-2 purchases, and were overall cheaper to convert ($5,484.53 to $5,598.68 vs $6,184.43).

## Recommendations

1. **Shift budget toward Conversion campaigns.** Conversion campaigns recorded the lowest cost per conversion at $5,312.06, the highest conversion rate (93.36%), and the most cost-effective performance across all five channels.
2. **Test a per-customer spend cap near $7,400.** Spending beyond the Q3 range added only 0.25 percentage points of conversion for about $2,660 more per conversion.
3. **Prioritize customers with 3 or more previous purchases.** These customers converted about 9 to 10 percentage points higher than customers with 0 to 2 purchases (and they cost less to convert).

Because this is observational data, these are associations, not proof of cause. I would run an A/B test, such as capped vs. current spend, before allocating any budget elsewhere.
