# CHANGELOG -- irt_me

## v2.0.0 -- 15dec2026, new engine; averaged effects

The command was rewritten. One engine (`_irt_engine.ado`, shared with `irt_coef`) reads the model in
`e()`, calculates every prediction, and gets the standard errors of all of the effects together with the
delta method, so any of them can be tested against each other.

**Changes to results.** The default is now the effect of a centered + SD change averaged over the
normal distribution that the model assumes for the latent variable. This is not an average marginal
effect: it does not average over the people in the sample. Version 1.0.1 reported the effect at the mean, now `atmeans`. The
change is one SD of the latent variable rather than one unit; the two are the same when its variance
is fixed at 1, as it is after `irt`.

**Errors fixed (all gave wrong results without a message).**

- `irt rsm`: the category intercepts were left out, so every prediction was wrong.
- A binary item followed by a count item: the count item's row repeated the binary item.
- A list of items in a model with several item types: an item could be given another item's model.
- Nominal items with a base other than the first category: rows had the wrong category labels.
- Covariates in an item's equation were set to 0. They are now averaged over.

**Other fixes.** Continuous items work, as documented. `latent()` after `irt` no longer stops the command.
Errors now stop a do-file. `range` uses the estimation sample. Categories come from the estimation sample.
Full value labels are shown. Results are returned rather than left in matrices named MEMs.

**New models.** `irt 3pl`, with common or separate guessing parameters; probit and
complementary log-log links, binary and ordinal; binomial, beta, gamma, and lognormal items; several latent
variables; latent variables predicted by other variables; higher-level latent variables; loadings that differ
by a covariate; `svy` with its degrees of freedom.

**New options.** `amount()`, `centered`, `uncentered`, `atmeans`, `totalme`, `sort`,
`statistics()`, `level()`, `labwidth()`, `statwidth()`, `norownum`, and `store()`. `start()` and `end()` take several
values. `latent()` is needed only when the model has more than one latent variable.

**Behavior to know about.** The marginal effects are posted in `e()`, as `mecompare` does, so `metest`,
`coefplot`, and `esttab` work. The model is kept as `_irt_src`: `irt_me` finds it when run again, and other
commands need `estimates restore _irt_src` first. `start()` alone now gives the effect at that value; in 1.0.1
the change ran from `start()` to .5. Requires Stata 16.

**Help file, 16dec2026.** Wording revised to match the website. The command is unchanged.

Gate: `test_irt_me_v06`.
