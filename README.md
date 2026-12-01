# Customer churn analysis and machine learning (Ecobank Togo) 🇹🇬

**Step 2 of the [AI for Togo](https://github.com/aifortogo) use case "Customer churn in retail banking".**

This project takes the synthetic banking dataset built in [step 1](https://github.com/aifortogo/I_ecobank_togo_Synthetic_data_generation) and shows how to explore it, build first predictive models in R, and explain their results to a business audience.

> **Disclaimer.** All data is **fictional and randomly generated**. It contains no real customer information. Ecobank Togo is used as a study case only; this project is **not affiliated with, endorsed by or based on data from Ecobank**.

## Business question

Customer churn is a key indicator for banks: a high rate points to weaknesses in service quality, products or satisfaction, and it makes growth more expensive. Can data science help identify which customers are at risk, and why?

Two approaches are considered:
1. **Classification** (logistic regression, random forest): will a customer leave, yes or no?
2. **Survival analysis**: what is the probability that a customer leaves in the next x days? *(planned, not implemented yet)*

## Data

Input: `ecobank_togo_customer_targets.csv` from step 1 (5,000 customers, 21 columns): demographics, customer type, region, urban / rural setting, balances, investments, fraud exposure, credits, and three rule-based targets (churn, retention, campaign).

## What the report covers

- **Exploratory analysis**: distributions of continuous variables, data description, correlations, churn rate by segment
- **Modelling**: 80 % / 20 % train and validation split
  - logistic regression with forward selection, then backward selection, then a final combined model
  - alternative link functions (probit, complementary log-log)
  - random forest with variable importance
- **Evaluation**: accuracy, confusion matrix, misclassification error, ROC curve, concordance, KS statistic, optimal cut-off
- **Explainability**: break-down plots that show how each variable contributes to a single prediction, with a path towards a dashboard

## Main results (honest summary)

- Overall accuracy is around **68 % to 72 %** depending on the model. Logistic and random forest models perform similarly, with no sign of overfitting.
- Accuracy alone is misleading here: the modelled target is rare, so the models **detect very few of the positive cases**. Sensitivity is the metric to improve.
- **Customer type** is the only variable with a clearly significant effect (employees and individuals differ from business customers). Age, gender, fraud exposure and number of credits are not significant.

These results are modest, and that is expected. The data is synthetic and its targets were built from simple business rules, so there is little hidden signal for a model to find. The value of this project is the **method**: a complete, reproducible workflow from data to explanation.

## Repository content

- `II_ecobank_togo_customers_churn.html`: the full report, with code and results
- R code and source files of the report
- Data: read from step 1 (`Data_Out/ecobank_togo_customer_targets.csv`)

## How to run

```r
install.packages(c("tidyverse", "readr", "kableExtra", "DT", "Hmisc", "corrplot",
                   "randomForest", "pROC", "InformationValue", "DALEX", "breakDown"))
# Update the path of the input CSV at the top of the script, then knit the report.
```

## Next steps

- [ ] Handle class imbalance (resampling, class weights) and tune the decision threshold
- [ ] Add survival analysis (time to churn)
- [ ] Compare with gradient boosting
- [ ] Interactive dashboard (flexdashboard / Shiny)
- [ ] From model to business case: costs, benefits and retention actions

## Contribute

Ideas, improvements, corrections and translations are welcome.
Open an **Issue**, or fork the repository and send a **Pull Request**. Please use synthetic or public data only.

## License

MIT, see `LICENSE`. You are free to use, adapt and share, with attribution.

## Author

Maurice Teko, [AI for Togo](https://github.com/aifortogo)

