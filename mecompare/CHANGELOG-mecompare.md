# CHANGELOG -- mecompare

Version history lifted out of `mecompare.ado` at v0.4.7. `which
mecompare` printed all 87 of these lines (surface gate v1.1, cell
1.mecompare); the `.ado` now carries one banner line, matching
`meinequality.ado` and `totalme.ado`.

## v1.17.0 -- 14dec2026, expression(): a formula of each model's predictions

**`expression()`.** A new option gives a model's prediction as a formula of its own predictions, written as
in `margins, expression()`, with one part for each model, `(name: formula)`, as `nlcom` names its parts. The
models not named keep their default prediction, and two-part pairs their two-part prediction; with one
model the formula may be given alone. One call can so compare, e.g., dollars from a zero-inflated model of
$50 bins (`50*(predict(n) - 1 + predict(pr(0)))`), from a regression of ln(y + 1) (`predict(duan) - 1`), and
from a two-part model, with Difference rows or `metest` for each cross-model difference, and ratio rows
(headed Ratio) whose differences `metest` tests. Each formula model gets `predict(model(name)
expression(formula))` (suest2_p 0.2.0); with one model the call goes through suest2, as `time()` does. Each
model's rows equal the model alone with `marginsopt(expression())`; calls without `expression()` are
unchanged. Refused: a name not in `models()`, a formula on a model of a two-part pair, a formula without
`predict()` or with `model()` in it, two formulas for one model, a formula alone with two or more models,
multilevel models, `mi estimate` results, and `expression()` with `predict()`, `groups`, `time()`,
`ownsample`, `engine(gsem)`, or `expression()` in `marginsopt()`; `twopart()` with one model stays refused,
with or without `expression()`. A first build ran `models(Any) twopart(Any Amount)` as a one-model call and
ignored `twopart()`; battery gate 97 caught it before release. Gate 106 (`test_expression_gate106_v1_2`):
PASSED 121 / 0. Battery rev91 (99 gates, `run_rev91_battery` v2.44): all PASSED.

Help: the option in the synopsis and its entry after `predict()`; an example with a two-part model and a
regression of the log of the outcome (MEPS), in whole dollars with `decimals(0)`. Help examples
(`test_help_examples_v1_31`): PASSED 246 / 246.

## v1.16.1 -- 14dec2026, rratios heading under expression()

**`rratios` under `marginsopt(expression())`.** The ratio rows are now headed Ratio. They were headed
Risk ratio whenever the expression's text contained `pr(` (e.g., `predict(pr(0))` after `zinb`), though
an expression need not be a probability; mecompare cannot tell what an expression computes, so every
expression gets the neutral heading. The ratios are unchanged; the names `store()` gives the ratio rows
carry the heading and change with it. Without `expression()` nothing changes: a probability prediction,
including `predict(pr(0))` through `predict()`, is still headed Risk ratio. Found in the two-part article
work (`zinb`, `expression(50*(predict(n) - 1 + predict(pr(0))))`). Gate 105
(`test_rratios_expr_gate105`): PASSED 74 / 0.

Help: no change.

## metest.sthlp -- 14dec2026, help only

The "Scaling by a literal value" example (`metest 1 * #10`, ten times the effect of age) is replaced by
two, the owner's code, at the end of the Examples, since each fits its own model: after `logit`, the
marginal effects on the probability in percentage points (`metest 1 * #100`); after `reg`, the
marginal effects in standard deviations of the outcome, as a measure of effect size
(`global sd_wage = r(sd)`, then `metest 1 / #$sd_wage`). Eleven `{stata}` lines replace one, so the
help-examples gate is regenerated as `test_help_examples_v1_29`. metest.ado is unchanged (0.6.0).
Distribution-Date 20261214.

## v1.16.0 -- 02dec2026, mcompare(holm); uncentered effects after xtreg, fe

**`mcompare(holm)`.** Holm's step-down adjustment joins `bonferroni` and `sidak`. Within each set (a
nominal variable's contrasts within one model, by() or over() level and outcome; the Difference rows; the
ratio rows), the p-values in order are multiplied by m, m-1, ..., 1, each kept at least as large as the
one before it and at most 1, the adjustment `test, mtest(holm)` gives. Holm's method has no confidence
intervals, so the CIs are the Bonferroni ones, and the note under the table says so: "NOTE: p-values of
the contrasts are Holm-adjusted and CIs are Bonferroni-adjusted (Holm's method has no CIs) within each
variable and model; the Difference rows are adjusted as a set of their own." A bare `mecompare` (replay)
now prints the mcompare() note under the table too, and e(mcompare) is stored only when some contrasts
were adjusted. Owner's request and decisions (02dec2026). Gate 104 (`test_mcompare_holm_gate104`): PASSED
96 / 0 (v1_0 93 / 2: the gate split row names at their spaces, so it counted a row of `hours` with the
`race` rows).

Help: `holm` in the mcompare() entry, with a sentence on the CIs.

**`uncentered` after `xtreg, fe`.** `mecompare x, models(A B) uncentered` after `xtreg, fe` models
stopped r(498), "not estimable". After `xtreg, fe` the model's constant is a function of its slopes, so
the margin at the observed values has no variance, and `margins` then posted a variance of zero for
every margin in the call. mecompare now rebuilds that variance from the derivatives `margins` reports
and the system's covariance, and a margin with no variance is taken as not estimable only when its
estimate is 0 as well, as `margins` posts one it cannot estimate. The effects equal the centered ones,
each model's coefficient of x, and R's: A .679 (.042), B .521 (.044), difference .158 (.020). Found in the suest R audit.

**Plain `xtgee` models** with the family and link of a population-averaged command run through suest2
1.5.0 and _mec_canonical 1.9.0.

Gate 102 (`test_audit_fixes_gate102_v1_8`): PASSED 164 / 0.

Help: plain `xtgee` in the list of panel models.

## metest 0.6.0 -- 02dec2026, mcompare(holm)

`mcompare(holm)` adjusts the p-values of the `pwcompare`, `sequential` or `reference` rows of one call
by Holm's step-down method, as mecompare's option does; the CIs are the Bonferroni ones, and the note
says so: "NOTE: p-values are Holm-adjusted and CIs Bonferroni-adjusted (Holm's method has no CIs) for
the 10 comparisons." With `add`, only the call's own rows are adjusted. Gate 104.

Help: `holm` in the mcompare() entry, with a sentence on the CIs.

## v1.15.0 -- 19nov2026, survey subpopulations and replicate weights

**Survey subpopulations.** After `svy, subpop()`, mecompare now averages the marginal effects over
the subpopulation, and computes the quantities it takes from the data (standard deviations, means,
ranges, level shares) in the subpopulation too, with a note. It averaged them over the whole estimation
sample, as `margins` does after `svy, subpop()`: e(sample) of a `svy` fit marks every observation used
for the design, in the subpopulation or not, so the effects of a model fit on men aged 40 and older were
averaged over everyone in the data (nhanes2: .0078355, against .0079030 over the subpopulation;
probe_svyrep_v1_3 PART A). This holds for linearized `svy` too. A `subpop()` given in `marginsopt()`
is used as given. The note reads "NOTE: the models were fit with svy, subpop(if age >= 40 & female ==
0), so the marginal effects are averaged over that subpopulation, and the standard deviations and
other quantities taken from the data are computed in the subpopulation too."

**Replicate-weight survey models** (`svy brr`, `svy jackknife`, `svy bootstrap`, `svy sdr`) run
through suest2 1.4.0; the standard errors use the delta method from the replicate covariance, as
`margins` does after each model. With several models the standard-error column is labelled by the
method (BRR_SE, Jackknife_SE, Bootstrap_SE, SDR_SE), as one model's already was.

Gate 98 (`test_mecompare_svyrep_gate98`, PART M and PART L): PASSED (19nov2026).

Help: one paragraph in the svy section.

## v1.14.0 -- 18nov2026, twopart(): a two-part model beside other models

`twopart()` can name the two-part models' parts, each first part then its second part. The other
models in `models()` keep their own prediction, so `mecompare x, models(Any Amount Pois)
twopart(Any Amount)` compares the two-part model Any+Amount with a Poisson model of the same
outcome. One model may be in more than one pair: `twopart(Any Amount Any LnAmount, duan)` compares
a gamma and a log-outcome second part with the same first part. `duan` and `normal`, alone or after
the names and a comma, apply to the pairs whose second part is a `regress` model; a `glm` second
part keeps its mean (`twopart(duan)` refused a `glm` pair before). The table keeps the order of
`models()`, each pair in the place of the first of its models listed there. `twopart` alone still
pairs `models()` in order, with the same results. The models beside a two-part model must be
single-level models. A first part may be any model of whether the outcome is positive whose
prediction is its probability: `logit`, `probit`, `cloglog`, `hetprobit`, or `glm` with a binomial
family (before: `logit` or `probit`); a second part may be a `glm`, `regress`, `poisson`, or `nbreg`
model (before: `glm` or `regress`). Owner's request (18nov2026). Probe (`probe_mecompare_twopart_mixed_v1_0`): a
two-part prediction beside other models' predictions in one margins call = margins with
expression(). Gates 97 (`test_mecompare_twopart_named_gate97`) and 99
(`test_mecompare_twopart_first_gate99`).

The two-part code moved from mecompare's main program into three subprograms, which keeps the main
program well inside Stata's size limit for a program.

