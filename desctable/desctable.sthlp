{smcl}
{* 2026-12-17 Trenton D Mize -- matches desctable v2.0.0}{...}
{title:Title}

{p2colset 5 18 18 1}{...}
{p2col:{cmd:desctable} {hline 2}}Tables of descriptive statistics in Excel, with
unique treatment of continuous, binary, and nominal variables{p_end}
{p2colreset}{...}

{marker syntax}{...}
{title:Syntax}

{p 8 18 2}
{cmdab:desctab:le} {varlist} [{it:if}] [{it:in}]{cmd:,} {opt file:name(string)} [{it:options}]
{p_end}

{synoptset 24 tabbed}{...}
{synopthdr}
{synoptline}
{syntab:Required}
{synopt:{opt file:name(string)}}name of the Excel file{p_end}

{syntab:Statistics}
{synopt:{opt stat:s(list)}}statistics to include; default is {bf:mean sd}{p_end}
{synopt:{opt listwise}}use only observations with no missing data on the variables{p_end}

{syntab:Groups and categories}
{synopt:{opt group(groupvar)}}separate columns for each group{p_end}
{synopt:{opt total}}add columns for all of the groups combined{p_end}
{synopt:{opt bin:aryboth}}show both categories of binary variables{p_end}

{syntab:Numbers and labels}
{synopt:{opt dec:imals(#)}}decimal places; default is 2{p_end}
{synopt:{opt perc:ent}}show proportions as percentages{p_end}
{synopt:{opt comma:s}}use commas in large numbers{p_end}
{synopt:{opt varname:s}}label the rows with variable names{p_end}
{synopt:{opt title(string)}}title of the table{p_end}
{synopt:{opt note:s(string)}}footnotes{p_end}

{syntab:Appearance}
{synopt:{opt font(string)}}font; default is Times New Roman{p_end}
{synopt:{opt fonts:ize(#)}}font size; default is 11{p_end}
{synopt:{opt notesi:ze(#)}}font size of the footnotes; default is 9{p_end}
{synopt:{opt txtindent(#)}}indent of the statistics from the right; default is 1{p_end}
{synopt:{opt sing:leborder}}single lines at the top and bottom of the table{p_end}
{synopt:{opt nobord:er}}no dotted lines between groups{p_end}

{syntab:Excel file}
{synopt:{opt sheet:name(string)}}name of the Excel sheet{p_end}
{synopt:{opt modify}}add the sheet to an existing Excel file{p_end}
{synoptline}
{p2colreset}{...}

{marker overview}{...}
{title:Overview}

{pstd}
{cmd:desctable} produces a descriptive (summary) statistics table. {cmd:desctable}
treats continuous, binary, and nominal variables differently -- providing
statistics and labeled output most appropriate for the measurement level of the
variable.

{pstd}
Factor syntax is required: binary and nominal variables must be entered into the
variable list with the {bf:i.} prefix. Variables without any prefix are assumed to
be continuous.

{pstd}
{cmd:desctable} outputs the descriptive statistics table to Excel; it can easily be
copied to Word without losing the formatting of the table.

{pstd}
{cmd:desctable} labels the rows of the table with the variable labels. Categories
of nominal variables are labeled with their value labels. Thus, the effectiveness of
the default table depends on the effectiveness of the labels in the data (see
{help label} for details on adding variable and value labels to your data).

{pstd}
A binary variable has one row, which reports the category with the higher value;
e.g., the proportion who are 1 for a variable coded 0/1. If the variable is not coded
0/1, the name of the category is added to the label; e.g., Gender (Female). Categories
with no observations are left blank.

{marker options}{...}
{title:Options}

{dlgtab:Required}

{p2colset 5 22 22 0}{...}
{p2col:{opt file:name(string)}}names the Excel file that the table is saved in. An
existing file with the same name is replaced unless {opt modify} is used. The name can
include a folder, e.g. {cmd:filename("Tables/table1")}.{p_end}

{dlgtab:Statistics}

{p2col:{opt stat:s(list)}}specifies which statistics are included in the table. Each
statistic is a separate column, in the order listed. The default is
{cmd:stats(mean sd)}, which reports the mean of continuous variables, the proportion in
each category of binary and nominal variables, and the standard deviation of continuous
variables.{p_end}

{p2colset 10 23 23 12}{...}
{p2col :Name}Description{p_end}
{p2line}
{p2col :{bf:mean}}Mean of continuous variables; proportion for binary and nominal variables{p_end}
{p2col :{bf:sd}}Standard deviation (c){p_end}
{p2col :{bf:freq}}Frequency of each category of binary and nominal variables{p_end}
{p2col :{bf:n}}Number of non-missing observations{p_end}
{p2col :{bf:nmiss}}Number of missing observations{p_end}
{p2col :{bf:variance}}Variance (c){p_end}
{p2col :{bf:median}}Median (c){p_end}
{p2col :{bf:min}}Minimum (c){p_end}
{p2col :{bf:max}}Maximum (c){p_end}
{p2col :{bf:range}}Range [max - min] (c){p_end}
{p2col :{bf:iqr}}Interquartile range [75th percentile - 25th percentile] (c){p_end}
{p2col :{bf:sum}}Sum (c){p_end}
{p2col :{bf:cv}}Coefficient of variation [sd/mean] (c){p_end}
{p2col :{bf:semean}}Standard error of the mean (c){p_end}
{p2col :{bf:skewness}}Skewness (c){p_end}
{p2col :{bf:kurtosis}}Kurtosis (c){p_end}
{p2col :{bf:p#}}Percentile: {bf:p1}, {bf:p5}, {bf:p10}, {bf:p25}, {bf:p50}, {bf:p75}, {bf:p90}, {bf:p95}, or {bf:p99} (c){p_end}
{p2col :{bf:svymean}}Survey weighted mean or proportion{p_end}
{p2col :{bf:svysd}}Survey weighted standard deviation (c){p_end}
{p2col :{bf:svysemean}}Survey weighted standard error of the mean (c){p_end}
{p2col :{bf:mimean}}Multiple imputation mean or proportion{p_end}
{p2col :{bf:misemean}}Multiple imputation standard error of the mean (c){p_end}
{p2col :{bf:misvymean}}Survey weighted multiple imputation mean or proportion{p_end}
{p2col :{bf:misvysemean}}Survey weighted multiple imputation standard error of the mean (c){p_end}
{p2line}

{p 9 9 12}(c) indicates the statistic is only reported for continuous variables.{p_end}

{p 9 9 12}The {bf:svy} statistics require data that are {help svyset}, the {bf:mi}
statistics require data that are {help mi set}, and the {bf:misvy} statistics require
data that are {help mi svyset}. Use {bf:misvy} rather than {bf:svy} with imputed
data.{p_end}

{p2colset 5 22 22 0}{...}
{p2col:{opt listwise}}excludes observations with missing data on any of the variables in
the table from all of the statistics. The default is to use every non-missing
observation for each variable. The {bf:mi} and {bf:misvy} statistics always use the
imputed data and are not affected by {opt listwise}.{p_end}

{dlgtab:Groups and categories}

{p2col:{opt group(groupvar)}}calculates the statistics separately for each group of a
nominal variable. Each group has its own columns, labeled with the group's value label
and number of observations. Observations that are missing on {it:groupvar} are not
included in the table.{p_end}

{p2col:{opt total}}adds columns to the right of the groups with the statistics for all of
the groups combined. Requires {opt group()}.{p_end}

{p2col:{opt bin:aryboth}}shows both categories of binary variables. Binary variables are
then shown like nominal variables, with a row for each category beneath the variable
label.{p_end}

{dlgtab:Numbers and labels}

{p2col:{opt dec:imals(#)}}sets the number of decimal places, from 0 to 5. The default is
2.{p_end}

{p2col:{opt perc:ent}}shows the proportions for binary and nominal variables as
percentages.{p_end}

{p2col:{opt comma:s}}adds commas to numbers of 1,000 or more.{p_end}

{p2col:{opt varname:s}}labels the rows of the table with the variable names rather than
the variable labels.{p_end}

{p2col:{opt title(string)}}changes the title. The default is "Table #: Descriptive
Statistics (N = ##)" where the N is the total number of observations that the statistics
are calculated for.{p_end}

{p2col:{opt note:s(string)}}adds footnotes to the bottom of the table. The notes wrap so
that they do not exceed the width of the table. Long notes can be listed on
several lines of the code, with each line enclosed in quotation marks.{p_end}

{dlgtab:Appearance}

{p2col:{opt font(string)}}changes the font of the table. The default is "Times New
Roman".{p_end}

{p2col:{opt fonts:ize(#)}}changes the font size of the numbers, labels, and title. The
default is 11.{p_end}

{p2col:{opt notesi:ze(#)}}changes the font size of the footnotes. The default is 9.{p_end}

{p2col:{opt txtindent(#)}}changes how far the statistics are indented from the right edge
of the column, from 0 to 15. The default is 1.{p_end}

{p2col:{opt sing:leborder}}uses single rather than double lines as the top and bottom
borders of the table.{p_end}

{p2col:{opt nobord:er}}removes the dotted lines between the groups.{p_end}

{dlgtab:Excel file}

{p2col:{opt sheet:name(string)}}names the Excel sheet that the table is on. The default is
"Descriptives Table".{p_end}

{p2col:{opt modify}}adds the table to an existing Excel file and keeps the other sheets in
the file. If there is already a sheet with the name in {opt sheetname()}, that sheet is
replaced.{p_end}

{marker examples}{...}
{title:Examples}

{pstd}Default table:{p_end}
{phang2}{stata sysuse nlsw88, clear}{p_end}
{phang2}{stata desctable wage age i.race i.union i.collgrad tenure i.occupation hours, filename("descriptivesEX1")}{p_end}

{pstd}Choose the statistics:{p_end}
{phang2}{stata desctable wage age i.race i.union i.collgrad tenure i.occupation hours, filename("descriptivesEX2") stats(mean freq sd min max iqr median)}{p_end}

{pstd}Change the font:{p_end}
{phang2}{stata desctable wage age i.race i.union i.collgrad tenure i.occupation hours, filename("descriptivesEX3") font("Helvetica") fontsize(13)}{p_end}

{pstd}Change the number of decimal places:{p_end}
{phang2}{stata desctable wage age i.race i.union i.collgrad tenure i.occupation hours, filename("descriptivesEX4") decimals(3)}{p_end}

{pstd}Statistics by group, with a total:{p_end}
{phang2}{stata desctable wage age i.union i.collgrad tenure i.occupation hours, filename("descriptivesEX5") group(race)}{p_end}
{phang2}{stata desctable wage age i.union i.collgrad tenure i.occupation hours, filename("descriptivesEX6") group(race) total}{p_end}

{pstd}Both categories of binary variables, with percentages:{p_end}
{phang2}{stata desctable wage age i.race i.union i.collgrad, filename("descriptivesEX7") binaryboth percent}{p_end}

{pstd}Two tables in the same Excel file:{p_end}
{phang2}{stata desctable wage age i.race, filename("descriptivesEX8") sheetname("Everyone")}{p_end}
{phang2}{stata desctable wage age i.race if union == 1, filename("descriptivesEX8") sheetname("Union workers") modify}{p_end}

{pstd}Footnotes:{p_end}
{phang2}{cmd:desctable wage age i.race i.union i.collgrad tenure i.occupation hours, ///}{p_end}
{phang3}{cmd:filename("descriptivesEX9") ///}{p_end}
{phang3}{cmd:notes("This is the first footnote." ///}{p_end}
{phang3}{cmd:"This is how to split long footnotes" ///}{p_end}
{phang3}{cmd:"onto multiple lines of the code.")}{p_end}

{pstd}Survey weighted statistics:{p_end}
{phang2}{stata webuse nhanes2f, clear}{p_end}
{phang2}{stata svyset psuid [pweight = finalwgt], strata(stratid)}{p_end}
{phang2}{stata desctable age weight i.sex i.race, filename("descriptivesEX10") stats(svymean svysd)}{p_end}

{pstd}Multiple imputation statistics:{p_end}
{phang2}{stata webuse mheart1s20, clear}{p_end}
{phang2}{stata desctable age bmi i.smokes i.attack, filename("descriptivesEX11") stats(mimean misemean)}{p_end}

{marker results}{...}
{title:Stored results}

{pstd}
{cmd:desctable} stores the following in {cmd:r()}:

{p2colset 9 24 24 2}{...}
{p2col:{cmd:r(N)}}number of observations in the title of the table{p_end}
{p2col:{cmd:r(filename)}}name and folder of the Excel file{p_end}
{p2col:{cmd:r(table)}}matrix with the statistics in the table{p_end}
{p2colreset}{...}

{title:Authorship}

{pstd}
{cmd:desctable} is written by Trenton D Mize (Departments of Sociology & Statistics
[by courtesy] & The Methodology Center at Purdue University) and Bianca Manago
(Department of Sociology, Vanderbilt University). Questions can be sent to
tmize@purdue.edu
{p_end}
