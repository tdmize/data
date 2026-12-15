# CHANGELOG -- suest2 package

Version history lifted out of the `.ado` files at rev43. `which` printed
every one of these lines; each file now carries a single banner. Nothing
is edited: the blocks below are the `*!` lines verbatim, in file order,
with the leading `*!` stripped.

Files: 11. Lines moved: 289.

Route map: ROUTE-MAP.md.

---

## suest2.ado

Current banner: `*! version 0.1.93  25aug2026`

```
0.1.93 routing containment: the 0.1.90 scan admitted plain ordinal
       constituents, which made an ALL-ordinary ologit+oprobit pair
       satisfy the nclasses>1 arm and hijacked it from the working
       ordinary route into the heterogeneous one, where an all-plain
       system has no grouping variable (mec-final-gate O pair,
       measured 25aug2026; the 0.1.90 containment cell tested only
       the same-class ologit+ologit shape). The scan now requires
       mixed company for every arm, and the estimate program refuses
       all-plain systems by name as defense in depth.
0.1.92 documentation alignment release: suest2_p drops the dead
       cauchit branch (GLM-1); suest2.sthlp corrects the stale
       0.1.79 banner, the glm link list, the panel model lines
       (DOC-S2-1), and documents the 0.1.90/0.1.91 plain-ordinal
       heterogeneous support and the gologit2 version note.
0.1.91 completes 0.1.90: the estimate program's own homogeneity
       shortcut guard -- a second copy of the routing condition the
       0.1.90 scan edit relaxed -- still redirected same-class
       plain+mixed ordinal pairs to the family-specific route, which
       refuses them (test_cf1_ext_v1: meologit+ologit and
       meoprobit+oprobit r(322) homogeneous-shortcut refusals, while
       xtologit+ologit passed its full value battery including the
       1e-17 external V oracle, and melogit+ologit passed as a
       two-class system). The guard now exempts plain-with-mixed
       company, mirroring the scan.
0.1.90 CF-1 extension: ordinary ologit and oprobit are admitted as
       constituents of the heterogeneous mixed-family route, so
       xtologit+ologit, meologit+ologit and their probit twins now
       combine instead of refusing r(322). Measured groundwork
       (probe_cf1_hetero_v1): the route's scores are native and its
       me-family constituents supply them per COLUMN, while ordinary
       ordinal models supply them per EQUATION (rc 103 when asked for
       column counts), so the plain path expands equation scores to
       columns (slope columns times the covariate via fvrevar, zeros
       for omitted columns, cutpoints one to one). Plain constituents
       carry no grouping variable; they inherit the joint cluster from
       their mixed partner, exactly as the observation-layout
       alignment already sums scores within the partner's groups.
       Admission requires an unprefixed, unweighted, conventionally
       estimated store; anything else keeps today's refusals. The
       route's internal block-reproduction check gains a plain variant
       (_robust2 over the expanded scores) because the native variant
       asks predict for column-count scores, which ordinary ordinal
       models refuse. Value gate: test_cf1_ext_v1.
0.1.89 the change is in suest2_p.ado: the shared ordinary branch gains
       the family statistic gate (PRED-ORD-1). Banner + runtime only
       here.
0.1.88 the change is in suest2_p.ado: -rename- on the bridge repost,
       completing the 0.1.87 stripe merge (which was measured inert
       because repost without rename silently keeps prior column
       names -- probe_merge_localize_v2). Banner + runtime move here.
0.1.87 the change is in suest2_p.ado: the restore/repost bridge stripe
       merge fixing S2-PRED-1 and M1-PRED-1 (factor at() counterfactual
       collapse for tobit/intreg/heckman/streg and melogit/meprobit).
       Mechanism measured in probe_legacy_bridge_mech_v1 (14/0); see
       the suest2_p.ado banner. This file moves banner + runtime
       version only.
0.1.86 SKIPPED: number retired with the cancelled pre-certification
       candidate so a stale copy cannot masquerade as a release.
0.1.85 the runtime self-report was stale AGAIN. 0.1.84 moved the
       banner and left ereturn local suest2_version at "0.1.83" --
       the identical defect 0.1.83 had just been cut to fix, made one
       revision later by the person who wrote the fix. 0.1.84 was
       packed and never released.
       Caught by gate 32 v1_1 PART 0, which exists for exactly this
       and was added at 0.1.83. It worked. What did NOT work was the
       comment beside the string asking the next editor to keep it in
       step: a comment is not a mechanism. stata_preflight.py now
       checks banner against runtime string at BUILD time (E10), so
       the next occurrence is caught before a battery run rather than
       during one.
0.1.84 the Gaussian-RE bridge accuracy refusal named a number that
       cannot fix it. It said "use at least 12 quadrature points" to a
       model already fit with 12 -- minquad is the bridge FLOOR, below
       which scores are unavailable, and a model can clear that floor
       and still miss the accuracy tolerance. Anyone following the
       instruction got the identical refusal.
       The message now reports what the model HAS, the discrepancy it
       produced, the tolerance it missed, and a concrete refit to try.
       Measured (probe_xtquad_v1_0): xtlogit re on nlsw88 sits at
       ratio 3.087 at its default 12 points, 0.270 at 16, and 0.047 at
       32 -- so doubling is a sound suggestion, and it is offered as a
       suggestion rather than a promise.
0.1.83 e(suest2_version) reported "0.1.79" while the banner read
       0.1.82. The hardcoded string had not moved since 0.1.79, so
       every release from 0.1.80 onward -- including the certified
       rev 30 push candidate -- told callers the wrong version at
       RUNTIME while the file said otherwise. Nothing depended on it
       numerically, but it is the value instruments and users read to
       decide what is installed.
       Found by test_suest2_xtgre_bare_v1_1, the one instrument that
       reads e(suest2_version) and compares it; the battery's other
       version checks all read the FILE BANNER, which was correct the
       whole time. Two different claims, and only one was being
       tested. Gate 32 v1_1 now asserts they agree.
0.1.82 ivprobit and ivtobit admitted, completing parity: every family
       suest2 combines is now drivable except the six that are
       measured impossible. Needed mec_share v1.3.0 first -- the e(b)
       predictor union spans their reduced-form equation and returned
       the instrument as a predictor.
0.1.81 six families from the parked set: betareg, truncreg, hetprobit,
       zip, zinb, biprobit. Per-family capture branches supply the
       metadata each prediction needs (betareg link normalized out of
       its own dialect; zip/zinb inflation link from e(inflate)) and
       the systempred list admits all six. Gate 31.
Candidate history: CHANGELOG-suest2.md. Route map: ROUTE-MAP.md.
0.1.80 fracreg (logit and probit) joins the active-system predictor:
       the family capture reads the link from e(cmdline) word 2 (fracreg
       posts no distinguishing macro -- measured), and prediction reuses
       the glm link-inversion branch, whose logit and probit cases are
       exactly fracreg's mu. Value gate: test_suest2_fracreg_gate30_v1_0.
0.1.79 is the simplification release: no behavior change intended. One
defect fixed: suest2_xtmlogitscan declared version 17 and ran uncaptured,
so 0.1.73-0.1.78 exited r(9) on Stata 16 for every input.
```

## suest2_p.ado

Current banner: `*! version 0.1.93  01sep2026`

