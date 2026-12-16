{smcl}
{* 2026-12-15 Trenton D Mize -- matches irt_coef v2.0.0}{...}
{title:Title}

{p2colset 5 17 17 1}{...}
{p2col:{cmd:irt_coef} {hline 2}}y*-standardized coefficients (discrimination
parameters) after item response theory (IRT) models fit with {cmd:irt} or
{cmd:gsem}{p_end}
{p2colreset}{...}

{title:Syntax}

{p 8 20 2}
{cmd:irt_coef} [{varlist}] [{cmd:,} {it:options}]
{p_end}

{synoptset 24 tabbed}{...}
{synopthdr}
{synoptline}
{synopt:{opt mod:el(name)}}stored model to use; default is the model in memory{p_end}
{synopt:{opt lat:ent(name)}}the latent variable; needed only when the model has more than one{p_end}
{synopt:{opt sort}}order the items from the lowest to the highest standardized coefficient{p_end}
{synopt:{opt stat:istics(list)}}statistics to display{p_end}
{synopt:{opt l:evel(#)}}confidence level{p_end}
{synopt:{opt dec:imals(#)}}decimal places; default is 3{p_end}
{synopt:{opt labw:idth(#)}}width of the label column{p_end}
{synopt:{opt statw:idth(#)}}width of the statistics columns; default is 9{p_end}
{synopt:{opt norow:num}}remove the # column{p_end}
{synopt:{opt tit:le(string)}}title of the table{p_end}
{synopt:{opt help}}explain the columns beneath the table{p_end}
{synopt:{opt store(name)}}save the estimates for {cmd:coefplot} and {cmd:esttab}{p_end}
{synoptline}
{p2colreset}{...}

{title:Overview}

{pstd}
{cmd:irt_coef} calculates y*-standardized coefficients for the items of an IRT
model: the change in y*, the continuous variable underlying the item, in standard
deviations, for a one standard deviation increase in the latent variable. The
coefficient as estimated is also reported. If no {it:varlist} is given,
coefficients are calculated for every item.

{pstd}
Binary and ordinal items with a logit, probit, or complementary log-log link are
supported, as are continuous items, for which the result is a standardized
loading.

{marker options}{...}
{title:Options}

{p2colset 5 22 22 0}{...}
{p2col:{opt mod:el(name)}}uses a model saved with {help estimates store}.{p_end}

{p2col:{opt lat:ent(name)}}names the latent variable whose coefficients are
standardized. After {cmd:irt} it is always {it:Theta}.{p_end}

{p2col:{opt stat:istics(list)}}selects from {bf:coef}, {bf:coefse} (the standard
error of the coefficient as estimated), {bf:stdcoef}, {bf:se}, {bf:z},
{bf:pvalue}, {bf:ll}, and {bf:ul}, or {bf:all}. {bf:se}, {bf:z}, {bf:pvalue},
{bf:ll}, and {bf:ul} are for the standardized coefficient.{p_end}

{title:Saved results}

{pstd}
The standardized coefficients are saved in {cmd:e(b)} and {cmd:e(V)}, and the full
table in {cmd:e(table)}. {cmd:irt_coef} and {help irt_me} can be run again without
refitting the model. To use other commands after the model, first type
{cmd:estimates restore _irt_src}.

{marker examples}{...}
{title:Examples}

{phang2}{stata webuse charity, clear}{p_end}
{phang2}{stata irt grm ta1 ta2 ta3 ta4 ta5}{p_end}
{phang2}{stata irt_coef, help}{p_end}
{phang2}{stata irt_coef, sort}{p_end}

{phang2}{stata "gsem (Theta -> ta1 ta2 ta3 ta4 ta5, ologit), var(Theta@1)"}{p_end}
{phang2}{stata irt_coef}{p_end}

{title:Comments}

{pstd}
For details on y*-standardized coefficients see Long 1997 (pages 69-71; 128-130).
In the context of IRT models, see Bartholomew et al. 2008 (pages 224-225;
259-260).

{title:Authorship}

{pstd}
{cmd:irt_coef} is written by Trenton D Mize (Departments of Sociology & Statistics
[by courtesy] & The Methodology Center at Purdue University). Questions can be
sent to tmize@purdue.edu
{p_end}

{title:Citation}

{pstd}Please cite the use of irt_coef as:{p_end}

{phang2}
Mize, Trenton D. 2024. "irt_coef: Stata command for y*-standardized coefficients
in item response theory models."
{browse "https://www.trentonmize.com/software/irt_coef"}
{p_end}

{title:References}

{pstd}
Bartholomew, David J., Fiona Steele, Irini Moustaki, and Jane I. Galbraith. 2008.
{it:Analysis of Multivariate Social Science Data}. Second Edition. CRC Press.
{p_end}

{pstd}
Long, J. Scott. 1997.
{it:Regression Models for Categorical and Limited Dependent Variables}. Sage.
{p_end}
