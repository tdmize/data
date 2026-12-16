# CHANGELOG -- irt_coef

## v2.0.0 -- 15dec2026, new engine; standard errors for the standardized coefficient

**Errors fixed.** `sort` ordered the values but not the item names, so rows had the wrong names. When the
variance of the latent variable was not fixed at 1, as with the `gsem` default, the standardized coefficients
were wrong. Other latent variables and covariates in an item's equation were left out of the variance of y*.
`irt_coef` stopped with an error after `irt 1pl`.

**New.** The standard error, test, and confidence interval are for the standardized coefficient; before, they
were for the coefficient as estimated, which `statistics(coefse)` now shows. Complementary log-log and
continuous items are supported, as are models with several latent
variables, and covariates. `latent()` is needed only when the model has more than one latent variable. New
options: `statistics()`, `level()`, `labwidth()`, `statwidth()`, `norownum`, and `store()`.

Items without a y* (nominal, partial credit, rating scale, three-parameter, and count items) are left out with
a note, or stop the command when no other items remain.

**Behavior to know about.** The results are posted in `e()`, and the model is kept as `_irt_src`. Uses
`_irt_engine.ado`, shared with `irt_me`. Requires Stata 16.

Gate: `test_irt_me_v06`.