```
0.1.93 duplicate inlist() entry removed. The log-log inverse-link
       branch listed four spellings but only three distinct ones:
       "log-log", en-dash "log–log", "log_log", and en-dash
       "log–log" again. inlist() takes at most ten string arguments
       and one slot was spent twice, so an intended alternative was
       either lost or never added. Behavior-neutral: the duplicate
       could never match anything the surviving entry did not.
       No em-dash entry was added in its place -- glink reads
       e(suest2_link#), which suest2.ado:449 writes as the ASCII
       form, and there is no evidence any other dash reaches it.
       Found by inlist_audit.py, which scans the whole release; it
       is the only such call in it.
0.1.92 dead code removed with its claim: the cauchit inverse-link
       branch was unreachable (standard glm offers no cauchit link;
       measured r(198) at fit time, GLM-1) and the help claimed the
       link. Both are gone together. Behavior-neutral by measurement.
0.1.89 PRED-ORD-1: the shared linear/binary/count branch gains the
       family statistic gate every other family branch already had.
       Recognized but family-inappropriate tokens fell through to the
       family default, silently changing the estimand -- measured:
       two-model regress predict(pr) equaled default xb and poisson
       predict(pr) equaled the default mean, points AND variances,
       while native and one-model use refuse the same tokens r(198).
       Allowed now: xb for regress/anova/xtreg/ivregress; pr or xb for
       logit/logistic/probit; n or xb for poisson/nbreg. Everything
       else refuses r(198) with the family's supported list. No
       computation moved: every certified positive predict() cell used
       only the allowed tokens.
0.1.88 one word: the bridge repost gains -rename-. 0.1.87's stripe
       merge was correct but inert, and probe_merge_localize_v2
       measured why: -ereturn repost b=- WITHOUT rename posts the
       VALUES and silently keeps the PREVIOUS column names (measured:
       submitted bcf names, posted names reverted, predict gap 0).
       WITH rename the names post and the native predictor responds
       (measured end-to-end on melogit: names kept, mu-marginal gap
       .151 = the true effect). rename with an unchanged stripe is a
       no-op, so every non-margins call through this repost behaves
       exactly as before.
0.1.87 S2-PRED-1 and M1-PRED-1, one measured mechanism: margins applies
       scalar-list factor at() counterfactuals by rebinding the factor
       columns of the ACTIVE e(b) stripe to counterfactual tempvars --
       the data never change (probe_legacy_bridge_mech_v1, 14/0). Both
       restore/repost bridges (legacy and multilevel) then overwrote
       the stripe wholesale from the restored ORIGINAL result, so the
       native predictor read the real variables and every two-model
       factor counterfactual was invariant: tobit, intreg, heckman,
       streg (legacy), melogit, meprobit (multilevel -- the other me
       families route through suest2_margins' specialized path for
       at() and never hit the bridge, which is why mecloglog was a
       passing control on identical code). Fix: _s2p_mergestripe keeps
       the ORIGINAL equation names and adopts an active column name
       only where it differs AND carries the margins tempvar
       signature; anything else keeps the original name, exactly the
       old behavior. Continuous at(...=generate()) was never affected:
       margins rewrites the data for those.
0.1.86 SKIPPED. The number was used by a cancelled pre-certification
       candidate (24aug2026 handoff); it is retired so no stale copy
       of that candidate can masquerade as this release.
0.1.85 no change here; the banner moves with suest2.ado.
0.1.84 no change here; the banner moves with suest2.ado.
0.1.83 no change here; the banner moves with suest2.ado, which fixed a
       stale e(suest2_version).
0.1.82 ivprobit and ivtobit. Both native defaults are the plain linear
       index of the STRUCTURAL equation -- predict with no options
       labels them "Fitted values" and "Linear prediction" -- and both
       were value-verified exact against native predict (max reldif 0,
       probe_fam_forms_v1_1). The average-structural-function forms are
       NOT these: ivprobit pr measured .0056 against normal(xb) and
       ivtobit e()/ystar() measured .031/.047 against the plain tobit
       forms, so they are refused rather than approximated.
0.1.81 six new family branches, each returning that family NATIVE
       DEFAULT statistic. Every closed form value-verified against
       native predict (probe_fam_forms v1_0 and v1_1, 20aug2026):
         betareg   cmean = linkinv(xb#1)   0 / 0 / 0 / 8.6e-17
         truncreg  xb    = xb#1            exact
         hetprobit pr    = normal(xb#1/exp(xb#2))    0
         zip zinb  n     = (1-F(xb#2))*exp(xb#1)     0 / 2.3e-16
         biprobit  p11   = binormal(xb#1,xb#2,tanh(xb#3))  7.3e-17
       No option KEYWORD is added and no existing branch is edited,
       so no badopt list outside these six changes.
0.1.80 the glm link-inversion branch also serves fracreg (mu default,
       xb; links logit and probit from the per-model capture).
Candidate history moved to CHANGELOG-suest2.md at 0.1.75 candidate 19.
```

## _mec_canonical.ado

Current banner: `*! _mec_canonical v1.7.0 Trenton Mize 2026-08-27`

```
v1.7.0 moves melogit and meprobit from tranche A to tranche B, so
       r(spec) returns 1 for them and the mecompare crosswalk builds
       `<store>:' prefixes instead of `N._predict#'.

       This is the OTHER HALF of suest2_margins candidate 20 and must
       never be separated from it. Candidate 20 gives melogit and
       meprobit the unconditional native-constituent flag; the native
       route posts the by-equation stripe. Moving the route without the
       tranche was measured (probe_reslope_v1_1, 27aug2026) to produce
       r(111) `[1._predict#2._at] not found' on ALL TWELVE melogit and
       meprobit cells -- including the intercept-only ones that had
       worked before the patch. The route flag and the stripe dialect
       are one change.

       mixed stays alone in tranche A: it takes the fall-through route
       and still reads D1.

       This does NOT change the quantity any family reports.
       probe_mecestimand_v1_0 measured mecompare's constituent against
       eleven candidates at intpoints 3, 7 and 15: melogit (fall-through
       route at the time) and mecloglog and mepoisson (native route)
       ALL equal the centered unit change under Stata's default
       prediction, reldif 0.000e+00, nearest rival 4.6e-04.

       Closed mehetero as a side effect. The melogit+meprobit pair had
       failed r(111) in every run, with a random slope AND with a random
       intercept: it enters the native path unconditionally through
       `ismehetero' while melogit sat at spec=0. Verified, not assumed
       (probe_reslope_v2_2).

       Route map page: melogit and meprobit D1 -> D2, gate 24 v2.5.
```

```
v1.6.0 admits ivprobit and ivtobit, the last two families suest2 can
       combine that were not yet drivable. Their defaults were exact
       all along; what blocked them was the PREDICTOR LIST, fixed at
       mec_share v1.3.0 by restricting the e(b) scan to the outcome
       equation for these two. Value gate:
       test_suest2_ivpair_gate32_v1_0, which asserts the instrument is
       absent from the predictor list as well as checking values.
v1.5.0 admits six more of the parked families: betareg, truncreg,
       hetprobit, zip, zinb, biprobit. suest2 0.1.81 gives the
       active-system predictor each one NATIVE DEFAULT statistic,
       every closed form value-verified against native predict.
       Value gate: test_suest2_famsix_gate31_v1_0.
       ivprobit and ivtobit are NOT here: their defaults are exact
       too, but mec_share ebvars returns the INSTRUMENT among the
       predictors (xe x z for a one-instrument fit), because the
       e(b) union spans the reduced-form equation. Admitting them
       would put a structurally-zero row in the table. Measured
       probe_mec_admit_v1_0; needs an outcome-equation restriction
       in the shared extractor first.
v1.4.0 admits fracreg (logit and probit), the first family from the
       parked ten: suest2 0.1.80 gave the active-system predictor its
       mu (the glm link branch). Value gate:
       test_suest2_fracreg_gate30_v1_0.
v1.3.0 admitted xtpoisson re-gamma, closing the parity holdouts.
v1.3.0 admits xtpoisson re-gamma, closing the parity holdouts: cre is
       measured-impossible in ALL call shapes and xtnbreg fe has no
       scores to build a sandwich from (probe_xt_holdouts_v1_0).
v1.2.0 added tranches J and K, the xt parity arc (probe_xt_parity_v1_0;
       value gate test_mecompare_gate28_xtparity).
v1.2.0 adds tranches J and K, the xt parity arc. Measured 19aug2026
       (probe_xt_parity_v1_0): thirteen candidate cells fitted; twelve
       combine at rc 0 and post layouts the crosswalk already drives.
       Value gate: test_mecompare_gate28_xtparity_v1_0.
v1.1.0 admits xtcloglog re to tranche H. Measured 18aug2026: fitted with
       intpoints(24) the pair combines and margins posts. It was excluded
       because suest2 rejects it at the default 12 points, which is a
       quadrature question, not a support one.
Extracted VERBATIM from mecompare.ado v0.3.5 lines 4062-4355. The body
below is byte-identical to the subprogram it replaces; the extraction is
asserted byte for byte by patch_extract_canonical.py and measured
against the inline original by test_canonical_extract_v1_0.do.

Ships with suest2, which is a prerequisite for mecompare, meinequality
and totalme. It lives here rather than in mecompare because all three
post-estimation commands must agree on which models the suite supports,
and a subprogram inside one of them cannot be that agreement. A second
copy anywhere would shadow this one depending on load order -- rule 49.

Candidate history for the model-support tranches: CHANGELOG-mecompare.md.
```

## suest2_cleanup.ado

Current banner: `*! version 0.1.75  06aug2026`

```
CHANGED WITHIN 0.1.75 (was 0.1.59). A file banner carries the PACKAGE
release at which that file last changed -- suest2_mi.ado still reads
0.1.59 for exactly that reason -- so this reads 0.1.75. Nothing has been
released past 0.1.75, e(suest2_version) stays there deliberately, and 35
suite members assert it.
Restore an EMPTY e() on exit, not just a populated one.
  The discovery loop below does `estimates restore' on every stored
  result in turn. The active result is saved and put back afterwards --
  but ONLY when e(b) existed on entry. With an empty e() and any stores
  in memory, the loop therefore left the LAST result it restored sitting
  in e(), silently handing whatever ran next a model it never asked for.
  Measured (diag_mec0295_P3, 06aug2026): mecompare calls
  `capture suest2_cleanup, force' before its own syntax statement, and
  with e() cleared it was handed a logit from the store list; with the
  stores dropped as well, e() stayed empty and the caller behaved
  correctly. Latent since mecompare v0.2.80 added that call, and harmless
  until mecompare v0.2.95 became the first caller to READ e().
List or remove private estimates and composite weights created by suest2.
```

## _mec_prefix.ado

Current banner: `*! _mec_prefix v1.0.0 Trenton Mize 2026-08-18`

```
Extracted VERBATIM from meinequality.ado v1.3.6, where it was
_mei_prefix. The body below is byte-identical to the subprogram it
replaces apart from the program name; the extraction is asserted by
patch_extract_mec_helpers.py and measured against the inline original by
test_mec_helpers_extract_v1_0.do.

