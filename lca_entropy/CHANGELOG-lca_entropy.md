# CHANGELOG -- lca_entropy

## v2.0.0 -- 17dec2026, error fixes and new options

Entropy is unchanged for unweighted models with one latent class variable, when the data used to fit the model
are in memory.

**Errors fixed (all gave wrong results without a message).**

- Frequency weights: the weights were not applied to the sum, but the N was the weighted N. Entropy was far too
  high (.976 rather than .719 for the help-file example entered as frequencies).
- Sampling weights and `svy`: entropy ignored the weights. The weights used to fit the model are now used;
  `noweights` gives the earlier result, which is also what Stata's `lcstats` reports.
- `svy, subpop()`: entropy used all of the observations, not the subpopulation.
- More than one latent class variable: only the number of classes of the first variable was used.
- Estimates loaded with `estimates use`, or data reloaded after fitting the model: entropy was always 1. If
  observations had been dropped, entropy was calculated from those that were left. These are now errors.
- A variable in the data named `LCA_Entropy` was displayed instead of the entropy statistic.

**Other fixes.** `model()` no longer changes the active estimates. Variables beginning with `__prpprob` and
`__sumpprob`, the scalar `LCA_Entropy`, and the matrix `classmat` are no longer created, replaced, or dropped. Using
the command after another type of model is now an error that stops a do-file. `decimals()` works for 6 to 8 and
does not allow a list. There are no more "missing values generated" messages. Posterior probabilities are in
double precision. The help file named `irt_me` in the authorship section.

**New.** `models()` takes several stored models and shows the classes, N, AIC, BIC, and entropy of each;
`model()` still works. `classes` adds the size, number assigned, and average probability of each class. `fmm`
models are documented as supported. Notes are shown for models that did not converge and for models with one class.
Results are returned in `r(table)`, `r(classes)`, `r(k_classes)`, and `r(N)`, in addition to `r(entropy)`.

**Package.** Requires Stata 15, the first version with `lclass()`. The distribution date in the `.pkg` file that
`net install` uses had not been changed for v1.0.2, so `ado update` did not offer that version.

Gate: `test_lca_entropy_v02`.