Help: the twopart entry ("a model of whether the outcome is positive, such as logit or probit, and a
glm, regress, poisson, or nbreg model of the outcome where it is positive") and its line in the
options list; an example of a two-part model and a Poisson model.

## v1.13.0 -- 16nov2026, time(#) beside multilevel, panel and ivregress models

`time()` no longer refuses multilevel, panel and `ivregress` models: suest2 1.3.0 combines `streg`
and Cox models with them and decides what can be combined. With an `ivregress` model the note under
the table says that mecompare computes robust standard errors for every model and to fit every
model without vce(robust). The Predicting line names every model: with `time()`, a model margins
gives no label is labeled "Default prediction". mecompare reads how margins named its results from
the results themselves, so a system whose models are named by equation is read correctly when the
first model is named otherwise (`xtlogit, fe` beside `streg`). Gate 95 (see suest2's CHANGELOG):
the rows and differences equal each model's own margins on the three routes. Gate 91 v1_7 170 / 0
(a Cox model stored with vce(robust) beside melogit or ivregress is now refused by suest2, r(322)).

**An effect a model cannot estimate is shown as `.`.** When the variable was omitted from a model
(it does not vary within groups in an `xtlogit, fe` model, say, or is collinear), or margins cannot
estimate a prediction the effect needs, the row showed 0.000 with SE 0.000, and a Difference using
it showed the other model's effect. Such a row, and any Difference that uses it, is now `.`, with a
note under the table (also on replay); when no effect is left, mecompare stops, r(498). mecompare
finds them by splitting each effect into each model's part: a part with no variance or no slope, or
one that uses a prediction with no variance, cannot be estimated. In `e(b)` they are 0 with zero
rows and columns of `e(V)`, and `e(k_noest)` counts them. Gate 96 (`test_mecompare_noest_gate96`).

**A fixed-effects model that dropped a covariate.** When a fixed-effects model drops a covariate
because it does not vary within groups, Stata's `margins` calls every counterfactual prediction not
estimable, so the model's other effects were 0.000 (now they would be `.`). With one such model
mecompare runs `margins` with `noestimcheck`: the dropped covariate's coefficient is fixed at 0 and
absorbed by the fixed effects, so it does not enter the prediction. When a cell of an interaction is
empty as well, the check stays, so an effect that needs the empty cell is not estimated. Gate 96 (E, K, L).

Help: the survival paragraph ends "time() cannot be combined with predict() or mestreg."; `e(k_noest)`.

## metest 0.5.2 -- 16nov2026, effects mecompare could not estimate

After mecompare, an effect posted as 0 with no variance (one mecompare could not estimate) is
refused, r(498), by number or by name, in expressions and in `pwcompare`, `sequential` and
`reference` lists. Gate 96.

## metest 0.5.1 -- 16nov2026, list comparisons labeled by name

Without `rownames()`, the rows of `pwcompare`, `sequential` and `reference` are labeled as
`metest a - b` labels its row, with `vs` for the minus: after `mecompare college, models(m1 m2 m3
m4)`, `metest 1/4, sequential reverse` reads `college` / `m1 vs m2`, `m2 vs m3`, `m3 vs m4` (was
`ME 1 vs ME 2`, ...); after `regress`, `ttl_exp vs age` (was `2 vs 1`). Levels of one factor
variable are named by level, with the variable heading the row, in expressions and list rows
alike: after `margins agec, post`, `metest 2 - 1` reads `agec` / `2 - 1` (was `2_agec -
1bn_agec`). Owner's request (16nov2026). Gate 94 (`test_metest_labels_gate94`): 262 / 0.

Help: the `pwcompare`, `sequential`, `reference` and `reverse` entries, and one sentence of "Use
after other commands". mecompare's help: the four-model example's three metest lines are now
`metest 1/4, sequential reverse`.

## v1.12.1 -- 15nov2026, time(#) with weighted models

`time()` no longer refuses models fit with weights but without `svy`; weighted `streg` models now
go through suest2 1.2.2 like the other weighted models. On simulated data (gate 92), with a
pweighted Weibull model alone and beside a pweighted logit, the rows equal each model alone, with
`time(5)` and with the default prediction. A Cox model with weights or `svy` is still refused. The
help's survival paragraph no longer says to fit weighted models with the `svy` prefix.

## metest 0.5.0 -- 15nov2026, sequential, reference and reverse

`metest 1 2 3, sequential` compares each listed estimate with the one before it (`ME 2 vs ME 1`,
`ME 3 vs ME 2`), as `margins ar.` does; `metest 1 2 3, reference` compares each with the first
one listed (`ME 2 vs ME 1`, `ME 3 vs ME 1`), as `margins r.` does. `reverse` turns the rows of
`pwcompare`, `sequential` or `reference` around, earlier minus later (`ME 1 vs ME 2`), so
`sequential reverse` is `margins a.`. Together they give the comparisons of marginaleffects'
`hypotheses()`: pairwise, revpairwise, sequential, revsequential, reference and revreference.
The list, `rownames()`, `mcompare()` (adjusting for the number of rows in the call), `add` and
r(table) work as they do with `pwcompare`. Refused, r(198): more than one of `pwcompare`,
`sequential` and `reference`, and `reverse` without one of them; `mcompare()` now requires one
of the three. Owner's request and decisions (15nov2026). Gate 93 (`test_metest_sequential_gate93`): 139 / 0,
including each comparison set against Stata's own `margins r.`, `a.`, `ar.` and `margins, pwcompare`.

Help: the second syntax line, the `sequential`, `reference` and `reverse` entries, and two
examples.

## v1.12.0 -- 14nov2026, time(#): effects on the probability of the event by a chosen time

`time(#)` gives the marginal effects of `stcox` and `streg` models as changes in the
probability that the event has happened by time #, one minus the survival probability (Jones
and Metzger 2019 and Metzger and Jones 2022 recommend interpreting duration models through
these probabilities). Cox models (`stcox`) are now accepted, with `time()` only. Every model
goes through suest2 (1.2.1), a single model too, and the rows of each `stcox` and `streg`
model come from `margins, predict(model(name) pr)`; the other models keep their default
prediction, so a logit of the same event can sit beside a Cox model. The prediction label is
"Pr(event by t=#)". With one model the standard errors are suest2's robust ones and the column
is labelled Robust SE (a `svy` model keeps Linearized SE). On the cancer data, with Cox and
Weibull models of age and drug, the effect of the second drug on the probability of death by
month 10 is -0.419 (Cox) and -0.439 (Weibull), as R's survival and flexsurv packages give them.

`time()` works with `groups` and `groupme`, `ownsample`, `over()`, `rratios`, `svy`
results (for `streg`) and `mi estimate` results. The conditions on a Cox model are suest2's:
Breslow ties, one record per subject, no delayed entry, and no weights, `strata()`, `tvc()`,
`shared()`, `offset()` or clustering. Refused, r(198), each message naming the model: a Cox
model without `time()`; `time()` with `predict()`, `expression()` in `marginsopt()`, `twopart`
or `engine(gsem)`; with a `mestreg` model; with a multilevel, panel or `ivregress` model; with a
weighted model fit without `svy` (the message points to the `svy` prefix); a Cox model with
weights or `svy`; and `time()` with no `stcox` or `streg` model.

The survival note: with `time()` it says the rows are changes in the probability that the
event has happened by the time; without it, after `streg` or `mestreg`, its last sentence now
points to `time(#)` in place of "which mecompare does not compute".

**groupme uses the table's predictions.** Its margins call carried no `predict()`, so with
`predict()` the group difference was on the model's default prediction while the table was on
the one requested (with `predict(xb)` after `ologit` it differenced two outcomes of the first
model). It now uses the same predictions as the table, from `predict()` or `time()`.

`_mec_canonical` 1.8.0 (suest2 package) admits `stcox` for mecompare only; meinequality and
totalme still refuse it.

Gate 91 (`test_mecompare_time_gate91`): one Cox model at t = 10 and 20, two and three models,
and Cox with logit and with Weibull equal R's values (estimates within 4e-11, standard errors
within 6e-10 relative); `groups`, `groupme`, `ownsample` and `over()` equal each model alone or
suest2 and margins by hand; `svy` rows equal Stata's own `svy` margins (2.5e-11); with `mi
estimate`, the rows for `streg`, Cox and logit models, and for `svy` models within `mi`, equal
Rubin's rules over each imputation's own suest2 and margins (within 2.1e-13 relative); the refusals and
notes as described; the help example. Rounds: 142 / 0 (v1_1, build v02); 147 / 0 (v1_2, parts A
to K, build v03); v1_3 and v1_4 for the mi part and the help example (10 / 0 to its stop, then
21 / 0; the stops were instrument defects). 170 checks in the battery copy, v1_5.

Help: the syntax table, the `time()` entry, the supported estimators, a Survival models
paragraph, and a Cox and Weibull example.

## v1.11.0 -- 12nov2026, ownsample: each model averaged over its own sample

`ownsample` averages each model's marginal effects over its own estimation sample, for
models whose samples partly overlap, such as models of the stages of a process (entering
college, then graduating among those who entered). By default every model is still
averaged over the same observations, those in any model's sample. mecompare makes one
margins call over() each observation's pattern of samples (which models' samples it is
in), weights each pattern by its share of a model's sample, and posts the result under the
names margins gives without over(), so the Differences, their standard errors and
`metest` keep the cross-model covariance. On nlsw88, with a logit of entering college
(2,244 women) and a logit of graduating among the 967 who entered (both on south, race,
age and wage), the effect of living in
the South on graduating is 0.1133 with `ownsample`, as the graduation logit gives it on its
own, against 0.1148 averaged over all 2,244. The amounts of change (a standard deviation,
a range) are computed over every model's observations, as under `groups`; the level shares
used by `meinequality()` and `totalme()` over each model's own.

The sample-size note with `ownsample` reads "Sample size varies across the models:
N_Enter=2244 ; N_Grad=967. With ownsample, each model's marginal effects are averaged
over its own estimation sample." The default note adds "Add ownsample to average each
model over its own sample."

Refused, r(198): one model; `ownsample` with `groups`, `twopart`, `over()`,
`engine(gsem)`, `atmeans` or a statistic such as (mean) in `covariates()`,
`vce(unconditional)` in `marginsopt()`, or `mi estimate` or `svy` results. Refused,
r(459): a model that cannot predict some observations in another model's sample because
of missing values on its variables; the message names the model and the count.

**Observations a model cannot predict.** When a model has a missing value on one of its
variables for an observation in another model's sample, margins averages every model over
the observations all of them can predict. The sample-size note, e(N) and e(sample) still
counted every observation in any model's sample (on nlsw88, 2,246, where margins used
1,878). Without `groups` or `twopart`, mecompare now drops those observations from its own
sample as margins does, so the note, e(N) and e(sample) count the observations used, and
the standard deviations and level shares are computed over them.

Gate 89 (`test_mecompare_ownsample_gate89`): on nlsw88, with `ownsample` each model's
effects equal the model's own `margins` over its own sample, and the Difference equals the
difference of the two, for the two stage logits, three models with `amount(sd)` (the
standard deviation over every model's observations), pweights, `by(race)`,
`meinequality()`, and `melogit` with `melogit` or `meprobit`; without `ownsample` the
results are unchanged. With a covariate missing in one model, e(N), e(sample) and the
standard deviation count the 1,878 observations margins uses, and `ownsample` is refused
with r(459). The other refusals are as described. Rounds: 25 / 6 (v1.0), 42 / 2 and 46 / 0
(v1.1, on the second and third builds). Gate 90 (`test_suest2_overown_gate90`): `groups`
and `ownsample` with two `melogit` models give each model alone.

Help: the syntax line, the `ownsample` entry, and an example.

## metest 0.4.0 -- 11nov2026, pwcompare and mcompare(); rownames()

`metest 1 2 3, pwcompare` compares the listed estimates pairwise in one table: each
later estimate in the list minus each earlier one, in the order `margins, pwcompare`
uses, labeled `ME 2 vs ME 1`, `ME 3 vs ME 1`, `ME 3 vs ME 2` (`2 vs 1` after
commands other than mecompare). The list takes ME numbers, ranges (`1/3`) and
coefficient names. Each row is `metest j - i`, run in turn, so a call without `add`
starts a new table and one with `add` adds to it; r(table) holds the rows.
`mcompare(bonferroni|sidak)` adjusts the p-values and, when shown, the confidence
intervals for the number of comparisons in the call, as mecompare's option does, with a
note under the table. Refused, r(198): `pwcompare` without a list or with one estimate,
a term that is not an estimate, an estimate listed twice, `mcompare()` without
`pwcompare` or with another method, a `rownames()` list of the wrong length, and a
label with a colon.

`rowname()` is now `rownames()`; `rowname()` still works, as an abbreviation. With
`pwcompare` it takes one label per estimate (`rownames("age 35" "age 40" "age 45")`
gives `age 40 vs age 35`, ...); labels of up to 14 characters are shown in full and
longer ones are shortened so the row label fits 32 characters. Any row label longer
than 32 characters (after a heading) is cut to 32. Owner's request and decisions
(11nov2026). Gate 87 (`test_metest_pwcompare_gate87`).

Help: a second syntax line, the pairwise-comparison options, the rownames() entry,
r(table), and one example.

## v1.10.0 -- 09nov2026, twopart: two-part models

`twopart` compares two-part models. A two-part model is two stored models: a `logit` or
`probit` model of whether the outcome is positive, and a `glm` or `regress` model of the
outcome where it is positive. `models()` lists each first part and then its second part, as
in `mecompare x, models(Any1 Amount1 Any Amount) twopart`, and each pair is one model in the
table, labeled `Any1+Amount1` (or by `mod1name()` and `mod2name()`); its e(b) names use
`Any1_Amount1`. The marginal effects are on the expected outcome, the first part's
probability times the second part's mean, from suest2's `predict(twopart())` (suest2
1.1.5). With a `regress` model of the log of the outcome as each second part,
`twopart(duan)` uses Duan's smearing estimate and `twopart(normal)` the normal-theory
retransformation. The Predicting line reads "Two-part mean of exp_tot", or "Two-part mean of
exp(lnexp), duan". The amounts, `over()`, `rratios` and `metest` work as for other models.
`twopart` may be typed bare, as `twopart()`, or shortened to `twop`; only an option of its
own is read that way, so a model or variable whose name starts with "twop" is left alone.

Refused, r(198): an odd number of models; a first part that is not `logit`, `logistic` or
`probit`, or a second part that is not `glm` or `regress`; `duan` or `normal` without a
`regress` second part; a second part fit on observations its first part does not count as
positive; `twopart` with `groups`, `predict()`, `engine(gsem)` or `expression()` in
`marginsopt()`; `mi estimate` results. No sample-size note prints with `twopart`, since a
second part uses fewer observations by design.

Two notes are fixed:

- The sample-size note said that each model keeps its own estimation sample, so the effects
  are the ones each stored model implies. mecompare does not do that: every model's effects
  are averaged over the same observations, those in any model's sample (on the 2004 MEPS, a
  glm fit on 15,946 observations gave -2,484 averaged over 19,386, against -2,728 over its
  own sample). The note now says so: "Sample size varies across the models: N_Any=19386 ;
  N_Amount=15946. The marginal effects of every model are averaged over the same 19386
  observations, those in any model's sample, so a model's effects can differ from the ones
  it gives on its own." The `engine(gsem)` note is unchanged.
- The note recommending `vce(robust)` printed for models fit with `vce(cluster)`, whose
  clustered standard errors mecompare reproduces. It now prints only when a model was fit
  with neither.

Gate 85 (`test_mecompare_twopart_gate85`): on the 2004 MEPS expenditures, mecompare's
two-part effects, Differences and `metest` equal `margins` with `predict(twopart())` on the
same suest2 system (within 1e-10; variances within 1e-9) for a factor variable, two and three
two-part models, a continuous variable's centered unit change, `twopart(duan)` and
`twopart(normal)`, `over()` and `rratios`; `amount(rate)`, a difference over 1/1000 of the
range, is within 4e-7 of `dydx()`. The labels, the Predicting line, the spellings, the
refusals and both notes print as described. Rounds: 51 / 1 (v1.0; the failure was the gate's
tolerance for `amount(rate)`), 3 / 0 (v1.1), 12 / 0 (v1.2, the option spellings and names
that start with "twop").

Help: the syntax line, the `twopart` entry, and an example with two two-part models.

## mecompare.sthlp -- 04nov2026, help only

The Mize and Han chapter is cited as forthcoming, under its final title and
book: "Marginal effects: a flexible method for substantively meaningful
interpretations across linear and nonlinear models," in *Understanding Data
Modeling and Data Analysis* (Edward Elgar Publishing). The help had the working
title, the book as *Handbook on Data Modeling and Data Analysis* with its
editor, and 2026; the two citations in the text now read "forthcoming". No .ado
moved; mecompare stays 1.9.0. Distribution-Date 20261104.

## v1.9.0 -- 20oct2026, rratios: ratios of the predictions under the marginal effects

`rratios` reports, under each variable's marginal effects, the ratio of the same
two predictions (end over start): headed "Risk ratio" when the predictions are
probabilities, "Ratio" otherwise (counts, means). As in Stata's eform output, z,
the p-value and the confidence interval come from the log of the ratio -- the
test is that the ratio equals 1 and the interval is exponentiated -- and the SE
shown is the ratio times the SE of its log, the delta-method SE that e(V) holds.
A nominal variable's contrasts repeat inside the block as "hi / lo". The ratio
rows are numbered and posted in e(b) like the other rows (names end in `_RR`), so
the ME numbers of later variables shift when `rratios` is on and metest can use
the ratios. With two models there is no cross-model ratio row; `metest` gives the
difference of the two ratios. No ratio is reported for `amount(rate)` rows or
where a prediction is zero or negative, with a note under the table;
`predict(xb)` is refused. `mcompare()` adjusts a nominal variable's ratios as a
set of their own, the interval on the log scale. Without `rratios` nothing moves.

Implementation: each model row records its two predictions as it is built; at
the end of the variable the new helper `_mec_rrrow` appends the heading and one
row per model row from `nlcom` of the log ratio, and the row spec adds the block
before the variable's closing line. Owner's decisions (20oct2026). Gate 79
(`test_rratios_gate79_v1_0`, 173 / 2, both failures instrument defects, fixed
in v1_1): against glm log-binomial eform and poisson on saturated models, and
against margins plus nlcom by hand.

Help: `rratios` in the Reporting group, its entry, and one example. metest.sthlp:
the `margins, post` example now takes the difference of two predicted
probabilities (`metest 2 - 1`, as `mecompare collegeB` gives), and a paragraph
points risk ratios to `mecompare, rratios`, noting that metest would test a
ratio against 0, which is not appropriate for risk ratios.

## v1.8.3 -- 05oct2026, the standard-error note for every panel model

As totalme 1.8.3 and meinequality 1.10.3. The note for multilevel and panel
models (1.7.1) printed for xtologit and xtoprobit, and for xtlogit, xtprobit,
xtcloglog and xtpoisson only with the re estimator. For xtreg, xtnbreg and
xtmlogit, and for the pa and fe estimators, the vce(robust) note printed
instead and recommended refitting with vce(robust), which suest2's help
advises against for every panel model and which suest2 refuses for most of
them. The test (`mecml#`, in the models loop) is now whether the model is an
xt command (`e(cmd)`, or `e(cmd2)` for xtgee and for clogit under xtlogit,
fe), so every panel model gets the note, whatever its estimator. Nothing else
moves (gate 78, `test_panel_vcenote_gate78_v1_0`).