Ships with suest2, which is a prerequisite for mecompare, meinequality
and totalme. totalme needs the same read: its statistic sums over
outcome categories, so it addresses every model x outcome x level cell
and cannot use a prefix rule that is one measurement behind.
A rule can be wrong about a layout. A read cannot.
```

## _mec_omitchk.ado

Current banner: `*! _mec_omitchk v1.0.0 Trenton Mize 2026-08-18`

```
Extracted VERBATIM from meinequality.ado v1.3.6, where it was
_mei_omitchk. The body below is byte-identical to the subprogram it
replaces apart from the program name; the extraction is asserted by
patch_extract_mec_helpers.py and measured against the inline original by
test_mec_helpers_extract_v1_0.do.

Ships with suest2, which is a prerequisite for mecompare, meinequality
and totalme. It lives here because totalme needs the same guard and a
second copy would shadow this one depending on load order -- rule 49.
Same reasoning, and the same move, as _mec_canonical at 1.0.0.
```

## mec_gsem.ado

Current banner: `*! mec_gsem v0.2.1 Trenton Mize 2026-08-17`

```
v0.2.1 resolve the family through _mec_canonical. A logistic model
       reached gsem as "logistic", which is not a gsem family, and the
       pair exited 198 -- although logistic IS supported and is only
       logit with odds-ratio reporting.
v0.2.0 self-contained: the predictor lists are read from each stored
       model here instead of arriving in ivs1()/ivs2(), so any caller
       can combine two models with two store names. meinequality and
       totalme could not build those lists and so could not reach this
       engine at all.
Candidate history moved to CHANGELOG-suest2.md at 0.1.75 candidate 19.
```

## suest2_xtregmle_p.ado

Current banner: `*! version 0.1.73  30jul2026`

```
Score predictor for private xtreg, mle analytic-score bridge estimates.
Renamed from the xtmlbridge stem at 0.1.75 candidate 18: the old name
said xtmlogit, a different family. Contents unchanged apart from the
program name, which must match the filename for Stata to find it.
```

## suest2_margins.ado

Current banner: `*! version 0.1.75  03aug2026`  (line 2: `* Candidate 21.`)

```
Candidate history moved to CHANGELOG-suest2.md at 0.1.75 candidate 19.

candidate 21 (29aug2026) -- LABEL-1. predict_label was the hardcoded
       string "Predicted mean, fixed portion only", posted at two sites
       and never value-checked by any instrument. It was FALSE.
       probe_mecestimand_v1_0 separated the candidates by value:
       mepoisson at intpoints 15 returned 0.3894204848584 through
       mecompare, against 0.3641712595445 for the fixed-portion form and
       0.4380523857817 for the marginal form -- matching the DEFAULT and
       neither of the others. probe_meroute_v1_0 then measured that for
       every me family the default IS the marginal prediction: default
       and predict(mu marginal) agreed to every printed digit in all
       eight nonlinear cells.

       Replaced with "Default prediction for each model", deliberately
       family-agnostic: this path also serves eight xt families and
       ivregress, where "random effects integrated out" would be wrong
       or meaningless. What the default MEANS per family belongs in the
       help file, and mecompare.sthlp now states it.

