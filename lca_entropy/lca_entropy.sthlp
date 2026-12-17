{smcl}
{* 2026-12-17 Trenton D Mize -- matches lca_entropy v2.0.0}{...}
{title:Title}

{p2colset 5 20 20 1}{...}
{p2col:{cmd:lca_entropy} {hline 2}}Entropy statistic for latent class analysis (LCA)
models{p_end}
{p2colreset}{...}

{marker syntax}{...}
{title:Syntax}

{p 8 20 2}
{cmd:lca_entropy} [{cmd:,} {it:options}]
{p_end}

{synoptset 22 tabbed}{...}
{synopthdr}
{synoptline}
{synopt:{opt mod:els(names)}}names of the stored model(s) to use; default is the active
model{p_end}
{synopt:{opt class:es}}add the size and average probability of each class{p_end}
{synopt:{opt noweight:s}}ignore sampling weights{p_end}
{synopt:{opt dec:imals(#)}}decimal places; default is 3{p_end}
{synoptline}
{p2colreset}{...}

{marker overview}{...}
{title:Overview}

{pstd}
{cmd:lca_entropy} calculates an entropy statistic for latent class analysis (LCA) models.
Entropy summarizes how cleanly the model separates the observations into classes. It runs
from 0 to 1; values close to 1 mean that most observations have a high probability of being
in one class and low probabilities of being in the others.

{pstd}
The model must be fit with {helpb gsem} and the {opt lclass( )} option, or with
{helpb fmm}. The items can be any type that {cmd:gsem} allows (e.g., binary, ordinal, nominal,
count, or continuous). Models with predictors of class membership, groups, missing data on the
items, weights, and the {helpb svy} prefix are supported.

{pstd}
The data used to fit the model must be in memory.

{marker options}{...}
{title:Options}

{phang}
{opt mod:els(names)} specifies the stored model or models to use. See
{helpb estimates store} for storing a model. With more than one name, the number of classes, N,
AIC, BIC, and entropy of each model are shown in one table. Wildcards are allowed, e.g.
{cmd:models(lca*)}, and {bf:.} refers to the active model. The active model is not changed.

{phang}
{opt class:es} adds a table with a row for each class:

{p2colset 10 28 28 12}{...}
{p2col :Name}Description{p_end}
{p2line}
{p2col :{bf:Size}}Proportion in the class (the average of the probabilities of being in the
class){p_end}
{p2col :{bf:Assigned (n)}}Number of observations for whom the class is their most likely
class{p_end}
{p2col :{bf:Avg. probability}}Average probability of being in the class among the observations
assigned to it{p_end}
{p2line}
{p2colreset}{...}

{pmore}
{opt classes} can only be used with one model.

{phang}
{opt noweight:s} ignores the sampling weights. By default, if the model was fit with weights, the
same weights are used to calculate entropy. {cmd:noweights} matches the entropy reported by
Stata's {cmd:lcstats}, which does not use sampling weights. {opt noweights} is not allowed with
frequency weights.

{phang}
{opt dec:imals(#)} specifies the number of decimal places, from 1 to 8. The default is 3.

{marker examples}{...}
{title:Examples}

{pstd}Entropy for a model with two classes:{p_end}
{phang2}{stata "use http://www.stata-press.com/data/r15/gsem_lca1, clear":. use http://www.stata-press.com/data/r15/gsem_lca1, clear}{p_end}
{phang2}{stata "gsem (accident play insurance stock <- ), logit lclass(C 2)":. gsem (accident play insurance stock <- ), logit lclass(C 2)}{p_end}
{phang2}{stata "lca_entropy":. lca_entropy}{p_end}

{pstd}Add the size and average probability of each class:{p_end}
{phang2}{stata "lca_entropy, classes":. lca_entropy, classes}{p_end}

{pstd}Compare models with one, two, and three classes:{p_end}
{phang2}{stata "estimates store lca2":. estimates store lca2}{p_end}
{phang2}{stata "quietly gsem (accident play insurance stock <- ), logit lclass(C 1)":. quietly gsem (accident play insurance stock <- ), logit lclass(C 1)}{p_end}
{phang2}{stata "estimates store lca1":. estimates store lca1}{p_end}
{phang2}{stata "quietly gsem (accident play insurance stock <- ), logit lclass(C 3)":. quietly gsem (accident play insurance stock <- ), logit lclass(C 3)}{p_end}
{phang2}{stata "estimates store lca3":. estimates store lca3}{p_end}
{phang2}{stata "lca_entropy, models(lca1 lca2 lca3)":. lca_entropy, models(lca1 lca2 lca3)}{p_end}

{pstd}One stored model, with two decimal places:{p_end}
{phang2}{stata "lca_entropy, model(lca2) decimals(2)":. lca_entropy, model(lca2) decimals(2)}{p_end}

{pstd}Survey data, with and without the sampling weights:{p_end}
{phang2}{stata "webuse nhanes2, clear":. webuse nhanes2, clear}{p_end}
{phang2}{stata "quietly svy: gsem (heartatk diabetes highbp <- ), logit lclass(C 2)":. quietly svy: gsem (heartatk diabetes highbp <- ), logit lclass(C 2)}{p_end}
{phang2}{stata "lca_entropy":. lca_entropy}{p_end}
{phang2}{stata "lca_entropy, noweights":. lca_entropy, noweights}{p_end}

{marker results}{...}
{title:Stored results}

{p2colset 5 24 24 2}{...}
{pstd}Scalars (one model){p_end}
{p2col:{cmd:r(entropy)}}entropy{p_end}
{p2col:{cmd:r(k_classes)}}number of classes{p_end}
{p2col:{cmd:r(N)}}number of observations{p_end}

{pstd}Matrices{p_end}
{p2col:{cmd:r(table)}}classes, N, AIC, BIC, and entropy; one row for each model{p_end}
{p2col:{cmd:r(classes)}}size, number assigned, and average probability of each class (with
{opt classes}){p_end}
{p2colreset}{...}

{marker methods}{...}
{title:Methods and formulas}

{pstd}
With N observations, K classes, and p_ik the posterior probability that observation i is in
class k,

{p 8 8 2}
{cmd:Entropy = 1 - [sum_i sum_k -p_ik*ln(p_ik)] / [N*ln(K)]}

{pstd}
(Ramaswamy et al. 1993; Collins and Lanza 2010:75). With weights, the sum over the observations
is weighted and N is the sum of the weights.

{pstd}
Entropy is not defined for a model with one class. If a model has more than one latent class
variable, the classes are all of the combinations of the latent class variables. With
{cmd:svy, subpop()}, only the subpopulation is used. AIC and BIC are not available for models
fit with {cmd:svy}.

{marker author}{...}
{title:Authorship}

{pstd}
{cmd:lca_entropy} is written by Trenton D Mize (Departments of Sociology & Statistics [by
courtesy] & The Methodology Center at Purdue University). Questions can be sent to
tmize@purdue.edu

{marker citation}{...}
{title:Citation}

{pstd}Please cite use of lca_entropy as:{p_end}

{phang2}
Mize, Trenton D. 2024. "lca_entropy: Stata command for entropy fit statistics for latent
class analysis." {browse "https://www.trentonmize.com/software/lca_entropy"}

{marker references}{...}
{title:References}

{phang}
Collins, Linda M. and Stephanie T. Lanza. 2010.
{it:Latent Class and Latent Transition Analysis}. Wiley.

{phang}
Ramaswamy, Venkatram, Wayne S. DeSarbo, David J. Reibstein, and William T. Robinson. 1993. "An
Empirical Pooling Approach for Estimating Marketing Mix Elasticities with PIMS Data."
{it:Marketing Science} 12(1):103-124.