Help: `models()` gains one sentence: "When a multilevel or panel model is
among the models, fit every model without vce(robust); suest2 then clusters
the standard errors on the highest-level group." The comparable-models
section adds that a multilevel or panel model pairs with a single-level model
only if that model is a regress, logit, probit, cloglog, poisson, nbreg,
ologit or oprobit (as suest2's help says).

## v1.8.2 -- 29sep2026, one blank line after the command and above each note; options table in the help

`di _newline(1)` prints two blank lines -- the `_newline` and the line end
every `display` adds -- so the output opened with two blank lines and each note
or message sat under two. All 67 are now `di ""`. The Predicting line and the
table's title print together (`matlist, noblank` when the Predicting line
prints), with one blank line before the table:

    . mecompare x2, amount(sd) model(simmod)

    Predicting: Pr(y)
    Marginal effects (N_simmod=5000)

                                     |  ME #   Estimate         SE      P>|z|

With `commands`, one blank line above the models' command lines (was three).
When the stored models were fit with `if` or `in`, two blank lines printed
even when no note followed; the blank line now prints with each note. Notes
that printed with no blank line above get one: the standard-error note, the
note that the model from the previous run is reused, a focal variable that is
also a `by()` variable, and a variable that is not a predictor in every model.
`melincom.ado` (retired stub): the same, one blank line each. Owner's
decisions (29sep2026). Only blank lines move (gate 74,
`test_spacing_gate74_v1_1`).

Help (30sep2026): a Syntax section lists every option in a table, one line
each, in seven groups (Models, Amount of change, Values of the variables,
Within levels of a variable, Nominal and ordinal variables, Prediction,
Reporting); the Options section follows the table's order under headings of
the same names, the group options under Models and `store()` last under
Reporting. No option's text changed. metest.sthlp: the same layout (Statistics,
Accumulating results, Display); metest.ado unchanged (0.3.2).

## v1.8.1 -- 28sep2026, the models' command lines only with commands

The command line of each model ("Model 1 (m1) is:" and the model) no longer
prints by default; the `commands` option prints it, before the margins and
suest2 commands it already printed -- as totalme 1.8.0 and meinequality 1.10.0
do. With one model, `commands` now prints its command line too (before, only
two or more models printed theirs). Help: `commands` names the models' commands. Owner's request (28sep2026).
Nothing else moves (gate 73, `test_siblings_gate73_v1_1`).

## v1.8.0 -- 28sep2026, readable labels in the table and in store() names

