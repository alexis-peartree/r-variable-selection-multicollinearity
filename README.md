# Pizza Nutrition Analysis | Variable Selection & Multicollinearity in R

**R Programming · Statistical Modeling · VIF Diagnostics · Stepwise Regression · Multicollinearity**

## Executive Overview

A regression model can explain almost all observed variation and still have unreliable individual coefficients. This project demonstrates that challenge using **300 frozen-pizza nutrition records**. I evaluated how strongly correlated nutritional variables affect calorie models, used constrained stepwise regression, and explored a simpler specification to improve coefficient stability.

**Business scenario:** Stakeholders want to understand pizza calorie content and specifically require fat and carbohydrate measures in the model. That reporting constraint creates a trade-off between stakeholder needs and controlling multicollinearity.

## Project at a Glance

| Dimension | Details |
| --- | --- |
| Dataset | 300 frozen-pizza samples, 100 g each |
| Target | Calories (`cal`) |
| Predictors | Imported status, moisture, protein, fat, ash, sodium, carbohydrates |
| Methods | OLS, VIF, condition indices, constrained stepwise selection |
| Tools | Base R, Quarto, optional `car` and `klaR` |

## 📊 Model Evaluation & Variable Selection

### Multicollinearity Assessment

The initial multiple linear regression model achieved an R² of approximately 99.94%, indicating exceptionally strong in-sample explanatory power. However, Variance Inflation Factor (VIF) analysis identified severe multicollinearity among several nutritional predictors.

### Variable Selection & Model Refinement

To investigate multicollinearity, I evaluated alternative regression specifications using stepwise variable selection and model diagnostics.

## Key Findings

| Analysis | Key Result |
| --- | --- |
| Full OLS Regression | R² = 99.94% |
| Multicollinearity Assessment | Maximum VIF approximately 62,784 |
| Simplified Exploratory Model | Maximum VIF approximately 4.82 |


1. **High fit did not mean stable coefficients.** The full OLS model reported **R² = 0.9994**, but a maximum condition index of approximately **4,046.58** and extreme nutrient VIFs indicated severe collinearity. The VIF for carbohydrate was about **62,784**; the VIF for imported status was only **3.18**, so not every predictor had extreme collinearity.
2. **Selection depended on its penalty.** With fat and carbohydrates protected, the default `k=2` stepwise search retained **moisture, protein, fat, ash, and carbohydrate**. Increasing the penalty to approximately `k=3.84` removed **protein**, leaving four predictors.
3. **Variable selection did not completely resolve collinearity.** The four-variable model still showed carbohydrate VIF approximately **30.51**.
4. **A simpler model highlighted the trade-off between statistical stability and business requirements.** A separate exploratory model using moisture, fat, and ash reduced VIFs to approximately **1.85, 4.61, and 4.82**, respectively. However, excluding carbohydrates conflicts with the original requirement to retain that predictor. Consequently, this specification serves as a diagnostic comparison rather than the recommended stakeholder-facing model.

### Business Insight

This analysis demonstrates that high explanatory power does not automatically guarantee reliable interpretation of individual regression coefficients.

Effective model development requires balancing statistical performance, predictor redundancy, interpretability, and business requirements.

The findings highlight the importance of evaluating both model fit and multicollinearity before selecting a final regression specification.


## Why Multicollinearity is Substantial

Moisture, protein, fat, ash, and carbohydrate together total approximately **100 grams per 100-gram sample**. This near-constant sum creates strong interdependence among nutrient predictors. It also helps explain why a calorie model fits the sample very tightly without guaranteeing well-identified individual coefficients.

## Analytical Workflow

1. Import the diet composition dataset and select the eight model-relevant columns.
2. Fit a full OLS calorie model to establish a baseline.
3. Evaluate condition indices and variance inflation factors (VIFs).
4. Perform two constrained stepwise searches, requiring **fat** and **carbohydrate** in the models.
5. Recalculate collinearity diagnostics for selected models.
6. Explore an alternative excluding carbohydrates to demonstrate the stability-versus-business-requirements trade-off.

**Method clarification:** R's `stats::step()` selects models using an information-criterion-style penalty. The `test='F'` setting displays F-test results, but model selection itself remains penalty-based. The different `k` values should not be described as literal p-value cutoff rules.


## Files

| File | Purpose |
| --- | --- |
| `README.md` | Executive overview and findings |
| `Variable Selection and Multicollinearity.R` | Reusable R script |
| `Variable Selection and Multicollinearity.qmd` | Reproducible Quarto report |
| `PizzaCal.csv` | Input dataset if permitted for public redistribution |

## Reproduce

1. Place `PizzaCal.csv` alongside the R and Quarto files.
2. Open the R script in RStudio and run it, or render the `.qmd` report to HTML with Quarto.
3. To display package-based collinearity diagnostics, install R packages `car` and `klaR`; the regression and selection analysis uses base R.
4. Confirm model output against the original report before publishing screenshots.

## Limitations and future improvements

- The exceptionally high in-sample R² does **not** demonstrate deployment readiness.
- Stepwise coefficient p-values are affected by model selection; interpret them cautiously.
- Strong compositional dependence makes isolated nutrient coefficients difficult to interpret causally.
- Validation on held-out data and sensitivity analysis of feature selection would strengthen this project.
- Check dataset permissions before committing the source CSV publicly.

---

**Author:** Alexis Peartree
