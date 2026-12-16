{smcl}
{* 2026-12-16 Trenton D Mize -- matches irt_me v2.0.0}{...}
{title:Title}

{p2colset 5 15 15 1}{...}
{p2col:{cmd:irt_me} {hline 2}}Marginal effects of the latent variable after
item response theory (IRT) models fit with {cmd:irt} or {cmd:gsem}{p_end}
{p2colreset}{...}

{marker syntax}{...}
{title:Syntax}

{p 8 18 2}
{cmd:irt_me} [{varlist}] [{cmd:,} {it:options}]
{p_end}

{synoptset 24 tabbed}{...}
{synopthdr}
{synoptline}
{syntab:Model}
{synopt:{opt mod:el(name)}}stored model to use; default is the model in memory{p_end}
{synopt:{opt lat:ent(name)}}the latent variable; needed only when the model has more than one{p_end}

{syntab:Amount of change}
{synopt:{opt amo:unt(list)}}change in the latent variable; default is {bf:sd}{p_end}
{synopt:{opt center:ed}}centered change; the default{p_end}
{synopt:{opt uncent:ered}}change from the value up by the amount{p_end}
{synopt:{opt start(numlist)}}starting values of the latent variable{p_end}
{synopt:{opt end(numlist)}}ending values of the latent variable{p_end}
{synopt:{opt range}}change from the 1st to the 99th percentile{p_end}
{synopt:{opt atm:eans}}effects at the mean of the latent variable{p_end}

{syntab:Summaries}
{synopt:{opt total:me}}Total ME for each ordinal and nominal item{p_end}

