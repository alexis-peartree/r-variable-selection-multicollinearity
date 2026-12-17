# Variable Selection & Multicollinearity | Pizza Nutrition (R)
# Alexis Peartree | Portfolio adaptation of an academic exercise
# Run in the directory containing PizzaCal.csv

pizza_full <- read.csv('PizzaCal.csv')
stopifnot(nrow(pizza_full) > 0,
          identical(names(pizza_full)[3:10],
                    c('import','mois','prot','fat','ash','sodium','carb','cal')))
pizza <- na.omit(pizza_full[, 3:10])
stopifnot(nrow(pizza) == 300)

# Predictor composition: moisture/protein/fat/ash/carbohydrates sum roughly to 100g.
pizza$composition_sum <- with(pizza, mois + prot + fat + ash + carb)
print(summary(pizza$composition_sum))
pizza$composition_sum <- NULL

# Baseline ordinary least squares model
fit.full <- lm(cal ~ ., data = pizza)
print(summary(fit.full))

# Diagnostics: optional packages car and klaR
show_multicollinearity <- function(model) {
  if (requireNamespace('car', quietly = TRUE)) {
    print(car::vif(model))
  } else {
    message('Install car to display its VIF diagnostics.')
  }
  if (requireNamespace('klaR', quietly = TRUE)) {
    print(klaR::cond.index(model, data = pizza))
  } else {
    message('Install klaR to display its condition-index diagnostics.')
  }
}
show_multicollinearity(fit.full)

# Stepwise AIC search, constrained to always retain fat and carb.
# NOTE: test='F' prints F-test summaries but selection is still penalty-based.
fit.small <- lm(cal ~ fat + carb, data = pizza)
fit.step.15p <- step(
  fit.full,
  scope = list(lower = formula(fit.small), upper = formula(fit.full)),
  direction = 'both', test = 'F', k = 2, trace = 0
)
print(summary(fit.step.15p))

# Larger penalty, corresponding approximately to a 5% one-df chi-square cutoff.
kval <- qchisq(0.05, df = 1, lower.tail = FALSE)
print(kval)
fit.step.05p <- step(
  fit.full,
  scope = list(lower = formula(fit.small), upper = formula(fit.full)),
  direction = 'both', test = 'F', k = kval, trace = 0
)
print(summary(fit.step.05p))

# Inspect collinearity after both selections.
show_multicollinearity(fit.step.15p)
show_multicollinearity(fit.step.05p)

# Domain-informed alternative: remove carbohydrate from the selected model.
# This is a separate exploratory model, not the output of constrained selection.
fit.nocarb <- lm(cal ~ mois + fat + ash, data = pizza)
print(summary(fit.nocarb))
show_multicollinearity(fit.nocarb)

# Simple model inventory (in-sample only; these are not validation scores).
models <- list(full = fit.full, step_k2 = fit.step.15p,
               step_k384 = fit.step.05p, without_carb = fit.nocarb)
model_inventory <- data.frame(
  model = names(models),
  terms = vapply(models, function(x) paste(attr(terms(x), 'term.labels'), collapse = ', '), ''),
  adjusted_R2 = vapply(models, function(x) summary(x)$adj.r.squared, 0.0),
  residual_SE = vapply(models, function(x) summary(x)$sigma, 0.0)
)
print(model_inventory)

# Descriptive graphics; save from RStudio as desired for the README.
pairs(pizza[, c('mois','prot','fat','ash','carb')],
      main = 'Nutrient Relationships')
plot(fit.nocarb, which = 1)  # Residuals versus fitted
plot(fit.nocarb, which = 2)  # Residual Q-Q