`store()` names its coefficients with the table's labels, so esttab and coefplot
show readable rows: `age + SD (centered)`, `Women - Men`, `Black - White`, and
with `by()`/`over()`, a `covariates()` or `start()` list, or a multi-category
outcome the level or outcome after a comma (`Black - White, Women`); total-ME and
ME-inequality rows read `race, ME Inequality`. Names were `race_BlackvWhite`,
`woman` (esttab's `label` then showed the variable label, not the contrast),
`age_collgrad_0`. When two variables would get the same name in one stored
estimate, the variable is added in parentheses; a name Stata will not hold as
written is stored in its valid-name form (`strtoname()`). A dot is stored as a
centered dot (`hours=40·5`): esttab, combining stored estimates, reads a dot as
factor-variable syntax. Names hold 32 characters
(measured: 33 refused); a longer label is cut with every part -- each side of
the contrast, the level, the outcome -- given an equal share and a short part
keeping its full text (`_mec_fit`); a cut that leaves a parenthesis open ends
with `)` (`age + 1 (center)`), since coefplot cannot read an open one. The table
uses all the room it has the same
way: contrast labels (were cut to 10 characters a side, 8 for binary
variables), `mod1name()`/`mod2name()`/`groupnames()` (10), and level and outcome
labels (13) are no longer cut to fixed lengths; row labels share the width
between outcome, model and level (`_mec_rowlab`) -- the label column less the 4
characters matlist indents a row, 8 for a contrast heading. The main table's coefficient
names (metest, lincom, coeflegend) do not change. Scripts that name stored
coefficients (e.g. coefplot `keep()` or `coeflabels()`) need the new names.
The "Predicting:" line (and `e(predict_label)`) of a multi-outcome model reads
`Pr(y)`, not `Pr(y==<first outcome>)` (owner's report, mlogit).
Owner's design (28sep2026; probes `probe_storenames_v1_0`, `v1_1`).

## v1.7.3 -- 28sep2026, the model in e() is m1 in store() names

With `models()` omitted, mecompare stores the model in e() under a temporary
name, and `store()` named its estimates after it: `mecompare, store(emod)`
saved `emod___000003`, titled "ME (__000003)". It now saves `emod_m1`, titled
"ME (m1)", matching the table's `m1` rows; `mod1name()` changes the table
label only, as it does with `models()`. The temporary name also reached two
one-model messages (a command mecompare does not support; a multilevel model
weighted without a stage weight); without `models()` they now say "the model
in memory", and with `models(mymod)` the first reads "model mymod is a ...".
Help: the `models()`-omitted bullet says `m1` is also the name in `store()`.
Reported by the owner (28sep2026). Gate 71 (`test_solo_store_gate71_v1_0`).

## mecompare.sthlp -- 27sep2026, testing an effect across by() and over() levels

Help only; no .ado moved. One paragraph under "Testing and combining the
marginal effects": with `by()` or `over()` a variable's rows are its effect at
each level in turn, so with `by(race)` `metest 1 = 2 = 3` is the joint test of
the interaction and `metest 1 - 2` one pair. Two example groups under
"Effects within levels of a variable (by, over)": `mecompare age,
models(basemod) by(race)` with `metest 1 = 2 = 3` and `metest 1 - 2`, and
`mecompare race, models(basemod) by(collgrad)` with `metest (1 = 2) (3 = 4)`,
one equality per contrast. The four-model block's first `metest` line no
longer has `add`, so its table starts fresh after the new examples. Owner's
decision (27sep2026): no automatic Diff. rows across by()/over() levels in
mecompare; metest does the tests. Pinned by gate 70
(`test_bytest_help_gate70_v1_1`, 41 / 0) and the help-examples gate
(`test_help_examples_v1_18`, 185 / 0), 27sep2026.

## v1.7.2 -- 25sep2026, three blocks of the main program in subprograms

A refactor; no result, message, stored result or return code changes.
Stata allows 135,600 bytes and 3,500 lines in one program ([R] limits). After
1.7.1 the main program stood at 131,679 bytes (97.1%) and 3,373 lines
(96.4%), 3,921 bytes (roughly 100 lines) short of the limit that
stopped mecompare.ado loading in rev69. Three self-contained blocks now run
as subprograms of
mecompare.ado, verbatim apart from their inputs and outputs: the vce(robust)
note (`_mec_vcenote`), the survival-time note (`_mec_survnote`), and the
recovery of e(b)/e(V), the coefficient names, store() and `ereturn post`
(`_mec_post`, eclass). The main program then adds the other e() results in
the same order as before. Per-model values (mod#, cmd#, vcetype#, mecml#) and
the ME expressions are passed as quoted words, so an empty value or a value
label with parentheses or commas keeps its place. The main program is now
120,424 bytes (88.8%) and 3,046 lines (87.0%). Gate 68
(`test_helpers_ab_gate68_v1_0`) runs the same calls on 1.7.1 and 1.7.2 and
compares return codes, printed output, e(), r() and _rc.

## v1.7.1 -- 24sep2026, ordinary models beside multilevel and panel models

With suest2 1.1.0, an ordinary model (`regress`, `logit`, `probit`,
`cloglog`, `poisson`, `nbreg`) can be compared with a multilevel or panel
model, e.g. `mecompare i.x, models(m_logit m_melogit)`. Two changes here.
(1) suest2 labels the margins of every model in such a system by equation
(the specialized stripe), and so does any system it builds on its
heterogeneous multilevel route (e.g. mixed then melogit). mecompare read the
labelling off model 1's family alone (r(spec) of `_mec_canonical`), so a
system whose first model was an ordinary model or `mixed` addressed columns
that do not exist. It now also reads `e(suest2_mehetero)` off the system.
(2) With a multilevel or panel model the stored models must be conventional:
suest2 refuses robust stores there and clusters on the highest-level group
itself. The note that recommended refitting with vce(robust) now says to fit
every model without it. Help: the comparable-models list adds logit vs
melogit. Gate 67 (`test_ordinary_mixed_gate67_v1_0`).

### Build v02 -- 25sep2026 (still v1.7.1, unreleased)

With one model, the SE column is labelled by the model's own VCE (its
e(vcetype)): "Robust SE" when the model was fit with robust or clustered
standard errors, "SE" when conventional, otherwise its type ("Linearized
SE" after svy, "Bootstrap SE", ...). It always said "Robust SE", so a
multilevel model fit without vce(robust) showed model-based standard errors
under that label (owner, 25sep2026: "fix the 'Robust SE' label so it
accurately reflects if robust SEs were used or not"). With several models
the column stays "Robust SE": suest2 always supplies a robust or clustered
VCE. `marginsopt(vce(unconditional))` still gives "Uncond SE". The
column-name substitution now matches whole words, so a label cannot absorb
a later statistic's name (e.g. the "p" in "Bootstrap"). Gate 67 v1_2 PART G.

## mecompare.sthlp -- 24sep2026, help only

Corrected wording in the CRE section: with `x` entered as is (`xtreg y
x mean_x i.d, re`), the `mean_x` coefficient is the difference between
the between-person and within-person estimates; the help had called it
the between-person estimate. No `.ado` moved.

## metest.sthlp -- 24sep2026, help only

A risk-ratio example in "Use after other commands": after `margins
collegeB, post` on the HRS 2020 data (`cda_hrs`), `metest 1 / 2` is the
ratio of the two predicted probabilities (the owner's code). Five new
`{stata}` lines, so the help-examples gate is regenerated as
`test_help_examples_v1_14`. metest.ado is unchanged (0.3.2).
Later the same day: the variable is spelled out as `collegeB` (it was
`college`, which ran through Stata's variable abbreviation); gate
`test_help_examples_v1_15`.

## v1.7.0 -- 23sep2026, group(varname); amount(p#-p#); mcompare(); amount((list)); cochange()

**Generalized marginal effects: `cochange(varlist)`.** The varlist holds one
focal variable; cochange() names the variables that change along with it
(co-change variables, often mediators). The table shows the focal
variable's usual rows (co-change variables held: the direct effect) and a
row set labelled "<focal> with co-change" in which all of them change
together (the total effect), from one margins call, so metest gives the
difference (the indirect effect) with its SE. A note under the table lists
each variable's change. A continuous variable changes as its own rows would
(amount(), or start() to end()); a binary one from its first level to its
second unless start() and end() give its two levels; a nominal one with
three or more categories needs them. The co-change variables join the
varlist after syntax, so they are read and checked like focal variables;
the margins list is the focal variable's own at() specs and then one pair
per cell with every variable's change, read as one continuous variable
named `cochange`, so several models, groups, by()/over(), covariates(),
totalme() and the metest numbering run on the existing paths. e(n_vars) is
1. Refused (rc 198): not exactly one focal variable, a variable listed
twice, a list of amounts, value lists in start()/end(), amount(rate),
groupsd, pwcompare, mcompare(), a focal or co-change variable in
by()/over() or missing from a model, a factor variable without its two
levels. Code in `_mec_ccvars`, `_mec_cocheck` and `_mec_conom`. Help: the
cochange() entry after end() (gate 66, `test_cochange_gate66_v1_2`).

**The main program within Stata's limits.** Stata allows 135,600 bytes and
3,500 lines in one program ([R] limits, every flavor); with the amount
lists the main program passed both and mecompare.ado stopped loading,
r(1000) (gate 65 v1.0). Four self-contained blocks now run as
subprograms of mecompare.ado -- the covariates()/start()/end() value-list
reader (`_mec_vlparse`), the marginsopt() checks (`_mec_mocheck`), the
amount-list expansion (`_mec_amtlist`) and the mcompare() adjustment
(`_mec_mcadj`) -- verbatim apart from their inputs and outputs. No result
changes.

**Several amounts for one variable: `amount((one sd rate))`.** A list in
parentheses is one entry of amount(): alone it applies to every continuous
focal variable, and in a list of entries it applies to its own variable
(`amount((one sd) 5)`). Each amount gets its own rows, as if the variable
were listed once per amount -- which is how it is done: the variable is
repeated in the internal list, one copy per amount, so at() sets, rows,
by()/over(), several models, the totalme and meinequality options and the
metest numbering run unchanged. The copies' e(b) names carry the amount
(`age_one`, `age_sd`, `age_rate`; with several models the equation is
`age_sd` and the coefficient the model). e(n_vars) counts the variables as
typed. Refused: a list with a value list in start() or with end() (rc 198),
an empty list, and a number of entries that is neither one nor the number of
continuous variables. Help: four sentences in amount(), the owner's
wording (gate 65, `test_amtlist_gate65_v1_0`, 44 / 0).

**`mcompare(bonferroni|sidak)`.** Adjusts the p-values, and the confidence
intervals when statistics() shows them, of the contrasts of nominal focal
variables (against the base, or all pairs with `pwcompare`) for multiple
comparisons, as `mchange ..., mcompare()` and margins do. A set is one
variable's contrasts within one model (and one by()/over() level and one
outcome); its Difference rows are a set of their own. Bonferroni: p times
the set size (at most 1), intervals at level 1 - alpha/m; Sidak: 1 - (1 -
p)^m, intervals at (1 - alpha)^(1/m); t with the df lincom used, else
normal. A variable with one contrast is not adjusted. e(b), e(V) and the
estimates do not change; e(table) carries the adjusted columns and
e(mcompare) the method; a note under the table says what was adjusted.
`marginsopt(mcompare())` stays refused, now pointing to the option. Help:
one entry after pwcompare (gate 64, `test_mcompare_gate64_v1_0`).

**`amount(p#-p#)`.** The change from one percentile of the variable to
another in the estimation sample, e.g. `amount(p10-p90)` for the 10th to
the 90th; one word, so it mixes with the other amounts in the list
(`amount(sd p10-p90)`). It rides the trimrange path -- the same weighted
percentiles, a scalar start() does not apply, a start() value list is
refused -- and `trimrange` is `p5-p95` with its label and values
unchanged; a pair is labelled `age (10-90%)`. Both percentiles must lie
between 0 and 100, the first below the second, else rc 198. Help: one row
in the amount() table (gate 63, `test_pctpair_gate63_v1_0`).

`group(varname)`, the spelling of the groups option in earlier versions
(the 2019 article, the Handbook chapter), is accepted again. It runs as
`groups` after checking that the named variable takes one value in each
model's sample and a different value in each model; otherwise it stops,
rc 198, naming the model. `groups(varname)` is read the same way, and
`groups` typed as well is fine. Before, `group(varname)` stopped with
r(198). The help's groups entry has one sentence. Nothing else moves
(gate 62, `test_group_var_gate62_v1_1`). In the same entry the help now
says metest "can be used to test" the differences among three or more
groups (owner's wording).

## v1.6.1 -- 23sep2026, version 16 or later (mecomp 1.0.1, metest 0.3.2)

A caller running under version 15 or older -- a `version 15` line at the
top of a do-file, as in Bing Han's example files -- is now refused at once by mecompare
and metest, rc 9, with a message naming the version to set. Under such a line every
two-model comparison had stopped inside suest2 with r(509) "matrix
operators that return matrices not allowed in this context"
(`probe_bing_*_v1_0`, 22sep2026); the same pairs run at version 16 or later
(`probe_bing_checks_v1_0` B2). The suite supports version 16 or later only
(owner, 23sep2026). The check reads `_caller()`. Help: a "Stata version"
section. Nothing else moves; results at version 16 or later are unchanged.
`mecomp` hands the caller's version on to `mecompare`, so the alias is
checked too.

## v1.6.0 -- 21sep2026, amount(range); end()

Two additions to the continuous-variable change, both the owner's
(21sep2026). Nothing else moves: every existing call gives the same at()
strings, so the same e(b), e(V) and names, byte for byte.

**`amount(range)`.** The change from the minimum to the maximum of the
variable in the estimation sample, the sixth keyword next to `one`, `sd`,
`#`, `2sd`, `trimrange` and `rate`, read case-insensitively and mixable in
the list. It rides the `trimrange` path (`:1866-1874`): `_mec_misum` on the
estimation sample (weights as the SDs; averaged across imputations under mi),
the two values written into the at() pair as fixed values, so a scalar
`start()` and centering do not apply, and a `start()` value list is refused
with the same message as `trimrange`, which now names both (`:1967-1971`).
Label `age (min-max)`, beside `age (5-95%)`. The coverage inventory's A21
("change over the full observed range", worked around as `start(x=min)
amount(max-min) uncentered`) is a direct call.

**`end(varname=#)`.** With `start(age=20) end(age=30)` the change runs from
20 to 30; the route `start(age=20) amount(10) uncentered` stays and gives the
same at() strings, so the two are byte-identical in e(b), e(V) and names
(gate 58 B.1-B.4). `end()` is read by the `covariates()`/`start()` parser
(`:177-187`), so its entries are `varname=#` or `varname=(numlist)`, one list
per option, no variable twice. Checked up front (`:286-338`), r(198) each: a
variable in `end()` must be in `start()`; a scalar against a `start()` list,
a list against a scalar, lists of different lengths, `end(atmeans)`, and an
end equal to its start (no change to compute) are refused. An end below the
start is a decrease. Per variable (`:1799-1821`): when `end()` names it, the at()
pair is `start` and `end` and the amount branch is skipped, so `amount()`
(including `rate`, `trimrange`, `range`), `centered` and `uncentered` do not
apply to that variable -- the owner's choice (3a, 21sep2026), the same rule
`trimrange` already applies to `start()` -- while the amount list is still
consumed in order for the other continuous variables. Label
`age 20 to 30`.

**Paired lists.** `start(age=(30 60)) end(age=(40 70))` gives one row per
pair -- 30 to 40, 60 to 70 -- on the start-list scaffold (`:1982-1986`, `:2475-2480`; the rows
of one variable, cells outer, pairs inner), labelled `30 to 40` and named
`age_at30to40`, so `metest 1 - 2` tests the ME of aging 30-40 against 60-70
in one call (coverage A39 / A-S1, two calls before). Lists follow the
start-list rules: refused with `over()` and `groups`.

Help: `range` row in the amount() table; `end()` under start(), whose
heading now reads "starting and ending values"; one range example and two
end() examples. The end() examples and the existing start() list example
use in-sample ages -- `start(age=35) end(age=40)`, `start(age=(35 40))
end(age=(40 45))`, `start(age=(35 40 45))` -- since nlsw88's ages run
34-46 (owner, 21sep2026). `.pkg` date 20260921.

Pinned by `test_range_end_gate58_v1_0`: amount(range) against hand `margins
at(min) at(max)` + `lincom` (1e-10), against the workaround, case, a mixed
list, two models, by(), a scalar start() ignored, the list refusal, and
totalme 1.7.4's amount(range) on a logit and an ologit (gate-52 identity);
end() byte-identical to the amount route (mreldif 0 on e(b) and e(V), names
equal) on one model, two models and by(), against hand margins, a decrease,
the amount list feeding the other variable, six option combinations that
must not move the result, paired lists on one model, by() and two models
with every row against hand margins and metest against a hand second
difference, store(), replay, and thirteen refusals each with a control.
Help examples regenerated as `test_help_examples_v1_13` (v1_12 ran the
out-of-sample values, 175 / 0, and is superseded).

## v1.5.2 -- 17sep2026, no SPost13 needed (mec_mlincom 0.1.4)

mecompare no longer needs SPost13. Owner, 17sep2026: "I would like to
delete the SPost13 dependency and have our package be as self-contained as
possible." Only mecompare used it (meinequality, totalme, metest and the
suest2 package call nothing from SPost13), in two ways:

- `mlincom` itself. Seven `qui mlincom 1, stat(`stats')` calls started the
  `_mlincom` table with the right columns before a blank heading row was put
  on top and the started row cut away. They are now
  `qui mec_mlincom 1, stat(`stats')` (`:2429, 2524, 2630, 2834, 3039, 3117,
  3124`). One more call, `qui mlincom, title(...) twidth() width() stat()
  decimals()` after the columns are relabelled, is removed: with no
  expression mlincom only lists `_mlincom`, and under `quietly` that listing
  is not shown. The table users see is `matlist _mecompare` (`:3520`), which
  carries the ME # column that `_mlincom` does not. Part Q of
  `test_nospost_v1_0` measures this.
- `_rm_lincom_stats`, SPost13's helper that turns lincom's returns into the
  estimate, SE, z, p and confidence limits; `mec_mlincom` called it for every
  row.

The SPost13 check (`capture which mlincom`, formerly `:128-136`) is gone,
and with it a refusal that ended with a bare `exit`, so a missing SPost13
returned rc 0.

**mec_mlincom 0.1.4.** A bare positive integer is read as the n-th
non-omitted coefficient of `e(b)`, as mlincom does (`:117-129`); the
expressions mecompare passes are never bare integers. `_mec_lincom_stats`
(`:351-387`) is SPost13's `_rm_lincom_stats` 1.1.0 under our name, the same
statements (t statistic when `r(df)` is finite, `$S_level` for the
interval), called at `:187`. Credited in the file.

Help: the banner, and `mlincom` is dropped from the "can also be used
directly" sentence and from the examples under it (owner, 17sep2026: the
package no longer needs SPost13, so the help should not send users to it;
`metest` covers the same ground by ME number). No `{stata}` line moves, so
`test_help_examples_v1_11` stays current. `.pkg` date 20260917; the file
list is unchanged.

Pinned by `test_nospost_v1_1`: **248 / 0** (17sep2026, 15:59). 1.5.1 with
SPost13 and 1.5.2 with SPost13's folder off the adopath give the same
return code, printed output, `e()`, `r()`, table matrices and scalars on
all 23 calls; with SPost13 hidden `mlincom` cannot be found, calling it
fails r(199), and neither it nor `_rm_lincom_stats` is ever loaded;
`mec_mlincom` and `_mec_lincom_stats` equal SPost13's `mlincom` and
`_rm_lincom_stats` exactly (logit, regress, level 90, `svy:`,
`margins, post`, start-then-add, expression vs number). Part Q: the closing
`qui mlincom, title(...)` call printed 0 lines, the same call without
`quietly` printed the raw 19-line `_mlincom` table, and the ME # column is
in `_mecompare` only. Nine of the 23 calls ran a table-start call, covering
the binary, nominal (single and multi-outcome), ME inequality, Total ME and
Total ME inequality headings. Its v1.0 stopped at 56 / 0 on an instrument
defect (`c(adopath)` wraps entries in compound quotes, r(198) on display);
no code cell had failed.

## v1.5.1 -- 16sep2026, ibn. models; models with different base levels

Measured with `probe_ibase_siblings_v1_0` alongside the meinequality 1.9.2
and totalme 1.7.3 base-level fixes. mecompare already reads factor
variables from `e(b)`, so `ib#.` models, typed prefixes, by()/over() and
two `ib3.` models all matched the `i.` results; two cases did not.

**`ibn.` models.** `logit union ibn.race ..., noconstant` then
`mecompare race` stopped with "1bn invalid name". For a nominal variable
with no base level the first level stands in as the base (`:1998-2002`),
but it was read as everything before the dot of the first expanded token,
which for `1bn.race` is `1bn`; `local q1 = 1bn` then failed. Now the
leading digits are read (`regexm("`mectk'", "^([0-9]+)")`), as the
`#b.` branch above it already did. The contrasts are then taken against the
first level, as the existing comment says.

**Different base levels across models.** Two or more models whose base
levels differ for any shared factor variable (focal or not) are refused
before they are combined (`:954-982`), r(198): "race enters m1 as
ib1.race and m2 as ib3.race. The two models are combined into one set of
estimates, which holds one base level per variable. Refit the models so
the base levels match." ("The models are" with three or more.) Before,
suest2 stopped with a bare "race: factor variable base category
conflict", which official `suest` also gives. Each model's `e(b)` column
names are kept at `:808`; `_mec_bases` (`:4267-4288`) lists each
variable's base as `name:ib#.name`, and each model is checked against the
first model that holds the variable.

Binary variables are unchanged by design (owner, 16sep2026): with
`ib1.married` the row is still "Married - Single", the 1-minus-0 change;
nominal contrasts follow the model's base.

Help: banner date only. Pinned by `test_ibase_siblings_v1_1` (148 / 0, 16sep2026).

## v1.5.0 -- 13sep2026, models() takes any number of models

`models()` accepted one or two names; `suest2` already stacks any number.
mecompare now takes any number, and every increment is the same rule
applied per model: `nummods` counts the list and the two-model checks run
over `j = 2..nummods` against model 1 (weights `:931-939`, mi/svy, sample
overlap `:1012-1024`, prediction counts `:1029-1038`, outcome values and
value labels `:1039-1064`, vce(robust) `:1091-1118`), the stored names go to
`suest2` as one list (`:1197`, `nowarn`), margins' predict-less default
supplies one `_predict` level per model, and the crosswalk reads model j's
outcome o at `_predict` number `o + (j-1)*mod1cats` (`:2174-2182`; the
equation-named suest2 stripe keeps `mod`j':`). The table lists every
model's rows in `models()` order under each variable (`:2511-2536`,
`:2719-2744`, `:3147-3171`; blank row where the variable is absent from that
model), the Total ME / ME inequality summaries get one row per model
(`:2428`, `:2652`, `:2901`, `:3038`), and the Difference rows are reported
only with two models -- with three or more no cross-model test is chosen for
the user; `metest` does it (`metest 1 - 2` after `models(m1 m2 m3)` is the
two-model Difference, same estimate and SE). Row spans follow
`mcnrolef` = number of models, 3 with two (`:3290-3291`); the title with
three or more is `Marginal effects across models (N_m1=..) (N_m2=..)
(N_m3=..)` (`:3231`); the `Predicting:` line labels each model's quantity
when they differ (`:3484-3498`); `e(predict#_label)` is posted per model in
that case (`:3897-3905`). Fixed on the way (gate 56 v1.0 log, 13sep2026):
model j's label is now margins' prediction `1 + (j-1)*mod1cats`
(`:2130-2133`); 1.4.4 read prediction j, which for a multi-category
outcome is model 1's j-th outcome, so two ologits printed "Predicting:
Pr(hours_ord==0) (o1), Pr(hours_ord==30) (o2)" and posted
`e(predict2_label)` the same way -- now one label, as with one model.
Also new (owner, 13sep2026, from the gsem design work): a note under the
table on the survival routes (`:3532-3561`). margins' default prediction
differs by command -- after `streg` the rows are changes in the predicted
MEDIAN survival time, after `mestreg` in the predicted MEAN survival time
(`probe_gsem_survival_v1_0`, cancer: age -1.473 vs -1.619; mestreg's rows
equal streg's `predict(mean time)` to the digit) -- and nothing in
mecompare chose either, so the note names the quantity (one model: "after
streg the marginal effects are changes in the predicted median survival
time (margins' default; after mestreg it is the predicted mean)"; several
models: "the rows for m1 m2 (streg) are changes in ... and the rows for
m3 (mestreg) in ..."; with predict()/expression(): "the survival-model
rows are changes in the prediction you requested"), says that predicted
survival times extrapolate beyond the observed follow-up under censoring
(default case only), and cites Jones and Metzger (2019) and Metzger and
Jones (2022) for interpreting duration models through probabilities at
chosen times, which mecompare does not compute. Detection is the
canonical command name (`streg`, `mestreg`; svy and mi prefixes
included). Help: a "Survival models" section (`{marker survival}`) and
the two references. Gate 56 v1.2 PART F reads the note from a captured
copy (streg, mestreg, two stregs, predict(mean time), a logit control). `groups` takes one model per group for any number
of groups (the `groupsd` at() block holds one SD pair per group, `:1817`,
advance `2*nummods`, `:2572`; the SD note names every group, `:3510-3514`);
`groupnames()` takes one name per model, and a name left out no longer
blanks that model's label; `groupme` (a two-group difference) and the
undocumented `engine(gsem)` are refused with three or more models (`:555`,
`:642`). The not-in-all-models note reads "... is not a predictor in all the
models; its marginal effect is shown only for the model(s) that contain
it." (`:1635`; the two-model note keeps its bytes). `store()` saves one
estimate per model and `_diff` only with two
(`:3760-3764`); the role-specific N under `groups` is read per model
(`:3823-3829`). Role tokens for e(b) are built per model with the same
Difference-collision and duplicate-name rules (`:589-598`). The one- and
two-model paths are unchanged: every message a 1.4.4 gate pins keeps its
bytes (the two-model texts are chosen by `nummods == 2`; the two that
moved are the models() count refusal, now "needs at least one model", and
the suest2-in-memory refusal, now "needs at least two"), the two-model
e(b)/e(V), row names and title are byte-identical, and the model-j rows of a
k-model call equal the same model's rows in a two-model call (`suest2`
posts each model's own coefficients whatever the stack). Help: `models()`,
`groups`/`groupnames()`/`groupme`, `mod1name()`/`mod2name()`, `store()`,
the prediction and comparability sections, e() list, a `metest` paragraph
on testing across three or more models, and -- the owner's choice,
14sep2026 -- the four nested logits of Example 6.2 of Mize, Doan and Long
(2019) in one call (gss_cme from tdmize.github.io; `mecompare college,
models(m1 m2 m3 m4)`, then `metest 1 - 2, add`, `metest 2 - 3, add`,
`metest 3 - 4, add`: whether the college effect diminishes in each
subsequent model; the owner cut the block to that from a draft that also
carried wages and occprest and the article's six pairwise tests). Gate 57
(`test_cme62_fourmodels_gate57_v1_0`, network) pins the four-model rows
to the six pairwise two-model calls, the (m3 m4) wages call and the
one-model occprest call, and each `metest i - j` to that pair's
Difference row -- the two-model route is the one the corpus C cells
verified against the article. Pinned
by `test_kmodels_gate56_v1_2` (v1.1 ran 193 / 0 on build v2, 13sep2026; v1.0 ran 182 / 9 on the first build:
the nine were its own expectation that a group's SE under `groups`
equals the group model's own robust SE; it equals it times
sqrt([N_g/(N_g-1)] / [N/(N-1)]), N the pooled sample, because `suest2`
-- like `suest` -- applies the N/(N-1) factor with the pooled N, to
1e-10 in every cell, and the two-group route has always done the same;
v1.1 pins that factor). The rev62 battery is the regression run once the
increment is confirmed.

## v1.4.4 -- 13sep2026, a focal variable in by() no longer flips its own sign; a focal variable in covariates() is refused

`by(collgrad)` with `collgrad` also focal built `at(collgrad=0
collgrad=(0 1)) at(collgrad=1 collgrad=(0 1))`: margins keeps the
`collgrad=(0 1)` part, so both blocks were the ordinary (pooled) AME, and
it orders a block's at-rows by first appearance inside the at() -- [0, 1]
in the first block, [1, 0] in the second (`probe_focal_at_v1_0`, 13sep2026,
nlsw88: row 4 - row 3 = -AME, reldif 0). mecompare reads every ME as the
second at-row minus the first by position (`:2657` for a binary), so the focal variable's
own College-grad rows came back as -0.102 / -0.052 / -0.050 (owner's
output, 13sep2026; the binary-mediation handoff of 12sep2026 found the same
on `probit y i.x` / `probit y i.x m`, `by(x)`). The other focal variables'
by() rows were right. Fix (`:1862`, `:1905`): a focal variable's own by()
token is dropped from its own at() (`" varname=value"` removed by
`regexr`; any other by() variables and covariates() stay), so its by()
cells become identical at() blocks -- the probe's PART B/C: margins accepts
duplicate at() blocks and returns the same value in each -- and its rows
are the same effect at every level of itself, or its effect by the other
by() variables. Nothing else moves: the at() count per cell, the `_at`
index arithmetic, the row counts and the metest numbering are untouched.
A note prints once per such variable (`:1324-1335`): "collgrad is both a
focal and a by() variable. The by() level does not apply to its own
marginal effect, so those rows repeat across the levels of collgrad."
over() is unchanged: with a focal variable it is the effect within each
observed group of that variable (for a reduced/full model pair the natural
direct effects and, in the Difference rows, the natural indirect effects,
matching Stata's `mediate` -- handoff, 750 reps). Second defect, same
route: `covariates(collgrad=0)` with `collgrad` focal was not refused (only
the value-list form was) and its at() prefix was silently ignored; the
refusal now covers a fixed value as well as a list (`:1363-1381`, message
"... is in covariates() but is a focal variable ..."). Help: one sentence
under covariates(), one paragraph under by()/over() (the focal-in-by()
behaviour and what over(x) with x focal reports; owner's wording,
13sep2026). Pinned by `test_focal_byover_gate54_v1_0`.

## v1.4.3 -- 10sep2026, centered changes are labelled

The row label for a continuous IV tagged only the uncentered case (`age + SD
(uncentered)`), so the default -- centered since v0.2.0 -- could be learned
only from the help file; `totalme` prints `+ SD (centered)`. `centerlab` is
now ` (centered)` for the default (`:1792-1797`), so the labels read `age +
1 (centered)`, `age + SD (centered)`, `age + 2SD (centered)`, `age + 10
(centered)`; `(uncentered)` unchanged; `(5-95%)` and `(rate)` carry no tag
because centering does not apply to them. Display only: the label is the
equation part of the table's row names and nothing else reads it (the
posted e(b) names and `store()` names come from the variable and contrast).
Help unchanged (it already documents the default). Pinned by
`test_amount_display_gate52_v1_0` PART C, one centered and one uncentered
call, label text read from the row names.

## v1.4.2 -- 05sep2026, factor syntax is optional and must agree with the model

A prefix on a variable in the varlist or in `by()`/`over()` is for clarity
only: the stored model(s) decide whether a variable is continuous or a
factor and which level is the base, and a prefix that says otherwise is
refused r(198) with a message naming both sides. `c.married` on a model
that entered `i.married`: "c.married contradicts the stored model(s):
married was entered as a factor variable (ib0.married), not as continuous.
Factor syntax is optional in mecompare but must match the model(s); type
i.married or married, or refit with c.married." `i.age` on a continuous
age: "entered as a continuous variable, not with a factor prefix".
`ib2.race` or `ibn.race` on a model with base 1: "entered with base level 1
(ib1.race). The base level is set on the stored model(s)". A prefix other
than `c.`, `i.`, `ib#.`, `ib(#).`, `ibn.` (`2.race`, `o.race`,
`ib(first).race`) is refused with a message saying which prefixes are read.
Bare names, and prefixes that agree with the model (`i.`, `c.`, `ib#.` at
the model's base, `ib(#).`, abbreviated names), give the same e(b), e(V)
and names as v1.4.0, byte for byte. A term with `#` in the varlist
(`i.married#c.age`) passes through unchanged and is refused by the
existing predictor check, r(111), as before. A variable in neither model
is still refused by that check.

Before: `_mec_annotate` stripped the literal strings `i.` and `c.` from each
user token and returned the model's own token for the bare name, so `c.` on
a factor and `i.` on a continuous variable were silently dropped and the
model's type used; `ib2.race` against base 1 survived the strip, missed the
model list and was refused as "is not a predictor in the model(s)", which
it is; `by()`/`over()` stripped `i.` only, so `by(ib2.race)` was refused as
"not found as a nominal (i.) predictor".

Implementation. `_mec_annotate` (`:4153-4247`) splits the user prefix from
the name at the first `.`, classifies it (`c.` continuous; `i.` factor;
`ibn.` factor with no base; `ib#.` / `ib(#).` factor with base #, read with
`confirm integer number`), finds the first factor token and/or the bare
name for that name in the model list, and refuses a contradiction before
returning what v1.4.0 returned. The `by()`/`over()` branch (`:1288-1295`)
hands its tokens to the same routine against the same model list the
nominal check reads (`clean_list1b fvivs1 fvivs2`) and strips the returned
prefix back to the bare names every downstream reader expects, replacing
the `subinstr(..., "i.", "")` strip. Measured first (gate 51 v1.0 on the
first cut, v1.4.1, 54 / 3: A.1, A.7, C.2, every varlist `c.` cell):
`syntax varlist(fv)` normalizes a lone `c.x` to `x` before the program
sees `varlist`, while `i.`, `ib#.`, `ibn.`, `2.` survive it (`2.race` comes
back as `i2.race`, `ib(2).race` as `ib2.race`, so those two refusal
messages show the normalized token). So the `c.` prefixes are read off the
raw command line before `syntax` (`:71-83`: the text before the first
comma, walked up to `if`, `in` or `[`; each `c.name` without `#` expanded
with `unab`) and restored on the list the two `_mec_annotate` calls take
(`:96-103`, `:773`, `:1069`); `varlist` itself is untouched. Not a second
`syntax` call (HANDOFF rule 134). v1.4.1 (05sep2026) was that first cut and
was never posted.

Help: one sentence added to the varlist paragraph.

Covered by `test_fvcheck_gate51_v1_2` (61 / 0 on v1.4.2, alone and inside
`run_rev59_mecompare` v1.3, 25 / 25 gates PASSED, 05sep2026; v1_3 is the
same gate writing one log, 61 / 0): every refusal above on one model, two
models, `by()` and `over()`, each with its rc and message fragments, and
each paired with a control whose e(b) and e(V) equal the bare-name call
(shape, names, equations, mreldif 0) -- `i.married c.age i.race`,
`ib0.married age ib1.race`, `ib(1).race`, `i.race` and `ib2.race` on a
base-2 model, `c.married` on a model that entered married continuous, no
varlist, `c.ag i.marr`, `by(i.race)`, `by(ib1.race)`, `over(i.race)`,
`by(i.race i.married)`, two-model `by(i.race)`; `by(age)` still gets the
nominal-check message; `i.collgrad` (not in the model) and
`i.married#c.age` still get the predictor check.

## v1.4.0 -- 02sep2026, more than one variable in over()

`over(w1 w2 ...)` hands every variable to margins `over()` and reports one
row set per combination of levels, first variable slowest -- the order
margins posts them (`probe_overlayout_v1_0.log`: columns
`k._at#l.race#m.collgrad`; two models `_predict#_at#race#collgrad`) --
labelled with every level (`White College grad`) and named
`var_w1_a_w2_b`. Each `over()` variable is validated as `by()` variables
are (nominal in the model(s); a variable twice refused; levels from the
estimation sample). A combination of levels with no observations in the
estimation sample has no margins group and no posted column (probe A6:
`[1._at#3.race#1.collgrad] not found`, rc 111), so it is dropped from the
table before margins is read; `by()` is a counterfactual and keeps it.
With one variable the scaffold is what it was: `over(race)` posts the same
names and values as rev57. The `over()`/`by()` asymmetry of v1.2.0 is
closed.

Implementation: the over branch sets the variable list where the by
branch does (`:1262-1270`), the one-variable level scaffold is gone, the
margins line carries `over(`byvars')` (`:1947`), and the over cells are the
product of the per-variable level lists grown one variable at a time
(`:2096-2148`), each cell carrying its `#l.v` suffix for the column name,
its label, its name token and a sample condition; cells are kept only if
`count if <sample> & <cell>` is positive, and only when more than one
variable is named, so the one-variable path is byte-equivalent in effect.

Covered by `test_multiover_gate50_v1_0` (37 / 0): every `over(race
collgrad)` cell equals `lincom` on a hand `margins, at() at() over(race
collgrad) post` (reldif 0) on one model, two models (m1, m2, Difference)
and a binary focal variable; `over(collgrad race)` maps onto it by index;
`metest 2 - 1` equals the hand second difference; the empty-combination
case on a cut sample (five rows, against the hand call) with `by()` keeping
six as the control; the `commands` echo; refusals with controls; `over(race)`
alone on the rev57 names and the hand value.

## v1.3.1 -- 02sep2026, atmeans by itself

`atmeans` (abbreviation `atm`) may be given as an option on its own and
means exactly `covariates(atmeans)`: the option is folded into the
`covariates()` string before anything reads it (`:146-149`), so the
value-list parser, the margins line, `by()`, two models and the header all
see one form. Both spellings together are one `atmeans`; `start(atmeans)`
is unchanged and remains a different thing (the focal variable starts at
its mean). The `marginsopt(atmeans)` refusal now points to either spelling.

Covered by `test_atmeans_gate49_v1_0` (21 / 0): the bare call equals the
`covariates(atmeans)` call element for element (mreldif 0, the same
margins call) on the plain call, under `by(race)`, with a covariate value,
with a value list and with two models; both differ from as-observed; the
age row equals a hand `margins, at() at() atmeans`; the `commands` line
carries `atmeans`; the refusal and its message; `start(atmeans)` against
its controls.

## v1.3.0 -- 02sep2026, marginsopt(): a pass-through to margins

`marginsopt(string)` passes *string* to `margins` exactly as typed,
after the options the command sets itself and before `post`, and prints
it in the `commands` line. The command does not check that the result
means anything; the user does, with `commands` and `details`. What it
exists for is `expression()` on one model: dollar-scale effects after a
regression of log wages (cda-02 2.8, cda-10 10.1),
`marginsopt(expression(exp(predict(xb))))`; effects in percentage points,
`expression(100*predict(pr))`; and, measured along the way,
`vce(unconditional)` and `subpop()` on the counterfactual at() layout.

Measured before a line moved (`probe_marginsopt_v1_0.log`): on the
command's at() layout `expression()` leaves every coefficient name as it
was and empties every predict label, with the text in `e(expression)`; it
removes the `_predict` dimension, so it is a single quantity exactly as
`predict(outcome(#))` already is on the one-model path and cannot feed the
two-model table; margins itself refuses `predict()` next to
`expression()`; `vce(unconditional)`, `subpop()` and `over()` change no
name; under suest2 `vce(unconditional)` fails with margins' own message.

So: the string is walked with `gettoken ... , bind`; an `expression()`
token is set aside and everything else is tested, after every
parenthesised argument has been blanked, for the tokens the command sets
or reads -- `at()`, `over()`, `predict()`, `post`, `atmeans`, the `dydx()`
family, `contrast`, `pwcompare`, `mcompare()`, `within()`, `nose` -- each
refused with a message that says why and what to use instead. A word
inside `subpop()` or `vce()` is not read as an option (a variable named
`post` is fine); `noatlegend` is not `at()`. `expression()` is refused
with two models and next to `predict()`; with one model it resets the
outcome count to one (the `predict(outcome(#))` mechanism), and the header
prints "Predicting: <expression>" from `e(expression)` when every predict
label is empty. On the mi path `predict(default)` is dropped under an
expression as it is under `predict()`. `vce(unconditional)` relabels the SE
column `Uncond SE`. `e(marginsopt)` holds the string. The `groupme` summary
call does not carry it.

Not a second `syntax` call: the first draft split the expression out with
an inner `syntax , [EXPression(string asis) *]`, and the first run of gate
48 (63 / 16) showed that a second `syntax` clears the `varlist` the first
one set -- every marginsopt() call computed all predictors. HANDOFF rule
134.

Covered by `test_marginsopt_gate48_v1_1` (v1.0 79 / 0 on this build; v1.1
tightens one control floor): every marginal effect through the
pass-through equals `lincom` on a hand `margins` (or `mimrgns`) call
carrying the same option, at reldif 0 measured -- plain, `by(race)`,
`covariates(ttl_exp=(5 20))`, binary and nominal focal variables, `svy:`,
mlogit with `expression(100*predict(outcome(2)))` (also equal to 100 x the
`predict(pr outcome(2))` call), `over(race)`, and `mi estimate`; `metest`
across `by()` rows equals the hand second difference; `level(90)` and
`noatlegend` leave e(b) identical; `vce(unconditional)` leaves the
estimates identical and changes the SE; fourteen refusals with their
messages and controls; two models with `vce(unconditional)` show margins'
message at rc 322; the `commands` line, the header, `e(marginsopt)` and
`e(predict_label)`.

## v1.2.0 -- 02sep2026, more than one variable in by()

`by(w1 w2 ...)` reports one set of rows per combination of the levels of
the named variables, the first variable varying slowest, each row labelled
with all its levels (`Married White`) and named `var_w1_a_w2_b`. `metest`
then tests a second or third difference directly (`metest 4 - 1` on
`by(married race)` is the interaction of marriage with the age effect
among Whites). Three-way interactions that took two `covariates()` calls
with the third difference spanning them (S3.5.c, cda-10 10.7) are one call.

Built on the cell scaffold of v1.1.0 rather than as a second mechanism:
each `by()` variable is a dimension, the `covariates()` list is the last
dimension, and the cells are the product, grown one dimension at a time
(`:1240-1290`). A `by(w)` with one variable goes through the same loop
with one dimension and produces the rev54 names and values unchanged.
Every `by()` variable is validated on its own (`:1159-1197`): it must be a
nominal (`i.`) term in the model(s), and its levels are read from the
estimation sample with `meclevif`. `over()` keeps its one-variable scaffold
(`:1153`, `:1198`) and its message says so. Refused, each with a control in
the gate: a variable named twice in `by()`; a continuous variable in
`by()`; two variables in `over()`; a `covariates()` value list on any
`by()` variable (`:1221`). Every `by()` variable joins `mecfixvars`
(`:1345`) so the fixed-variable check covers all of them.

Help: `by(varlist)`; the sentence that said `by()` and `over()` "may each
name only one variable" now says `over()` may name one and `by()` several.

Covered by `test_multiby_gate47_v1_0` (50 / 0 on this build): every
`by(married race)` cell equals the single `covariates(married=a race=b)`
call and the hand `margins, at()` + `lincom`; the six cells map onto
`by(race) covariates(married=(0 1))` in the documented order; three
variables (12 cells); crossed with a `covariates()` list and a `start()`
list; two models (18 rows); a binary focal variable; the four refusals; and
`by(race)` alone on the rev54 names.

## v1.1.0 -- 02sep2026, value lists in start() and covariates()

`covariates(z=(numlist))` reports the marginal effect of each focal
variable with the whole sample set to each listed value of `z`, one set of
rows per value, labelled `z=25` and named `var_z_25`; `start(x=(numlist))`
reports the effect of the focal variable `x` from each listed starting
value, labelled `at 30` and named `var_at30`. Both are counterfactuals
(`at()` in one `margins` call), so `metest` tests the differences between
the rows: whether the effect of X differs at Z = 25, 44, 72 (S3 Table 4,
cda-02 2.4.c, cda-07 7.5), the effect of age + 5 starting at 20, 30 and 60
(S3 Table 2, cme-6_1, cda-03 3.18), and the same by gender
(`start(age=(20 30 60)) by(woman)`), each one call where each was three
to six. `covariates(z=(10(10)90))` with `store()` gives `coefplot` the
effect of X across the range of Z.

The parser (`:159-257`) reads each `covariates()` and `start()` entry with
`gettoken ... , bind` so a stepped numlist keeps its parentheses; an entry
of the form `name=(numlist)` is a value list, `name=value` is what it was,
and any other entry is passed through unchanged, so nothing that ran before
is refused now. One list per option; the listed covariate may not be a
focal variable (its values come from `start()`), and a value list cannot
be combined with `over()`, which splits the sample rather than setting it,
or with `groups`.

**The cell scaffold.** `by()` had been a level scaffold: every focal
variable's at() block repeated once per level, with `w=level` written
inside each at(), and the table loop read a block by
`atnum + bymult_bo * nc_at`. That scaffold is now a list of cells, each
with an at() assignment string, a label and a name token; `by()` levels
and the `covariates()` list are its dimensions, and with neither there is
one cell with an empty assignment, which is the rev54 path. A `start()`
list is the inner dimension of the one variable it names: the continuous
at() builder writes one (start, end) pair per cell and per base
(`:1697-1704`), the table loop temporarily expands the cells to cells x
bases for that variable (`:2081-2113`) and restores them after it
(`:2335`), and the row-specification builder sizes each variable's rows
from its own count (`nlv_i = nlev_me x nsl_i`, `:3163-3171`) rather than
from a global one -- the defect the first run of gate 46 found (84 / 23,
"too few specifications in rspec()") and the second run closed (107 / 0).
Row labels are capped at 28 characters so that the `{sf}` prefix keeps
every coefficient name within Stata's 32.

Covered by `test_valuelist_gate46_v1_0` (107 / 0): each list row equals the
single-value call that names the same value, and the hand `margins, at()`
+ `lincom`; `metest` across list rows equals `lincom` on the hand margins;
lists on a binary moderator equal `by()`; mixed varlists with the list on
one variable; two models; mlogit with `totalme`; the refusals with their
controls. Corpus A 130 / 0, B 153 / 0, D 78 / 5 on this build (the five are
the same reference-only cells as on rev54).

## v1.0.2 -- 02sep2026, the estimation sample

Three defects, all found by the corpus run of the lecture and chapter
do-files (531 pass / 11 FAIL / 0 NOREF against rev53).

**Levels and category counts come from the estimation sample.** The levels
of the by()/over() variable (`:1109`) and of a binary or nominal focal
variable (`:1492`, `:1537`, `:2297`, `:2940`) were read with a bare
`levelsof`, and the category count that picks the binary or nominal path,
with the base level, came from a bare `fvexpand` (`:1249`, `:1524`, `:1856`,
`:2886`) -- all over the whole dataset in memory. A model fit with `if` on a
subset of the levels of a nominal variable then asked margins for a level it
never saw:

    invalid at() option; at level for factor country not present during estimation
    [2._at#12.country] not found

(corpus B28 and B29, `regress ... i.country if country == 276 | country ==
566` on lvm_wvs6, which holds many countries; the control B29c, the same
model on data restricted to the two countries, passed with the 2024 values).
A variable with three levels in the data and two in the sample took the
nominal path and asked for the third.

One if-condition now serves every one of those reads: `meclevif`, defined
where `mec_sample` is built on each of the two paths (`:513`, `:979`), and
empty when that sample holds no observation so the command does what it did
before rather than reading nothing (rule 46). `fvexpand` accepts if/in. The
continuous-detection `fvexpand` at `:1231` is unchanged: a factor variable
is a factor variable whatever the sample, and a one-level factor is refused
by the guard at `:1268` before its count matters.

The two-model path reads the levels present in the union of the two samples
(suest2's posted esample), which is per system rather than per model: a
level present in only one model's sample is still requested from both. That
is strictly narrower than before and is left as a note, not a claim.

**A continuous focal variable present only in model 2.** `mecompare
occprest, models(m3 m4)` with occprest absent from m3 (corpus C09, cme-6_2
#6) stopped with `matrix _mlincom does not exist`: the blank model-1 row was
added with `_mec_addz` before anything had created the matrix. The binary
(`:2113`) and nominal (`:2339`) paths carry a faux init for the first table
row; the continuous path now carries the same one (`:2016`), gated on
`confirm matrix _mlincom` rather than on the row position, because that is
the condition the failure actually depends on. Blank rows are not posted,
so e(b) holds one estimate for that variable and metest numbering is
unchanged.

**One model with by()/over() and a continuous focal variable labels its rows
with the level.** `mecompare age, models(opintmod) by(woman)` printed
`opintmod / opintmod` (corpus B01); the binary and nominal paths print the
level. The continuous path passed the model name into `_mec_rowlab` in the
single-model case (`:1995`); it now passes the level label, which is what
`bolab_` already holds, and which equals the model name when there is no
by()/over(), so the no-level table is unchanged. Display only: coefficient
names in e(b) come from `MEC_eqn`/`MEC_rol`/`MEC_lev` and did not move.

Covered by `test_sample_scope_gate45_v1_1` parts A, D and E; every defect
cell is paired with a control on the kept data and, where a value comes out,
asserted equal to it.

## v1.0.1 -- 31aug2026, long variable names

`mecompare` refused any focal variable whose name ran past about 25
characters, and the nominal path refused past about 17. Stata permits 32.
The message named a macro the user never wrote:

    _changeoccupational_prestige_score invalid name

Stata caps a local macro NAME at 31 characters, and thirteen per-variable
macros built their name out of the variable name -- `change`varname'',
`mcineqL_`varname'', `mcineqpos_`varname'_`vp'', `mcineqn`mm'_`varname'_`vp'',
`mcineqN`mm'_`varname'', `mcctrlo_/hi_/lab_`varname'_`nc'' and
`mcncontr_`varname''. Eleven shapes here, two in `totalme.ado`, none in
`meinequality.ado`. Found incidentally by a probe that was measuring
something else; scanned for the defect afterwards rather than fixing the one
instance that surfaced.

**The name was never needed in the key.** Both regions that WRITE these
macros and both that READ them are `forvalues i = 1/`numvars'' over
`list_ivs', so position `i' identifies the same variable in all four. The
key is now the position, held in `vnum' -- which is `totalme`'s existing
idiom (`totalme.ado:953`, `:1307`), put there because inner loops clobber
`i'. mecompare's do not today, but a key resting on that is a key that
breaks quietly later.

`change`varname'`h'' gains a separator, `change`vnum'_`h'', because without
one i=1,h=2 and i=12 would both read change12.

Nothing user-facing moved: the tables still print the variable name. A
Stata variable name cannot begin with a digit, so the new keys cannot
collide with the old ones; checked that no literal `change<digit>`,
`mcctrlo_<digit>`, `mcineqL_<digit>` or `mcncontr_<digit>` exists in either
file. `sibling_audit` reports 135 divergences before and after.

`test_longname_gate_v1_0` drives 25, 27, 30 and 32-character names through
every path that carried one of the thirteen shapes, each paired with the
identical short-name call and required to agree to 1e-12 -- so it fails
whether the long name aborts or runs and computes something else.

## v0.3.1 -- 01sep2026, tighter labels

Parentheses and commas bind tight in the row label: `abs(ttl_exp)` not
`abs ( ttl_exp )`, `min(age,ttl_exp)` not `min ( age , ttl_exp )`,
`(age~1 - age~2) - (mar~1 - mar~2)` not the padded form. Binary operators
keep their spaces. Every label carrying a parenthesis gets shorter -- 21 to
18, 21 to 16, 22 to 16 -- in the column the row-label work of v0.2.0 was
about.

Display only. The label block never reads or writes `lcstr`, which is what
goes to `nlcom` and `test`; gate cell F.15 pins that by VALUE, re-running
`1 - abs(2)` after the change and requiring the estimate to still match
`b1 - abs(b2)` from `e(b)`.

Checked before the change that no label crosses the 32-character boundary
and silently takes a different rung of the abbreviation ladder. The nested
case goes 37 to 33 -- still over, so it still falls back to the expression
and C.6b/C.6c/C.6d are unmoved.

## v0.3.0 -- 01sep2026, nonlinear functions

`metest 1 - abs(2)` returned "abs is neither a marginal effect number nor a
coefficient name" while `nlcom _b[age] - abs(_b[ttl_exp])` ran. The help had
claimed functions since the file was written -- `:25` and `:200` -- and no
instrument ever drove one. The claims gate covers `1 / 2` and
`(1 + 2) / #2`, which are arithmetic. The claim sat beside true neighbours
and went in untested.

TWO CAUSES. The decoder sorted every token into operator, number, or
coefficient name, with no fourth category, so `abs` fell to the name branch.
Separately, a multi-argument function could not be TYPED: the gatherer split
on the first comma to find the options, so `metest min(1,2)` sent `min(1` to
the decoder and `2)` to `syntax`.

BOTH FIXES ARE nlcom's. `gettoken ..., bind` (`nlcom.ado:75`) keeps a
parenthesised group whole, so an internal comma no longer ends the
expression. A token immediately followed by `(` is a function name and is
passed to `nlcom` verbatim -- `metest` keeps no list of Stata's functions
and does not want one: `nlcom` already rejects what does not exist, and a
list would go stale. `,` joins the operators, so `min(1,2)` resolves both
arguments as ME numbers.

`bind` returns a parenthesised group WITH its spaces, which would have put
`(1 - 2)` into `r(expression)` spaced where it never was. The gatherer
strips spaces, so the macro is exactly what it has always been.

An expression with `=` goes to `test`, which is linear-only; a function
there is refused with a message naming which half cannot do it, rather than
letting `test` produce its own.

Certified by `test_metest_rev49_v1_3`, 52 cells. PART F asserts VALUES: the
result of `1 - abs(2)` is checked against `e(b)` by hand AND against `nlcom`
run directly, `min(1,2)` against `min(b1,b2)`, and `exp(ln(2))` against an
identity that does not depend on the data. The controls are what make those
mean anything -- F.8 requires a bare unknown name to still be refused, since
a build that passed every token through untouched would satisfy the rest.

## rev49 -- 31aug2026, metest v0.1.6 -> v0.2.0

Three defects reported by the owner, and one change that was not asked for.

**`clear` is an option.** `metest, clear` is unchanged. `metest clear` --
the bare word, which every previous version accepted and the help
documented -- now refuses r(198) and names the form that works. Measured
before the change (`probe_metest_label_v1_0`, 6a): the bare form returned
rc 0.

**`metest` on its own redisplays the saved table.** It returned r(198) in
every shape tried -- nothing saved, two rows saved, both matrices saved,
with `title()`, with `decimals()`/`width()` (probe 6c-6g, 7b) -- so a loop
of `qui metest ..., add` had no way to show its result at the end. It now
redisplays whatever is saved, honouring `title()`, `decimals()`,
`width()`, `labwidth()` and `notable`, and refuses only when nothing is
saved. Table sizing moved into `_metest_show`, one table at a time,
because a replay has no `newmat` to size from; that also fixes
`stat(all)` followed by `1 = 2, add`, which sized the six-column estimate
table from the three-column test matrix.

**Row labels factor whatever every term shares.** Same-variable
expressions already split at the colon. Cross-variable ones did not -- the
colon was converted to `_` and everything was jammed into 32 characters:

| expression | before | after |
|---|---|---|
| `1 - 4` | `age_m1 - married_m1` | `m1` / `age - married` |
| `3 - 6` | `age_Difference - married_Diff~e` | `Difference` / `age - married` |
| `1 = 4` | `age_m1 = married_m1` | `m1` / `age = married` |
| `(1 - 2) - (4 - 5)` | `( age~1 - age~2 ) - ( mar~1 - ..` | `(1-2)-(4-5)` |

All four share their MODEL, not their variable, so none got a heading row.
The label now factors the variable when the terms come from one variable
and the model otherwise, and falls back to the expression when they share
neither. Two grammar facts settled by probe PART 1 and relied on here: the
32-character cap binds on the NAME side only, and the space after the
colon is not needed.

Also repaired: `eqlist` collected only non-empty equation parts, so a mix
of named and unnamed terms could look uniform and factor a variable the
expression did not share.

**Not asked for.** `metest 1 - 2` then `metest 4 - 5, add stat(all)`
stacked a 1x3 onto a 1x6 and aborted r(503) raw inside `matrix`. mlincom
guards this; metest guarded only the chi2-versus-F case. It now refuses
r(198) and says which statistics do not match.

`melincom.ado` and `melincom.sthlp`: the retirement notice told the reader
to type the form this release retired. Both repointed.

`mecompare.sthlp`: the owner's revision, adopted verbatim except for one
run-together sentence break (`(multiply-imputed data).For`). Note for the
record: the by()/over() paragraph no longer lists `ibn.`, which is the
owner's intent, but `mecompare.ado:1099` still ACCEPTS it
(`^i(b[0-9]+|bn)?\.`) and the comment above it says so deliberately. The
code is wider than the documentation, on purpose.

Certified 31aug2026: 30 gates (29 in the battery run plus the claims gate
re-run at v1.11), 150/150 help examples, `test_metest_rev49_v1_1` 37/0.

## rev48 -- 31aug2026, comments only (v1.0.0 unchanged)

Comment compression to the owner's one-line rule (HANDOFF rule 115);
no code line moved (verified token-identical). Removed text preserved
verbatim in COMMENT-HISTORY-rev48.md.

## v1.0.0 -- 30aug2026

Public release. No code change from v0.4.16; the version is promoted so
the number says what the release is. `suest2` goes to 1.0.0 the same day.

Help: two example directives repaired. The Examples section opened with
`sysuse nlsw88` and no `, clear`, which fails r(4) for anyone who clicked
the plotting section's examples first; and the plotting section's own
`sysuse` label omitted the `, clear` its command carries. Found by
`test_help_examples_v1_0`, which runs every clickable example in the five
help files from the shipped copies.

## metest.sthlp -- 30aug2026, help only

Two examples put a colon inside an unquoted `{stata}` command
(`metest age:m1`). SMCL splits at the first colon, so clicking ran
`metest age` and displayed the rest as the label. Both are quoted now.

## v0.4.16 -- 30aug2026

Pre-release audit. No computation change.

- Dead locals removed: `N` (set from the if/in count, never read), `nn_all`,
  `nvendspec` (three sites), `rownms` in `matinsert`.
- Header version notes (v0.3.8, v0.3.9, v0.2.99) and an orphaned note about
  the retired `me__#` globals relocated to `COMMENT-HISTORY-rev46.md`. The
  v0.2.99 note pointed at `suest2-mecompare-TODO.md`, which ships nowhere.
- Help: `group:s`, `groupn:ames`, `groupm:e` underlines now match the
  syntax line's minimum abbreviations.

Sibling changes of the same session: `meinequality` v1.8.6, `totalme`
v1.6.6. `metest.ado` and `mecomp.ado` are unchanged in code; their banners
now name this changelog, and `metest`'s revision notes live below.

## v0.4.15 -- 29aug2026

Two changes to what `mecompare` leaves in the user's session, and one repair
to the first attempt at the second of them.

### The stored system is named for the engine that built it

`engine()` has defaulted to `suest2` since v0.2.71, but the combined system
was still stored under `mec_gsem` -- the fallback engine's name, which
nothing reaches by default. It is now `mec_suest2` under the default engine
and `mec_gsem` only under `engine(gsem)`, and the name **not** in use is
dropped at store time, so a session that switches engines cannot leave a
second, stale system restorable under the other name.

`mec-final-gate.do` and `mec-final-gate-suest2.do` both drive
`est restore <system>` then `margins` and value-check the result; both are
re-pinned. `meinequality` v1.8.4 and `totalme` v1.6.4 take the same change.

### Estimation-sample markers are labelled -- at the END of the command

`estimates store` writes an `_est_<name>` variable to record `e(sample)` and
gives every one of them the same stock label. A user who had run the
help-file examples saw six, four of them the package's, with no way to tell
which was which.

The first attempt labelled each marker beside its store, and **failed**:
surface gate v1.12 cells 6.4, 6.5 and 6.7 came back with the stock label.
`probe_estlabel_v1_0` measured why -- 16 cells, no exception:

> `estimates restore NAME` rewrites `_est_NAME` and puts the stock label
> back, but **only when it actually swaps the active results**. Restoring
> what is already active leaves the variable alone.

    6b  est restore QMARG while QMARG active  -> KEPT
    6c  est restore QSYS  while QMARG active  -> RESET
    3a  est restore PSYS  while PSYS active,
        then margins, post                    -> KEPT

so `margins` is not implicated; the swapping restore is. `mecompare` restores
`mec_margins` eight times and `suest2_margins` restores each private copy by
name, all after the stores.

The labels now sit in the last executable block of the program. Hold names
are captured at the system store, where `e(suest2_holds)` is readable, and
used at the end, where it is not -- by then `e()` holds `mecompare`'s own
table. The probe found that too: PART 7 read `e(suest2_holds)` at the end,
got nothing, and silently relabelled nothing.

| variable | label |
|---|---|
| `_est_mec_suest2` (or `_est_mec_gsem`) | mecompare: est. sample for stored system ... |
| `_est_mec_margins` | mecompare: est. sample for stored margins mec_margins |
| `_est__mec_src` | mecompare: est. sample for source-model stash _mec_src |
| `_est___s2_<runid>_<i>` | suest2: est. sample for private copy of `<model>` |

**Known limit, stated rather than papered over.** The same Stata behaviour
means the user's own `estimates restore mec_suest2` puts the stock label
back. Nothing inside the command can prevent it. What is guaranteed is the
label at the moment the command returns, which is when `codebook` gets run --
the question that started this. Gate cells 6.16-6.17 assert the limit so it
cannot later be mistaken for a regression.

**One thing not established.** Cell 6.4 -- `mec_suest2` -- is not explained
by the measured mechanism: nothing on that path restores it by name. The
repair is positional rather than causal, which is why it does not depend on
knowing what did it, and PART 6 of the gate is what confirms or refuses that.

### Instrument

Surface gate v1.11 -> v1.13, PART 6, 28 cells: the stored names, the labels,
the alternate name dropped in both directions, the `_est_*` footprint flat
over four runs, the known limit, and the same assertions on both siblings.

### The return code, and a defect the first version of this shipped

`capture` sets `_rc`, `_rc` is global, and it is what the **caller** reads
after this command returns. The label block ends in `capture` statements,
and several of the markers do not exist on every path -- there is no
`<cmd>_mod1` when `models()` was given -- so a failing `capture` here handed
the caller a 111 it never earned.

Caught by `mec-final-gate` and `mec-final-gate-suest2`, both of which drove

    qui meinequality i.race if age > 40, models(o_l1)

then asserted `_rc == 0`. Both FAILED on cells that were green in rev44. The
command had run correctly; the return code was the label block's.

`_rc` is now saved before the block and restored after with `capture error`,
so the block is invisible to the return code whatever it does.

`mecompare` was never observed leaking, because `_est__mec_src` is stashed on
any `nummods == 1` run and its `capture` succeeds -- but the same guard is
applied to all three rather than only where a gate happened to look.

Surface gate v1.15 cells 6.29-6.32 assert `_rc` after each command. PART 6
had read every label and no return code: a gate that checks what a command
leaves behind has to count the return code among the things left behind.

## v0.4.12 -- 29aug2026

The mlogit `predict()` block was DELETED and then RESTORED unchanged. No
behaviour change ships at this version; what ships is the reason it must
stay, written beside it.

It was read as a v0.3-era family-name check superseded by the v0.4.1 rewrite
to category counts, on the grounds that it carries no `predlin` guard while
the category-count block six lines below explicitly permits `xb` and `eta`.
That reading was wrong and the missing guard is deliberate. Measured with the
block removed (probe_predmlogit_v1_0, 29aug2026):

- two models, `predict(xb)` -> r(198) `option outcome() is required after
  mlogit`, from official margins rather than from us, so the user gets
  Stata's error in place of ours
- one model, `predict(xb)` -> **rc 0 and a silently wrong answer**:
  `Predicting: Linear prediction, grp==1`, estimate 0.000, SE 0.000, p
  missing

mlogit normalises the base outcome to zero, so `xb` for the base category is
identically zero. mlogit is the one multi-category family whose linear
predictor is one per outcome EQUATION rather than a single index, which is
why the category-count rule -- right for ologit, oprobit, meologit,
xtoprobit -- is wrong for it. A refusal replaced by zeros is the worst
available outcome and this block is what prevents it.

Verified probe_predmlogit_v1_1, 16/16: three illegal forms still refused,
`predict(pr outcome(2))` still runs, and the refusal is asserted to be the
mlogit-named message rather than the generic one.

## v0.4.11 -- 29aug2026

**The two-model echo no longer claims a refit that does not happen.**

`mod1specs`/`mod2specs` appended `, vce(robust)` to each model's echoed
command line. The gsem-era engine really did refit each model that way;
suest2 refits nothing -- it reads the stored estimates and builds the joint
VCE from their scores. The line therefore attributed an option to the user's
model that the user never wrote, on every two-model table.

Measured 25aug2026, g41_cmd.txt and g42_cmd.txt: `p_logit` was fitted as
`logit y i.g c.x` with no `vce()` and echoed as `logit y i.g c.x,
vce(robust)`. Nothing in the testing tree asserts this text and
`mecompare.sthlp` never quotes it, so the echo is display-only in the strict
sense. Same line removed from `meinequality` v1.8.2 and `totalme` v1.6.2 in
the same pass -- fixing one and not its siblings is the propagation failure
this project already has a rule about.

The separate vce(robust) RECOMMENDATION printed above the echo is CORRECT and
stays: a constituent fitted without vce(robust) really does give different
standard errors from the ones this command reports. The gate asserts the
recommendation is still present as well as that the false echo is gone,
because deleting both would have made a one-sided check pass.

## v0.4.10 -- 29aug2026

**`e(predict_label)` is posted.** It reached the screen and nowhere else:
`plab1`/`plab2` were read from `r()` at the crosswalk, printed on the
`Predicting:` line, and discarded. No instrument and no downstream command
could read which quantity produced a table.

That also made the first version of the label check pass VACUOUSLY -- an
empty string is trivially not the old string, so `5a_old_gone` could not
fail. Measured probe_reslope_v2_2: `e(predict_label)` came back empty in all
three cells while the banner printed normally.

Posted now, with `e(predict1_label)`/`e(predict2_label)` when the two models
disagree, mirroring what the display already does. `check_eretnames`: 3
gained, 0 lost. `sibling_audit` 130 -> 133; the three new divergences are
mecompare-only and judged, since neither sibling displays a prediction label
at all. Documented under Stored results in `mecompare.sthlp`.

## v0.4.9 -- 26aug2026

Option C, chosen over adding a `post` option. `mecompare` keeps posting to
`e()` like `margins, post` — `metest`, `lincom`, `nlcom`, `test`, `mlincom`,
`coefplot`/`esttab` from `e(b)`, replay and the whole Saved-results section
all depend on it — and additionally **stashes the source model** so a
consecutive `models()`-omitted call recovers it instead of refusing.

- One-model runs stash the source under the reserved store `_mec_src`,
  alongside `mec_gsem` which the package already reserves and documents.
- Two-model runs **drop** the stash. `_mec_src` holds one model; recovering it
  for a two-model call would silently answer a different question. Absent
  stash means refusal by name, never a guess.
- Recovery is **announced**, naming the model being reused and pointing at
  bare `mecompare` for replay. Silently reusing a model the user doesn't
  remember naming was the standing objection to this design; saying so is the
  answer to it.

### Staleness guard

Stored estimates survive `clear`, so the stash can outlive the data it was
fit on:

```
logit y x  /  mecompare  /  use otherdata, clear  /  mecompare age
```

`_N` and the dependent variable name are recorded at stash time and must
still hold at recovery. Either failing is a refusal, not a fallback — a wrong
model quietly reused is worse than an error.

**Known limit, stated rather than papered over.** The guard is deliberately
not a `datasignature`: generating a new covariate between calls is ordinary
and harmless and would trip an exact signature every time. It therefore does
not catch a different dataset that happens to carry the same observation
count and a same-named dependent variable.

### Instrumented by

Surface gate v1.5 PART 2S. The recovery cells are the easy half; the ones
that matter are 2S.6/2S.7 (two-model run invalidates the stash) and
2S.8/2S.9 (moved data refuses rather than recomputes). 2S.5 value-checks a
recovered run against a freshly fitted one at mreldif < 1e-12 — recovery that
quietly returned different numbers would be worse than the refusal it
replaced.

## v0.4.8 -- 26aug2026

- **SELF-1.** `mecompare` is e-class: it posts its own table to `e()`. A
  second call with `models()` omitted therefore read that table as if it were
  a model, stored it under a tempname, and the family resolver refused it with
  `__000003 is a mecompare` followed by the list of supported estimation
  commands. Correct refusal, incomprehensible message.

  Reachable long before rev43, by typing `mecompare <varlist>` twice. v0.4.7
  made bare `mecompare` work, which made it the natural next keystroke and is
  how it surfaced (user report, 26aug2026: `logit` → `mecompare` →
  `mecompare age`).

  The models()-omitted branch now detects a prior `mecompare` in `e()` and
  says so, naming both remedies: refit, or replay with bare `mecompare`.

  **Why no instrument caught it.** Every gate cell refits the model
  immediately before the command under test, so `e()` was never a prior
  `mecompare`. Users fit once and run the command repeatedly. Surface gate
  v1.4 PART 2S drives consecutive calls without an intervening fit, for all
  three commands.

## v0.4.7 -- 26aug2026

Three defects found by the surface gate, an axis the battery did not
previously have. None was a model-family defect.

- BANNER: the 87-line `*!` history moved here. `which mecompare` now
  prints one line.
- REPLAY-1: the replay guard refused every bare `mecompare` after an
  ordinary estimation command with r(301), although the varlist-less
  form is documented in Overview and in `e(n_vars)`. Bare `mecompare`
  now falls through to the ordinary path when `e(cmd)` is not
  `mecompare`. `coeflegend` without a prior `mecompare` table is still
  refused, now by name. An empty `e()` still exits 301.
  Measured: cells 2.3a (was rc 301), 2.3b (varlist-less compute path
  sound, rc 0), 2.3c, 2.3d and 2.3e.
- LEAK-1: `est restore` in the one-model branch was the only unquieted
  restore in the file and printed `(results __000003 are active now)`
  above every one-model table. Measured: cell 2T.1.

## metest.ado

Current banner: `*! metest v0.1.6 Trenton Mize 2026-07-30`. Revision notes
moved here from the file header on 30aug2026, verbatim.

```
v0.1.6 added `capture program drop metest' -- without it, running the file
       a second time in a session failed with r(110), and every other
       command in the suite already had it.
v0.1.5 labwidth() capped at 32 (Stata rejects a longer row name).
v0.1.4 labwidth() option, matching mecompare, to widen the leftmost
       column. Default still sizes the table to 80 columns.
v0.1.3 a label too long even at maximum abbreviation is now cut at a token
       boundary and marked "..", instead of mid-name.
v0.1.2 labels from factor-variable names (1.collgrad, normal after margins,
       post) were rejected by matrix rowname; now applied defensively.
v0.1.1 no longer restricted to mecompare; message wording follows the
       originating command; chi2 and F tables cannot be stacked.
v0.1.0 initial version.
```

Help (30aug2026): `rown:ame` and `l:evel` underlines now match the syntax
line.

## mecomp.ado

`*! mecomp v1.0.0 Trenton Mize 2026-07-30`. Short-name alias; hands
everything to `mecompare` unchanged. Banner names this changelog as of
30aug2026; no other change.

## mec_mlincom.ado -- v0.1.4, 17sep2026

See mecompare v1.5.2 above: bare-integer references and `_mec_lincom_stats`,
so the file no longer calls SPost13. `*! mec_mlincom v0.1.4`.

## mec_mlincom.ado -- rev43, banner only

`which mec_mlincom` printed two `*!` lines. One is this file's own banner; the
other is the upstream attribution for Long & Freese's `mlincom` 1.0.3, which
`mec_mlincom` adapts. Upstream credit is not this file's version history, so it
was NOT moved here: line 9 was demoted from `*!` to `*` and left exactly where
it sits, beside the three upstream version lines that were already plain
comments. The source still carries the credit in full; `which` now shows one
line. No code line moved.

## Earlier history (verbatim, as it stood in the .ado at v0.4.6)

```
*! mecompare v0.4.6 Trenton Mize 2026-08-25
*! v0.4.6 PRED-MCAT-1 extension: with ONE model, predict() may carry an
*!        outcome(#) selection on multi-category models (ologit-kin,
*!        mlogit-kin, and their panel/multilevel counterparts). An
*!        outcome() selection returns a single quantity, so the same
*!        category-count reset the certified xb/eta path uses makes the
*!        whole downstream table machinery valid; the prediction itself
*!        passes through to native margins unchanged (one-model predspec
*!        is a passthrough). Two-model multi-category predict() remains
*!        xb/eta only, and one-per-category predictions (bare pr) remain
*!        refused; the refusal now names the one-model outcome() form.
*!        Value gate: test_predmcat_ext_v1.
*! v0.4.5 the syntax line's own numlist bounds (labwidth >19, statwidth
*!        >7) intercepted out-of-range values below the bound with
*!        Stata's r(125) before the v0.4.4 range guard could refuse
*!        r(198) with the actionable message (measured: labwidth(19)
*!        rc 125 in test_mech_batch_fix_v1 D). The bounds are removed
*!        from syntax; the guard owns the full documented ranges.
*! v0.4.4 five measured fixes, no new features:
*!        ENG-XB-1: same-DV engine(gsem) explicit predict() selectors now
*!        use the equation names mec_gsem actually returns (the clone when
*!        one was made); both selectors previously addressed the first
*!        gsem equation and model 2 collapsed onto model 1 exactly
*!        (measured, cert baseline E6).
*!        PW-ME-1: the one-model path now applies the same stage-weight
*!        gate suest2 applies to systems; a pweighted multilevel model
*!        with empty e(pweight1) was accepted one-model while the
*!        documented contract and the two-model route both refuse it
*!        (measured, cert baseline D2/D3).
*!        RS-MAT-1: e(table) is posted with copy, so the documented
*!        _mecompare matrix now actually persists (ereturn matrix MOVES
*!        without copy -- measured, cert baseline F2).
*!        RS-VAL-1: decimals() 0-7, statwidth() 9-20 and the labwidth()
*!        lower bound are now enforced up front with r(198), as the help
*!        documents (measured, cert baseline G1-G3, G5: labwidth(19)
*!        surfaced rc 125 from deep inside the table builder).
*!        CF-2: with two models, multi-category outcome rows are labeled
*!        from MODEL 1's value labels for every row, as the differing-
*!        label note has always promised; model-2 rows previously kept
*!        model-2 labels (measured, cert baseline J2).
*! v0.4.3 message text only. The vce(robust) warning promised that
*!        refitting with vce(robust) would make mecompare's results
*!        match the constituent models "exactly". Measured 21aug2026
*!        (mec-CME_examples-02/03.log, probe_mec_regress_se_v1_0.log):
*!        they do not, in two cases, and both are convention rather
*!        than defect. A `regress' constituent differs by
*!        sqrt((N-1)/(N-k)) -- regress corrects its robust VCE by
*!        N/(N-k) and suest2's sandwich by N/(N-1), the ML
*!        convention. Under `groups' each model differs by
*!        sqrt(Ng/(Ng-1))/sqrt(Np/(Np-1)) -- the same convention at
*!        the pooled N rather than the group's. Both measured to
*!        1e-13. A stacked system has one N and one sandwich, and no
*!        per-equation k, so a single convention is the only well
*!        defined choice. The promise is REMOVED rather than
*!        qualified: the recommendation to refit with vce(robust)
*!        stands on its own and does not need a guarantee attached.
*!        No control flow, no computation, no e() name changes.
*! v0.4.2 message-list only: fracreg (logit and probit), admitted at
*!        _mec_canonical v1.4.0 over suest2 0.1.80's predictor.
*! v0.4.1 category-count predict guard; stripe-assuming guard deleted.
*! v0.4.1 the multi-quantity predict() guard moves UPFRONT and is keyed on
*!        the outcome-category counts rather than a family-name list --
*!        which also closes a hole (xtologit and its kin were not in the
*!        old ordmod list) -- and the post-margins _predict-token guard is
*!        DELETED: it assumed the ordinary stripe's naming and fired
*!        falsely on specialized-stripe pairs (probe_predict_parity_v1_1:
*!        xtlogit-re pr/pu0, both actually sound). Wrapper-vocabulary
*!        limits (ir, streg time statistics, tobit pr->prrange) surface
*!        with suest2's own actionable messages and are documented.
*! v0.4.0 two changes, both measured first:
*!        COMPARABILITY: the cross-family pair whitelist is gone. Two
*!        models are comparable when they return the same number of
*!        predictions; multi-category pairs must also agree on outcome
*!        values. The stripes need not match: prefixes are READ off e(b)
*!        per model. Value gate: test_mecompare_gate29_combos_v1_0.
*!        predict(): with two models the user's statistic passes through
*!        as per-model selectors -- probe_predict2_v1_0 measured pr and n
*!        posting the same layout as xb -- guarded by the family refusals
*!        and a post-margins one-quantity-per-model check.
*! v0.3.11 message-list only: xtpoisson (re) covers both RE distributions.
*! v0.3.11 message-list only: xtpoisson (re) now covers both RE
*!         distributions (_mec_canonical v1.3.0 admits the gamma one).
*! v0.3.10 message-list only: tranche J/K estimators and xtcloglog (re).
*! v0.3.10 message-list only: the supported-commands message now names the
*!         tranche J/K estimators (_mec_canonical v1.2.0) and xtcloglog
*!         (re), which resolver v1.1.0 admitted but the message never
*!         gained. No code path moved.
```