{syntab:Reporting}
{synopt:{opt sort}}order the items from the lowest to the highest effect{p_end}
{synopt:{opt stat:istics(list)}}statistics to display{p_end}
{synopt:{opt l:evel(#)}}confidence level{p_end}
{synopt:{opt dec:imals(#)}}decimal places; default is 3{p_end}
{synopt:{opt labw:idth(#)}}width of the label column{p_end}
{synopt:{opt statw:idth(#)}}width of the statistics columns; default is 9{p_end}
{synopt:{opt norow:num}}remove the ME # column{p_end}
{synopt:{opt tit:le(string)}}title of the table{p_end}
{synopt:{opt help}}explain the columns beneath the table{p_end}
{synopt:{opt store(name)}}save the estimates for {cmd:coefplot} and {cmd:esttab}{p_end}
{synoptline}
{p2colreset}{...}

{marker overview}{...}
{title:Overview}

{pstd}
{cmd:irt_me} calculates marginal effects after item response theory (IRT) models
fit with {cmd:irt} or {cmd:gsem}. In an IRT model the latent variable is the
independent variable and the observed items are the dependent variables. In IRT, a
marginal effect quantifies the relationship between the latent variable and an
item in terms of the predictions -- e.g., the change in the probability of
reporting a symptom as (latent) depression increases. This is an alternative to
interpreting only the discrimination parameters, which are in the metric of
log-odds, and the difficulty parameters, which are on the scale of the latent
variable. If no {it:varlist} is given, effects are calculated for every item.

{pstd}
By default, {cmd:irt_me} reports the effect of a one standard deviation increase
in the latent variable. The increase is centered by default: from half a standard
deviation below to half a standard deviation above each value of the latent
variable. The marginal effect is averaged over the assumed normal distribution of
the latent variable. Note that the averaging is over this assumed
distribution, not over the observations in the sample. {cmd:irt_me} can also
calculate effects at the mean ({opt atmeans}), at specific values of interest
({opt start()} and {opt end()}), and/or across the range of the latent variable
({opt range}). For ordinal and nominal items, a Total ME ({opt totalme})
summarizes the overall effect.

{marker models}{...}
{title:Supported models}

{p 8 12 2}
{cmd:irt_me} is compatible with all of the {cmd:irt} models: {cmd:1pl},
{cmd:2pl}, {cmd:3pl}, {cmd:grm}, {cmd:nrm}, {cmd:pcm}, {cmd:gpcm}, {cmd:rsm}, and
{cmd:hybrid}, including with {cmd:svy}.

{p 8 12 2}
After {cmd:gsem}, it can be used with items that are binary ({cmd:logit}, {cmd:probit},
{cmd:cloglog}), ordinal ({cmd:ologit}, {cmd:oprobit}, {cmd:ocloglog}), nominal
({cmd:mlogit}), counts ({cmd:poisson}, {cmd:nbreg}, binomial), or continuous
({cmd:regress}, {cmd:gamma}, beta, lognormal). Items of different types can be
in one model.

{p 8 12 2}
After {cmd:gsem}, it can also be used with models with several latent variables,
covariates, latent variables predicted by other variables, and higher-level latent variables.
Covariates are held at their observed values, and the other latent variables are
averaged over.

{marker options}{...}
{title:Options}

{dlgtab:Model}

{p2colset 5 22 22 0}{...}
{p2col:{opt mod:el(name)}}uses a model saved with {help estimates store}.{p_end}

{p2col:{opt lat:ent(name)}}names the latent variable whose effects are
calculated. After {cmd:irt} it is always {it:Theta}.{p_end}

{dlgtab:Amount of change}

{p2col:{opt amo:unt(list)}}sets the size of the change in the latent variable.
Several amounts can be listed, e.g. {cmd:amount(one sd)}.{p_end}

{p2colset 10 23 23 12}{...}
{p2col :Name}Description{p_end}
{p2line}
{p2col :{bf:sd}}A standard deviation change; the default{p_end}
{p2col :{bf:one}}A one unit change{p_end}
{p2col :{bf:#}}A change of {it:#}{p_end}
{p2col :{bf:twosd}}A two standard deviation change; {bf:2sd} is a synonym{p_end}
{p2col :{bf:trimrange}}A change from the 5th to the 95th percentile of the
predicted latent variable{p_end}
{p2col :{bf:p#-p#}}A change from one percentile to another, e.g. {bf:p10-p90}{p_end}
{p2col :{bf:range}}A change from the minimum to the maximum{p_end}
{p2col :{bf:rate}}An instantaneous rate of change; {bf:slope} and {bf:dydx} are
synonyms{p_end}
{p2line}

{p2colset 5 22 22 0}{...}
{p2col:{opt center:ed}}centers the change: from half the amount below to half the
amount above each value of the latent variable. The default.{p_end}

{p2col:{opt uncent:ered}}increases the latent variable by the amount.{p_end}

{p2col:{opt start(numlist)}}calculates the effect at each value of the latent
variable listed, e.g. {cmd:start(-1 0 1)}. After {cmd:irt}, the latent variable is
assumed standard normal, so the values are in standard deviation units.{p_end}

{p2col:{opt end(numlist)}}sets where the change ends, e.g. {cmd:start(2) end(3)} for the change from 2 to 3.{p_end}

{p2col:{opt range}}calculates the change from the 1st to the 99th percentile of
the predicted latent variable.{p_end}

{p2col:{opt atm:eans}}calculates the effects at the mean of the latent variable,
with any covariates at their means, rather than averaging over them.{p_end}

{dlgtab:Summaries}

{p2col:{opt total:me}}adds the Total ME, which summarizes the overall effect on
an ordinal or nominal item in one number: the sum of the absolute effects across
its categories, divided by two (see Mize and Han 2025).{p_end}

{dlgtab:Reporting}

{p2col:{opt sort}}orders the items from the lowest to the highest effect, or Total
ME.{p_end}

{p2col:{opt stat:istics(list)}}selects from {bf:start}, {bf:end},
{bf:est}imate, {bf:se}, {bf:z}, {bf:p}value, {bf:ll}, and {bf:ul}, or
{bf:all}. {bf:start} and {bf:end} are the predictions at the start and the end
of the change.{p_end}

{marker posttest}{...}
{title:Testing, plotting, and returning to the model}

{pstd}
Any marginal effect calculated by {cmd:irt_me} can be tested using {help metest}
(installed with {cmd:mecompare}), by referring to the numbers in the {it:ME #}
column, e.g. {cmd:metest 1 - 2}.

{pstd}
The marginal effects are saved in {cmd:e(b)} and {cmd:e(V)}, so {help lincom} can
also test them, and {cmd:coefplot} and {cmd:esttab} can display them. The full
table is in {cmd:e(table)}.

{pstd}
{cmd:irt_me} can be run again without refitting the model. To use other commands
after the model, such as {help irtgraph icc}, first type
{cmd:estimates restore _irt_src}.

{marker examples}{...}
{title:Examples}

{pstd}Binary items:{p_end}
{phang2}{stata webuse masc1, clear}{p_end}
{phang2}{stata irt 2pl q1 q2 q3 q4 q5}{p_end}
{phang2}{stata irt_me, help}{p_end}
{phang2}{stata irt_me, atmeans}{p_end}
{phang2}{stata irt_me, range}{p_end}
{phang2}{stata irt_me q1 q2, start(-1 0 1)}{p_end}
{phang2}{stata metest 1 - 3}{p_end}

{pstd}The same model with gsem:{p_end}
{phang2}{stata "gsem (Theta -> q1 q2 q3 q4 q5, logit), var(Theta@1)"}{p_end}
{phang2}{stata irt_me}{p_end}

{pstd}Ordinal items:{p_end}
{phang2}{stata webuse charity, clear}{p_end}
{phang2}{stata irt grm ta1 ta2 ta3 ta4 ta5}{p_end}
{phang2}{stata irt_me, totalme sort}{p_end}


{title:Authorship}

{pstd}
{cmd:irt_me} is written by Trenton D Mize (Departments of Sociology & Statistics
[by courtesy] & The Methodology Center at Purdue University). Questions can be
sent to tmize@purdue.edu
{p_end}

{title:Citation}

{pstd}Please cite the use of irt_me as:{p_end}

{phang2}
Mize, Trenton D. 2024. "Stata command for marginal effects from item response
theory models." {browse "https://www.trentonmize.com/software/irt_me"}
{p_end}

{title:References}

{pstd}
Mize, Trenton D. 2024. "Using Marginal Effects for Interpretation in Item
Response Theory and for Tests of Differential Item Functioning." Italian Stata
Conference.
{p_end}

{pstd}
Mize, Trenton D. and Bing Han. 2025. "Inequality and Total Effect Summary
Measures for Nominal and Ordinal Variables." {it:Sociological Science}.
{p_end}
