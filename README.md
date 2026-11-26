# SaaS Subscription Revenue & Churn Analytics

## Project Overview

This project analyzes a SaaS subscription business using SQL and Tableau to understand recurring revenue, subscription churn, regional performance, and payment activity.

The analysis uses a SaaS subscription dataset and BigQuery for data analysis. The results are presented through an interactive Tableau dashboard.

## Business Questions

- How much Monthly Recurring Revenue (MRR) does each subscription plan generate?
- Which plans contribute the most to total MRR?
- How does monthly invoiced revenue change over time?
- What is the monthly subscription churn rate?
- Which regions contribute the most recurring revenue?
- What do payment attempts reveal about payment activity and status?

## Tools & Technologies

- SQL
- Google BigQuery
- Tableau
- Excel
- GitHub

## Key Findings

- Current MRR is approximately **1.39 million**.
- Annualized Recurring Revenue (ARR) is approximately **16.65 million**, calculated as current MRR × 12.
- The business has **4,035 active subscriptions**.
- Enterprise and Scale plans together contribute approximately **73.3% of total MRR**.
- Regional MRR is relatively evenly distributed across LATAM, EMEA, APAC, and North America.

## Dashboard

The Tableau dashboard includes:

- MRR by Plan
- Monthly Revenue Trend
- Monthly Subscription Churn Rate
- Current MRR by Region
- Payment Attempts by Status

[View the Tableau dashboard screenshot](02_Tableau/Screenshot%202026-11-26%20191041.png)

## Dataset

Dataset: SaaS Subscriptions & Customer Churn
Source: Analytics Engineering
Version used: 1.0.0
License: CC BY 4.0

Source: [https://www.analyticsengineering.com/datasets/saas-subscriptions](https://www.analyticsengineering.com/datasets/saas-subscriptions)

The dataset is used for educational and analytical purposes. Attribution is provided to the original dataset source.

## Important Notes

- ARR is an annualized run-rate based on current MRR. It is not actual revenue collected during the year.
- Monthly revenue represents invoice amounts, not necessarily cash received.
- Payment activity is based on payment attempts, which may include retries.

## Project Structure

```text
SaaS-Subscription-Revenue-Churn-Analytics/
├── 01_SQL/
│   └── SaaS_Subscription_Analytics.sql
├── 02_Tableau/
│   ├── SaaS_Subscription_Revenue_Churn_Analytics.twbx
│   └── Dashboard Screenshot
└── 03_Dataset/
    ├── Original dataset CSVs
    └── Summary CSVs used in Tableau
```

## Author

Created as a portfolio project to practice SQL-based business analysis and Tableau dashboard development.