candidate 20 (27aug2026) -- ROUTE-1. Adds `allmelogit' and `allmeprobit'
       and puts them in the UNCONDITIONAL arm of the native-constituent
       gate, alongside allmecount, allmeologit, allmeoprobit and
       allmecloglog. melogit and meprobit reached that path only through
       (`hasdydx' & `allme'), and `hasdydx' is a string search for
       "dydx(" in the margins call. mecompare emits an at() unit shift
       and never dydx(, so for those two the gate never opened and every
       random-slope system exited r(133) "unknown function var()" while
       nine sibling families ran.

       The mechanism was already documented at line 72: mixed-effects
       systems carry ancillary var()/cov() stripes, official margins
       parses those function-like names, and the native path exists to
       dodge exactly that.

       Isolated on one system, probe_meroute_v1_0 PART 2: dydx alone
       rc 0, at() alone rc 133, dydx WITH at() rc 0, at() with an
       explicit predict() rc 133. Intercept-only control ran all four.

       `allme' is deliberately LEFT inside its conjunction: it also
       covers eight xt families that are not implicated.

       REQUIRES _mec_canonical v1.7.0 in the same pass. See that file.

       Verified probe_reslope_v2_1: melogit and meprobit 12/12 cells,
       points at 1e-7 and robust SEs at 1e-6, across all five
       random-effects shapes -- intercept, one slope,
       covariance(unstructured), two slopes, nested two-level with the
       slope inner -- and with the focal variable outside the random
       part.
```

## suest2_mi.ado

Current banner: `*! version 0.1.59  26jul2026`

```
Internal engine: re-estimate labeled models within mi estimate and call suest2.
```

## suest2_marg_check.ado

Current banner: `*! version 0.1.59  26jul2026`

```
Estimability hook used by official margins after suest2.
```

---

## mec_share.ado

Added 30aug2026. Current banner: `*! mec_share v1.3.0 Trenton Mize 2026-08-20`.
Revision notes moved here from the file header, verbatim. The header had
pointed at `suest2-mecompare-TODO.md`, which ships nowhere.

```
v1.3.0 _mec_ebvars restricts its scan to the OUTCOME equation for
       ivprobit and ivtobit. Those two carry a reduced-form equation
       alongside the structural one, so the e(b) union returned the
       INSTRUMENT as a predictor (xe x z for a one-instrument fit,
       measured probe_mec_admit_v1_0). z appears in no structural
       equation, so a marginal effect on it is zero by construction and
       would have put a meaningless row in every comparison table.
       The rule lives HERE rather than at the two mecompare call sites
       because the model is live in e() at both, so the extractor can
       read e(cmd) itself and the two sites cannot desync. Behaviour for
       every other family is byte-identical: the limit is empty unless
       e(cmd) is one of the two. suest2_margins_ebvars, the separate
       copy in suest2_margins.ado, is deliberately NOT changed.
v1.2.0 _mec_ebvars also returns s(fvvars), the factor-dialect list
       (ib<base>.name reconstructed from e(b) level markers) that
       mecompare's annotator and ME code require. s(vars) unchanged.
v1.1.0 _mec_ebvars, the e(b)-sourced predictor list (parity-arc port),
       and the -mec_share ebvars- autoload entry. Level shares unchanged.
v1.0.0 level shares, one implementation for the three commands.
```

## mec_wcheck.ado

Added 30aug2026. Current banner: `*! mec_wcheck v1.0.0 Trenton Mize 2026-07-31`.

```
v1.0.0 weight validation shared by mecompare, meinequality and totalme:
       a weight given on the command must match the stored model's, and a
       weight given alongside svy: is refused.
```

## suest2.sthlp -- 30aug2026, help only

`cl:uster`, `r:obust`, `l:evel`, `ef:orm` underlines now match the syntax
lines' minimum abbreviations, and `nowarn` -- the option the three commands
pass and `mecompare` echoes under `commands` -- has a row. No `.ado` moved.

---

## suest2.ado 1.0.0 -- 30aug2026

Public release. The banner and `e(suest2_version)` move from 0.1.93 to
1.0.0; no other line changes. The 36-suite regression is re-run because an
executable line moved (BATTERY.md's rule), not because anything it measures
could have changed. The suites' own floors are component-wise minimums
(`needs 0.1.75 or later`, encoded 1075), so 1.0.0 passes them without a
repin; the battery runner's EXACT pin moves to 1.0.0.

## suest2.ado 1.0.1 -- 23sep2026

A caller running under version 15 or older -- a `version 15` line at the
top of a do-file, as in Bing Han's example files -- is now refused at once,
rc 9, with a message naming the version to set. Under such a line every
two-model comparison had stopped inside suest2 with r(509) "matrix
operators that return matrices not allowed in this context"
(`probe_bing_*_v1_0`, 22sep2026); the same pairs run at version 16 or later
(`probe_bing_checks_v1_0` B2). The suite supports version 16 or later only
(owner, 23sep2026). The check reads `_caller()`. Help: a "Stata version"
section. Nothing else moves; results at version 16 or later are unchanged.
The banner and `e(suest2_version)` move to 1.0.1; the 36-suite regression
is re-run because an executable line moved, and the battery runner's EXACT
pin moves to 1.0.1.

## suest2.sthlp -- 24sep2026, help only

Corrected wording in the CRE section: with `x` entered as is (`xtreg y
x mean_x i.d, re`), the `mean_x` coefficient is the difference between
the between-person and within-person estimates; the help had called it
the between-person estimate, and wrote `x_mean` for `mean_x`. No `.ado`
moved; suest2 stays 1.0.1 (1.1.0 below).

## suest2.ado 1.1.0 -- 24sep2026

An ordinary single-level model -- `regress`, `logit`/`logistic`, `probit`,
`cloglog`, `poisson`, `nbreg` -- can be combined with a multilevel or panel
model (`melogit`, `xtlogit, re`, `mixed`, and the rest of the heterogeneous
route), as `ologit` and `oprobit` could since 0.1.90 (owner, 24sep2026: "This
is an oversight."). Until now logit + melogit stopped with "the first melogit
increment requires every constituent model to be melogit" and logit + xtlogit
fell through to official suest, which does not support xtlogit. The ordinary
model is admitted unweighted, unprefixed and with conventional standard
errors; its scores are its equation scores times the design columns (as for
the ordinal models), summed within the system's highest-level group, with its
e(V) as the bread -- so its block reproduces the model fit with
vce(cluster group). The ordinary model may come first: the highest-level group
is now read off the first multilevel or panel model before any model is scored
(0.1.90's ordinal models worked only after their multilevel partner, because
the group was read as the loop reached that partner). `regress`: the residual
score is divided by e(rmse)^2 (the
scale in e(V)) and multiplied by sqrt((N-1)/(N-k)), regress's own cluster
adjustment, and it gets no lnvar column on this route (official suest's lnvar
stays on its own route). A system of only ordinary models still takes official
suest's route. Five suites encoded the old refusal and move to suite-version
v1.6 (melogit, meprobit_candidate1, mixed_candidate1_rev5, mecloglog_release,
mehetero_release); the full-regression runner moves to v2.6. The banner and
`e(suest2_version)` move to 1.1.0; the 36-suite regression is required.

### Build v02 -- 25sep2026 (still 1.1.0, unreleased)

The accuracy check of the Gaussian random-effects bridge (`xtlogit`,
`xtprobit`, `xtcloglog`, `xtpoisson, normal` re; `xtologit`, `xtoprobit`) is
judged in standard errors: suest2 refits the model as a mixed model for its
scores and now requires the refit to match within 1% of a standard error on
every estimate (the model's own e(V); the variance on its natural scale).
Before, it required the coefficients within 1e-5 x (1 + the largest estimate)
and the log likelihoods within 1e-8 -- numerical tolerances, not statistical
ones. Measured on the HRS panel of the new site pages
(`probe_xtbridge_hrs_v1_0`, owner's run 24sep2026, 104,078 interviews,
random-intercept variance 5.9): at 30 points the refit was within 0.0004 SE
on the fixed part and 0.003 SE on the variance and was refused; at 60 points
the coefficients agreed to 1e-6 SE and it was still refused, on a
log-likelihood gap of 1.1e-8, while the message named the coefficient gap as
the reason. At the default 12 points the gap is 0.8 SE and the model's own
estimates move 0.35 SE between 12 and 60 points -- a real quadrature problem,
and still refused. The message reports the gap in standard errors and
suggests doubling the points; suest2 leaves scalar `__s2het_bridge_gse` (it
replaces `__s2het_bridge_bdiff` and `__s2het_bridge_bscale`). The 12-point
floor (24 for xtcloglog) and the score-centering check are unchanged.
`test_suest2_xtgre_bare` moves to v1_4: its bare `xtlogit re` row at
nlsw88's default 12 points (a gap of 8.3e-5, refused by the old rule) now
combines. Gate 67 v1_2 PART F.

## suest2_margins.ado 0.1.76 -- 24sep2026

The branch that removes model() from a user's predict() before the native
margins call now also covers `probit`, `cloglog`, `poisson`, `nbreg` and
`regress`, the ordinary models the heterogeneous route admits in 1.1.0.

## suest2.sthlp -- 24sep2026 (1.1.0)

The multilevel section lists the ordinary models that can be combined with
multilevel and panel models.

## suest2.sthlp -- 26sep2026, help only

One sentence in the panel-models paragraph: for `xtpoisson, re`, the robust
and clustered standard errors suest2 reports match those `xtpoisson, re`
itself reports (measured to 2e-8 for the default gamma random effects,
`probe_xpgr_native_v1_0`, 10sep2026). The route keeps that parity on
purpose (owner, 10sep2026); the question to StataCorp about native's robust
variance for this model is still open. No `.ado` moved; no `{stata}` line
was added.

## suest2.ado 1.1.1 -- 05oct2026

Three fixes, found while checking the suest R package against Stata (the
owner's handoffs `suest2_streg_weibull_handoff_v01.md`, 04oct2026, and
`suest2_mcaghermite_xtpoisson_handoff_v02.md`, 05oct2026).

**Weibull `streg` with `vce(robust)` or `vce(cluster)`.** After these fits
Stata stores an `e(V_modelbased)` that is not in the parameterization of
`e(b)` (largest gap against the same model fit without `vce()`: 3.3e-3 in the
accelerated failure-time metric, 1.3e-3 in the proportional-hazards metric;
0 for every other `streg` distribution). The ordinary route hands that matrix
to official `suest` as the bread, so the standard errors were wrong: about
twice native in the accelerated failure-time metric (model A, `x1`: 0.069
against native 0.034) and smaller errors in the proportional-hazards metric
(`_cons`: 0.061 against 0.077). suest2 now refits each such model from its
`e(cmdline)` without `vce()`, requires the same sample and coefficients
(reldif 1e-8), and uses that fit's `e(V)` as the bread (`suest2_weibullmb`).
The refits run before any stored model is touched, and each model is put back
as it was stored, `e(V_modelbased)` included.

**`intmethod(mcaghermite)`.** Multilevel models fit with mode-curvature
adaptive quadrature are accepted on the single-family and the mixed-family
routes; their scores come from the model's own `predict, scores`, as for
`mvaghermite`. Other methods are still refused, and the message now names the
method the model used: "model A was fit with intmethod(laplace); suest2
supports intmethod(mvaghermite) and intmethod(mcaghermite)". Before, every
other method was reported as Laplace.

**`xtpoisson, fe`.** The joint covariance no longer carries `G/(G-1)` for the
clusters in the union of the samples (116/115 in the handoff's example), so
each model's block equals its native `vce(robust)` result, which applies no
such factor. The same holds under a larger `cluster()`, for which native
`xtpoisson, fe` has no option. The gamma `xtpoisson, re` route removes the
factor the same way.

Help: one sentence in the multilevel section naming the two accepted
integration methods. Gate 77 (`test_suest2_gate77_v01`) passed 48 / 1: every
model's block equals its native result; the one cell compares Stata's 7-point
`melogit` with R (covariance 9.4e-4), not suest2. The 36-suite regression
passed 36 / 36. The banner and `e(suest2_version)` move to 1.1.1.

## suest2.ado 1.1.2 -- 22oct2026

**`regress` with `vce(robust)` or `vce(cluster)`: standard errors too large when
the errors are heteroskedastic.** Found in the MED project's simulations (the
owner's handoff `suest2_regress_rescale_handoff_v01.md`, 22oct2026). After these
fits Stata stores `e(V_modelbased)` without the residual variance, so suest2
multiplies it by `e(rmse)^2` before official `suest` uses it as the bread. suest2
decided whether to do this with a ratio check: the median ratio of the robust
`e(V)` to `e(V_modelbased)` had to lie within 0.5 to 1.5 times `e(rmse)^2`. With
strongly heteroskedastic errors the check missed, the matrix went to `suest`
unscaled, and that model's standard errors came out too large. Linear probability
models with a rare or common outcome are the common case. On the handoff's data
(N = 20,000), mecompare's Difference had a standard error 109 times too large for
a binary outcome at 1%, and 31 times too large for a continuous outcome whose
error SD is .05 or .35 across a binary regressor. Point estimates were not
affected. `regress` is now rescaled whenever it was fit with `vce(robust)`,
`vce(cluster)`, `vce(hc2)` or `vce(hc3)`, and never after `vce(bootstrap)` or
`vce(jackknife)`, whose `e(V_modelbased)` already carries the residual variance;
the old check also rescaled those when `e(rmse)^2` was between about 2/3 and 2
(measured at 1.4). Other families keep the ratio check. Models fit without
`vce()` were never affected. Help: header line only. Gate 80
(`test_suest2_rescale_gate80_v1_0`) passed 86 / 0: on five data sets, suest2's
joint covariance from fits with each `vce()` type equals the one from the same
models fit without `vce()`, and mecompare's Difference has the same standard
error with robust and with plain fits. The 36-suite regression passed 36 / 36.
The banner and `e(suest2_version)` move to 1.1.2.

## suest2.ado 1.1.3 -- 29oct2026

**`gologit2` with a value label that cannot be an equation name: a clear message instead of
official `suest`'s.** Found in the owner's checks of ordinal models (the owner's handoff
`suest2_gologit2_comma_handoff_v02.md`, 29oct2026). `gologit2` names its equations after the
outcome's value labels. It turns spaces, periods and colons into underscores and parentheses
into braces, and keeps every other character, so the GSS `polviews` label "moderate, middle of
the road" becomes the equation `moderate,_middle_of_the_road`. `gologit2`'s own
`predict, scores` then fails (r(111) for a comma, r(198) for most other characters), and
official `suest` stopped with "unable to generate scores for model gol", r(322), which does not
say what is wrong. Only the scores fail; ordinary predictions work. Relabeling without refitting
does not help, since `predict` uses the stored names. suest2 now checks every stored `gologit2`
model before choosing a route and stops with r(459):

    model gol uses gologit2, which names its equations after the value labels of polviews;
    equation moderate,_middle_of_the_road is not a valid Stata name, so gologit2 cannot compute
    the scores suest2 needs
    use only letters, numbers and spaces in the value label of polviews = 4, then refit the model

The check (`suest2_g2scan`) refuses an equation name with a character a Stata name cannot have
(it compares the name with `ustrtoname(name, 0)`). A leading digit is allowed, because
`gologit2`'s scores work with it. The category is read from `e(cat)`. mecompare, totalme and
meinequality pass the message and r(459) through. Help: header line only. Gate 81
(`test_suest2_g2comma_gate81`, 2018 GSS, final round 27 / 0) showed that for 22 labels, suest2
refuses exactly when `gologit2`'s scores fail. That covers a comma, parentheses, an apostrophe,
a slash, a hyphen, `&`, `%`, `+`, `#`, `=`, `*`, `;`, `?` and the GSS label "2-3 times a month".
It combines when the scores work: spaces, periods, colons, digits, accented letters and a
60-character label. With the comma removed and the models refit, suest2 and mecompare give
results identical to 1.1.2. The 36-suite regression passed 36 / 36. The banner and
`e(suest2_version)` move to 1.1.3.

## suest2.sthlp -- 04nov2026, help only

The correlated random effects section cites Mize and Han as forthcoming rather
than 2026 (the chapter is not yet published). No `.ado` moved; suest2 stays
1.1.3. Distribution-Date 20261104.

## suest2.ado 1.1.4, suest2_p.ado 0.1.94 -- 07nov2026

**Two-part models: every glm second part, and pweighted glm.** Found while recreating `twopm`
(Belotti, Deb, Manning and Norton 2015) with suest2 and `margins`. The approach: fit the first
part (logit or probit of whether the outcome is positive) and the second part (glm or regress
among the positive outcomes) separately, combine them with suest2, and use
`margins, expression(predict(model(first)) * predict(model(second)))`. On the 2004 MEPS
expenditures and the womenwk wages, this reproduced `twopm ..., suest` to 1e-8 or better for
predictions, discrete changes and `dydx()`, with clustering, iweights and `svy:` (probes
`probe_twopart_v1_0` to `v1_3` and `probe_twopm_gaps_v1_0`, 07nov2026). Two things did not work,
and both are fixed here.

- **glm links.** The active-system glm prediction inverted only the identity, log, logit,
  probit, cloglog and log-log links. Any other link, including gamma's default (reciprocal),
  stopped `margins` with r(321) "active-system glm prediction is not implemented for link
  reciprocal". It now also inverts the power links (`link(power #)`, the reciprocal, and inverse
  Gaussian's default power -2), the odds-power link (`link(opower #)`), and the log-complement
  link (`link(logc)`). suest2 keeps each glm model's `e(power)` as `e(suest2_power#)`
  (suest2.ado lines 389, 427, 746), and suest2_p reads it (lines 148-158). The negative binomial
  link is still not inverted.
- **pweighted glm.** The pweight route refused glm with r(321) "pweight support is not yet
  implemented for glm results". glm is now accepted (suest2.ado line 1716). As for the other
  families, each model is refit with iweights on the union weight and combined by official
  `suest`. The family check is a separate condition because `inlist()` takes at most ten string
  arguments, and the list already had ten.

Gate 82 (`test_suest2_twopart_gate82`): on the womenwk wages, each new link's prediction equals
glm's own `predict, mu` (within 3.5e-16), and the age effect on expected wages equals
`twopm ..., suest` for the reciprocal, power .5, inverse Gaussian and odds-power second parts,
and official `suest` for the log-complement one, which `twopm` cannot fit (r(109)). On the MEPS
expenditures with pweights, suest2's e(V) equals official `suest` of the iweighted models, and
the age effect equals `twopm [iw], suest`. A pweighted glm fit with `vce(cluster)` and a
pweighted cloglog are still refused. Final round 3 / 0 (v1.1); the three failures in v1.0 were
the gate's own.

Help: the glm links, glm among the pweight families, `e(suest2_power#)`. The banner and
`e(suest2_version)` move to 1.1.4.

The 36-suite regression passed 36 / 36 on Stata SE 19.5 (runner v2.9). Four multilevel suites
were rerun in a fresh session after test models of their own failed to converge in the first
run. pweight_nbreg and pweight_categorical (v1.6) now use cloglog for their refused-family check,
since glm is accepted; menbreg_release (v1.7) gives its second Laplace test model the first
one's covariates, as the old one did not converge on SE.

## suest2_margins.ado 0.1.77 -- 08nov2026

**The table printed by suest2's own margins route.** suest2 computes some margins itself
instead of passing them to official `margins`: most `margins` calls on systems of multilevel
models, of several panel models and of `ivregress`, and `dydx()` for a `logit`, `logistic`,
`ologit`, `oprobit` or `mlogit` model named with `predict(model())`. That route printed its
results with `ereturn display`. The table had a "Coefficient" column header, an "(empty)" row
for the base level of a factor variable, and no margins title or number of observations. Found
while writing the two-part model page, with `margins, dydx(ins_unins) predict(model(Any))`
after a logit first part (`probe_twopart_page_v1_0`, 08nov2026). The values were right: they
equal official `margins` on the stored model exactly (`probe_margdisplay_v1_0`).

The route now prints the layout of `margins`: "Average marginal effects" or "Predictive
margins" with the number of observations, a "dy/dx" or "Margin" column without empty rows, and
the note that dy/dx for factor levels is the discrete change from the base level. The table is
printed with `_coef_table`. What the route stores and returns (`r()`, and `e()` after `post`)
is unchanged.

Gate 83 (`test_suest2_margdisplay_gate83`, 16 / 0): on the 2004 MEPS expenditures, the tables
for a factor variable, a continuous variable and both after `logit`, and after `ologit` with
`outcome(3)`, have the new layout, and their values equal official `margins` on the stored
model (difference 0). `post` still posts the results, and a glm named with `model()` is still
printed by official `margins`. On a pair of `melogit` models (`webuse bangladesh`), `margins`
and `margins, dydx(age)` print the new layout.

The 36-suite regression passed 36 / 36 on Stata SE 19.5 (runner v2.9). suest2.ado stays
1.1.4. Distribution-Date 20261109.

## suest2.ado 1.1.5, suest2_p.ado 0.1.95, suest2_margins.ado 0.1.78 -- 09nov2026

**Two-part models in one prediction: `twopart()`.** With the two parts of a two-part model
fit as separate models and combined by suest2 (1.1.4), the expected outcome took
`margins, expression(predict(model(first)) * predict(model(second)))`. It is now a prediction
of its own: `predict(twopart(first second))` is the first model's probability (`logit`,
`logistic` or `probit`) times the second model's mean (`glm` or `regress`). With a `regress`
model of the log of the outcome as the second part, `duan` uses Duan's smearing estimate,
exp(xb) times the mean of the exponentiated residuals, and `normal` the normal-theory
retransformation, exp(xb + residual variance / 2), as `twopm`'s `predict` does. It works in
`predict` and in `margins`, alone or beside other predictions, and mecompare's new `twopart`
option uses it (mecompare 1.10.0).

- suest2.ado: when the system is combined, each `regress` model's smearing constant and
  residual variance (divisor N, as `twopm`'s `e(sigma2)`) are computed with the model's own
  weights (as aweights) and stored as `e(suest2_duan#)` and `e(suest2_resvar#)`. Both are
  missing for other models; the smearing constant is also missing when exp() of a residual
  overflows (a regression of the outcome itself rather than its log). `twopart()`, `duan`
  and `normal` join the predictions `margins` accepts.
- suest2_p.ado: `twopart()` must name two models of the system, the first a `logit`,
  `logistic` or `probit` model and the second a `glm` or `regress` model; `duan` and
  `normal` need a `regress` second part, and no other prediction option may be combined
  with `twopart()`. `duan` or `normal` without `twopart()` is refused. Each refusal is r(198).
- suest2_margins.ado: the two models named in `twopart()` count as selected models, as a
  model named in `model()` does.

Gate 84 (`test_suest2_twopart_gate84`): on the womenwk wages, `margins` with `twopart()`
equals `margins` after `twopm ..., suest` for logit + gamma glm, probit + glm, probit +
regress, and probit + regress of log wages with `duan` and with `normal`: the average
prediction, predictions at four ages, by marital status, and `dydx()` of every covariate
(b within 5e-14 and V within 1e-10 for the first three; b within 5e-8 and V within 1e-8 with
`duan` and `normal`). The two constants equal `twopm`'s `e(duan)` and `e(sigma2)`, and with
pweights and with `svy:` they are the weighted means. Two `twopart()` predictions in one
`margins` call equal the matching `expression()`s, and so do their difference and its
variance. The refusals are r(198). Rounds: 46 / 0 (v1.1; v1.0 found that the first build's
option check, one long line, stopped with r(920)), 4 / 0 (v1.2, `duan` and `normal` alone).

Help: a paragraph with two calls on `twopart()`, the two stored results, and a "Two-part
models" example.

The 36-suite regression passed 36 / 36 on Stata SE 19.5 (runner v2.9).

## suest2_margins.ado 0.1.79 -- 12nov2026

**The sample margins averages over.** suest2 computes some margins one model at a time
instead of passing them to official `margins`: most `margins` calls on systems of multilevel
models, of several panel models and of `ivregress`, and `dydx()` for a `logit`, `logistic`,
`ologit`, `oprobit` or `mlogit` model named with `predict(model())`. That route averaged each
model over its own estimation sample, while official `margins` averages every model over the
suest2 sample, the observations in any model's sample. So the same effect depended on how it
was asked for: after a logit of entering college (2,244 women in nlsw88) and a logit of
graduating among those who entered (967), `margins, dydx(south) predict(model(Grad))` gave
.1133, averaged over the 967, and `margins, at(south = (0 1)) predict(model(Grad))` gave
.1148, averaged over the 2,244. The route now averages over the suest2 sample, as official
`margins` does, and reports the number of observations it averaged over (it reported the
suest2 N). A model whose sample is the suest2 sample gives the same results as before. To
average over one model's sample, add an `if` qualifier.

With `over()`, the route keeps each model's own sample, as before. Margins drops an
`over()` variable that takes one value in a model's sample, so with `groups` each
model returns only its own group, and mecompare and meinequality read it that way;
averaging over the combined sample broke `groups` with multilevel models in both. An
`xtreg, cre` model is still averaged over its own sample: its predictions use panel
means computed over that sample, and margins cannot predict other observations (r(322)).

**`if`, `in` and weights.** The same route refused `if`, `in` and weights with r(101), as in
`margins if entered == 1, dydx(south) predict(model(Grad))`. It now accepts them.

Gate 88 (`test_suest2_ownsample_gate88`, 16 / 0): on nlsw88, `dydx()` with `predict(model())`
equals `margins` on the stored model averaged over the suest2 sample (difference 0) and
official `margins` with `at()` (standard errors within 7e-13), with one prediction, two, and
`post`, for `logit`, for `ologit` with `outcome(3)`, for `melogit` with random intercepts for
industry, and in `mecompare` on the `melogit` pair. With `if entered == 1` it equals the model
alone over its 967 observations. A model whose sample is the suest2 sample gives the same
result as before. When a covariate is missing in one model, both models are averaged over the
1,878 observations both can predict, the number official `margins` reports.

Gate 90 (`test_suest2_overown_gate90`): on nlsw88, with a `melogit` model of everyone and
one of married women, `margins` with `over(race)` after suest2 equals each model alone, and
without `over()` the married women's model is averaged over everyone; `groups` in mecompare,
meinequality and totalme with `melogit` models of unmarried and married women equals each
model alone. Rounds: 12 / 1 (v1.0; the failure was totalme's, fixed in totalme 1.8.4),
6 / 0 (v1.1).

Help: a paragraph in the margins section on the sample every prediction is averaged over,
with an `if` example, and one on `over()` and `xtreg, cre`.

## suest2.ado 1.2.0, suest2_p.ado 0.1.96 -- 12nov2026

**Cox models, and the probability of the event by a chosen time: `time(#)`.** A Cox model
(`stcox`) can now join a suest2 system when `time(#)` gives the time t. Its block holds the
coefficients and, as `_cons`, the log of the Breslow baseline cumulative hazard at t, so
`predict(pr)` is the probability that the event has happened by t,
1 - exp(-exp(xb + ln H0(t))), and `margins` gives effects on that probability with standard
errors that include the uncertainty in the baseline. Cox models stack with each other and with
the ordinary single-level models (`logit`, `streg`, ...). With `time()`, `predict(pr)` after
`streg` is the same probability for every distribution (exponential, Weibull, Gompertz,
lognormal, loglogistic, generalized gamma; PH and AFT).

- suest2.ado: each Cox model's block is built from each observation's influence on the
  coefficients and on ln H0(t) (score residuals times the inverse information, Breslow ties)
  and enters official `suest` as a working estimate stored as `<name>__t`, dropped afterwards;
  the stored model is not changed. The coefficients' covariance in the system equals
  `stcox, vce(robust)`, and a fit without `vce(robust)` gives the same system. Supported:
  Breslow ties, one record per subject, and no delayed entry, `strata()`, `tvc()`, `shared()`,
  `offset()` or clustering (`vce(robust)` after `stset, id()` is accepted: with one record per
  subject it is the same covariance); other Cox models are refused with r(459). `time()` is
  required with a Cox model, must be positive, and may be neither later than the last analysis
  time nor earlier than the first event (r(198)). Cox models are refused with `mi estimate`,
  panel and multilevel models, and survey or weighted models (r(322)), and with suest2's
  `cluster()` (r(198)); an existing estimate named `<name>__t` that is not a working estimate
  is refused with r(110). New stored results: `e(suest2_time)`, and `e(suest2_anc#)`, a `streg`
  model's ancillary parameters.
- suest2_p.ado: `pr` after a Cox model (its default prediction) and after `streg`; `xb` after a
  Cox model includes ln H0(t). `pr` after `streg` without `time()` is refused with r(198).

Gate 86 (`test_suest2_survprob_gate86`), on the cancer data against R (survival, flexsurv) and
Stata's own results: one Cox model at t = 10 and 20 -- coefficients equal `stcox`, their
covariance `stcox, vce(robust)` (2e-13), ln H0(t) equals R's (1e-13), and the average
probability and the effects of drug and age equal R's (estimates within 3e-13, standard errors
within 1e-9 relative, with official suest's n/(n-1)); two Cox models, Cox with `logit`, and Cox
with Weibull -- each block equals its own robust covariance, and the effects in each model and
their cross-model differences equal R's (estimates within 4e-11, standard errors within 1.2e-6
relative); `predict(pr)` after `streg`, eight specifications at two times, equals 1 minus
`predict, surv` at that time (4e-16), and `margins` equals Stata's own `margins` of the formula;
the refusals; the help example. Rounds: 102 / 23 (v1.0: no Cox model reached official `suest`,
whose `predict` cannot call a program inside suest2.ado, and the stored model was left
replaced), 29 / 7 (v1.1: systems of two or more models), 36 / 0 (v1.2).

Help: a "Cox models" paragraph under the supported estimators, the `time(#)` option,
`e(suest2_time)`, and a "Cox models" example.

The 36-suite regression passed 36 / 36 on Stata SE 19.5 (runner v2.9), and so did every gate
of the rev83 battery (v2.29, 83 gates; gate 86 as v1_4, 172 / 0). Distribution-Date 20261114.

## suest2.ado 1.2.1, _mec_canonical.ado 1.8.0 -- 14nov2026

**`time()` with `mi estimate` results.** suest2 refits each model within every imputation and
combines the imputations by Rubin's rules; the time given in `time(#)` did not reach those
refits, so `predict(pr)` after `streg` had no time, and Cox models were refused with `mi
estimate` (r(322)). The time now reaches every imputation's suest2 call and is posted as
`e(suest2_time)` on the pooled result, and Cox models can be combined with `mi estimate`
results.

_mec_canonical.ado: `stcox` is a supported model when the caller passes the new option `cox`,
as mecompare 1.12.0 does (it then requires `time()`); meinequality and totalme do not pass it and
still refuse `stcox`. Ordinary stripe, so r(spec) is 0.

Gate 91 (`test_mecompare_time_gate91`, with mecompare 1.12.0): with `mi estimate` results, the
rows for `streg`, Cox and logit models, and for `svy` models within `mi`, equal Rubin's rules
over each imputation's own suest2 and margins (within 2.1e-13 relative).

Help: the Cox models paragraph adds "including mi estimate results".

The 36-suite regression passed 36 / 36 on Stata 19.5 (runner v2.9), and so did every gate of the
rev84 battery (v2.30, 84 gates; gate 68 as v1_5, 506 / 0). Distribution-Date 20261115.

## suest2.ado 1.2.2 -- 15nov2026

**Probability-weighted `streg`.** The pweight route refused `streg`, r(321): it refits each model
with iweights by rewriting the weight in the model's command, and a `streg` model takes its weight
from `stset`. Each `streg` model is now refit with `streset [iweight=]` on its own sample, `stset`
is put back with `streset [pweight=]`, and the refits are combined by official `suest`, as for the
other families. A pweighted `streg` after `stset, id()` clusters on the id variable by itself; that
clustering is accepted, and with several records per subject the system is clustered on the id
variable, so each `streg` model keeps its own standard errors. Clustering on another variable is
still refused, as is a Cox model with weights.

Gate 92 (`test_suest2_pwstreg_gate92`): for exponential and Weibull models (both metrics) and
Gompertz, lognormal, loglogistic and generalized gamma models, each with a pweighted logit,
suest2's coefficients equal each model's own, the `streg` standard errors its own pweighted ones
(within 4e-15 relative), and the whole covariance official `suest` of the same models fit with
`svy:` and `svyset _n [pw=w]` (exactly); `stset` is unchanged afterwards. With `time(5)`, the
effects of a Weibull, a lognormal and a logit model and their standard errors equal each model
alone (within 1e-16, and 3e-11 relative). A model fit on a subsample keeps its own standard errors
times the small-sample factor of the combined sample, sqrt((N/(N-1))/(n/(n-1))), as official
`suest` gives for every family. With `stset, id()` and several records per subject, the system is
clustered on the id variable and each model keeps its own standard errors. Rounds: 89 / 4 (v1.0;
the four failures were the gate's own), 28 / 0 (v1.1). Probe: `probe_pwstreg_v1_0`, 120 / 0.

Help: `streg` among the pweight families; the "Companion Commands" heading. The banner and
`e(suest2_version)` move to 1.2.2.

The 36-suite regression passed 36 / 36 on Stata 19.5 (runner v2.9), and so did every gate of the
rev85 battery (v2.32, 86 gates; gate 68 as v1_5, 506 / 0). Distribution-Date 20261116.

## suest2.ado 1.3.0, suest2_margins.ado 0.1.80, suest2_p.ado 0.1.97, suest2_marg_check.ado 0.1.60 -- 16nov2026

**`streg` and Cox models beside multilevel, `xtreg, re` and `ivregress` models.** With `time()`,
`streg` and `stcox` models now combine with the multilevel and panel models of the heterogeneous
route (melogit, meprobit, mecloglog, mepoisson, menbreg, meologit, meoprobit, meglm, mixed, and
the Gaussian random-effects xtlogit, xtprobit, xtpoisson, xtcloglog, xtologit and xtoprobit), with
`xtreg, re`, and with `ivregress 2sls`. `xtreg, re` and `ivregress` also take the ordinary models
the heterogeneous route takes (regress, logit, probit, cloglog, poisson, nbreg, ologit, oprobit).
Each model keeps its own command's standard errors: beside a multilevel or panel model they are
clustered on its highest-level group, G/(G-1); beside `ivregress` they are robust, n/(n-1), or
clustered with `cluster()`; `regress` and `xtreg, re` also carry (N-1)/(N-K), and `ivregress` no
factor; cross-model covariances carry the square root of the two models' factors. On these routes
`streg` and Cox models must be stored with conventional standard errors (a stored vce(robust) is
refused, r(322)); a Cox model beside any other panel model or `svy: ivregress` is refused, r(322).
`mestreg` with `time()` stays refused. On these systems `margins` takes each model's own margins
(an `ivregress` system with ordinary models too): for `streg` the probability of the event by
`time()`, for a Cox model the same probability from its coefficients and the log of its baseline
cumulative hazard at that time.

**`xtlogit, fe` beside other models.** `margins` gave 0 with standard error 0 for an `xtlogit, fe`
model beside any other model. suest2_marg_check judged its predictions with the whole system's
estimability matrix, which treats every equation as having a constant, and conditional logit has
none. Its own matrix fails too when a covariate is omitted for having no within-group variation (only
predictions with the other covariates at 0 passed), so an `xtlogit, fe` prediction is now taken as
estimable, as on the `xtreg, fe` route (suest2_marg_check 0.1.60).
suest2_p 0.1.97 computes the `xtlogit, fe` pu0 and xb from the system's own equation, as for logit.

**`margins` no longer prints the at() filter's working lines.** When `margins` ran on a system whose
models take their own margins, suest2_margins printed four lines per model (`at()-filter, model ...`,
the model's covariates, each at() and its class, a summary). They were diagnostics; the filter is
unchanged. When a fixed-effects model that dropped a covariate for having no within-group variance
takes its own margins, they run with `noestimcheck`, since Stata's check otherwise calls every
counterfactual prediction not estimable, unless a cell of an interaction is empty (suest2_margins 0.1.80).
Gate 96 (`test_mecompare_noest_gate96`), parts J and L.

Gate 95 (`test_time_companions_gate95`), against stacks rebuilt in the gate from each model's
scores and against Stata's own fits and margins: the whole covariance on each of the three routes
(within 3e-13; `xtreg, re` within 3e-8 once its (N-1)/(N-K) is taken out), each block equal to the
model's own clustered or robust fit, mecompare's rows and differences equal to each model's own
margins, and `xtlogit, fe` beside `streg`, `logit` and `tobit` equal to `clogit, vce(cluster)`
margins. Rounds: v1_0 142 / 0 (its `xtlogit, fe` reference took the same path; the zero was found
in the output), v1_2 154 / 5 (those five), v1_3 161 / 0. Gate 86 v1_6 172 / 0, gate 91 v1_7
170 / 0, gate 67 v1_2 139 / 0. Probe: `probe_time_companions` round 2 (Stata 84 / 3, the three
explained; R 34 / 0).

Help: `ivregress 2sls`, `streg` and `stcox` join the models that combine with multilevel and panel
models, with robust standard errors beside `ivregress 2sls`; a Cox model also beside a multilevel,
panel or `ivregress 2sls` model. The banner and `e(suest2_version)` move to 1.3.0.

## suest2_p.ado 0.1.98 -- 19nov2026

**More first and second parts for `predict(twopart())`.** The first part of a two-part prediction may
now be any model of whether the outcome is positive whose default prediction is its probability:
`logit`, `probit`, `cloglog`, `hetprobit`, or `glm` with a binomial family (before: `logit` or
`probit`). The second part may also be a `poisson` or `nbreg` model (before: `glm` or `regress`),
whose mean is its default prediction. The two-part prediction is the first part's probability times
the second part's mean, as before. Gate 99 (`test_mecompare_twopart_first_gate99`).

**`outcome(#k)` after `ologit`, `oprobit` and `mlogit`.** `predict(model(name) outcome(#2))` now means
the model's second outcome, as in official `predict`. Before, only the outcome's value, such as
`outcome(2)`, was accepted on the route `margins` takes with `at()`, so `outcome(#2)` stopped r(198)
("outcome #2 was not found"), while `margins, dydx()` accepted both. Found by gate 98 (G.9.3);
recheck `test_mecompare_svyrep_gate98_recheck`.

Help: the two-part paragraph reads "a model of whether the outcome is positive, such as logit or probit,
and a glm, regress, poisson, or nbreg model of the outcome where it is positive".

## suest2.ado 1.4.0, suest2_svyrep.ado 1.0.0 (new), suest2_margins.ado 0.1.81 -- 19nov2026

**Replicate-weight survey models.** suest2 now combines models fit with `svy brr`, `svy jackknife`,
`svy bootstrap` or `svy sdr`: replicate weights set with `svyset`, a jackknife built from the PSUs, or
BRR from a Hadamard matrix, with their mse, Fay, bsn, fpc and dof settings. It refused them, r(322),
because official `suest` takes only linearized survey results. Found with a student's example: three
nested logits on ACS data with successive-difference weights (`svyset [pw=perwt], vce(sdr)
sdrweight(repwtp1-repwtp80) dof(79) mse`) fit with `svy, subpop()`.

suest2 refits each model as a linearized stand-in under the survey weight alone (the same command,
sample and subpopulation) to build the system, then puts the stored models and `svyset` back. It then
runs the first model's own `svy` prefix on `suest2_svyrep`, which refits every model with the weight
`svy` gives for each replicate, so `svy` computes the covariance of all the models' coefficients with
its own formulas. That covariance replaces the stand-ins', with `svy`'s degrees of freedom (none, so
the normal distribution, for bootstrap and successive-difference replication without dof()),
e(vce), e(vcetype), e(mse), e(N_reps), e(N_misreps), e(N_psu) and e(N_strata); e(suest2_svyrep) is
1. Each model's block equals its own `svy` e(V), so `margins` for one model gives that model's own
effects and standard errors (the delta method, as `margins` after each `svy` model), and the blocks
between models come from the same replicates. When some replications fail, a note says how many
were left out. The refits take about as long as the models' own replicate fits.

Every model must be fit with `svy` and the same replication method, replicate weights, options and
subpopulation; otherwise refused, r(322), as are linearized and replicate-weight models together.
`cluster()`, `vce()` and `robust` are refused, r(198); data changed since the fits, r(498).

**Survey `ivregress 2sls`.** suest2 refused survey `ivregress` systems on real survey data such as
nhanes2, r(459) ("the stacked survey-IV covariance does not reproduce the native block"). Its check of
each model's covariance against the model's own e(V) demanded agreement to 1e-9, where `svy`'s own
arithmetic agrees to about 1e-7; the check is now on the correlation scale, at 1e-6. With `subpop()`,
the covariance it built was also wrong, 11% to 33% too large on nhanes2: after `svy, subpop()` the
estimation sample holds every observation, and `predict, scores` computed the scores over all of them.
They are now computed with the estimation sample restricted to the subpopulation, as `svy` computes
them. The check refused these systems, so no wrong results were posted. This also lets
replicate-weight `ivregress` models run. Found by gate 98 PART I and probe_svyiv_v1_0.

**`margins, dydx()` with `expression()` naming two models.** On a system of `logit`, `logistic`,
`ologit`, `oprobit` or `mlogit` models, `margins, dydx(x) expression(predict(model(A) pr) -
predict(model(B) pr))` stopped r(198): `dydx()` with `model()` sent the call to the route that takes
each model's own margins, where an `expression()` naming another model fails. `dydx()` with
`expression()` now goes to official `margins` (suest2_margins 0.1.81). Found in probe_svyrep_v1_1;
it did not depend on survey data.

Gate 98 (`test_mecompare_svyrep_gate98`): 169 / 2, both explained (U.9.1 the gate's own reference;
G.9.3 the suest2_p `outcome(#k)` fix); v1_1 171 / 0 in the battery. Gate 100 (`test_suest2_svyiv_gate100`):
PASSED 52 / 0. Probe: probe_svyrep v1_1 160 / 4 (the four were probe tolerances), v1_3 31 / 0.

Help: the survey section says linearized and replicate-weight results are supported, and lists
e(suest2_svyrep). The banner and e(suest2_version) move to 1.4.0; suest2.pkg lists suest2_svyrep.ado.

The 36-suite regression passed 36 / 36 on Stata 19.5 (runner v2.11), and so did every gate of the
rev88 battery, which covers rev87 too (v2.36, 93 gates; gates 95 and 96 as v1_4, 161 / 0 and 85 / 0,
after v1_3 failed only its exact version pins); the help examples passed 232 / 0. Distribution-Date
20261120.

## suest2.ado 1.4.1 -- 20nov2026

**`glm` fit with `scale()`.** A binomial, Poisson or negative binomial `glm` fit with `scale(x2)` or
`scale(#)` (without `vce(robust)`) got standard errors in the combined system multiplied by the scale:
21.85 times too large for a quasi-Poisson model of MEPS spending, 4 times with `scale(4)`, and 0.215
times (too small) for a quasi-binomial model of a proportion. For these families `glm` multiplies e(V)
by the scale but leaves its scores unchanged, and official `suest` builds the sandwich from both. The
model's e(V) is now divided by the scale for the combined estimate and put back afterwards, so the
system gives the same results as with `scale(1)` or `vce(robust)`, as it already did for Gaussian,
gamma and inverse Gaussian `glm` models, whose scores carry the scale. Found while checking
quasi-Poisson two-part models (probe_quasi_twopart_v1_2, probe_glmscale_v1_0).

Gate 101 (`test_suest2_glmscale_gate101`): PASSED 42 / 0 (v1_0 35 / 4 on the first build: `sc(x2)` is
accepted by `glm` but is not `scale()`, and two checks wrongly expected the ivregress and pweight routes
to accept a `glm`; they refuse it, as before).

The banner and e(suest2_version) move to 1.4.1.

The 36-suite regression passed 36 / 36 on Stata 19.5 (runner v2.11), and so did every gate of the
rev89 battery (v2.38, 94 gates; gate 101 as v1_1, 42 / 0); the help examples passed 232 / 0.
Distribution-Date 20261121.

## suest2.ado 1.5.0, suest2_p.ado 0.1.99, suest2_margins.ado 0.1.82, _mec_canonical.ado 1.9.0 -- 01dec2026

**Plain `xtgee` models.** suest2 now combines `xtgee` models whose family and link match one of the
population-averaged commands it supports: Gaussian and identity (`xtreg, pa`); binomial with logit,
probit or cloglog (`xtlogit`, `xtprobit`, `xtcloglog`, pa); Poisson and log (`xtpoisson, pa`); and
negative binomial and log (`xtnbreg, pa`). It refused every plain `xtgee`, r(322). A plain `xtgee` fit
posts no e(cmd2), so _mec_canonical now names it after the matching command from e(family) and e(link),
and suest2 treats it as that model: coefficients, covariance, margins and mecompare rows equal those of
the same models fit with the pa commands. Any other family and link is refused, r(322), with
a message that names them. Found in the suest R audit.

**`pr fixedasf` after `ivprobit`; `fixedasf` after `ivtobit`.** `margins, predict(model(m) pr fixedasf)`
gives the probability at the structural equation's linear prediction, as `predict, pr fixedasf` does
after `ivprobit` itself; after `ivtobit`, `ystar()`, `e()` and `pr()` with `fixedasf` work the same way.
Both equal `margins` after the model alone with `vce(robust)` (estimates to 1e-8), and the `ivprobit`
results equal R's. Found in the suest R audit.

**The average structural function after `ivprobit` and `ivtobit`.** `pr` after `ivprobit`, and `pr()`,
`e()` and `ystar()` without `fixedasf` after `ivtobit`, were refused. `margins` now takes them from each
model's own `margins`, which holds the first-stage residuals at their observed values when it changes a
covariate, with the system's covariance; `predict` gives them from the model's own `predict`. Evaluated
on the system, `margins` would let the residuals move with the covariate; `dydx()` measured 30 to 40
percent too small that way. Each equals `margins` after the model alone with `vce(robust)`: the margins,
`dydx()`, `at()`, their standard errors, and mecompare's rows. Found while checking the table of
statistics against Stata (probe_gaps_v1_0, v1_1).

**More prediction statistics.** suest2 refused statistics that `margins` accepts after the model alone.
It now gives them: `ir`, `pr(#)` and `pr(#,#)` after `poisson`, `nbreg`, `zip` and `zinb`, and `pr`
(the probability of a zero from the inflation part) after `zip` and `zinb`; `sigma` after `hetprobit`;
`cvariance` and `xbscale` after `betareg`; `pr()`, `e()` and `ystar()` after `truncreg` and `heckman`;
`p10`, `p01`, `p00`, `pmarg1`, `pmarg2`, `pcond1`, `pcond2`, `xb1` and `xb2` after `biprobit` (before,
only the joint probability); `mean` and `median` with `time` or `lntime`, and `hr`, after `streg`; `hr`
after `stcox`; and `xb` after `melogit`, `meprobit`, `mecloglog`, `mepoisson`, `menbreg`, `meologit`,
`meoprobit` and `meglm`. Stata's own names now work where suest2 had its own: `pr(a,b)` and `e(a,b)`
after `tobit`, `intreg` and `ivtobit` (beside `prrange()` and `expected()`), `cm` after `fracreg`,
`cmean` after `betareg`, `p11` after `biprobit`, and `eta` after `glm`. Each equals `margins` after the
model alone with `vce(robust)` (beside a multilevel model, with `vce(cluster)` on its groups, as the
system clusters): the margins, `dydx()`, their standard errors, a factor `at()`, and mecompare's rows.
For `hr`, `margins` differentiates directly, as it does after `streg` alone: its usual shortcut moves
each equation through its constant, which the hazard ratio leaves out, and gave standard errors of zero.
Found while writing a table of each model's default prediction and checking it against Stata
(probe_predstats_v1_0, probe_gaps_v1_0, v1_1).

**`surv` and `hazard` after `streg`.** `margins` refuses them after `streg` alone, r(498): they depend on
the observed survival time, the outcome (`hazard` does not after the exponential, and `margins` gives
it). After suest2 they ran; `margins` now refuses them as after `streg` alone, r(322), and gives
`hazard` after the exponential. `predict` still gives them. `density` after `streg`, which suest2's
message offered but `streg` does not have, is refused with the message.

**The message about models without a model-based covariance.** It named only the last such model and
called it the first; it now names every one ("affected models: G1 G2"). Found in the suest R audit.

**`pr(#)` and `pr(a,b)` with `legacy`.** `predict(model(m) pr(0,.) legacy)` passed `pr0()` to the
model's own `predict`, which has no such option; it now passes `pr()`.

Gate 102 (`test_audit_fixes_gate102_v1_8`): PASSED 164 / 0. Gate 103 (`test_predstats_gate103_v1_5`): PASSED
310 / 0. Gate 32 (`test_suest2_ivpair_gate32_v1_2`): PASSED 28 / 0.

The 36-suite regression passed 36 / 36 on Stata 19.5 (runner v2.12), and so did every gate of the rev90
battery (v2.41, 96 gates); the help examples passed 232 / 0. Distribution-Date 20261202.

Help: plain `xtgee` in the list of panel models; the first sentence on `margins` says that a bare
`margins` gives each model's default prediction, the one `margins` gives after that model alone, except
after `stcox`; a paragraph and example for `fixedasf` after `ivprobit` and `ivtobit`. The banner and
e(suest2_version) move to 1.5.0.

## suest2_p.ado 0.2.0, suest2.sthlp -- 14dec2026

**`expression()`.** A formula of one model's predictions, written as in `margins, expression()`: each
`predict()` inside it is that model's prediction on the system coefficients, as `twopart()` computes its two
parts, e.g. `predict(model(ZINB) expression(50*(predict(n) - 1 + predict(pr(0)))))`. `model()` inside the
formula is refused. One `margins` call can hold several such `predict()` columns, and the difference of two
columns equals one `margins, expression()` on the system. mecompare 1.17.0's `expression()` uses it.

**`duan` and `normal` on their own.** After `regress` of the log of an outcome, `predict(model(LnY) duan)` is
exp(xb) times the smearing factor `e(suest2_duan#)`, and `normal` is exp(xb + s2/2); before, both went only
with `twopart()`. They can be used inside a formula, as in `expression(predict(duan) - 1)`.

Each equals `margins, expression()` on the system written with `model()` (the margins and their
covariance), and the estimates equal the model alone (probe_expression_v1_2: PASSED 36 / 0). Gate 106
(`test_expression_gate106_v1_2`): PASSED 121 / 0. The 36-suite regression: 36 / 36; battery rev91 (99
gates): all PASSED.

Help: a paragraph and two `margins` lines after the two-part paragraph. Distribution-Date 20261214.

## suest2.sthlp -- 15dec2026, help only

A typo in the last line of the help: "uestions can be sent" now reads "Questions can be sent". Help text
only; no tests rerun. Distribution-Date 20261215.
