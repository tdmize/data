*******************
// mecompare.ado //
*******************

capture program drop mecompare
*! mecompare v1.17.0 Trenton Mize 2026-12-14  | history: CHANGELOG-mecompare.md (repo)

program define mecompare, eclass 
	version 16.0
	*Stata 16 or later, including the version the caller sets
	if _caller() < 16 {
		di as err "{cmd:mecompare} requires version 16 or later; this call " /*
		*/ "runs under version `=_caller()', set by a {cmd:version} " /*
		*/ "statement. Set version 16 or later."
		exit 9
	}

*Replay allows a plain mecompare call to reshow table of results
	if replay() {
		capture syntax [, coeflegend]
		if _rc == 0 {
		if "`e(cmd)'" == "mecompare" {
			if "`coeflegend'" != "" {
				ereturn display, coeflegend
				}
			else {
				matlist e(table), title(`"`e(dtitle)'"') 	///
					cspec(`"`e(dcspec)'"') rspec(`"`e(drspec)'"') 	///
					nodotz underscore
				if e(k_noest) > 0 & e(k_noest) < .  _mec_nenote `=e(n_mods)'
				if "`e(mcompare)'" != ""  _mec_mcnote `e(mcompare)' 1
				}
			exit
			}

*If no mecompare results active, a bare varlist calculates MEs for all IVs
		capture confirm matrix e(b)
		if _rc {
			di as err "{cmd:mecompare} found no estimation results to " /*
			*/ "replay and none to use. Fit a model, or name stored " /*
			*/ "estimates in {opt models( )}."
			exit 301
			}

*coeflegend shows the names of estimates
		if "`coeflegend'" != "" {
			di as err "{opt coeflegend} shows the coefficient names of a " /*
			*/ "previous {cmd:mecompare} table, and there is none in " /*
			*/ "memory. Run {cmd:mecompare} first, then replay it with " /*
			*/ "{cmd:mecompare, coeflegend}."
			exit 301
			}
			}
		}

*clean up stores from previous suest2 and/or mecompare calls if necessary
	capture suest2_cleanup, force

*Stata matches option names case sensitively: normalise these before syntax sees them
	foreach mecopt in groupsd groupme {
		local 0 = ustrregexra(`"`0'"', "\b`mecopt'\b", "`mecopt'", 1)
		}

*meinequality and totalme may be given bare to mean the default (weighted)
	local meccom = strpos(`"`0'"', ",")
	if `meccom' > 0 {
		local mecvl = substr(`"`0'"', 1, `meccom')
		local mecop = substr(`"`0'"', `meccom' + 1, .)
		local mecop = ustrregexra(`"`mecop'"', "\bmeineq[a-z]*[ ]*\([ ]*\)", " meinequality(weighted) ", 1)
		local mecop = ustrregexra(`"`mecop'"', "\btotal[a-z]*[ ]*\([ ]*\)", " totalme(weighted) ", 1)
		local mecop = ustrregexra(`"`mecop'"', "\bmeineq[a-z]*[ ]*\(", "MECqA(", 1)
		local mecop = ustrregexra(`"`mecop'"', "\btotal[a-z]*[ ]*\(", "MECqB(", 1)
		local mecop = ustrregexra(`"`mecop'"', "\bmeineq[a-z]*\b", " meinequality(weighted) ", 1)
		local mecop = ustrregexra(`"`mecop'"', "\btotalme[a-z]*\b", " totalme(weighted) ", 1)
		local mecop = subinstr(`"`mecop'"', "MECqA(", "meinequality(", .)
		local mecop = subinstr(`"`mecop'"', "MECqB(", "totalme(", .)
*twopart bare or empty means twopart(default); a name inside another option is left alone
		local mectp ""
		while `"`mecop'"' != "" {
			gettoken mectok mecop : mecop, bind quotes
			if ustrregexm(`"`mectok'"', "^twop(a|ar|art)?$", 1) & ustrregexm(`"`mecop'"', "^[ ]*\(") {
				gettoken mecnxt mecop : mecop, bind quotes
				local mectok `"`mectok'`mecnxt'"'
				}
			if ustrregexm(`"`mectok'"', "^twop(a|ar|art)?(\([ ]*\))?$", 1)  local mectok "twopart(default)"
			else  local mectok = ustrregexrf(`"`mectok'"', "^twop(a|ar|art)?\(", "twopart(", 1)
			local mectp `"`mectp' `mectok'"'
			}
		local mecop `"`mectp'"'
		local 0 `"`mecvl'`mecop'"'
		}

*group(varname), the earlier syntax, means groups; the variable is checked below
	local mecgrpv ""
	local mecgrpon = 0
	if ustrregexm(`"`0'"', "\bgroups?\(([^()]*)\)") {
		local mecgrpv = trim(ustrregexs(1))
		local mecgrpon = 1
		local 0 = ustrregexrf(`"`0'"', "\bgroups?\([^()]*\)", "")
		}

*syntax drops a c. that stands alone (c.x -> x): remember which variables the user typed with c.
	local mecrawc ""
	local mecrawv `"`0'"'
	local mecrcom = strpos(`"`mecrawv'"', ",")
	if `mecrcom' > 0  local mecrawv = substr(`"`mecrawv'"', 1, `mecrcom' - 1)
	foreach mectk of local mecrawv {
		if inlist("`mectk'", "if", "in") | substr("`mectk'", 1, 1) == "["  continue, break
		if substr("`mectk'", 1, 2) == "c." & strpos("`mectk'", "#") == 0 {
			local mecrc = substr("`mectk'", 3, .)
			capture unab mecrc : `mecrc'
			if _rc == 0  local mecrawc "`mecrawc' `mecrc'"
			}
		}

	syntax [varlist(default=none fv)] [if] [in] [fweight pweight iweight] ///
		/// models() optional, so the comma sits INSIDE the bracket.
		[, MODels(string) ///
		STATistics(string) amount(string) CENTERed UNCENTered COMMANDs DETAILs ///
		GROUPs GROUPNames(string) GROUPMe GROUPSD start(string) end(string) COVariates(string) ///
		DECimals(string) MOD1name(string) MOD2name(string) NOROWnum ///
		STORE(name) BY(string) OVER(string) PWCompare MCOMPare(string) MEINEQuality(string) ///
		PREDict(string) ENGine(string) ///
		TOTALme(string) MARGINSopt(string asis) ATMeans cochange(string) ///
		LABWidth(numlist integer) STATWidth(numlist integer) RRatios TWOPart(string) OWNsample TIME(numlist max=1 >0) EXPRession(string asis)]  
	if `mecgrpon' == 1  local groups "groups"
*twopart: the parts named in twopart(), else models() in pairs; duan or normal
	local mectpm ""
	if `"`twopart'"' != "" {
		local mecx = "`groups'`predict'" != "" | lower(strtrim("`engine'")) == "gsem" | strpos(lower(`"`marginsopt'"'), "expression(") > 0
		_mec_tpopt `mecx' `"`models'"' `"`twopart'"'
		}
	if `"`expression'"' != ""  _mec_exopt `"`expression'"' "`groups'`predict'`time'`ownsample'" `"`engine'"' `"`marginsopt'"'
	if `"`cochange'"' != "" {
		_mec_ccvars `cochange', focal(`varlist')
		local varlist "`varlist' `ccvl'"
		}

*The varlist as typed: the c. prefixes syntax dropped are put back for the prefix check
local mecuvl ""
foreach mectk of local varlist {
	local mecin : list posof "`mectk'" in mecrawc
	if `mecin' > 0  local mecuvl "`mecuvl' c.`mectk'"
	else  local mecuvl "`mecuvl' `mectk'"
	}
local mecuvl = trim(itrim("`mecuvl'"))

*Error out if if/in qualifiers specify no obs; store N
marksample touse
tempvar mectouse
marksample mectouse, novarlist
qui count if `touse'
	if `r(N)' == 0 {
		error 2000
		}
	
*The suest2 package is a PREREQUISITE and must be installed
local mecmissing ""
foreach mecreq in suest2 _mec_canonical mec_share mec_wcheck mec_gsem {
	capture which `mecreq'
	if _rc  local mecmissing "`mecmissing' `mecreq'"
	}
if "`mecmissing'" != "" {
	di ""
	di as err "{cmd:mecompare} requires the {cmd:suest2} package, which is "  /*
	*/ "missing or incomplete. Not found:`mecmissing'. Install or update "  /*
	*/ "{cmd:suest2} and try again."
	exit 199
	}

*Sub-option by any unambiguous prefix: w/u/a are already unique.
local meineqtype ""
if "`meinequality'" != "" {
	local meineqtype = lower(strtrim("`meinequality'"))
	local mecn = length("`meineqtype'")
	if "`meineqtype'" == "" | substr("weighted",1,`mecn') == "`meineqtype'"  local meineqtype "weighted"
	else if substr("unweighted",1,`mecn') == "`meineqtype'"  local meineqtype "unweighted"
	else if substr("all",1,`mecn') == "`meineqtype'" | "`meineqtype'" == "both"  local meineqtype "all"
	else {
		di ""
		di as err "{opt meinequality()} must be {opt weighted}, {opt unweighted}, or {opt all}."
		exit 198
		}
	}

*weighted/unweighted affect NOMINAL focal variables only
local totmetype ""
if "`totalme'" != "" {
	local totmetype = lower(strtrim("`totalme'"))
	local mecn = length("`totmetype'")
	if "`totmetype'" == "" | substr("weighted",1,`mecn') == "`totmetype'"  local totmetype "weighted"
	else if substr("unweighted",1,`mecn') == "`totmetype'"  local totmetype "unweighted"
	else if substr("all",1,`mecn') == "`totmetype'" | "`totmetype'" == "both"  local totmetype "all"
	else {
		di ""
		di as err "{opt totalme()} must be {opt weighted}, {opt unweighted}, or {opt all}."
		exit 198
		}
	}

*A bare atmeans is covariates(atmeans); folded in here so every later read sees one form
if "`atmeans'" != "" {
	local mecatmin : list posof "atmeans" in covariates
	if `mecatmin' == 0  local covariates = trim("`covariates' atmeans")
	}

*covariates( ) and start( ) hold one value per variable
local mecsupp "regress, logit, logistic, probit, mlogit, ologit, oprobit, "
local mecsupp "`mecsupp'gologit2, poisson, nbreg, glm, cloglog, tobit, "
local mecsupp "`mecsupp'intreg, streg, stcox, heckman (ml), ivregress (2sls); "
local mecsupp "`mecsupp'mixed, melogit, meprobit, mecloglog, mepoisson, "
local mecsupp "`mecsupp'menbreg, meologit, meoprobit, mestreg, meglm "
local mecsupp "`mecsupp'(gaussian-identity and gamma-log); fracreg "
local mecsupp "`mecsupp'(logit and probit); xtologit, "
local mecsupp "`mecsupp'xtoprobit, xtlogit (re, fe, pa), xtprobit (re, pa), "
local mecsupp "`mecsupp'xtreg (mle, fe, be, re, pa), "
local mecsupp "`mecsupp'xtpoisson (re, fe, pa), xtcloglog (re, pa), "
local mecsupp "`mecsupp'xtnbreg (re, pa) and xtmlogit (fe and re)"

*covariates(), start() and end(): varname=# or varname=(numlist); one list per option is lifted out
_mec_vlparse, covariates(`covariates') start(`start') end(`end')
local covlistvar  "`vlcovariatesvar'"
local covlistvals "`vlcovariatesvals'"
local ncovlist = `vlcovariatesn'
local stlistvar  "`vlstartvar'"
local stlistvals "`vlstartvals'"
local nstlist = `vlstartn'
local stlistseen = 0
local enlistvar  "`vlendvar'"
local enlistvals "`vlendvals'"
local nenlist = `vlendn'

*end(): each variable must be in start() in the same form; a list pairs with a start() list of the same length
if "`end'`enlistvar'" != "" {
	if `: list posof "atmeans" in end' > 0 {
		di as err "{opt end()} takes {it:varname}=# or {it:varname}=({it:numlist}); " /*
		*/ "{opt atmeans} belongs in {opt start()} or {opt covariates()}."
		exit 198
		}
	foreach mectk of local end {
		local mecfx = substr("`mectk'", 1, strpos("`mectk'", "=") - 1)
		local mecev = substr("`mectk'", strpos("`mectk'", "=") + 1, .)
		local mecsv ""
		foreach mecst of local start {
			if substr("`mecst'", 1, strpos("`mecst'", "=")) == "`mecfx'="  local mecsv = substr("`mecst'", strpos("`mecst'", "=") + 1, .)
			}
		if "`mecsv'" == "" & "`mecfx'" == "`stlistvar'" {
			di as err "{bf:`mecfx'} has a value list in {opt start()}, so {opt end()} " /*
			*/ "needs a list of the same length, as in {opt end(`mecfx'=(# # ...))}."
			exit 198
			}
		if "`mecsv'" == "" {
			di as err "{opt end()} names {bf:`mecfx'} but {opt start()} does not. " /*
			*/ "{opt end()} sets where the change ends and needs " /*
			*/ "{opt start(`mecfx'=#)} to say where it begins."
			exit 198
			}
		if `mecev' == `mecsv' {
			di as err "{opt end(`mecfx'=`mecev')} equals {opt start(`mecfx'=`mecsv')}: " /*
			*/ "there is no change to compute."
			exit 198
			}
		}
	if "`enlistvar'" != "" {
		if "`enlistvar'" != "`stlistvar'" {
			di as err "{bf:`enlistvar'} has a value list in {opt end()} but not in " /*
			*/ "{opt start()}. Give {opt start()} a list of the same length, " /*
			*/ "or {opt end()} a single value."
			exit 198
			}
		if `nenlist' != `nstlist' {
			di as err "The value lists for {bf:`enlistvar'} differ in length: " /*
			*/ "`nstlist' in {opt start()} and `nenlist' in {opt end()}. " /*
			*/ "Each start value needs one end value."
			exit 198
			}
		forvalues ks = 1/`nstlist' {
			if `: word `ks' of `stlistvals'' == `: word `ks' of `enlistvals'' {
				di as err "Value `ks' of the {bf:`enlistvar'} lists is the same in " /*
				*/ "{opt start()} and {opt end()}: there is no change to compute."
				exit 198
				}
			}
		}
	}

*marginsopt(): expression() comes out whole (gettoken bind keeps parentheses together); the rest is tested at the top level
local mecexpr ""
local mecmorest ""
if `"`marginsopt'"' != ""  _mec_mocheck `marginsopt'

*v0.2.0: centered changes are the default. `uncentered' an option
if "`uncentered'" != "" {
	local centered ""
	}
else {
	local centered "centered"
	}

*Set the statistics displayed in final table	
if "`statistics'" == "" {
	local stats = "estimate se pvalue"
	}
else {
	local stats = "`statistics'"
	}
if "`statistics'" == "all" {	// helps with labeling table at end
	local stats = "estimate se z pvalue ll ul"
	}	
*mcompare(): Bonferroni, Sidak or Holm adjustment of each nominal variable's contrasts
local mcmeth ""
if `"`mcompare'"' != "" {
	local mcm = lower(trim(`"`mcompare'"'))
	if strlen("`mcm'") >= 3 & strpos("bonferroni", "`mcm'") == 1  local mcmeth "bonferroni"
	if strlen("`mcm'") >= 3 & strpos("sidak", "`mcm'") == 1       local mcmeth "sidak"
	if strlen("`mcm'") >= 3 & strpos("holm", "`mcm'") == 1        local mcmeth "holm"
	if "`mcmeth'" == "" {
		di as err "{opt mcompare()} takes {bf:bonferroni}, {bf:sidak}, or {bf:holm}."
		exit 198
		}
	}

*Set display options for final table (# decimals, column widths, etc.)
if "`decimals'" == "" {
	local dec = 3
	}
	else {
	capture confirm integer number `decimals'
	if _rc | !inrange(real("`decimals'"), 0, 7) {
		di ""
		di as err "{opt decimals()} must be an integer between 0 and 7."
		exit 198
		}
	local dec = `decimals'
	}
if "`labwidth'" == "" {
	local twidth = 32
	}
	else {
*32 is the maximum width allowed
	capture confirm integer number `labwidth'
	if _rc | !inrange(real("`labwidth'"), 20, 32) {
		di ""
		di as err "{opt labwidth()} must be between 20 and 32. To fit longer " /*
		*/ "names, shorten them with {opt mod1name()} / {opt mod2name()} or " /*
		*/ "use shorter names in {opt models()}."
		exit 198
		}
	local twidth = `labwidth'
	}
*Label room: matlist shows a row name in the label column less 4; a {it} heading also carries 4 blanks
local rws = `twidth' - 4
local rcs = `twidth' - 8
if "`statwidth'" == "" {
	local width = 9
	}
	else {
	capture confirm integer number `statwidth'
	if _rc | !inrange(real("`statwidth'"), 9, 20) {
		di ""
		di as err "{opt statwidth()} must be an integer between 9 and 20."
		exit 198
		}
	local width = `statwidth'
	}

*Override default of adding row numbers if norownum is requested
if "`norownum'" != "" {
	local addnums = 0
	}
else {
	local addnums = 1
	}	
	
*if models() omitted: take the estimates from e()
if `"`models'"' == "" {

*Undocumented engine(gsem) REFITS both constituent commands (see mec_gsem)
	if lower(strtrim("`engine'")) == "gsem" {
		di as err "{opt engine(gsem)} requires {opt models( )}: it refits " /*
		*/ "the models rather than combining the stored estimates, so it " /*
		*/ "needs to be told which stores to refit."
		exit 198
		}

	local ecmdnow "`e(cmd)'"

*	SEVERAL MODELS: only allowed in memory if from a suest2 system
	if "`ecmdnow'" == "suest2" {
		local models `"`e(names)'"'
		local nfound : word count `models'
		if `nfound' < 2 {
			di as err "The {cmd:suest2} system in memory names `nfound' " /*
			*/ "model(s); {cmd:mecompare} needs at least two. Name them in " /*
			*/ "{opt models( )}."
			exit 198
			}
		}

*	ONE MODEL: whatever is in e()
	else {
		capture confirm matrix e(b)
		if _rc {
			di as err "{opt models( )} was omitted and there are no " /*
			*/ "estimation results in memory to use instead. Fit a model, " /*
			*/ "or name stored estimates in {opt models( )}."
			exit 301
			}
		if "`ecmdnow'" == "mecompare" {
			capture qui estimates restore _mec_src
			if _rc {
				di as err "The estimation results in memory are a " /*
				*/ "previous {cmd:mecompare} table, not a model, and no " /*
				*/ "source model was stashed -- the last run compared TWO " /*
				*/ "models, or the stash has been cleared."
				di as err "Refit the model, or name stored estimates in " /*
				*/ "{opt models( )}. To redisplay the table you already " /*
				*/ "have, type {cmd:mecompare} with no arguments."
				exit 198
				}

			local srcdv "`e(depvar)'"
			local srccmd "`e(cmd)'"
			local stale = 0
			if "$MEC_SRC_N" == "" | "$MEC_SRC_DV" == ""  local stale = 1
			else if `=_N' != $MEC_SRC_N                  local stale = 1
			else {
				capture confirm variable `srcdv'
				if _rc  local stale = 1
				}
			if `stale' {
				capture estimates drop _mec_src
				di as err "The stashed source model no longer matches the " /*
				*/ "data in memory (observation count or dependent " /*
				*/ "variable changed since it was fit), so it has not " /*
				*/ "been reused."
				di as err "Refit the model, or name stored estimates in " /*
				*/ "{opt models( )}."
				exit 198
				}
			di ""
			di as text "note: {opt models( )} omitted and {cmd:e()} holds a " /*
				*/ "previous {cmd:mecompare} table; reusing the " /*
				*/ "{cmd:`srccmd'} model from that run. Type " /*
				*/ "{cmd:mecompare} with no arguments to replay the table " /*
				*/ "instead."
			local ecmdnow "`srccmd'"
			}

		tempname mecsolo
		capture estimates store `mecsolo'
		if _rc {
			di as err "{opt models( )} was omitted and the estimation " /*
			*/ "results in memory could not be stored (rc `=_rc'). Store " /*
			*/ "them yourself and name them in {opt models( )}."
			exit 198
			}
		local models "`mecsolo'"
		if "`mod1name'" == ""  local mod1name "m1"
		}
	}
	
*Number of models; model labels (mod1name()/mod2name() rename the first two)
local nummods : word count `models'
if `nummods' == 0 {
	di as err "Invalid number of models listed in {opt models( )} option. " /*
	*/ "{cmd:mecompare} needs at least one model."
	exit 198
	}
forvalues j = 1/`nummods' {
	local mod`j' : word `j' of `models'
	local mod`j'lab : word `j' of `models'
	}
if "`mod1name'" != ""  local mod1lab "`mod1name'"
if "`mod2name'" != "" & `nummods' >= 2  local mod2lab "`mod2name'"
if `nummods' == 1  local mod2lab ""
*time(): what it cannot be combined with; a Cox model needs it
_mec_timechk "`time'" `"`predict'`mecexpr'"' "`twopart'`engine'" `models'

*v0.2.3: groupnames( ) labels the groups (else labeled by model name)
if "`groupnames'" != "" & "`groups'" == "" {
	di as err "The {opt groupnames} option requires the {opt groups} option. " /*
	*/ "See {help mecompare##groups}."
	exit 198
	}
if "`groupme'" != "" & "`groups'" == "" {
	di as err "The {opt groupme} option requires the {opt groups} option. " /*
	*/ "See {help mecompare##groups}."
	exit 198
	}
if "`groupsd'" != "" & "`groups'" == "" {
	di as err "The {opt groupsd} option requires the {opt groups} option. " /*
	*/ "See {help mecompare##groups}."
	exit 198
	}
if "`groupme'" != "" & `nummods' >= 3 {
	di as err "{opt groupme} reports the difference between two groups; with " /*
	*/ "three or more models in {opt models( )} no cross-model difference " /*
	*/ "is reported. Drop {opt groupme}."
	exit 198
	}
if "`groupnames'" != "" {
	forvalues j = 1/`nummods' {
		local gn`j' : word `j' of `groupnames'
		if "`gn`j''" != ""  local mod`j'lab "`gn`j''"
		}
	}

*Estimate gsem and margins command noisily or quietly based on details option
if "`details'" != "" {
	local cmdqui ""
	}
else {
	local cmdqui "qui"
	}

if `nummods' != 1 {
	capture estimates drop _mec_src
	macro drop MEC_SRC_N MEC_SRC_DV
	}

*Error out if groups specified incorrectly
if "`groups'" != "" & `nummods' == 1 {
	di as err "The {opt groups} option requires two models be specified in " /*
	*/ "{opt models( )} option -- one per group. See " /*
	*/ "{help mecompare##groups}."
	exit 198
	}

*Role tokens for e(b): one per model, Difference reserved, duplicates numbered
local rkeyD "Difference"
forvalues j = 1/`nummods' {
	local rkey`j' = strtoname(substr("`mod`j''",1,28))
	if "`rkey`j''" == "`rkeyD'"  local rkey`j' "`rkey`j''_`j'"
	local jm1 = `j' - 1
	forvalues q = 1/`jm1' {
		if "`rkey`j''" == "`rkey`q''"  local rkey`j' "`rkey`j''_`j'"
		}
	}
if `nummods' == 1  local rkey2 ""
*Without models(): store() names the model m1 and messages call it the model in memory
local mecnm1 "model `mod1'"
if "`mecsolo'" != "" {
	local rkey1 "m1"
	local mecnm1 "the model in memory"
	}

*Set weight specification 
if "`weight'" != "" {
	local weightspec = "[`weight' `exp']"
	}
	
forvalues j = 1/`nummods' {
	local list_ivs`j' ""
	}

// Needed for one model path
if `nummods' == 1 {
	qui est restore `mod1'
	capture estimates drop _mec_src
	capture estimates store _mec_src
	if _rc == 0 {
		global MEC_SRC_N  = _N
		global MEC_SRC_DV "`e(depvar)'"
		}
	else {
		macro drop MEC_SRC_N MEC_SRC_DV
		}

	local mwtype1 = "`e(wtype)'"
	local mwexp1  = "`e(wexp)'"
	local mprefix1 = "`e(prefix)'"
	local mecvct "`e(vcetype)'"

*The weight belongs on the STORED model
	if "`weight'" != ""  mec_wcheck, gweight(`weight') gexp(`exp') /*
		*/ mwtype(`mwtype1') mwexp(`mwexp1') prefix(`mprefix1') cmd(mecompare)
	}

// Needed for two model path	
*engine() selects how two models are combined (undocumented): suest2 default, gsem fallback
local engine = lower(strtrim("`engine'"))
if "`engine'" == ""  local engine "suest2"
if !inlist("`engine'", "gsem", "suest2") {
	di ""
	di as err "{opt engine()} must be {opt gsem} or {opt suest2}."
	exit 198
	}
if "`engine'" == "gsem" & `nummods' >= 3 {
	di ""
	di as err "{opt engine(gsem)} combines two models; with three or more " /*
	*/ "models use the default engine."
	exit 198
	}
if "`engine'" == "suest2" {
	capture which suest2
	if _rc {
		di ""
		di as err "{opt engine(suest2)} needs the {cmd:suest2} command, which " /*
		*/ "ships with {cmd:mecompare}. It was not found on the adopath."
		exit 199
		}
	}
*ownsample: the options it cannot be combined with
if "`ownsample'" != ""  _mec_ownchk, n(`nummods') g(`groups') t(`twopart') o(`over') e(`engine') c(`covariates') m(`marginsopt')

* the stored system is named for the ENGINE that built it
local mecsys "mec_suest2"
local mecalt "mec_gsem"
if "`engine'" == "gsem" {
	local mecsys "mec_gsem"
	local mecalt "mec_suest2"
	}

* mi estimate support -- defaults (overridden below when mi detected)
local marginscmd "margins"
local mimarginsspec ""
*information for mec_gsem
local ismi = 0
local s2spec1 = 0
local s2spec2 = 0
local issvy = 0

****************************************************************************
// If 1 model, restore the estimates and store information
****************************************************************************
if `nummods' == 1 {
	qui est restore `mod1'
	*A fixed-effects model's absorbed covariate (o. main effect) would make margins call every counterfactual not estimable
	local mecnoec ""
	if "`e(model)'" == "fe" & ustrregexm(" `: colnames e(b)' ", " [0-9]*o\.[^ #]+ ")  _mec_noec
	*commands prints the model's stored command line
	if "`commands'" != "" {
		local mecm1 = cond("`mecsolo'" != "", "m1", "`mod1'")
		di ""
		di 		as text "Model 1 (`mecm1') is:"
		di 		as result `"     `e(cmdline)'"'
		}
	
	local 	N1 = e(N)
	local 	dv1name 	= "`e(depvar)'"
	tempvar mec_sample 
	if "`e(cmd)'" == "mi estimate"        local ismi = 1
	if "`e(prefix_mi)'" == "mi estimate"  local ismi = 1
	if "`e(mi)'" == "mi"                  local ismi = 1
	capture confirm scalar e(M_mi)
	if !_rc                               local ismi = 1
	*additional info for mi estimate as it does not set e(sample)
	if `ismi' == 1  qui gen `mec_sample' = 1 if `mectouse'
	else            qui gen `mec_sample' = 1 if e(sample) & `touse'
	*Levels and category counts are read from the estimation sample (all data if it is empty)
	local meclevif "if `mec_sample' == 1"
	qui count if `mec_sample' == 1
	if r(N) == 0  local meclevif ""
	if "`e(prefix)'" == "svy" {
		local issvy = 1
		local mecsubpop `"`e(subpop)'"'
		}
	*check for supported pweight[] model
	if inlist("`e(cmd)'", "mixed", "melogit", "meprobit", "mecloglog", "mepoisson") | /*
	*/ inlist("`e(cmd)'", "menbreg", "meologit", "meoprobit", "mestreg", "meglm") {
		if trim("`e(prefix)'") == "" & "`e(wtype)'" == "pweight" & /*
		*/ trim(`"`e(pweight1)'"') == "" {
			di ""
			di as err "`mecnm1' was fit with a weight but without a stage " /*
			*/ "weight, so it carries no higher-level weight to build a design " /*
			*/ "from; a weighted multilevel model needs one, as in " /*
			*/ "[pw=w2] || group:, pweight(w1), or use the svy: prefix"
			exit 198
			}
		}

*mi with single model
	if `ismi' == 1 {
		local marginscmd "mimrgns"
		capture which mimrgns
		if _rc {
			di ""
			di as err "{cmd:mecompare} needs the user-written {cmd:mimrgns} " /*
			*/ "package to analyse {cmd:mi estimate} models. Install it " /*
			*/ "with {stata search mimrgns: search mimrgns}."
			exit 198
			}
		}

	if `ismi' == 1 {
		local s2under "`e(cmd_mi)'"
		if trim("`s2under'") == "" | "`s2under'" == "mi estimate" ///
			local s2under "`e(cmd)'"
		if trim("`s2under'") != "" & "`s2under'" != "mi estimate" ///
			local cmd1 "`s2under'"
		}

if trim("`cmd1'") == ""  local cmd1 "`e(cmd)'"
*The supported models details lives in _mec_canonical
local s2raw "`e(cmd)'"
if "`cmd1'" != "" & "`cmd1'" != "mi estimate"  local s2raw "`cmd1'"
_mec_canonical, cmd("`s2raw'") cmd2("`e(cmd2)'") model("`e(model)'") /*
	*/ distrib("`e(distrib)'") method("`e(method)'") estimator("`e(estimator)'") cox
local cmd1 "`r(canon)'"
local okmod = r(ok)
local s2only1 = r(suest2only)
local s2spec1 = r(spec)
if `okmod' == 0 {
	di as err "`mecnm1' is a {cmd:`cmd1'}. {cmd:mecompare} " /* 
	*/ "only supports the following estimation commands: `mecsupp'"
	exit 198	
	}
if `s2only1' == 1 & "`engine'" == "gsem" {
	di as err "{cmd:`cmd1'} is supported only by the default engine. " /*
	*/ "Remove {opt engine(gsem)}."
	exit 198
	}
	
// Set num of cats for predictions
if "`cmd1'" == "ologit" | "`cmd1'" == "oprobit" | "`cmd1'" == "gologit2" ///
	| "`cmd1'" == "meologit" | "`cmd1'" == "meoprobit" ///
	| "`cmd1'" == "xtologit" | "`cmd1'" == "xtoprobit" {
	local mod1cats = e(k_cat)
	}
else if "`cmd1'" == "mlogit" {
	local mod1cats = e(k_eq)
	}
else if "`cmd1'" == "xtmlogit" {
	local mod1cats = e(k_out)
	}
else {
	local mod1cats = 1
	}
		
*Extract the model's IVs from e(b) via mec_share's extractor
_mec_ebcheck, name("`mod1'")
mec_share ebvars
local clean_list1b `"`s(fvvars)'"'
local mecinmods    "`clean_list1b'"		

if "`varlist'" == "" { // If no vars listed, calculate MEs for all IVs
	local list_ivs : list uniq clean_list1b
	}
else { 	// annotate the specified plain/factor varlist
	_mec_annotate, uservars("`mecuvl'") modelivs("`clean_list1b'")
	local list_ivs "`r(annotated)'"
	}
}

****************************************************************************
// If 2 or more models, simultaneously estimate models with suest2 //
****************************************************************************
if `nummods' >= 2 {
	forvalues i = 1/`nummods' {

	qui est restore  `mod`i''

*Store DVs, estimation commands, list of IVs, sample
tempvar mod`i'samp
qui gen `mod`i'samp' = e(sample)
local Nsav`i' 		= e(N)	// N of saved model; double-checked after gsem
local dv`i' 		= "`e(depvar)'"
local dv`i'name 	= "`e(depvar)'" // store original name if duplicating
local cmd`i' 		= "`e(cmd)'"
*weights per model
local mwtype`i'		= "`e(wtype)'"
local mprefix`i'	= "`e(prefix)'"
local mwexp`i'		= "`e(wexp)'"
local cmdline`i' 	= "`e(cmdline)'"
*Strip a multilevel `|| group:' part from the IV list
local dpipe`i' = strpos("`cmdline`i''", "||")
if `dpipe`i'' != 0 ///
	local cmdline`i' = substr("`cmdline`i''", 1, `dpipe`i'' - 1)
*Check the varlist
_mec_ebcheck, name("`mod`i''")
local meccoln`i' : colnames e(b)
mec_share ebvars
local fvivs`i' `"`s(fvvars)'"'
local vcetype`i'	= "`e(vce)'" // Will produce warning below if not robust
*Multilevel and panel models are stored without vce(robust); suest2 clusters them
local mecml`i' = 0
foreach mecc in mixed melogit meprobit mecloglog mepoisson menbreg meologit meoprobit mestreg meglm xtologit xtoprobit {
	if "`e(cmd)'" == "`mecc'" | "`e(cmd2)'" == "`mecc'"  local mecml`i' = 1
	}
*Every xt panel model, any estimator; xtgee (pa) and clogit (xtlogit, fe) carry the xt command in e(cmd2)
if substr("`e(cmd)'", 1, 2) == "xt" | substr("`e(cmd2)'", 1, 2) == "xt"  local mecml`i' = 1
if "`e(cmd)'" == "ivregress"  local mecml`i' = 2
*mi checks / info
local ismi`i' = 0
local s2mimark = 0
if "`e(cmd)'" == "mi estimate"           local s2mimark = 1
if "`e(prefix_mi)'" == "mi estimate"     local s2mimark = 1
if "`e(mi)'" == "mi"                     local s2mimark = 1
capture confirm scalar e(M_mi)
if !_rc                                  local s2mimark = 1
if `s2mimark' == 1 {
*mi info and checks
	local cmd`i' = "`e(cmd_mi)'"
	if trim("`cmd`i''") == "" | "`cmd`i''" == "mi estimate" ///
		local cmd`i' = "`e(cmd)'"
	local Nsav`i' = e(N_mi)
	if missing(`Nsav`i'') local Nsav`i' = e(N)
	local mc = strpos("`cmdline`i''", ":")
	if `mc' > 0 local cmdline`i' = trim(substr("`cmdline`i''", `mc'+1, .))
	local ismi`i' = 1
	capture which mimrgns
	if _rc {
		di ""
		di as err "{cmd:mecompare} needs the user-written {cmd:mimrgns} " /*
		*/ "package to compare {cmd:mi estimate} models. Install it with " /*
		*/ "{stata search mimrgns: search mimrgns}."
		exit 198
		}
	}
*detect svy: models (run the combine gsem under svy:)
local issvy`i' = 0
if "`e(prefix)'" == "svy" {
	local issvy`i' = 1
	local mecsubpop `"`e(subpop)'"'
	local mc = strpos("`cmdline`i''", ":")
	if `mc' > 0 local cmdline`i' = trim(substr("`cmdline`i''", `mc'+1, .))
	}
	
*Canonical test in _mec_canonical; pass the already-resolved command for mi stores
local s2raw "`e(cmd)'"
if "`cmd`i''" != "" & "`cmd`i''" != "mi estimate"  local s2raw "`cmd`i''"
_mec_canonical, cmd("`s2raw'") cmd2("`e(cmd2)'") model("`e(model)'") /*
	*/ distrib("`e(distrib)'") method("`e(method)'") estimator("`e(estimator)'") cox
if "`r(canon)'" != ""  local cmd`i' "`r(canon)'"
local okmod = r(ok)
local s2only`i' = r(suest2only)
local s2spec`i' = r(spec)
if `okmod' == 0 {
	di as err "`mod`i'' is a {cmd:`cmd`i''}. {cmd:mecompare} only " /*
	*/ "supports the following estimation commands: `mecsupp'"
	exit 198
	}
if `s2only`i'' == 1 & "`engine'" == "gsem" {
	di as err "{cmd:`cmd`i''} is supported only by the default engine. " /*
	*/ "Remove {opt engine(gsem)}."
	exit 198
	}
*gologit2 with two models is supported under suest2 
if "`cmd`i''" == "gologit2" & "`engine'" == "gsem" {
	di as err "{cmd:gologit2} is not supported by {opt engine(gsem)} with two " /*
	*/ "models: {cmd:gsem} cannot replicate {cmd:gologit2}. Remove " /*
	*/ "{opt engine(gsem)} to use the default engine, which combines the " /*
	*/ "stored estimates without refitting them."
	exit 198
	}	
	
// Set num of cats for predictions	
if "`cmd`i''" == "ologit" | "`cmd`i''" == "oprobit" | "`cmd`i''" == "gologit2" ///
	| "`cmd`i''" == "meologit" | "`cmd`i''" == "meoprobit" ///
	| "`cmd`i''" == "xtologit" | "`cmd`i''" == "xtoprobit" {
	local mod`i'cats = e(k_cat)
	}
else if "`cmd`i''" == "mlogit" {
	local mod`i'cats = e(k_eq)
	}
else if "`cmd`i''" == "xtmlogit" {
	local mod`i'cats = e(k_out)
	}
else {
	local mod`i'cats = 1
	}
				
*Strip the model options after comma if present
local ifcomma = strpos("`cmdline`i''", ",")  
if `ifcomma' == 0 {
	local cmdline`i' = "`cmdline`i''"
	}
else {	
	local cmdline`i' = substr("`cmdline`i''", 1, strpos("`cmdline`i''", ",") - 1) 
	}

*Strip a [weight]; it precedes the options comma
local cmdline`i' = regexr("`cmdline`i''", "\[[^]]*\]", "")

*Strip any if/in clause
local hadifin`i' = 0
local ifpos = strpos("`cmdline`i''", " if ")
local inpos = strpos("`cmdline`i''", " in ")
if `ifpos' > 0 {
	local cmdline`i' = substr("`cmdline`i''", 1, `ifpos' - 1)
	local hadifin`i' = 1
	}
else if `inpos' > 0 {
	local cmdline`i' = substr("`cmdline`i''", 1, `inpos' - 1)
	local hadifin`i' = 1
	}



} // End of looping through each of the models

*twopart, expression(): check each pair and each formula; the other models keep their own prediction
if "`twopart'`mecex'" != "" {
	local mectl ""
	forvalues j = 1/`nummods' {
		local mectl `"`mectl' `"`mod`j''"' `"`cmd`j''"' `mod`j'samp' `"`dv`j''"' `mecml`j'' `mod`j'cats'"'
		}
	if "`twopart'" != ""  _mec_tpchk `twopart' `"`mectpm'"' `ismi' `mectl'
	if "`mecex'" != ""  _mec_exchk `"`mecexl'"' `"`mectpm'"' "`twopart'" `ismi1' `mectl'
	}

*With two or more models and no weight given, inherit the models' weight (all must agree)
local wtinherit = 0
local mectwosp "two "
local mecother "the other"
local mecbothm "both models"
local mecneither "neither"
if `nummods' >= 3 {
	local mectwosp ""
	local mecother "another"
	local mecbothm "all models"
	local mecneither "none"
	}
if `nummods' >= 2 {
	forvalues j = 2/`nummods' {
		if "`mwexp`j''" != "`mwexp1'" | "`mwtype`j''" != "`mwtype1'" {
			di ""
			di as err "The `mectwosp'models were fit with different weights, so they " /*
			*/ "cannot be combined. Refit them with the same weight."
			exit 198
			}
		}
*An explicit weight may restate the models' weight but not contradict it
	if "`weight'" != "" {
		forvalues j = 1/`nummods' {
			mec_wcheck, gweight(`weight') gexp(`exp') mwtype(`mwtype`j'') /*
				*/ mwexp(`mwexp`j'') prefix(`mprefix`j'') cmd(mecompare)
			}
		}
	else if "`mwexp1'" != "" {
		local weightspec "[`mwtype1' `mwexp1']"
		local wtinherit = 1
		}
	}

*The combined estimates hold one base level per factor variable
local mecbv ""
local mecbt ""
local mecbm ""
forvalues j = 1/`nummods' {
	_mec_bases, cols(`meccoln`j'')
	foreach t in `r(bases)' {
		gettoken v k : t, parse(":")
		local k = substr("`k'", 2, .)
		local p : list posof "`v'" in mecbv
		if `p' == 0 {
			local mecbv `mecbv' `v'
			local mecbt `mecbt' `k'
			local mecbm `mecbm' `mod`j''
			}
		else {
			local l : word `p' of `mecbt'
			local m : word `p' of `mecbm'
			if "`l'" != "`k'" {
				di ""
				di as err "`v' enters `m' as `l' and `mod`j'' as `k'. The " /*
				*/ "`mectwosp'models are combined into one set of estimates, which " /*
				*/ "holds one base level per variable. Refit the models so the base " /*
				*/ "levels match."
				exit 198
				}
			}
		}
	}

*mi estimate combine prefix + mimrgns; all models must match on mi
local ismiany = 0
local ismiall = 1
local issvyany = 0
local issvyall = 1
forvalues j = 1/`nummods' {
	if `ismi`j'' == 1  local ismiany = 1
	else               local ismiall = 0
	if `issvy`j'' == 1  local issvyany = 1
	else                local issvyall = 0
	}
if `ismiany' == 1 {
	if `ismiall' == 0 {
		di ""
		di as err "One model uses {cmd:mi estimate} and `mecother' does not; " /*
		*/ "`mecbothm' must be {cmd:mi estimate} (or `mecneither')."
		exit 198
		}
	local marginscmd "mimrgns"
	local mimarginsspec "predict(default) errorok esampvaryok"
	local ismi = 1
	}
*svy: combine (all models must be svy, and not mixed with mi)
if `issvyany' == 1 {
	if `issvyall' == 0 {
		di ""
		di as err "One model uses the {opt svy:} prefix and `mecother' does " /*
		*/ "not; `mecbothm' must be {opt svy:} (or `mecneither')."
		exit 198
		}
*mi estimate: svy: is supported; mi is the outer prefix
	local weightspec ""
	local issvy = 1
	}




*Build the group sample tempvar from the models' e(sample)s; samples must be distinct
tempvar mecgsamp
if "`groups'" != "" {
	qui gen `mecgsamp' = .
	forvalues j = 1/`nummods' {
		qui replace `mecgsamp' = `j' if `mod`j'samp' == 1
		}
	forvalues j = 1/`nummods' {
		qui count if `mecgsamp' == `j'
		if `r(N)' != `Nsav`j'' {
			di ""
			di as err "The {opt groups} option requires distinct " /*
			*/ "(non-overlapping) samples across the `mectwosp'models, but the " /*
			*/ "samples overlap. See {help mecompare##groups}."
			exit 198
			}
		}
	*group(varname): one value in each model's sample, a different value in each model
	if "`mecgrpv'" != "" {
		unab mecgrpv : `mecgrpv', max(1) name(group())
		forvalues j = 1/`nummods' {
			qui levelsof `mecgrpv' if `mecgsamp' == `j', local(mecgv`j') missing
			if r(r) != 1 {
				di ""
				di as err "`mecgrpv' takes `r(r)' values in the sample of `mod`j''. " /*
				*/ "With {opt group(`mecgrpv')} each model is fit to one group, " /*
				*/ "one value of `mecgrpv'."
				exit 198
				}
			forvalues k = 1/`=`j'-1' {
				if `"`mecgv`j''"' == `"`mecgv`k''"' {
					di ""
					di as err "`mecgrpv' takes the same value in the samples of " /*
					*/ "`mod`k'' and `mod`j''. With {opt group(`mecgrpv')} each " /*
					*/ "model is fit to a different group."
					exit 198
					}
				}
			}
		}
	}

*Point to groups if the samples do not overlap
if "`groups'" == "" & `ismi' != 1 {
	forvalues j = 2/`nummods' {
		qui count if `mod1samp' == 1 & `mod`j'samp' == 1
		if `r(N)' == 0 {
			di ""
			if `nummods' == 2  local mecovtxt "The two models"
			else               local mecovtxt "Models `mod1' and `mod`j''"
			di as err "`mecovtxt' were fit on non-overlapping samples. If " /*
			*/ "you intend to compare marginal effects across groups, specify " /*
			*/ "the {opt groups} option. See {help mecompare##groups}."
			exit 198
			}
		}
	}

*Any models are comparable when they return the same number of predictions

*The number of predictions must agree across the models
forvalues j = 2/`nummods' {
	if `mod1cats' != `mod`j'cats' {
		di ""
		di as err "The models return different numbers of predictions: `mod1' " /*
		*/ "returns `mod1cats' and `mod`j'' returns `mod`j'cats'. {cmd:mecompare} " /*
		*/ "compares models that return the same number of predictions. See " /*
		*/ "{help mecompare##model_combos}"
		exit 198
		}
	}
*Outcome values must also agree for multi-category models
if `nummods' >= 2 & `mod1cats' >= 3 {
*Outcomes are matched positionally, so equal counts are not enough
	qui levelsof `dv1name' if `mod1samp' == 1, local(mecoc1)
	local meclb1 : value label `dv1name'
	local meclbdiff ""
	forvalues j = 2/`nummods' {
		qui levelsof `dv`j'name' if `mod`j'samp' == 1, local(mecoc2)
		if "`mecoc1'" != "`mecoc2'" {
			di ""
			di as err "The outcome categories differ across the models: " /*
			*/ "`mod1' has `mecoc1' and `mod`j'' has `mecoc2'. {cmd:mecompare} " /*
			*/ "matches outcomes in order, so the values must agree."
			exit 198
			}
*	Values agree; warn if the value labels do not (model 1's are shown).
		local meclb2 : value label `dv`j'name'
		if "`meclb1'" != "`meclb2'"  local meclbdiff "`meclbdiff' `meclb2'"
		}
	if "`meclbdiff'" != "" {
		di ""
		di in red "NOTE: the `mectwosp'outcome variables carry different value " /*
		*/ "labels (`meclb1' and`meclbdiff'). The outcome VALUES agree, so " /*
		*/ "the comparison is well defined; the table is labeled with the " /*
		*/ "labels from `mod1'."
		}
}	

*Warn if an if/in was stripped: the models are refit over mecompare's sample.
local hadifinany = 0
forvalues j = 1/`nummods' {
	if `hadifin`j'' == 1  local hadifinany = 1
	}
if "`groups'" == "" & `hadifinany' == 1 {
	if `wtinherit' == 1 & `issvy' != 1 {
	di ""
	di in red "NOTE: no weight was given to {cmd:mecompare}, so the weight " /*
	*/ "from the stored models ([`mwtype1' `mwexp1']) is applied to the " /*
	*/ "combined fit."
	}

*Note applies to the gsem engine only; suest2 preserves each model's if/in
if "`engine'" == "gsem" {
di ""
di in red "NOTE: a model given in {opt models( )} was fit with an " /*
	*/ "{help if} or {help in} qualifier. {cmd:mecompare} combines and " /*
	*/ "refits the models over its own sample, so results will not match " /*
	*/ "the stored models unless the same qualifier is given to " /*
	*/ "{cmd:mecompare}."
	}
	}	

*Warn if vce(robust) not used on stored models
local mecvl ""
forvalues j = 1/`nummods' {
	local mecvl `"`mecvl' "`mod`j''" "`cmd`j''" "`vcetype`j''" `mecml`j''"'
	}
_mec_vcenote `issvy' `ismi' `nummods' `mecvl'
	
*ME lists come from the e(b)-sourced fvivs locals
local mecinmods ""
forvalues j = 1/`nummods' {
	local list_ivs`j' `"`fvivs`j''"'
	local mecinmods "`mecinmods' `list_ivs`j''"	// v0.2.45: for the check below
*Keep an unintersected copy of each model's IVs for the route guards
	local mecfull`j' "`list_ivs`j''"
	}

*Allow plain variable names in varlist; annotate against all models
if "`varlist'" != "" {
	_mec_annotate, uservars("`mecuvl'") modelivs("`mecinmods'")
	local varlist "`r(annotated)'"
	}

if "`varlist'" == "" { // If empty, calculate MEs for all vars in any model
	local combo_list ""
	forvalues j = 1/`nummods' {
		local list_ivs`j' 	: list uniq list_ivs`j'
		local combo_list 	"`combo_list' `list_ivs`j''"
		}
	local list_ivs 		: list uniq combo_list
	}

else {
	forvalues j = 1/`nummods' {
		local list_ivs`j' : list varlist & list_ivs`j'
		}
	local list_ivs "`varlist'"
	}

*DV cloning lives in mec_gsem (gsem only); clone names come back in r()
local mecdv1 ""
local mecdv2 ""
	
*Each model's own stored command line, with commands
if "`commands'" != "" {
	di ""
	forvalues j = 1/`nummods' {
		local 	mec_cl`j' = itrim(trim("`cmdline`j''"))
		local 	mod`j'specs "`mec_cl`j''"
		local 	mod`j'clean = itrim("`mod`j'specs'")
		di 		as text "Model `j' (`mod`j'') is:"
		di 		as result "     `mod`j'clean'"
		}
	}
	
*listwise moved to mec_gsem with the rest of the gsem call.
	
*Combine the two stored models with the chosen engine
if "`engine'" == "gsem" {
	local g_groups ""
	local g_samp ""
	if "`groups'" != "" {
		local g_groups "groups"
		local g_samp "sampvar(`mecgsamp')"
		}
	local g_cmds ""
	if "`commands'" != ""  local g_cmds "commands"
	local g_qui ""
	if "`cmdqui'" != ""  local g_qui "quietly"
	mec_gsem `mod1' `mod2' `weightspec', /*
		*/ `g_groups' `g_samp' `g_cmds' `g_qui'
	local mecdv1 "`mec_gsem_dv1'"
	local mecdv2 "`mec_gsem_dv2'"
	}
else {
	local mecmodlist ""
	forvalues j = 1/`nummods' {
		local mecmodlist "`mecmodlist' `mod`j''"
		}
	local mecmodlist = trim("`mecmodlist'")
	if "`commands'" != "" {
		di ""
		di as text "suest2 model is: "
		di as result "    suest2 `mecmodlist', nowarn`mectopt'"
		}
	`cmdqui' suest2 `mecmodlist', nowarn`mectopt'
	}

capture estimates drop `mecalt'
est 	store `mecsys'
if "`mecunits'" != ""  local mecmdall `"`e(marginsdefault)'"'
*A heterogeneous suest2 system labels every model by equation (the specialized stripe)
if "`engine'" != "gsem" & "`e(suest2_mehetero)'" == "1"  local s2spec1 = 1

*Capture suest2's private-copy names now; labelled at end of program
local mecholdn ""
local mecholdw ""
if "`engine'" != "gsem" {
	local mecholdn `"`e(suest2_holds)'"'
	local __nh : word count `mecholdn'
	forvalues __h = 1/`__nh' {
		local __mn "suest2_model`__h'"
		local mecholdw `"`mecholdw' `e(`__mn')'"'
		}
	}
tempvar mec_sample 
*Under mi, e(sample) is unset; if/in alone defines the analysis sample
if `ismi' == 1  qui gen `mec_sample' = 1 if `mectouse'
else            qui gen `mec_sample' = 1 if e(sample) & `touse'
*Drop the observations a model cannot predict, as margins does; under ownsample, mark each one's pattern of samples
tempvar mecpat
local mecmsv ""
forvalues j = 1/`nummods' {
	local mecmsv "`mecmsv' `mod`j'samp'"
	}
if "`engine'`groups'`twopart'" == "suest2"  _mec_predok, samp(`mec_sample') sys(`mecsys') names(`mecmodlist') msamp(`mecmsv') pat(`mecpat') own(`ownsample') mi(`ismi') svy(`issvy')
*Levels and category counts are read from the estimation sample (all data if it is empty)
local meclevif "if `mec_sample' == 1"
qui count if `mec_sample' == 1
local mecNall = r(N)
if r(N) == 0  local meclevif ""

matrix 	n_mods = e(_N)
forvalues j = 1/`nummods' {
	local 	N`j' = n_mods[1,`j']
	}

*Note when the models' sample sizes differ
if "`groups'" == "" & "`twopart'" == "" {
	local mecndiff = 0
	local mecnlist ""
	forvalues j = 1/`nummods' {
		if `Nsav`j'' != `Nsav1'  local mecndiff = 1
		local mecnlist "`mecnlist' N_`mod`j''=`Nsav`j'' ;"
		}
	local mecnlist = substr(trim("`mecnlist'"), 1, length(trim("`mecnlist'")) - 2)
	if `mecndiff' == 1 {
	di ""
	if "`engine'" == "gsem" {
	di in red "Sample size varies across the models: `mecnlist'. " /*
	*/ "The results from {cmd:mecompare} will not match " /*
	*/ "those from the specified models as {cmd:mecompare} uses listwise " /*
	*/ "deletion across the models resulting in N_mecompare = `N1'"
	}
	else if "`ownsample'" != "" {
	di in red "Sample size varies across the models: `mecnlist'. With ownsample, " /*
	*/ "each model's marginal effects are averaged over its own estimation sample."
	}
	else {
	di in red "Sample size varies across the models: `mecnlist'. " /*
	*/ "The marginal effects of every model are averaged over the same " /*
	*/ "`mecNall' observations, those in any model's sample, so a model's " /*
	*/ "effects can differ from the ones it gives on its own. " /*
	*/ "Add ownsample to average each model over its own sample."
	}
	}
}

}	// End of multi-model-specific options

*twopart, expression(): each pair of models is one two-part model from here on; the other models keep their own prediction
if "`mecunits'`twopart'" != "" {
	local mectl ""
	forvalues j = 1/`nummods' {
		local mectl `"`mectl' `"`mod`j''"' `N`j'' `"`dv`j'name'"' `"`cmd`j''"' `"`list_ivs`j''"' `"`mecfull`j''"' `"`fvivs`j''"' `mod`j'cats' `"`s2spec`j''"' `mod`j'samp'"'
		}
	_mec_tpunits "`mecunits'" `"`mecmdall'"' "`mod1name'" "`mod2name'" "`rkeyD'" `"`mecexl'"' `mectl'
	}

*After svy, subpop(), the effects and the quantities taken from the data are over the subpopulation (margins alone uses the whole sample)
local mecsubspec ""
if `issvy' == 1 & `"`mecsubpop'"' != "" & !strpos(`"`marginsopt'"', "subpop(") {
	local mecsubspec `" subpop(`mecsubpop')"'
	_mec_subpop `mec_sample' `mecsubpop'
	}

*Weight for SDs/shares: mecompare's if given, else the models' own (pweight maps to aweight)
local sdwtype ""
local sdwexp ""
if "`weight'" != "" {
	local sdwtype "`weight'"
	local sdwexp "`exp'"
	}
else if "`mwexp1'" != "" {
	local sdwtype "`mwtype1'"
	local sdwexp "`mwexp1'"
	}
if "`sdwtype'" == "pweight"  local sdwtype "aweight"
local sdwspec ""
if "`sdwtype'" != "" & "`sdwexp'" != ""  local sdwspec "[`sdwtype' `sdwexp']"

*marginsopt(expression()): one quantity, one model, in place of predict(); the count resets as for predict(outcome(#))
if `"`mecexpr'"' != "" {
	if `nummods' >= 2 {
		di ""
		di as err "{opt expression()} in {opt marginsopt()} returns one quantity, " /*
		*/ "and the two-model table needs one prediction per model. Use " /*
		*/ "{opt predict()}."
		exit 198
		}
	if "`predict'" != "" {
		di ""
		di as err "{opt expression()} in {opt marginsopt()} replaces {opt predict()}; " /*
		*/ "margins accepts one or the other. Put the prediction inside the " /*
		*/ "expression, as in {opt expression(exp(predict(xb)))}."
		exit 198
		}
	local mod1cats = 1
	}

*predict(): xb/eta = linear predictor; ordered models then return one quantity, so reset the count
local predlin = 0
if "`predict'" != "" {
*	cmd`i' is built in the two-model loop only
	if `nummods' == 1 & "`cmd1'" == ""  local cmd1 = "`e(cmd)'"
	local plow = lower(strtrim("`predict'"))
	if inlist("`plow'","xb","eta")  local predlin = 1
*An outcome(#) selection is a single quantity
	local predoc = strpos("`plow'", "outcome(") > 0

*mlogit xb is one per outcome equation, not a single quantity; refuse (do not delete this block)
	local mecanymlogit = 0
	forvalues j = 1/`nummods' {
		if "`cmd`j''" == "mlogit"  local mecanymlogit = 1
		}
	if `mecanymlogit' == 1 {
		if !(`nummods' == 1 & `predoc') {
			di ""
			di as err "{opt predict()} with {cmd:mlogit} needs a single-" /*
			*/ "quantity selection: its predictions are one per outcome " /*
			*/ "category. With one model, select one, as in " /*
			*/ "{opt predict(pr outcome(2))}."
			exit 198
			}
		}
*Keyed on category counts: any one-per-category prediction is refused with several models
	local ordmod = 0
	forvalues j = 1/`nummods' {
		if "`mod`j'cats'" != "" {
			if `mod`j'cats' > 1  local ordmod = 1
			}
		}
	if `predlin' == 0 & `ordmod' == 1 {
		if !(`nummods' == 1 & `predoc') {
			di ""
			di as err "With a multi-category outcome model {opt predict()} " /*
			*/ "accepts {opt xb} or {opt eta} (the linear predictor); other " /*
			*/ "predictions are one per outcome category. With one model, " /*
			*/ "a single category may be selected, as in " /*
			*/ "{opt predict(pr outcome(2))}."
			exit 198
			}
		}

*	the linear predictor is a single quantity per equation
	if `predlin' == 1 {
		forvalues j = 1/`nummods' {
			local mod`j'cats = 1
			}
		}
*so is an outcome(#) selection on the one-model path.
	if `nummods' == 1 & `predoc' {
		local mod1cats = 1
		}
	}

*rratios: a linear predictor can be zero or negative, so it has no ratio
if "`rratios'" != "" & `predlin' == 1 {
	di as err "{opt rratios} needs predictions that are positive; {opt predict(`predict')} " /*
	*/ "is the linear predictor, which can be zero or negative."
	exit 198
	}

*Parse and validate by()/over()
if "`by'" != "" & "`over'" != "" {
	di ""
	di as err "{opt by()} and {opt over()} cannot be specified together."
	exit 198
	}
if "`by'`over'" != "" {
	if "`groups'" != "" {
		di ""
		di as err "{opt by()}/{opt over()} cannot be combined with {opt groups}."
		exit 198
		}
	local byvars ""
	if "`by'" != "" {
		local botype "by"
		local byvars "`by'"
		}
	else {
		local botype "over"
		local byvars "`over'"
		}
	*A prefix on a by()/over() variable must agree with the model(s); the bare name is kept
	local mecallivs "`clean_list1b'"
	forvalues j = 1/`nummods' {
		local mecallivs "`mecallivs' `fvivs`j''"
		}
	_mec_annotate, uservars("`byvars'") modelivs("`mecallivs'")
	local byvars ""
	foreach mectk in `r(annotated)' {
		local mectkb = regexr("`mectk'", "^i(b[0-9]+|bn)?\.", "")
		local byvars "`byvars' `mectkb'"
		}
	local byvars = trim(itrim("`byvars'"))
	local byuniq : list uniq byvars
	if `: word count `byuniq'' != `: word count `byvars'' {
		di ""
		di as err "A variable is named twice in {opt `botype'()}."
		exit 198
		}
*Every by()/over() variable must be a nominal (i.) predictor in the model(s)
	local chkmods "`mecallivs'"
*Test the factor term itself (ib2.var and ibn.var are categorical too)
	local chkmods : subinstr local chkmods "#" " ", all
	local nbyvars : word count `byvars'
	forvalues bk = 1/`nbyvars' {
		local byv_`bk' : word `bk' of `byvars'
		local bofound = 0
		foreach mectk of local chkmods {
			local mecbase = regexr("`mectk'","^i(b[0-9]+|bn)?\.","")
			if "`mecbase'" != "`mectk'" & "`mecbase'" == "`byv_`bk''"  local bofound = 1
			}
		if `bofound' == 0 {
			di ""
			di as err "Variable {bf:`byv_`bk''} was not found as a nominal (i.) " /*
			*/ "predictor in the model(s). {opt `botype'()} requires a nominal " /*
			*/ "variable entered with the i. prefix in the model(s)."
			exit 198
			}
		qui levelsof `byv_`bk'' `meclevif', local(bylev_`bk')
		local bylabn_`bk' : value label `byv_`bk''
		}
*A focal variable in by(): its own by() token is dropped from its own at() (below); say so once
	if "`by'" != "" {
		foreach mectk of local list_ivs {
			local mectkb = regexr("`mectk'", "^(c|i(b[0-9]+|bn)?)\.", "")
			if `: list posof "`mectkb'" in byvars' > 0 {
				di ""
				di as text "Note: {bf:`mectkb'} is both a focal and a {opt by()} " /*
				*/ "variable. The {opt by()} level does not apply to its own " /*
				*/ "marginal effect, so those rows repeat across the levels of " /*
				*/ "{bf:`mectkb'}."
				}
			}
		}
	}

*Value lists: refused with over() and groups; the listed covariate is neither focal nor the by() variable
if "`covlistvar'`stlistvar'" != "" {
	if "`over'" != "" {
		di ""
		di as err "A value list in {opt covariates()} or {opt start()} is a " /*
		*/ "counterfactual and cannot be combined with {opt over()}, which " /*
		*/ "splits the sample. Use {opt by()} or drop the list."
		exit 198
		}
	if "`groups'" != "" {
		di ""
		di as err "A value list in {opt covariates()} or {opt start()} cannot " /*
		*/ "be combined with {opt groups}."
		exit 198
		}
	}
if "`covlistvar'" != "" {
	local covinby : list posof "`covlistvar'" in byvars
	if `covinby' > 0 {
		di ""
		di as err "{bf:`covlistvar'} carries a value list in {opt covariates()} " /*
		*/ "and is also a {opt by()} variable. Use one or the other."
		exit 198
		}
	}
*covariates() may not name a focal variable, as a fixed value or as a list
local covnames "`covlistvar'"
foreach mectk of local covariates {
	local meceq = strpos("`mectk'", "=")
	if `meceq' {
		local mecfx = substr("`mectk'", 1, `meceq' - 1)
		local covnames "`covnames' `mecfx'"
		}
	}
foreach mectk of local list_ivs {
	local mectkb = regexr("`mectk'", "^(c|i(b[0-9]+|bn)?)\.", "")
	if `: list posof "`mectkb'" in covnames' > 0 {
		di ""
		di as err "{bf:`mectkb'} is in {opt covariates()} but is a focal " /*
		*/ "variable (every model predictor is focal when no {it:varlist} is " /*
		*/ "given). A focal variable is not held fixed; a continuous focal " /*
		*/ "variable takes its start value from {opt start()}."
		exit 198
		}
	}

*Cells: by() levels x covariates() list values; one cell with an empty assignment otherwise
local nbocells = 1
local boat_1 ""
local bolabc_1 ""
local boclnc_1 ""
if "`by'`covlistvar'" != "" {
*Dimensions in order: each by() variable, then the covariates() list; first outermost
	local ndim = 0
	if "`by'" != "" {
		forvalues bk = 1/`nbyvars' {
			local ++ndim
			local dimvar_`ndim' "`byv_`bk''"
			local dimlev_`ndim' "`bylev_`bk''"
			local dimlab_`ndim' "`bylabn_`bk''"
			local dimkind_`ndim' "by"
			}
		}
	if "`covlistvar'" != "" {
		local ++ndim
		local dimvar_`ndim' "`covlistvar'"
		local dimlev_`ndim' "`covlistvals'"
		local dimlab_`ndim' ""
		local dimkind_`ndim' "cov"
		}
*Grow the cell list one dimension at a time
	forvalues dk = 1/`ndim' {
		local newn = 0
		forvalues c = 1/`nbocells' {
			foreach lv of local dimlev_`dk' {
				local ++newn
				local boatN_`newn' = trim("`boat_`c'' `dimvar_`dk''=`lv'")
				if "`dimlab_`dk''" != "" {
					local tmplab : label `dimlab_`dk'' `lv'
					}
				else if "`dimkind_`dk''" == "cov"  local tmplab "`dimvar_`dk''=`lv'"
				else  local tmplab "`dimvar_`dk''=`lv'"
				local bolabcN_`newn' = trim("`bolabc_`c'' `tmplab'")
				local lvtok = strtoname("`dimvar_`dk''_`lv'")
				if "`boclnc_`c''" == ""  local boclncN_`newn' "`lvtok'"
				else  local boclncN_`newn' "`boclnc_`c''_`lvtok'"
				}
			}
		local nbocells = `newn'
		forvalues c = 1/`nbocells' {
			local boat_`c' "`boatN_`c''"
			local bolabc_`c' "`bolabcN_`c''"
			local boclnc_`c' "`boclncN_`c''"
			}
		}
	}

****************************************************************************
// Set the margins specification and estimate predictions with margins 
*Set values of covariates if requested (atmeans set later on the margins call)
if "`covariates'" != "" {
	local covspec = subinword("`covariates'", "atmeans", " ", .)
	}
else {
	local covspec " "
	}

*Every focal variable must be a predictor in at least one model
local mecbadv ""
foreach mectk of local list_ivs {
	local mecfound = 0
	foreach mecm of local mecinmods {
		if "`mecm'" == "`mectk'"  local mecfound = 1
		}
	if `mecfound' == 0  local mecbadv "`mecbadv' `mectk'"
	}
if "`mecbadv'" != "" {
	di ""
	local mecinmods : list uniq mecinmods	// dedupe/clean for the message
	di as err "{bf:`mecbadv'} is not a predictor in the model(s) given in " /*
	*/ "{opt models( )}. {cmd:mecompare} calculates marginal effects only " /*
	*/ "for variables in the model(s); the predictors available are: " /*
	*/ "{it:`mecinmods'}."
	exit 111
	}

*Refuse only an at() mixing variables a model has and lacks, or a fixed/grouping variable absent from one model
local s2specany = 0
forvalues j = 1/`nummods' {
	if "`s2spec`j''" != "" {
		if `s2spec`j'' == 1  local s2specany = 1
		}
	}
local mecbothtxt "BOTH"
local mecbothtail "both"
local mecnotetxt "both models; its marginal effect is shown only for the model that contains it, and no cross-model difference is reported for it."
if `nummods' >= 3 {
	local mecbothtxt "EVERY ONE of the"
	local mecbothtail "all of them"
	local mecnotetxt "all the models; its marginal effect is shown only for the model(s) that contain it."
	}
if `s2specany' == 1 {
	local mecnotboth ""
	foreach mectk of local list_ivs {
		local inall = 1
		forvalues j = 1/`nummods' {
			local inj = 0
			foreach mecm of local mecfull`j' {
				if "`mecm'" == "`mectk'"  local inj = 1
				}
			if `inj' == 0  local inall = 0
			}
		if `nummods' >= 2 & `inall' == 0 ///
			local mecnotboth "`mecnotboth' `mectk'"
		}
	*covariates()/by()/over() variables ride inside every at()
	local mecfixvars ""
	foreach mectk of local covspec {
		local meceq = strpos("`mectk'", "=")
		if `meceq' {
			local mecfx = substr("`mectk'", 1, `meceq' - 1)
			local mecfixvars "`mecfixvars' `mecfx'"
			}
		}
	if "`byvars'" != ""  local mecfixvars "`mecfixvars' `byvars'"
	if "`covlistvar'" != ""  local mecfixvars "`mecfixvars' `covlistvar'"
	local mecfixnotboth ""
	foreach mectk of local mecfixvars {
		*Compare base-stripped names on both sides
		local mectkb = subinstr("`mectk'", "i.", "", .)
		local mectkb = subinstr("`mectkb'", "c.", "", .)
		local inall = 1
		forvalues j = 1/`nummods' {
			local inj = 0
			foreach mecm of local mecfull`j' {
				local mecmb = regexr("`mecm'","^i(b[0-9]+|bn)?\.","")
				if "`mecmb'" == "`mectkb'"  local inj = 1
				}
			if `inj' == 0  local inall = 0
			}
		if `nummods' >= 2 & `inall' == 0 ///
			local mecfixnotboth "`mecfixnotboth' `mectk'"
		}
	if "`mecfixnotboth'" != "" {
		di ""
		di as err "{bf:`mecfixnotboth'} is fixed by " /*
		*/ "{opt covariates()}/{opt by()}/{opt over()} but is not a " /*
		*/ "predictor in `mecbothtxt' models. For {cmd:`cmd1'} models every " /*
		*/ "fixed or grouping variable must appear in `mecbothtail'."
		exit 111
		}
	if "`mecnotboth'" != "" & trim("`mecfixvars'") != "" {
		di ""
		di as err "{bf:`mecnotboth'} is not a predictor in `mecbothtxt' models. " /*
		*/ "For {cmd:`cmd1'} models this comparison is supported, but not " /*
		*/ "combined with {opt covariates()}, {opt by()}, or {opt over()}: " /*
		*/ "the fixed values cannot be applied inside the model that lacks " /*
		*/ "{bf:`mecnotboth'}."
		di as err "Drop those options, or refit the models with the same " /*
		*/ "predictors."
		exit 111
		}
	if "`mecnotboth'" != "" {
		local mecnb = trim("`mecnotboth'")
		if wordcount("`mecnb'") == wordcount("`list_ivs'") {
			di ""
			di as err "None of the requested variables ({bf:`mecnb'}) is a " /*
			*/ "predictor in `mecbothtxt' models, so there is no cross-model " /*
			*/ "comparison to make. Run the model that contains them " /*
			*/ "alone instead."
			exit 111
			}
		di ""
		di as text "Note: {bf:`mecnotboth'} is not a predictor in `mecnotetxt'"
		}
	}

foreach var in `list_ivs' {		
	fvexpand `var'
	local numcategs : word count `r(varlist)' 
		if `numcategs' == 1 {
			local 	contvars "`contvars' `var'"		
			}
		}
*amount((a b ...)): the variable is repeated once per amount, each copy with one amount and its own rows
local mecnvars : word count `list_ivs'
_mec_amtlist, amount(`amount') ivs(`list_ivs') cont(`contvars') stlist(`stlistvar') end(`end')
if `"`cochange'"' != "" {
	local mecml ""
	forvalues j = 1/`nummods' {
		local mecml "`mecml'|`list_ivs`j''"
		}
	_mec_cocheck, ivs(`list_ivs') mods(`mecml') amount(`amount') by(`byvars') mcomp(`mcmeth') stlist(`stlistvar') enlist(`enlistvar') `groupsd' `pwcompare'
	}
local cnum = 1 	
local numamounts : word count `amount'
local numcontvars : word count `contvars'
if `numamounts' > 1 & `numamounts' != `numcontvars' {
	di as err "Incorrect specification in {opt amount( )} option. Either " /*
	*/ "specify only one amount which is used for all of the continuous " /*
	*/ "independent variables or specify an equal number of amounts as " /*
	*/ "continuous variables. There are `numcontvars' continuous variables: " /*
	*/ "{it:`contvars'} -- but `numamounts' amounts specified in {opt amount( )}"
	exit 198
	}

local mrgspec " "	
local numvars : word count `list_ivs'

forvalues i = 1/`numvars' {

	local 	v : word `i' of `list_ivs'
*	The variable's position in its own list; keys the per-variable macros
	local 	vnum = `i'
	fvexpand `v' `meclevif'
	local 	numcats : word count `r(varlist)' 
	local 	vbase = regexr("`v'", "^(c|i(b[0-9]+|bn)?)\.", "")
	if "`stlistvar'" != "" & "`vbase'" == "`stlistvar'" & `numcats' != 1 {
		di ""
		di as err "{bf:`stlistvar'} carries a value list in {opt start()} but is " /*
		*/ "not a continuous focal variable. {opt start()} lists apply to " /*
		*/ "continuous variables; a nominal moderator takes {opt by()}."
		exit 198
		}

*A factor needs two levels in the estimation sample; count==0 means the sample could not be read, so proceed
	local mecfvbase = regexr("`v'", "^(i(b[0-9]+|bn)?|[0-9]+(b|bn|o))\.", "")
	if "`mecfvbase'" != "`v'" {
		capture qui levelsof `mecfvbase' if `mec_sample' == 1, local(meconelv)
		if _rc == 0 {
			local mecnlev : word count `meconelv'
			if `mecnlev' == 1 {
				di ""
				di as err "{bf:`mecfvbase'} has only one level in the " /*
				*/ "estimation sample, so it has no contrast to " /*
				*/ "compare. {cmd:mecompare} needs a factor variable " /*
				*/ "to have at least two levels. Check any {cmd:if} " /*
				*/ "condition and the samples of the models given in " /*
				*/ "{opt models( )}."
				exit 198
				}
			}
		}

// Continuous IVs //
if `numcats' == 1 {

	if `numamounts' == 0 {		// default to 1
		local amount`cnum' "one"
		}	
	if `numamounts' == 1 {
		local amount`cnum' : word 1 of `amount' 
		}
	if `numamounts' > 1 {
		local amount`cnum' : word `cnum' of `amount' 
		}
	
	*accept amount keywords case-insensitively (SD=sd; 2sd/2SD=twosd)
	local amount`cnum' = lower("`amount`cnum''")
	if "`amount`cnum''" == "2sd" local amount`cnum' = "twosd"
	*p#-p#: from one percentile to another, on the trimrange path (trimrange is p5-p95)
	local trimlo`i' = 5
	local trimhi`i' = 95
	if ustrregexm("`amount`cnum''", "^p([0-9]*[.]?[0-9]+)-p([0-9]*[.]?[0-9]+)$") {
		local trimlo`i' = ustrregexs(1)
		local trimhi`i' = ustrregexs(2)
		if !(`trimlo`i'' > 0 & `trimlo`i'' < `trimhi`i'' & `trimhi`i'' < 100) {
			di as err "{opt amount(`amount`cnum'')}: the two percentiles must lie between " /*
			*/ "0 and 100, the first below the second, e.g. {opt amount(p10-p90)}."
			exit 198
			}
		local amount`cnum' "trimrange"
		}
	
	*need to remove = so that, e.g. age=50 and age = 50 are treated same
	local start 		= subinstr("`start'", "=", " ", .) 
	*Exact token match when reading start() values
	local hasiv 		: list posof "`v'" in start
	local hasatmeans 	: list posof "atmeans" in start
	*end(): the change runs from the start() value to the end() value; amount() and centering do not apply
	local end = subinstr("`end'", "=", " ", .)
	local hasend : list posof "`v'" in end
	local hasendl`i' = ("`enlistvar'" != "" & "`enlistvar'" == "`v'")

	*rate/slope/dydx: tiny centered step h; ME divided by h below to approximate the derivative
	local israte`i' = 0
	local istwosd`i' = 0
	local istrim`i' = 0
	local isrange`i' = 0
	local preset`i' = 0
	local isgroupsd`i' = 0
	if `hasend' > 0 | `hasendl`i'' == 1 {
		local preset`i' = 1
		if `hasend' > 0 {
			local whereval = `hasiv' + 1
			local startnum : word `whereval' of `start'
			local whereend = `hasend' + 1
			local endnum : word `whereend' of `end'
			local startval "`v'=`startnum'"
			local endval   "`v'=`endnum'"
			}
		}
	else if inlist("`amount`cnum''", "rate", "slope", "dydx") {
		local israte`i' = 1
		local preset`i' = 1
		_mec_misum `v' if `mec_sample' == 1, mi(`ismi') wspec(`sdwspec')
		local rmax = r(max)
		local rmin = r(min)
		local rmean = r(mean)
		local rateh`i' = (`rmax' - `rmin') / 1000
		local rh2 = `rateh`i'' / 2
		if `hasiv' == 0 & `hasatmeans' == 0 {
			local startval "`v'=gen(`v' - `rh2')"
			local endval   "`v'=gen(`v' + `rh2')"
			}
		else if `hasiv' == 0 & `hasatmeans' != 0 {
			local rsa = `rmean' - `rh2'
			local rea = `rmean' + `rh2'
			local startval "`v'=`rsa'"
			local endval   "`v'=`rea'"
			}
		else {
			local wherevar : list posof "`v'" in start
			local whereval = `wherevar' + 1
			local startnum : word `whereval' of `start'
			local rsa = `startnum' - `rh2'
			local rea = `startnum' + `rh2'
			local startval "`v'=`rsa'"
			local endval   "`v'=`rea'"
			}
		}
	else if "`amount`cnum''" == "twosd" {
		local istwosd`i' = 1
		if "`centered'" == "" local warn_twosd = 1
		_mec_misum `v' if `mec_sample' == 1, mi(`ismi') wspec(`sdwspec')
		local amount`cnum' = 2 * r(sd)
		}
	else if "`amount`cnum''" == "trimrange" {
		local istrim`i' = 1
		local preset`i' = 1
		_mec_mipct `v' if `mec_sample' == 1, p(`trimlo`i'' `trimhi`i'') mi(`ismi') wspec(`sdwspec')
		local p5 = r(r1)
		local p95 = r(r2)
		local startval "`v'=`p5'"
		local endval   "`v'=`p95'"
		}
	else if "`amount`cnum''" == "range" {
		local isrange`i' = 1
		local preset`i' = 1
		_mec_misum `v' if `mec_sample' == 1, mi(`ismi') wspec(`sdwspec')
		local rmin = r(min)
		local rmax = r(max)
		local startval "`v'=`rmin'"
		local endval   "`v'=`rmax'"
		}
	else if "`groups'" != "" & "`groupsd'" != "" & "`amount`cnum''" == "sd" {
		*groupsd: each group uses its own SD and mean; two at() per group
		local isgroupsd`i' = 1
		local preset`i' = 1
		local gsd_atspec`i' ""
		forvalues j = 1/`nummods' {
			qui sum `v' if `mecgsamp' == `j'
			local gsdj = r(sd)
			local gmnj = r(mean)
			local ghj = `gsdj' / 2
			if `hasiv' == 0 & `hasatmeans' == 0 {
				if "`centered'" != "" {
					local gsdaA "`v'=gen(`v' - `ghj')"
					local gsdaB "`v'=gen(`v' + `ghj')"
					}
				else {
					local gsdaA "`v'=gen(`v')"
					local gsdaB "`v'=gen(`v' + `gsdj')"
					}
				}
			else if `hasiv' == 0 & `hasatmeans' != 0 {
				if "`centered'" != "" {
					local sj = `gmnj' - `ghj'
					local ej = `gmnj' + `ghj'
					}
				else {
					local sj = `gmnj'
					local ej = `gmnj' + `gsdj'
					}
				local gsdaA "`v'=`sj'"
				local gsdaB "`v'=`ej'"
				}
			else {
				local wherevar : list posof "`v'" in start
				local whereval = `wherevar' + 1
				local startnum : word `whereval' of `start'
				if "`centered'" != "" {
					local sj = `startnum' - `ghj'
					local ej = `startnum' + `ghj'
					}
				else {
					local sj = `startnum'
					local ej = `startnum' + `gsdj'
					}
				local gsdaA "`v'=`sj'"
				local gsdaB "`v'=`ej'"
				}
			if `j' > 1  local gsd_atspec`i' "`gsd_atspec`i'' "
			local gsd_atspec`i' "`gsd_atspec`i''at(`covspec' `gsdaA') at(`covspec' `gsdaB')"
			}
		}
		
	if `hasiv' == 0  & `hasatmeans' == 0 & `preset`i'' == 0 {	// as observed
		if "`amount`cnum''" == "sd" {
			_mec_misum `v' if `mec_sample' == 1, mi(`ismi') wspec(`sdwspec')
			local sd = r(sd)
			local halfsd = `sd' / 2
			}
		_mec_atvals, var(`v') amount("`amount`cnum''") /*
			*/ sd("`sd'") halfsd("`halfsd'") `centered'
		local startval "`r(startval)'"
		local endval   "`r(endval)'"
		}
	
	if `hasiv' == 0 & `hasatmeans' != 0 & `preset`i'' == 0 {	// start at mean
		_mec_misum `v' if `mec_sample' == 1, mi(`ismi') wspec(`sdwspec')
		local meanv = r(mean)
		local sd = r(sd)
		local halfsd = `sd' / 2
		_mec_atvals, var(`v') amount("`amount`cnum''") base(`meanv') /*
			*/ sd("`sd'") halfsd("`halfsd'") `centered'
		local startval "`r(startval)'"
		local endval   "`r(endval)'"
		}
	
	if `hasiv'!= 0 & `preset`i'' == 0 {	// start at a specified value
		local wherevar : list posof "`v'" in start
		local whereval = `wherevar' + 1
		local startnum : word `whereval' of `start'
		_mec_misum `v' if `mec_sample' == 1, mi(`ismi') wspec(`sdwspec')
		local sd = r(sd)
		local halfsd = `sd' / 2
		_mec_atvals, var(`v') amount("`amount`cnum''") base(`startnum') /*
			*/ sd("`sd'") halfsd("`halfsd'") `centered'
		local startval "`r(startval)'"
		local endval   "`r(endval)'"
		}
	*start() value list: one (start, end) pair per base; every other variable has one pair
	local nsl`i' = 1
	local startval_1 "`startval'"
	local endval_1 "`endval'"
	if "`stlistvar'" != "" & "`vbase'" == "`stlistvar'" {
		if `istrim`i'' == 1 | `isrange`i'' == 1 | `isgroupsd`i'' == 1 {
			di ""
			di as err "A value list in {opt start()} cannot be combined with " /*
			*/ "{opt amount(trimrange)}, {opt amount(p#-p#)}, {opt amount(range)} or {opt groupsd}."
			exit 198
			}
		local stlistseen = 1
		local nsl`i' = `nstlist'
		if `israte`i'' == 0 {
			_mec_misum `v' if `mec_sample' == 1, mi(`ismi') wspec(`sdwspec')
			local sd = r(sd)
			local halfsd = `sd' / 2
			}
		forvalues ks = 1/`nstlist' {
			local sbk : word `ks' of `stlistvals'
			if `hasendl`i'' == 1 {
				local ebk : word `ks' of `enlistvals'
				local startval_`ks' "`v'=`sbk'"
				local endval_`ks'   "`v'=`ebk'"
				}
			else if `israte`i'' == 1 {
				local rsa = `sbk' - `rh2'
				local rea = `sbk' + `rh2'
				local startval_`ks' "`v'=`rsa'"
				local endval_`ks'   "`v'=`rea'"
				}
			else {
				_mec_atvals, var(`v') amount("`amount`cnum''") base(`sbk') /*
					*/ sd("`sd'") halfsd("`halfsd'") `centered'
				local startval_`ks' "`r(startval)'"
				local endval_`ks'   "`r(endval)'"
				}
			}
		}
	*Set labels for table
	if "`centered'" != "" {
		local centerlab " (centered)"
		}
	if "`centered'" == "" {
		local centerlab " (uncentered)"
		}
	if `hasend' > 0 {
		local change`vnum' "`v' `startnum' to `endnum'"
		}
	else if `hasendl`i'' == 1 {
		local change`vnum' "`v'"
		}
	else if `isrange`i'' == 1 {
		local change`vnum' "`v' (min-max)"
		}
	else if `istrim`i'' == 1 {
		local change`vnum' "`v' (`trimlo`i''-`trimhi`i''%)"
		}
	else if `israte`i'' == 1 {
		local change`vnum' "`v' (rate)"
		}
	else if `istwosd`i'' == 1 {
		local change`vnum' "`v' + 2SD`centerlab'"
		}
	else if "`amount`cnum''" == "one" {
		local change`vnum' "`v' + 1`centerlab'"
		}
	else if "`amount`cnum''" == "sd" {
		local change`vnum' "`v' + SD`centerlab'"
		}
	else {
		local change`vnum' "`v' + `amount`cnum''`centerlab'"
		}	
	if `isgroupsd`i'' == 1 {
		local mspec`i' "`gsd_atspec`i''"
		}
	else {	// one (start, end) pair per cell and per start() base; cells outer
		local mspec`i' ""
		forvalues bc = 1/`nbocells' {
			forvalues ks = 1/`nsl`i'' {
				local mspec`i' "`mspec`i'' at(`covspec' `boat_`bc'' `startval_`ks'') at(`covspec' `boat_`bc'' `endval_`ks'')"
				}
			}
		}
	local ccS`i' "`startval_1'"
	local ccE`i' "`endval_1'"
	local ccL`i' "`change`vnum''"
	local 	++cnum	
	}	

*Binary vars use at() so predictions stay separate when continuous vars are also specified
if `numcats' == 2 {
	local 	fv = strpos("`v'", ".") + 1 	// find where . is
	local 	varname = substr("`v'",`fv',.) 	// strip fv prefix
	qui 	levelsof `varname' `meclevif', local(levels)
	local 	lbe : value label `varname'
	local 	numlbe = strlen("`lbe'")	// store whether value labels exist
	local 	catsnom = "`r(levels)'"
	local mspec`i' ""	// one at() per cell (by() level x covariates() value); a focal by() variable's own token is dropped
	forvalues bc = 1/`nbocells' {
		local boatv = trim(regexr(" `boat_`bc''", " `varname'=[^ ]+", ""))
		local mspec`i' "`mspec`i'' at(`covspec' `boatv' `varname'=(`catsnom'))"
		}
	
	local totcats : word count `levels'
	forvalues h = 1/`totcats' {
		local q : word `h' of `levels'
		local q`h' = `q'
		if `numlbe' == 0 {
			local c`h' = `q'	// store category # if no value label
			}
		else {
			local tempc`h' : label `lbe' `q'
			local numtempc`h' = strlen("`tempc`h''")
			local c`h' "`tempc`h''"
		}
	}
	_mec_fit `rcs' "" `"`c2'"' " - " `"`c1'"'
	local change`vnum' `"`r(lab)'"'
	local cfa`vnum' `"`c2'"'
	local cfb`vnum' `"`c1'"'
}

*Nominal vars (3+ categories)
if `numcats' >= 3 {
	qui 	fvexpand `v' `meclevif'
*Read the base level from the #b. token
	local 	fvlist "`r(varlist)'"
	local 	basenum ""
	foreach mectk of local fvlist {
		if regexm("`mectk'","^([0-9]+)b\.")  local basenum = regexs(1)
		}
	if "`basenum'" == "" {		// ibn. (no base): use the first level
		local mectk : word 1 of `fvlist'
		if regexm("`mectk'", "^([0-9]+)")  local basenum = regexs(1)
		}
	local 	fv = strpos("`v'", ".") + 1 	// find where . is
	local 	varname = substr("`v'",`fv',.) 	// strip fv prefix
	qui 	levelsof `varname' `meclevif', local(levels)
	local 	lbe : value label `varname'
	local 	numlbe = strlen("`lbe'")	// store whether value labels exist	
	local 	catsnom = "`r(levels)'"
	local 	catsnob = subinstr("`catsnom'", "`basenum'", "", 1) // remove base	
	local 	catspred = "`basenum' `catsnob'" // make base 1st prediction
	local mspec`i' ""	// one at() per cell (by() level x covariates() value); a focal by() variable's own token is dropped
	forvalues bc = 1/`nbocells' {
		local boatv = trim(regexr(" `boat_`bc''", " `varname'=[^ ]+", ""))
		local mspec`i' "`mspec`i'' at(`covspec' `boatv' `varname'=(`catspred'))"
		}
	
	local totcats : word count `catspred'
	forvalues h = 1/`totcats' {
		local q : word `h' of `catspred'
		local q`h' = `q'
		if `numlbe' == 0 {
			local c`h' = `q'	// store category # if no value label
			}		
		else {
			local tempc`h' : label `lbe' `q'
			local numtempc`h' = strlen("`tempc`h''")
			local c`h' = substr("`tempc`h''",1,10) // truncate value label
			}
		local cf`h' `"`tempc`h''"'
		if `numlbe' == 0  local cf`h' "`q'"
		local change`vnum'_`h' "`c`h'' - `c1'"	
		}

	*Contrast list for this nominal var: default = each level vs base; pwcompare = all pairs
	forvalues p = 1/`totcats' {			// value -> position + label lookups
		local vp : word `p' of `catspred'
		local atpos_`vp' = `p'
		local labof_`vp' "`c`p''"
		local labf_`vp' `"`cf`p''"'
		}
	if "`meinequality'" != "" | "`totalme'" != "" {	// store level positions + shares
		local mcineqL_`vnum' = `totcats'	// (weighted ME inequality needs all
		foreach vp of local levels {		// pairs + proportions, regardless of the pwcompare option).
			local mcineqpos_`vnum'_`vp' = `atpos_`vp''
			}
*Level shares from _mec_share over the analysis sample (each model's own sample under groups)
		forvalues mm = 1/`nummods' {
			local psamp`mm' "`mec_sample' == 1"
			if "`groups'" != ""  local psamp`mm' "`mec_sample' == 1 & `mecgsamp' == `mm'"
			if "`ownsample'" != ""  local psamp`mm' "`mec_sample' == 1 & `mod`mm'samp' == 1"
			}
		*Shares = aweighted mean of a level indicator; same weight as the SDs
		forvalues mm = 1/`nummods' {
			foreach vp of local levels {
				mec_share `varname' if `psamp`mm'', level(`vp') /*
					*/ mi(`ismi') wspec(`sdwspec')
				local mcineqn`mm'_`vnum'_`vp' = r(share)
				}
			local mcineqN`mm'_`vnum' = 1
			}
		}
	if "`pwcompare'" != "" {			// all pairs, ordered lower-then-higher
		local nc = 0
		local nlv : word count `levels'
		forvalues li = 1/`nlv' {
			local lov : word `li' of `levels'
			local hstart = `li' + 1
			forvalues hj = `hstart'/`nlv' {
				local hiv : word `hj' of `levels'
				local ++nc
				local mcctrlo_`vnum'_`nc' = `atpos_`lov''
				local mcctrhi_`vnum'_`nc' = `atpos_`hiv''
				local mcctrlab_`vnum'_`nc' "`labof_`hiv'' - `labof_`lov''"
				local mcfa_`vnum'_`nc' `"`labf_`hiv''"'
				local mcfb_`vnum'_`nc' `"`labf_`lov''"'
				}
			}
		local mcncontr_`vnum' = `nc'
		}
	else {						// default: each non-base level vs the base
		local nc = `totcats' - 1
		forvalues cc = 1/`nc' {
			local hh = `cc' + 1
			local mcctrlo_`vnum'_`cc' = 1
			local mcctrhi_`vnum'_`cc' = `hh'
			local mcctrlab_`vnum'_`cc' "`change`vnum'_`hh''"
			local mcfa_`vnum'_`cc' `"`cf`hh''"'
			local mcfb_`vnum'_`cc' `"`cf1'"'
			}
		local mcncontr_`vnum' = `nc'
		}
	}
if `"`cochange'"' != "" & `numcats' > 1  _mec_conom `varname' `i', levels(`levels') start(`start') end(`end')
local mrgspec "`mrgspec' `mspec`i''" 	
}	
*cochange(): the focal rows, then one at() pair per cell moving it and its co-change variables, read as one continuous variable
if `"`cochange'"' != "" {
	forvalues q = 1/`numvars' {
		local cca "`cca' `ccS`q''"
		local ccb "`ccb' `ccE`q''"
		local ccnote "`ccnote'`ccsep'`ccL`q''"
		local ccsep "; "
		}
	local mrgspec " `mspec1'"
	forvalues bc = 1/`nbocells' {
		local mrgspec "`mrgspec' at(`covspec' `boat_`bc'' `cca') at(`covspec' `boat_`bc'' `ccb')"
		}
	local list_ivs : word 1 of `list_ivs'
	local change2 = regexr("`list_ivs'", "^(c|i(b[0-9]+|bn)?)\.", "") + " with co-change"
	local list_ivs "`list_ivs' cochange"
	local numvars = 2
	local mecnvars = 1
	local nsl2 = 1
	local israte2 = 0
	local isgroupsd2 ""
	local amtag2 ""
	}
if "`stlistvar'" != "" & `stlistseen' == 0 {
	di ""
	di as err "{bf:`stlistvar'} carries a value list in {opt start()} but is not " /*
	*/ "in the {it:varlist}. {opt start()} sets where a focal variable starts."
	exit 198
	}

*Add atmeans for covariates if requested
local hasatmeans : list posof "atmeans" in covariates	// v0.2.46: exact
if "`covariates'" != "" & `hasatmeans' != 0 {
	local atmeans "atmeans"
	}
else {
	local atmeans " "
	}
	
*over the group sample variable when groups
if "`groups'" != "" {
	local overspec "over(`mecgsamp')"
	}
else if "`over'" != "" {
	local overspec "over(`byvars')"
	}
else if "`ownsample'" != "" {
	local overspec "over(`mecpat')"
	}
else {
	local overspec " "
	}
	
// Calculate the predictions with margins //
*One model: native xb; two models under gsem: eta with named equations
if "`predict'" != "" {
	if `nummods' == 1 {
		if `predlin' == 1  local predspec "predict(xb)"
		else               local predspec "predict(`predict')"
		}
	else if "`engine'" == "gsem" {
*Address the equation names mec_gsem returns (clones under a repeated DV)
		local gdv1 "`dv1'"
		local gdv2 "`dv2'"
		if "`mecdv1'" != ""  local gdv1 "`mecdv1'"
		if "`mecdv2'" != ""  local gdv2 "`mecdv2'"
		local predspec "predict(eta outcome(`gdv1')) predict(eta outcome(`gdv2'))"
		}
	else {
*Under suest2 each model keeps its own prediction names; one selector per model
		local predspec ""
		forvalues j = 1/`nummods' {
			if `predlin' == 1  local predspec "`predspec' predict(model(`mod`j'') xb)"
			else               local predspec "`predspec' predict(model(`mod`j'') `predict')"
			}
		}
	}

*twopart, expression(): a two-part prediction for each pair, a formula's for each formula model, the others their default
if "`mecunits'" != ""  local predspec `"`mectpps'"'
if "`mecex'" != "" & `nummods' == 1  _mec_exone `"`mecexl'"' "`cmdqui'" "`commands'" `ismi' "`mod1'" "`mod1lab'"
*time(): one model also goes through suest2; stcox and streg rows on the probability of the event by the time
if "`time'" != ""  _mec_timepred `time' `nummods' "`cmdqui'" "`commands'" "`mectst'" `mod1' `mecmodlist'

*predict() and mimarginsspec are alternatives; user's when given, predict(default) otherwise
if `ismi' == 1 {
	if `"`predict'`mecexpr'`time'"' != "" {
		local mimarginsspec "errorok esampvaryok"
		}
	else {
		local mimarginsspec "predict(default) errorok esampvaryok"
		}
	}

if "`commands'" != "" {		// show command line if requested
	di ""
	di as text "margins command is: "
	di as result `"    `marginscmd' `if' `in', `mrgspec' `predspec' `mimarginsspec' `overspec' `atmeans'`mecsubspec' `marginsopt'`mecnoec' post"'
	}

tempname mecVs
capture matrix `mecVs' = e(V)
`cmdqui'	`marginscmd' `if' `in', `mrgspec' `predspec' `mimarginsspec' /*
		*/ `overspec' `atmeans'`mecsubspec' `marginsopt'`mecnoec' post  
_mec_vfix `mecVs'
*The stripe margins posted decides the crosswalk: each model labelled by equation, or by _predict
if "`engine'" != "gsem" {
	local mecceq : coleq e(b)
	local s2spec1 : list mod1 in mecceq
	}


*What margins says it is predicting, for the table header: model j's label is its first prediction
local plab1 "`r(predict1_label)'"
forvalues j = 2/`nummods' {
	local mecpj = 1 + (`j' - 1)*`mod1cats'
	local plab`j' "`r(predict`mecpj'_label)'"
	}
if "`plab1'" == ""  local plab1 "`r(predict_label)'"
if "`plab1'" == ""  local plab1 "`e(predict1_label)'"
if "`plab1'" == ""  local plab1 "`e(predict_label)'"
*Under expression() margins leaves every predict label empty and e(expression) holds the text
if "`plab1'" == "" & `"`e(expression)'"' != "" & `"`e(expression)'"' != "predict()"  local plab1 `"`e(expression)'"'
*A multi-outcome label names only the first outcome, Pr(y==first); the rows cover every outcome
if `mod1cats' > 1 {
	forvalues j = 1/`nummods' {
		local plab`j' = regexr("`plab`j''", "==.*\)$", ")")
		}
	}

*twopart, expression(): a pair's prediction is the expected outcome (the first part's probability times the second part's mean); a formula's, the formula
if "`mecunits'" != "" {
	forvalues j = 1/`nummods' {
		if "`mectpl`j''" != ""  local plab`j' "`mectpl`j''"
		}
	}
forvalues j = 1/`nummods' {
	if "`mectl`j''" != ""  local plab`j' "`mectl`j''"
	if "`time'" != "" & "`s2spec1'" == "1" & inlist("`plab`j''", "", "Default prediction for each model")  local plab`j' "Default prediction"
	}

*rratios: probabilities give risk ratios; other predictions and expressions a ratio
local rrlab = cond(`"`mecexpr'`mecex'"' == "" & ustrregexm(`"`plab1'"', "Pr\(|probab", 1), "Risk ratio", "Ratio")

*ownsample: each model's margins over its own sample, posted under the names margins gives without over()
if "`ownsample'" != ""  _mec_ownpost, pat(`mecpat') ncat(`mod1cats') names(`mecmodlist') w(`sdwspec') samp(`mec_sample')

qui est 	store mec_margins	// For use with post-estimation metest

****************************************************************************
// Define the cross-walk from the models/predictions and how margins 
*Label the predictions: #_# = model_outcome; over() appends the group level

forvalues j = 1/`nummods' {
	local g`j'spec ""
	}
if "`groups'" != "" {
	forvalues j = 1/`nummods' {
		local g`j'spec = "#`j'.`mecgsamp'"
		}
*Specialized route: no over() level in the names; the equation encodes the group
	if "`s2spec1'" != "" & `s2spec1' == 1 {
		forvalues j = 1/`nummods' {
			local g`j'spec = ""
			}
		}
	}
if `nummods' == 1 & `mod1cats' == 1 {
	local prnum1_1 = ""
	}
if `nummods' >= 2 & `mod1cats' == 1 {
	forvalues j = 1/`nummods' {
		local prnum`j'_1 = "`j'._predict#"
*Specialized stripe labels each model by equation (_b[m1:1bn._at]) instead of N._predict#
		if `s2spec1' == 1  local prnum`j'_1 = "`mod`j'':"
		}
	}
if `nummods' == 1 & `mod1cats' != 1 {
	forvalues outc = 1/`mod1cats' {
		local prnum1_`outc' = "`outc'._predict#"
		}
	}
if `nummods' >= 2 & `mod1cats' != 1 {
	forvalues j = 1/`nummods' {
		forvalues outc = 1/`mod1cats' {
			local margnum = `outc' + (`j' - 1)*`mod1cats'
			local prnum`j'_`outc' = "`margnum'._predict#"
*Specialized multi-outcome: each model numbers predicts 1..k inside its own equation
			if `s2spec1' == 1  local prnum`j'_`outc' = "`mod`j'':`outc'._predict#"
			}
		}
	*groups with a multi-outcome model on this route is not yet verified
	if `s2spec1' == 1 & "`groups'" != "" & `mod1cats' != 1 {
		di ""
		di as err "{opt groups} is not yet supported for multi-outcome " /*
		*/ "models on this route ({cmd:`cmd1'}). Compare the groups " /*
		*/ "separately for now."
		exit 198
		}
	}	

if `mod1cats' != 1 {	// label DV categories for m/ologit
*With two or more models every row is labeled from model 1's value labels
	forvalues modnum = 1/`nummods' {
		local lbsrc `dv`modnum'name'
		if `nummods' >= 2  local lbsrc `dv1name'
		qui levelsof `lbsrc' if `mec_sample' == 1, local(levels_dv)	// v0.2.45
		qui ds `lbsrc', has(vallabel)
	local m = 1
	if "`r(varlist)'" !=  "" {	// if value labels exist
		local lbe : value label `lbsrc'
		
		foreach outnum of local levels_dv {
			local temp_out_`modnum'_`m' : label `lbe' `outnum'
			local out_`modnum'_`m' "`temp_out_`modnum'_`m''"
			local ++m
			}	
		}
	else {	// if no value labels
		foreach outnum of local levels_dv {
			local out_`modnum'_`m' "Outcome `outnum'"
			local ++m
			}
		}	
	}
}

****************************************************************************
// Calculate the Marginal Effects; Loop through each IV; parse type of IV //
*Level scaffolding: one 'level' unless single-model over()
if "`over'" != "" {		// single- or two-model over(): one row set per cell of the over() variables
*Cells grow one variable at a time, first variable slowest, as margins orders over() groups
	local novc = 1
	local ovg_1 ""
	local ovlab_1 ""
	local ovcln_1 ""
	local ovcond_1 ""
	forvalues bk = 1/`nbyvars' {
		local newn = 0
		forvalues c = 1/`novc' {
			foreach lv of local bylev_`bk' {
				local ++newn
				local ovgN_`newn' "`ovg_`c''#`lv'.`byv_`bk''"
				if "`bylabn_`bk''" != "" {
					local tmplab : label `bylabn_`bk'' `lv'
					}
				else  local tmplab "`byv_`bk''=`lv'"
				local ovlabN_`newn' = trim("`ovlab_`c'' `tmplab'")
				local lvtok = strtoname("`byv_`bk''_`lv'")
				if "`ovcln_`c''" == ""  local ovclnN_`newn' "`lvtok'"
				else  local ovclnN_`newn' "`ovcln_`c''_`lvtok'"
				local ovcondN_`newn' "`ovcond_`c'' & `byv_`bk'' == `lv'"
				}
			}
		local novc = `newn'
		forvalues c = 1/`novc' {
			local ovg_`c' "`ovgN_`c''"
			local ovlab_`c' "`ovlabN_`c''"
			local ovcln_`c' "`ovclnN_`c''"
			local ovcond_`c' "`ovcondN_`c''"
			}
		}
*A combination with no observations in the sample has no margins group and no column: it is dropped
	local mecocond "`meclevif'"
	if "`mecocond'" == ""  local mecocond "if 1"
	local bo_j = 0
	forvalues c = 1/`novc' {
		local ovkeep = 1
		if `nbyvars' > 1 {
			qui count `mecocond' `ovcond_`c''
			if r(N) == 0  local ovkeep = 0
			}
		if `ovkeep' {
			local ++bo_j
			forvalues j = 1/`nummods' {
				local bog`j'_`bo_j' "`ovg_`c''"	// models split by _predict, not over
				}
			local bymult_`bo_j' = 0			// over() reuses _at positions (no shift)
			local bolab_`bo_j' "`ovlab_`c''"
			local bocln_`bo_j' "`ovcln_`c''"
			}
		}
	local nlev_me = `bo_j'
	}
else if "`by'`covlistvar'" != "" {	// by()/covariates() cells: counterfactual via at(); the _at
	local nlev_me = `nbocells'	// positions repeat per cell, so the ME reads a shifted index
	forvalues bo_j = 1/`nbocells' {
		forvalues j = 1/`nummods' {
			local bog`j'_`bo_j' ""
			}
		local bymult_`bo_j' = `bo_j' - 1	// shift = (cell-1) * (#at per cell)
		local bolab_`bo_j' "`bolabc_`bo_j''"
		local bocln_`bo_j' "`boclnc_`bo_j''"
		}
	}
else {
	local nlev_me = 1
	forvalues j = 1/`nummods' {
		local bog`j'_1 "`g`j'spec'"
		}
	local bymult_1 = 0
	local bolab_1 "`mod1lab'"
	local bocln_1 "`mod1lab'"
	}
local 		atnum1 = 1 // determines where in table each pred is
local 		atnum2 = 2
local 		me_num = 1 	// ME numbering that metest reads

*v0.2.35 totalme scope guard (two-model and by/over are being added).

*capture variable + model-role for each ME (for eq:coef names)
local MEC_eqn ""
local MEC_rol ""
local MEC_lev ""
local MEC_ctr ""
local MEC_nam ""
local mecd = char(30)
local mcfams ""
qui mec_mlincom, clear
forvalues i = 1/`numvars' {
	local var : word `i' of `list_ivs'
	*the amount tag of a copy made by an amount list; . otherwise
	local mctag "`amtag`i''"
	if "`mctag'" == ""  local mctag "."
	local rrg = 0
	local rrn`i' = 0
*	The variable's position in its own list; keys the per-variable macros
	local vnum = `i'
*Exact membership test, not substring
	forvalues j = 1/`nummods' {
		local inm`j' = 0
		foreach mectok of local list_ivs`j' {
			if "`mectok'" == "`var'" | ("`var'" == "cochange" & `"`cochange'"' != "")  local inm`j' = 1
			}
		}
	local numcats = 1
	if "`var'" != "cochange" | `"`cochange'"' == "" {
		fvexpand `var' `meclevif'
		local numcats : word count `r(varlist)'
		}
	
	local rpre ""
	local rsuf ""
	*each model's _at base; under groupsd every group has its own SD pair
	forvalues j = 1/`nummods' {
		local m`j'a1 = `atnum1'
		local m`j'a2 = `atnum2'
		if "`isgroupsd`i''" == "1" {
			local m`j'a1 = `atnum1' + 2*(`j' - 1)
			local m`j'a2 = `atnum2' + 2*(`j' - 1)
			}
		}
	*Continuous IVs
	if `numcats' == 1 {
		local nc_at = 2		// by(): #at positions per level for a continuous var
		*start() value list: rows are cell x base, bases inner; each row is its own 2-at() block
		local nlev_me0 = `nlev_me'
		if `nsl`i'' > 1 {
			forvalues bo = 1/`nlev_me0' {
				forvalues j = 1/`nummods' {
					local bog`j's_`bo' "`bog`j'_`bo''"
					}
				local bymults_`bo' = `bymult_`bo''
				local bolabs_`bo' "`bolab_`bo''"
				local boclns_`bo' "`bocln_`bo''"
				}
			local xn = 0
			forvalues bo = 1/`nlev_me0' {
				forvalues ks = 1/`nsl`i'' {
					local ++xn
					local sbk : word `ks' of `stlistvals'
					local stok = strtoname("at`sbk'")
					local slab "at `sbk'"
					if `hasendl`i'' == 1 {
						local ebk : word `ks' of `enlistvals'
						local stok = strtoname("at`sbk'to`ebk'")
						local slab "`sbk' to `ebk'"
						}
					forvalues j = 1/`nummods' {
						local bog`j'x_`xn' "`bog`j's_`bo''"
						}
					if `nlev_me0' > 1 {
						local bolabx_`xn' "`bolabs_`bo'' `slab'"
						local boclnx_`xn' "`boclns_`bo''_`stok'"
						}
					else {
						local bolabx_`xn' "`slab'"
						local boclnx_`xn' "`stok'"
						}
					}
				}
			local nlev_me = `xn'
			forvalues c = 1/`xn' {
				forvalues j = 1/`nummods' {
					local bog`j'_`c' "`bog`j'x_`c''"
					}
				local bymult_`c' = `c' - 1
				local bolab_`c' "`bolabx_`c''"
				local bocln_`c' "`boclnx_`c''"
				}
			}
	
		*for rate vars, wrap the ME and divide by the step h
		if `israte`i'' == 1 {
			local rpre "("
			local rsuf ")/`rateh`i''"
			}
	
		*Total ME summary row = sum over outcomes of |ME| / div
		if "`totalme'" != "" {
			qui est restore mec_margins
			local varname = "`var'"
			local sectitle "`change`vnum''"
			local totdiv = cond(`mod1cats' > 1, 2, 1)
			local totsub = 0
			if `nummods' >= 2 | `nlev_me' > 1  local totsub = 1
			forvalues bo = 1/`nlev_me' {	// per by/over level
				forvalues j = 1/`nummods' {
					local m`j'e_`bo' 0
					local aj1 = `m`j'a1' + `bymult_`bo''*`nc_at'
					local aj2 = `m`j'a2' + `bymult_`bo''*`nc_at'
					forvalues oo = 1/`mod1cats' {
						local dh = _b[`prnum`j'_`oo''`aj2'._at`bog`j'_`bo''] - _b[`prnum`j'_`oo''`aj1'._at`bog`j'_`bo'']
						local sg = cond(`dh' < 0, -1, 1)
						local m`j'e_`bo' `m`j'e_`bo'' + `sg'* ///
							(_b[`prnum`j'_`oo''`aj2'._at`bog`j'_`bo''] - _b[`prnum`j'_`oo''`aj1'._at`bog`j'_`bo''])
						}
					}
				}
			if `totsub' == 1 {		// "Total ME" subheader
				if `i' == 1 & "`meineqinit'`totmeinit'" == "" {
					qui mec_mlincom 1, stat(`stats')
					_mec_addz, matrix(_mlincom) rowname("`sectitle':{it}Total ME    ") top
					mat tempmat = _mlincom
					_mec_matselrc tempmat _mlincom, row(1)
					}
				else  _mec_addz, matrix(_mlincom) rowname("`sectitle':{it}Total ME    ")
				}
			if `nummods' == 1 {		// one model: one Total ME per level
				forvalues bo = 1/`nlev_me' {
					local mexp`me_num' `rpre'(`m1e_`bo'')`rsuf'/`totdiv'
					_mec_rowlab, mod("`bolab_`bo''") width(`rws')
					local _mcrn "`r(lab)'"
					if `totsub' == 0  qui mec_mlincom `mexp`me_num'', add rowname(`sectitle':Total ME) stat(`stats')
					else              qui mec_mlincom `mexp`me_num'', add rowname(`sectitle':{sf}`_mcrn') stat(`stats')
					local MEC_eqn "`MEC_eqn' `var'"
					local MEC_rol "`MEC_rol' `rkey1'"
					if `nlev_me' > 1  local MEC_lev "`MEC_lev' `bocln_`bo''"
					else              local MEC_lev "`MEC_lev' ."
					local MEC_ctr "`MEC_ctr' TotME"
					local MEC_nam `"`MEC_nam' `"`sectitle'`mecd'`mecd'Total ME`mecd'`bolab_`bo''`mecd'"'"'
					local ++me_num
					}
				}
			else {				// several models: one row per model per level, Difference with two
				forvalues j = 1/`nummods' {
					forvalues bo = 1/`nlev_me' {
						local _lv ""
						if `nlev_me' > 1  local _lv "`bolab_`bo''"
						_mec_rowlab, mod("`mod`j'lab'") lev("`_lv'") width(`rws')
						local Lt "`r(lab)'"
						local mexp`me_num' `rpre'(`m`j'e_`bo'')`rsuf'/`totdiv'
						qui mec_mlincom `mexp`me_num'', add rowname(`sectitle':{sf}`Lt') stat(`stats')
						local MEC_eqn "`MEC_eqn' `var'"
						local MEC_rol "`MEC_rol' `rkey`j''"
						if `nlev_me' > 1  local MEC_lev "`MEC_lev' `bocln_`bo''"
						else              local MEC_lev "`MEC_lev' ."
						local MEC_ctr "`MEC_ctr' TotME"
						local MEC_nam `"`MEC_nam' `"`sectitle'`mecd'`mecd'Total ME`mecd'`bolab_`bo''`mecd'"'"'
						local ++me_num
						}
					}
				if `nummods' == 2 {
				forvalues bo = 1/`nlev_me' {
					local _lv ""
					if `nlev_me' > 1  local _lv "`bolab_`bo''"
					_mec_rowlab, mod("Difference") lev("`_lv'") width(`rws')
					local Lt "`r(lab)'"
					local mexp`me_num' `rpre'(`m1e_`bo'')`rsuf'/`totdiv' - `rpre'(`m2e_`bo'')`rsuf'/`totdiv'
					qui mec_mlincom `mexp`me_num'', add rowname(`sectitle':{sf}`Lt') stat(`stats')
					local MEC_eqn "`MEC_eqn' `var'"
					local MEC_rol "`MEC_rol' `rkeyD'"
					if `nlev_me' > 1  local MEC_lev "`MEC_lev' `bocln_`bo''"
					else              local MEC_lev "`MEC_lev' ."
					local MEC_ctr "`MEC_ctr' TotME"
					local MEC_nam `"`MEC_nam' `"`sectitle'`mecd'`mecd'Total ME`mecd'`bolab_`bo''`mecd'"'"'
					local ++me_num
					}
				}
				}
			if `i' == 1  local totmeinit = 1
			}
	
		local ++rrg
		local rrq`rrg' ""
		local rrh`rrg' ""
		forvalues o = 1/`mod1cats' {
	
	_mec_catlabs, ncats(`mod1cats') out1("`out_1_`o''") out2("`out_2_`o''")
	local cat1name "`r(cat1name)'"
	local cat2name "`r(cat2name)'"
	local catDname "`r(catDname)'"
	local _ou "`r(out)'"
	local _oD "`r(outD)'"
	
	local varname = "`var'"
	local sectitle "`change`vnum''"	
	
	*---- model 1 marginal effect (looped over over() levels) ----
	forvalues bo = 1/`nlev_me' {
	if `nummods' >= 2 & `nlev_me' > 1  local L1 "`mod1lab' `bolab_`bo''"
	else                               local L1 "`bolab_`bo''"
*Cap the display row name (Stata rejects an over-long one)
	local _lv ""
	if `nummods' >= 2 & `nlev_me' > 1  local _lv "`bolab_`bo''"
	local _md "`mod1lab'"
	if `nummods' == 1  local _md "`bolab_`bo''"	// one model: the level labels the row
	_mec_rowlab, out("`_ou'") mod("`_md'") lev("`_lv'") /*
		*/ width(`rws')
	local _rn1 "`r(lab)'"
	local R1 "`rkey1'"		// MEC_rol = pure model role; level -> MEC_lev
	if `inm1' > 0 | `nummods' == 1 {		// If var is in model 1
		local a1 = `atnum1' + `bymult_`bo''*`nc_at'	// by() shifts the _at index
		local a2 = `atnum2' + `bymult_`bo''*`nc_at'	//   per level; 0 for over/none
		local mexp`me_num' `rpre'(_b[`prnum1_`o''`a2'._at`bog1_`bo''] - ///
							 _b[`prnum1_`o''`a1'._at`bog1_`bo''])`rsuf'
		qui mec_mlincom `mexp`me_num'', ///
			add rowname(`sectitle':`_rn1') stat(`stats')
		local MEC_eqn "`MEC_eqn' `var'"
		local MEC_rol "`MEC_rol' `R1'"
		if `nlev_me' > 1  local MEC_lev "`MEC_lev' `bocln_`bo''"
		else              local MEC_lev "`MEC_lev' ."
		local MEC_ctr "`MEC_ctr' `mctag'"
		local MEC_nam `"`MEC_nam' `"`sectitle'`mecd'`mecd'`mecd'`bolab_`bo''`mecd'`_ou'"'"'
		local ++me_num
		}
	else if `nummods' >= 2 {
		capture confirm matrix _mlincom
		if _rc {		// first table row: a faux row gives the blank row its columns
			qui mec_mlincom 1, stat(`stats')
			_mec_addz, matrix(_mlincom) rowname("`sectitle':`_rn1'") top
			mat tempmat = _mlincom
			_mec_matselrc tempmat _mlincom, row(1)
			}
		else  _mec_addz, matrix(_mlincom) rowname("`sectitle':`_rn1'")
		}
	if "`rratios'" != "" {
		local rrok = (`inm1' > 0 | `nummods' == 1) * (1 + ("`rpre'" == ""))
		local rrq`rrg' "`rrq`rrg'' `=rowsof(_mlincom)'|`rrok'|`=`me_num' - 1'|`prnum1_`o''`a2'._at`bog1_`bo''|`prnum1_`o''`a1'._at`bog1_`bo''"
		}
	}
	*---- models 2..k marginal effects ----
	forvalues j = 2/`nummods' {
	forvalues bo = 1/`nlev_me' {
	local _lv ""
	if `nlev_me' > 1  local _lv "`bolab_`bo''"
	_mec_rowlab, out("`_ou'") mod("`mod`j'lab'") lev("`_lv'") /*
		*/ width(`rws')
	local _rn2 "`r(lab)'"
	if `inm`j'' > 0 {		// If var is in model j
		local am1 = `m`j'a1' + `bymult_`bo''*`nc_at'	// by() shifts the _at index
		local am2 = `m`j'a2' + `bymult_`bo''*`nc_at'
		local mexp`me_num' `rpre'(_b[`prnum`j'_`o''`am2'._at`bog`j'_`bo''] - ///
							 _b[`prnum`j'_`o''`am1'._at`bog`j'_`bo''])`rsuf'
		qui mec_mlincom `mexp`me_num'', ///
				add rowname(`sectitle':`_rn2') stat(`stats')
		local MEC_eqn "`MEC_eqn' `var'"
		local MEC_rol "`MEC_rol' `rkey`j''"
		if `nlev_me' > 1  local MEC_lev "`MEC_lev' `bocln_`bo''"
		else              local MEC_lev "`MEC_lev' ."
		local MEC_ctr "`MEC_ctr' `mctag'"
		local MEC_nam `"`MEC_nam' `"`sectitle'`mecd'`mecd'`mecd'`bolab_`bo''`mecd'`_ou'"'"'
		local ++me_num
		}
	else {
		_mec_addz, matrix(_mlincom) rowname("`sectitle':`_rn2'")
		}
	if "`rratios'" != "" {
		local rrok = (`inm`j'' > 0) * (1 + ("`rpre'" == ""))
		local rrq`rrg' "`rrq`rrg'' `=rowsof(_mlincom)'|`rrok'|`=`me_num' - 1'|`prnum`j'_`o''`am2'._at`bog`j'_`bo''|`prnum`j'_`o''`am1'._at`bog`j'_`bo''"
		}
	}
	}
	*---- cross-model Difference (two models, var in both) ----
	if `nummods' == 2 {
	forvalues bo = 1/`nlev_me' {
	local _lv ""
	if `nlev_me' > 1  local _lv "`bolab_`bo''"
	_mec_rowlab, out("`_oD'") mod("Difference") lev("`_lv'") /*
		*/ width(`rws')
	local _rnD "`r(lab)'"
	local RD "`rkeyD'"
	if `inm1' > 0 & `inm2' > 0 {
		local a1  = `atnum1' + `bymult_`bo''*`nc_at'	// by() shifts both models'
		local a2  = `atnum2' + `bymult_`bo''*`nc_at'	//   _at index per level
		local am1 = `m2a1'  + `bymult_`bo''*`nc_at'
		local am2 = `m2a2'  + `bymult_`bo''*`nc_at'
		local mexp`me_num' `rpre'(_b[`prnum1_`o''`a2'._at`bog1_`bo''] - ///
							 _b[`prnum1_`o''`a1'._at`bog1_`bo'']) - ///
							(_b[`prnum2_`o''`am2'._at`bog2_`bo''] - ///
							_b[`prnum2_`o''`am1'._at`bog2_`bo''])`rsuf'
		qui mec_mlincom `mexp`me_num'', ///
			add rowname(`sectitle':`_rnD') stat(`stats')
		local MEC_eqn "`MEC_eqn' `var'"
		local MEC_rol "`MEC_rol' `RD'"
		if `nlev_me' > 1  local MEC_lev "`MEC_lev' `bocln_`bo''"
		else              local MEC_lev "`MEC_lev' ."
		local MEC_ctr "`MEC_ctr' `mctag'"
		local MEC_nam `"`MEC_nam' `"`sectitle'`mecd'`mecd'`mecd'`bolab_`bo''`mecd'`_oD'"'"'
		local ++me_num
		}
	else {
		_mec_addz, matrix(_mlincom) rowname("`sectitle':`_rnD'")
		}
	}
	}
	}
	if "`isgroupsd`i''" == "1" {		// groupsd uses 2 at() per group
		local atnum1 = `atnum1' + 2*`nummods'
		local atnum2 = `atnum2' + 2*`nummods'
		}
	else {
		local bymul = `nbocells' * `nsl`i''	// the var's at() pairs repeat per cell and per base
		local atnum1 = `atnum1' + 2*`bymul'	// advance _at label # in margins table
		local atnum2 = `atnum2' + 2*`bymul'
		}
	if `nsl`i'' > 1 {	// put the cell scaffold back for the next variable
		forvalues bo = 1/`nlev_me0' {
			forvalues j = 1/`nummods' {
				local bog`j'_`bo' "`bog`j's_`bo''"
				}
			local bymult_`bo' = `bymults_`bo''
			local bolab_`bo' "`bolabs_`bo''"
			local bocln_`bo' "`boclns_`bo''"
			}
		local nlev_me = `nlev_me0'
		}
}
	
	*Binary IVs
	if `numcats' == 2 { 
		local nc_at = 2		// by(): #at positions per level for a binary var
		local ++rrg
		local rrq`rrg' ""
		local rrh`rrg' ""
			forvalues o = 1/`mod1cats' {
	
	_mec_catlabs, ncats(`mod1cats') out1("`out_1_`o''") out2("`out_2_`o''")
	local cat1name "`r(cat1name)'"
	local cat2name "`r(cat2name)'"
	local catDname "`r(catDname)'"
	local _ou "`r(out)'"
	local _oD "`r(outD)'"
		
	local 	fv = strpos("`var'", ".") + 1 		// find where . is
	local 	varname = substr("`var'",`fv',.) 	// strip fv prefix
	local	sectitle "`change`vnum''"	

	if `i' == 1 & `o' == 1 {
		*Create a quick faux table to get category label row
		qui mec_mlincom 1, stat(`stats') 
		_mec_addz, matrix(_mlincom) rowname("`varname':{it}`sectitle'    ") top
		mat tempmat = _mlincom
		_mec_matselrc tempmat _mlincom, row(1)
		}
		
	if `i' != 1 & `o' == 1 {
		_mec_addz, matrix(_mlincom) rowname("`varname':{it}`sectitle'    ")
		}
	
	*Total ME summary row (once per var, above the detail rows).
	if "`totalme'" != "" & `o' == 1 {
		qui est restore mec_margins
		local totdiv = cond(`mod1cats' > 1, 2, 1)
		local totsub = 0
		if `nummods' >= 2 | `nlev_me' > 1  local totsub = 1
		forvalues bo = 1/`nlev_me' {	// per by/over level
			forvalues j = 1/`nummods' {
				local m`j'e_`bo' 0
				local aj1 = `m`j'a1' + `bymult_`bo''*`nc_at'
				local aj2 = `m`j'a2' + `bymult_`bo''*`nc_at'
				forvalues oo = 1/`mod1cats' {
					local dh = _b[`prnum`j'_`oo''`aj2'._at`bog`j'_`bo''] - _b[`prnum`j'_`oo''`aj1'._at`bog`j'_`bo'']
					local sg = cond(`dh' < 0, -1, 1)
					local m`j'e_`bo' `m`j'e_`bo'' + `sg'* ///
						(_b[`prnum`j'_`oo''`aj2'._at`bog`j'_`bo''] - _b[`prnum`j'_`oo''`aj1'._at`bog`j'_`bo''])
					}
				}
			}
		if `totsub' == 1  _mec_addz, matrix(_mlincom) rowname("`varname':{it}Total ME    ")
		if `nummods' == 1 {		// one model: one Total ME per level
			forvalues bo = 1/`nlev_me' {
				local mexp`me_num' (`m1e_`bo'')/`totdiv'
				_mec_rowlab, mod("`bolab_`bo''") width(`rws')
				local _mcrn "`r(lab)'"
				if `totsub' == 0  qui mec_mlincom `mexp`me_num'', add rowname(`varname':{sf}Total ME) stat(`stats')
				else              qui mec_mlincom `mexp`me_num'', add rowname(`varname':{sf}`_mcrn') stat(`stats')
				local MEC_eqn "`MEC_eqn' `varname'"
				local MEC_rol "`MEC_rol' `rkey1'"
				if `nlev_me' > 1  local MEC_lev "`MEC_lev' `bocln_`bo''"
				else              local MEC_lev "`MEC_lev' ."
				local MEC_ctr "`MEC_ctr' TotME"
				local MEC_nam `"`MEC_nam' `"`varname'`mecd'`mecd'Total ME`mecd'`bolab_`bo''`mecd'"'"'
				local ++me_num
				}
			}
		else {				// several models: one row per model per level, Difference with two
			forvalues j = 1/`nummods' {
				forvalues bo = 1/`nlev_me' {
					local _lv ""
					if `nlev_me' > 1  local _lv "`bolab_`bo''"
					_mec_rowlab, mod("`mod`j'lab'") lev("`_lv'") width(`rws')
					local Lt "`r(lab)'"
					local mexp`me_num' (`m`j'e_`bo'')/`totdiv'
					local _mcrn = substr("`Lt'", 1, 28)
					qui mec_mlincom `mexp`me_num'', add rowname(`varname':{sf}`_mcrn') stat(`stats')
					local MEC_eqn "`MEC_eqn' `varname'"
					local MEC_rol "`MEC_rol' `rkey`j''"
					if `nlev_me' > 1  local MEC_lev "`MEC_lev' `bocln_`bo''"
					else              local MEC_lev "`MEC_lev' ."
					local MEC_ctr "`MEC_ctr' TotME"
					local MEC_nam `"`MEC_nam' `"`varname'`mecd'`mecd'Total ME`mecd'`bolab_`bo''`mecd'"'"'
					local ++me_num
					}
				}
			if `nummods' == 2 {
			forvalues bo = 1/`nlev_me' {
				local _lv ""
				if `nlev_me' > 1  local _lv "`bolab_`bo''"
				_mec_rowlab, mod("Difference") lev("`_lv'") width(`rws')
				local Lt "`r(lab)'"
				local mexp`me_num' (`m1e_`bo'')/`totdiv' - (`m2e_`bo'')/`totdiv'
				local _mcrn = substr("`Lt'", 1, 28)
				qui mec_mlincom `mexp`me_num'', add rowname(`varname':{sf}`_mcrn') stat(`stats')
				local MEC_eqn "`MEC_eqn' `varname'"
				local MEC_rol "`MEC_rol' `rkeyD'"
				if `nlev_me' > 1  local MEC_lev "`MEC_lev' `bocln_`bo''"
				else              local MEC_lev "`MEC_lev' ."
				local MEC_ctr "`MEC_ctr' TotME"
				local MEC_nam `"`MEC_nam' `"`varname'`mecd'`mecd'Total ME`mecd'`bolab_`bo''`mecd'"'"'
				local ++me_num
				}
			}
			}
		}
		
	*---- model 1 marginal effect (looped over over() levels) ----
	forvalues bo = 1/`nlev_me' {
	local _lv ""
	if `nummods' >= 2 & `nlev_me' > 1  local _lv "`bolab_`bo''"
	local _md "`mod1lab'"
	if `nummods' == 1  local _md "`bolab_`bo''"
	_mec_rowlab, out("`_ou'") mod("`_md'") lev("`_lv'") width(`rws')
	local _mcrn "`r(lab)'"
	local R1 "`rkey1'"		// MEC_rol = pure model role; level -> MEC_lev
	if `inm1' > 0 | `nummods' == 1 {		// If var is in model 1
		local a1 = `atnum1' + `bymult_`bo''*`nc_at'	// by() shifts the _at index
		local a2 = `atnum2' + `bymult_`bo''*`nc_at'	//   per level; 0 for over/none
		local mexp`me_num' `rpre'(_b[`prnum1_`o''`a2'._at`bog1_`bo''] - ///
							 _b[`prnum1_`o''`a1'._at`bog1_`bo''])`rsuf'
		qui mec_mlincom `mexp`me_num'', ///
			add rowname(`varname':{sf}`_mcrn') stat(`stats')
		local MEC_eqn "`MEC_eqn' `varname'"
		local MEC_rol "`MEC_rol' `R1'"
		if `nlev_me' > 1  local MEC_lev "`MEC_lev' `bocln_`bo''"
		else              local MEC_lev "`MEC_lev' ."
		local MEC_ctr "`MEC_ctr' ."
		local MEC_nam `"`MEC_nam' `"`cfa`vnum''`mecd'`cfb`vnum''`mecd'`mecd'`bolab_`bo''`mecd'`_ou'"'"'
		local ++me_num
		}
	else if `nummods' >= 2 {
		_mec_addz, matrix(_mlincom) rowname("`varname':{sf}`_mcrn'")
		}
	if "`rratios'" != "" {
		local rrok = (`inm1' > 0 | `nummods' == 1) * (1 + ("`rpre'" == ""))
		local rrq`rrg' "`rrq`rrg'' `=rowsof(_mlincom)'|`rrok'|`=`me_num' - 1'|`prnum1_`o''`a2'._at`bog1_`bo''|`prnum1_`o''`a1'._at`bog1_`bo''"
		}
	}
	*---- models 2..k marginal effects ----
	forvalues j = 2/`nummods' {
	forvalues bo = 1/`nlev_me' {
	local _lv ""
	if `nlev_me' > 1  local _lv "`bolab_`bo''"
	_mec_rowlab, out("`_ou'") mod("`mod`j'lab'") lev("`_lv'") width(`rws')
	local _mcrn "`r(lab)'"
	if `inm`j'' > 0 {		// If var is in model j
		local am1 = `m`j'a1' + `bymult_`bo''*`nc_at'	// by() shifts the _at index
		local am2 = `m`j'a2' + `bymult_`bo''*`nc_at'
		local mexp`me_num' `rpre'(_b[`prnum`j'_`o''`am2'._at`bog`j'_`bo''] - ///
							 _b[`prnum`j'_`o''`am1'._at`bog`j'_`bo''])`rsuf'
		qui mec_mlincom `mexp`me_num'', ///
			add rowname(`varname':{sf}`_mcrn') stat(`stats')
		local MEC_eqn "`MEC_eqn' `varname'"
		local MEC_rol "`MEC_rol' `rkey`j''"
		if `nlev_me' > 1  local MEC_lev "`MEC_lev' `bocln_`bo''"
		else              local MEC_lev "`MEC_lev' ."
		local MEC_ctr "`MEC_ctr' ."
		local MEC_nam `"`MEC_nam' `"`cfa`vnum''`mecd'`cfb`vnum''`mecd'`mecd'`bolab_`bo''`mecd'`_ou'"'"'
		local ++me_num
		}
	else {
		_mec_addz, matrix(_mlincom) rowname("`varname':{sf}`_mcrn'")
		}
	if "`rratios'" != "" {
		local rrok = (`inm`j'' > 0) * (1 + ("`rpre'" == ""))
		local rrq`rrg' "`rrq`rrg'' `=rowsof(_mlincom)'|`rrok'|`=`me_num' - 1'|`prnum`j'_`o''`am2'._at`bog`j'_`bo''|`prnum`j'_`o''`am1'._at`bog`j'_`bo''"
		}
	}
	}
	*---- cross-model Difference (two models, var in both) ----
	if `nummods' == 2 {
	forvalues bo = 1/`nlev_me' {
	local _lv ""
	if `nlev_me' > 1  local _lv "`bolab_`bo''"
	_mec_rowlab, out("`_oD'") mod("Difference") lev("`_lv'") width(`rws')
	local _mcrn "`r(lab)'"
	if `inm1' > 0 & `inm2' > 0 {
		local a1  = `atnum1' + `bymult_`bo''*`nc_at'	// by() shifts both models'
		local a2  = `atnum2' + `bymult_`bo''*`nc_at'	//   _at index per level
		local am1 = `m2a1'  + `bymult_`bo''*`nc_at'
		local am2 = `m2a2'  + `bymult_`bo''*`nc_at'
		local mexp`me_num' `rpre'(_b[`prnum1_`o''`a2'._at`bog1_`bo''] - ///
							 _b[`prnum1_`o''`a1'._at`bog1_`bo'']) - ///
							(_b[`prnum2_`o''`am2'._at`bog2_`bo''] - ///
							_b[`prnum2_`o''`am1'._at`bog2_`bo''])`rsuf'
		qui mec_mlincom `mexp`me_num'', ///
			add rowname(`varname':{sf}`_mcrn') stat(`stats')
		local MEC_eqn "`MEC_eqn' `varname'"
		local MEC_rol "`MEC_rol' `rkeyD'"
		if `nlev_me' > 1  local MEC_lev "`MEC_lev' `bocln_`bo''"
		else              local MEC_lev "`MEC_lev' ."
		local MEC_ctr "`MEC_ctr' ."
		local MEC_nam `"`MEC_nam' `"`cfa`vnum''`mecd'`cfb`vnum''`mecd'`mecd'`bolab_`bo''`mecd'`_oD'"'"'
		local ++me_num
		}
	else {
		_mec_addz, matrix(_mlincom) rowname("`varname':{sf}`_mcrn'")
		}
		}		// close forvalues bo (over levels) for Difference
		}		// close if nummods == 2
		}		// close forvalues o (DV categories)
	local bymul = `nbocells'		// at() specs repeat per cell
	local atnum1 = `atnum1' + 2*`bymul'	// advance _at label # in margins table
	local atnum2 = `atnum2' + 2*`bymul'
}
	
	*Nominal IVs
	if `numcats' >= 3 {
	local nc_at = `numcats'	// by(): #at positions per level (all IV levels)
	local 	fv = strpos("`var'", ".") + 1 		// find where . is
	local 	varname = substr("`var'",`fv',.) 	// strip fv prefix
	qui 	levelsof `varname' `meclevif', local(levels)
	local 	totcats : word count `levels'
	
	*Weighted ME inequality summary row(s) above the variable's contrasts
	if "`meinequality'" != "" {
		qui est restore mec_margins		// activate predictions for the signs
		local Lc   = `mcineqL_`vnum''
		forvalues j = 1/`nummods' {
			local Ntot`j' = `mcineqN`j'_`vnum''
			}
		local mineqNC = `Lc' * (`Lc' - 1) / 2	// # pairwise comparisons
		if "`meineqtype'" == "all"          local wtypes "weighted unweighted"
		else if "`meineqtype'" == "unweighted"  local wtypes "unweighted"
		else                                local wtypes "weighted"
		foreach wt of local wtypes {		// weighted and/or unweighted
		if "`wt'" == "unweighted" {
			local mineqlab "Unwgt ME Ineq."
			local mtok "MEineqUnw"
			}
		else {
			local mineqlab "ME Inequality"
			local mtok "MEineq"
			}
		local mineqsub = 0			// subheader when >1 ME-inequality row
		if `mod1cats' > 1 | `nummods' >= 2 | `nlev_me' > 1  local mineqsub = 1
		if `mineqsub' == 1 {			// add the subheader
			if `i' == 1 & "`meineqinit'`totmeinit'" == "" {	// first table row: faux init
				qui mec_mlincom 1, stat(`stats')
				_mec_addz, matrix(_mlincom) ///
					rowname("`varname':{it}`mineqlab'    ") top
				mat tempmat = _mlincom
				_mec_matselrc tempmat _mlincom, row(1)
				}
			else {
				_mec_addz, matrix(_mlincom) ///
					rowname("`varname':{it}`mineqlab'    ")
				}
			}
		forvalues oo = 1/`mod1cats' {		// one ME inequality per outcome
			local _oo ""
			if `mod1cats' > 1  local _oo "`out_1_`oo''"
			*Collect each prediction's net coefficient (same quantity, compact expression)
			forvalues j = 1/`nummods' {
				tempname MC`j'
				}
			forvalues bo = 1/`nlev_me' {	// build per by/over level
				forvalues j = 1/`nummods' {
					matrix `MC`j'' = J(1, `Lc', 0)
					}
				local si = 0
				foreach va of local levels {
					local ++si
					local pa = `atnum1' + `mcineqpos_`vnum'_`va'' - 1 + `bymult_`bo''*`nc_at'
					local sj = 0
					foreach vb of local levels {
						local ++sj
						if `si' < `sj' {
							local pb = `atnum1' + `mcineqpos_`vnum'_`vb'' - 1 + `bymult_`bo''*`nc_at'
							forvalues j = 1/`nummods' {
								if "`wt'" == "unweighted" {	// mean of |contrasts|
									local wabj = 1 / `mineqNC'
									}
								else {				// (p_a+p_b)/(L-1), each model's own shares
									local wabj = (`mcineqn`j'_`vnum'_`va'' + `mcineqn`j'_`vnum'_`vb'') ///
											/ `Ntot`j'' / (`Lc' - 1)
									}
								local d1 = _b[`prnum`j'_`oo''`pa'._at`bog`j'_`bo''] - _b[`prnum`j'_`oo''`pb'._at`bog`j'_`bo'']
								local s1 = cond(`d1' < 0, -1, 1)
								matrix `MC`j''[1,`si'] = `MC`j''[1,`si'] + `wabj'*`s1'
								matrix `MC`j''[1,`sj'] = `MC`j''[1,`sj'] - `wabj'*`s1'
								}
							}
						}
					}
				forvalues j = 1/`nummods' {
					local m`j'e_`bo' 0
					}
				local si = 0
				foreach va of local levels {
					local ++si
					local pa = `atnum1' + `mcineqpos_`vnum'_`va'' - 1 + `bymult_`bo''*`nc_at'
					forvalues j = 1/`nummods' {
						if `MC`j''[1,`si'] != 0 {
							local cfm : display %21x (`MC`j''[1,`si'])
							local m`j'e_`bo' `m`j'e_`bo'' + (`cfm')*_b[`prnum`j'_`oo''`pa'._at`bog`j'_`bo'']
							}
						}
					}
				}
			if `nummods' == 1 {			// one model: m1 row(s), per level
				forvalues bo = 1/`nlev_me' {
					_mec_rowlab, out("`_oo'") mod("`bolab_`bo''") width(`rws')
					local _mcrn "`r(lab)'"
					local mexp`me_num' (`m1e_`bo'')
					if `mineqsub' == 0 {	// one model/one outcome/no by-over
						qui mec_mlincom `mexp`me_num'', ///
							add rowname(`varname':`mineqlab') stat(`stats')
						}
					else {
						qui mec_mlincom `mexp`me_num'', ///
							add rowname(`varname':{sf}`_mcrn') stat(`stats')
						}
					local MEC_eqn "`MEC_eqn' `varname'"
					local MEC_rol "`MEC_rol' `rkey1'"
					if `nlev_me' > 1  local MEC_lev "`MEC_lev' `bocln_`bo''"
					else              local MEC_lev "`MEC_lev' ."
					local MEC_ctr "`MEC_ctr' `mtok'"
					local MEC_nam `"`MEC_nam' `"`varname'`mecd'`mecd'`mineqlab'`mecd'`bolab_`bo''`mecd'`_oo'"'"'
					local ++me_num
					}
				}
			else {					// several models: one row per model per level, Difference with two
				forvalues j = 1/`nummods' {
				forvalues bo = 1/`nlev_me' {
					local _lv ""
					if `nlev_me' > 1  local _lv "`bolab_`bo''"
					_mec_rowlab, out("`_oo'") mod("`mod`j'lab'") lev("`_lv'") width(`rws')
					local _mcrn "`r(lab)'"
					local mexp`me_num' (`m`j'e_`bo'')
					qui mec_mlincom `mexp`me_num'', ///
						add rowname(`varname':{sf}`_mcrn') stat(`stats')
					local MEC_eqn "`MEC_eqn' `varname'"
					local MEC_rol "`MEC_rol' `rkey`j''"
					if `nlev_me' > 1  local MEC_lev "`MEC_lev' `bocln_`bo''"
					else              local MEC_lev "`MEC_lev' ."
					local MEC_ctr "`MEC_ctr' `mtok'"
					local MEC_nam `"`MEC_nam' `"`varname'`mecd'`mecd'`mineqlab'`mecd'`bolab_`bo''`mecd'`_oo'"'"'
					local ++me_num
					}
				}
				if `nummods' == 2 {
				forvalues bo = 1/`nlev_me' {	// cross-model Difference
					local _lv ""
					if `nlev_me' > 1  local _lv "`bolab_`bo''"
					_mec_rowlab, out("`_oo'") mod("Difference") lev("`_lv'") width(`rws')
					local _mcrn "`r(lab)'"
					local mexp`me_num' ((`m1e_`bo'') - (`m2e_`bo''))
					qui mec_mlincom `mexp`me_num'', ///
						add rowname(`varname':{sf}`_mcrn') stat(`stats')
					local MEC_eqn "`MEC_eqn' `varname'"
					local MEC_rol "`MEC_rol' `rkeyD'"
					if `nlev_me' > 1  local MEC_lev "`MEC_lev' `bocln_`bo''"
					else              local MEC_lev "`MEC_lev' ."
					local MEC_ctr "`MEC_ctr' `mtok'"
					local MEC_nam `"`MEC_nam' `"`varname'`mecd'`mecd'`mineqlab'`mecd'`bolab_`bo''`mecd'`_oo'"'"'
					local ++me_num
					}
				}
				}
			}					// end outcome loop
		if `i' == 1  local meineqinit = 1	// after 1st type: skip contrast faux
		}					// end weighting-type loop
		}
	
	*Total ME inequality row = weighted/unweighted sum of |pairwise contrasts| / div
	if "`totalme'" != "" {
		qui est restore mec_margins
		local Lc   = `mcineqL_`vnum''
		forvalues j = 1/`nummods' {
			local Ntot`j' = `mcineqN`j'_`vnum''
			}
		local totdiv = cond(`mod1cats' > 1, 2, 1)
		if "`totmetype'" == "all"              local twtypes "weighted unweighted"
		else if "`totmetype'" == "unweighted"  local twtypes "unweighted"
		else                                   local twtypes "weighted"
		foreach wt of local twtypes {
			if "`wt'" == "unweighted" {
				local tmlab "Unwgt Total ME Ineq."
				local tmtok "TotMEIneqUnw"
				}
			else {
				local tmlab "Total ME Ineq."
				local tmtok "TotMEIneq"
				}
			forvalues j = 1/`nummods' {
				tempname TC`j'
				}
			forvalues bo = 1/`nlev_me' {	// per by/over level
				*Collect each prediction's net coefficient (same quantity, compact expression)
				forvalues j = 1/`nummods' {
					matrix `TC`j'' = J(`mod1cats', `Lc', 0)
					}
				forvalues oo = 1/`mod1cats' {
					local si = 0
					foreach va of local levels {
						local ++si
						local pa = `atnum1' + `mcineqpos_`vnum'_`va'' - 1 + `bymult_`bo''*`nc_at'
						local sj = 0
						foreach vb of local levels {
							local ++sj
							if `si' < `sj' {
								local pb = `atnum1' + `mcineqpos_`vnum'_`vb'' - 1 + `bymult_`bo''*`nc_at'
								forvalues j = 1/`nummods' {
									if "`wt'" == "unweighted" {
*Divide by the number of pairs: the mean absolute pairwise ME
										local tmNC = `Lc' * (`Lc' - 1) / 2
										local wabj = 1 / `tmNC'
										}
									else {			// each model's own shares
										local wabj = (`mcineqn`j'_`vnum'_`va'' + `mcineqn`j'_`vnum'_`vb'') ///
												/ `Ntot`j'' / (`Lc' - 1)
										}
									local dh = _b[`prnum`j'_`oo''`pa'._at`bog`j'_`bo''] - _b[`prnum`j'_`oo''`pb'._at`bog`j'_`bo'']
									local sg = cond(`dh' < 0, -1, 1)
									matrix `TC`j''[`oo',`si'] = `TC`j''[`oo',`si'] + `wabj'*`sg'
									matrix `TC`j''[`oo',`sj'] = `TC`j''[`oo',`sj'] - `wabj'*`sg'
									}
								}
							}
						}
					}
				forvalues j = 1/`nummods' {
					local m`j'e_`bo' 0
					}
				forvalues oo = 1/`mod1cats' {
					local si = 0
					foreach va of local levels {
						local ++si
						local pa = `atnum1' + `mcineqpos_`vnum'_`va'' - 1 + `bymult_`bo''*`nc_at'
						forvalues j = 1/`nummods' {
							if `TC`j''[`oo',`si'] != 0 {
								local cf : display %21x (`TC`j''[`oo',`si'])
								local m`j'e_`bo' `m`j'e_`bo'' + (`cf')*_b[`prnum`j'_`oo''`pa'._at`bog`j'_`bo'']
								}
							}
						}
					}
				}
			local totsub = 0
			if `nummods' >= 2 | `nlev_me' > 1  local totsub = 1
			if `totsub' == 1 {
				if `i' == 1 & "`meineqinit'`totmeinit'" == "" {
					qui mec_mlincom 1, stat(`stats')
					_mec_addz, matrix(_mlincom) rowname("`varname':{it}`tmlab'    ") top
					mat tempmat = _mlincom
					_mec_matselrc tempmat _mlincom, row(1)
					}
				else  _mec_addz, matrix(_mlincom) rowname("`varname':{it}`tmlab'    ")
				}
			if `nummods' == 1 {			// one model: one Total ME per level
				forvalues bo = 1/`nlev_me' {
					local mexp`me_num' (`m1e_`bo'')/`totdiv'
					_mec_rowlab, mod("`bolab_`bo''") width(`rws')
					local _mcrn "`r(lab)'"
					if `totsub' == 0  qui mec_mlincom `mexp`me_num'', add rowname(`varname':`tmlab') stat(`stats')
					else              qui mec_mlincom `mexp`me_num'', add rowname(`varname':{sf}`_mcrn') stat(`stats')
					local MEC_eqn "`MEC_eqn' `varname'"
					local MEC_rol "`MEC_rol' `rkey1'"
					if `nlev_me' > 1  local MEC_lev "`MEC_lev' `bocln_`bo''"
					else              local MEC_lev "`MEC_lev' ."
					local MEC_ctr "`MEC_ctr' `tmtok'"
					local MEC_nam `"`MEC_nam' `"`varname'`mecd'`mecd'`tmlab'`mecd'`bolab_`bo''`mecd'"'"'
					local ++me_num
					}
				}
			else {					// several models: one row per model per level, Difference with two
				forvalues j = 1/`nummods' {
				forvalues bo = 1/`nlev_me' {
					local _lv ""
					if `nlev_me' > 1  local _lv "`bolab_`bo''"
					_mec_rowlab, mod("`mod`j'lab'") lev("`_lv'") width(`rws')
					local Lt "`r(lab)'"
					local mexp`me_num' (`m`j'e_`bo'')/`totdiv'
					local _mcrn = substr("`Lt'", 1, 28)
					qui mec_mlincom `mexp`me_num'', add rowname(`varname':{sf}`_mcrn') stat(`stats')
					local MEC_eqn "`MEC_eqn' `varname'"
					local MEC_rol "`MEC_rol' `rkey`j''"
					if `nlev_me' > 1  local MEC_lev "`MEC_lev' `bocln_`bo''"
					else              local MEC_lev "`MEC_lev' ."
					local MEC_ctr "`MEC_ctr' `tmtok'"
					local MEC_nam `"`MEC_nam' `"`varname'`mecd'`mecd'`tmlab'`mecd'`bolab_`bo''`mecd'"'"'
					local ++me_num
					}
				}
				if `nummods' == 2 {
				forvalues bo = 1/`nlev_me' {
					local _lv ""
					if `nlev_me' > 1  local _lv "`bolab_`bo''"
					_mec_rowlab, mod("Difference") lev("`_lv'") width(`rws')
					local Lt "`r(lab)'"
					local mexp`me_num' (`m1e_`bo'')/`totdiv' - (`m2e_`bo'')/`totdiv'
					local _mcrn = substr("`Lt'", 1, 28)
					qui mec_mlincom `mexp`me_num'', add rowname(`varname':{sf}`_mcrn') stat(`stats')
					local MEC_eqn "`MEC_eqn' `varname'"
					local MEC_rol "`MEC_rol' `rkeyD'"
					if `nlev_me' > 1  local MEC_lev "`MEC_lev' `bocln_`bo''"
					else              local MEC_lev "`MEC_lev' ."
					local MEC_ctr "`MEC_ctr' `tmtok'"
					local MEC_nam `"`MEC_nam' `"`varname'`mecd'`mecd'`tmlab'`mecd'`bolab_`bo''`mecd'"'"'
					local ++me_num
					}
				}
			}
			if `i' == 1  local totmeinit = 1
			}
		}
	
	local ncontr = `mcncontr_`vnum''	// #contrasts (vs-base, or all pairs)
	forvalues h = 1/`ncontr' {		// Loop through the contrast list
		local ++rrg
		local rrq`rrg' ""
		local rrh`rrg' ""
		if "`rratios'" != "" {
			_mec_fit `rcs' "" `"`mcfa_`vnum'_`h''"' " / " `"`mcfb_`vnum'_`h''"'
			local rrh`rrg' `"`r(lab)'"'
			}
		*Absolute _at positions for this contrast's lower/higher levels
		local pclo = `atnum1' + `mcctrlo_`vnum'_`h'' - 1
		local pchi = `atnum1' + `mcctrhi_`vnum'_`h'' - 1
		forvalues j = 1/`nummods' {
			local m`j'a1 = `pclo'
			local m`j'a2 = `pchi'
			}
		forvalues o = 1/`mod1cats' { // Loop through all categories of DV
	
	_mec_catlabs, ncats(`mod1cats') out1("`out_1_`o''") out2("`out_2_`o''")
	local cat1name "`r(cat1name)'"
	local cat2name "`r(cat2name)'"
	local catDname "`r(catDname)'"
	local _ou "`r(out)'"
	local _oD "`r(outD)'"
		
	_mec_fit `rcs' "" `"`mcfa_`vnum'_`h''"' " - " `"`mcfb_`vnum'_`h''"'
	local ctrdsp `"`r(lab)'"'
	local sectitle "`mcctrlab_`vnum'_`h''"	

		*If first in table, create quick faux table to get category label row	
		if `i' == 1 & `h' == 1 & `mod1cats' == 1 & "`meineqinit'`totmeinit'" == "" {
			qui mec_mlincom 1, stat(`stats') 
			_mec_addz, matrix(_mlincom) ///
				rowname("`varname':{it}`ctrdsp'    ") top
			mat tempmat = _mlincom
			_mec_matselrc tempmat _mlincom, row(1)
		}
		else if `i' == 1 & `h' == 1 & `mod1cats' != 1 & `o' == 1 & "`meineqinit'`totmeinit'" == "" {
			qui mec_mlincom 1, stat(`stats') 
			_mec_addz, matrix(_mlincom) ///
				rowname("`varname':{it}`ctrdsp'    ") top
			mat tempmat = _mlincom
			_mec_matselrc tempmat _mlincom, row(1)
		}
		else if `o' == 1 {
			_mec_addz, matrix(_mlincom) ///
				rowname("`varname':{it}`ctrdsp'    ")
		}	
		
	*---- model 1 marginal effect (looped over over() levels) ----
	forvalues bo = 1/`nlev_me' {
	local _lv ""
	if `nummods' >= 2 & `nlev_me' > 1  local _lv "`bolab_`bo''"
	local _md "`mod1lab'"
	if `nummods' == 1  local _md "`bolab_`bo''"
	_mec_rowlab, out("`_ou'") mod("`_md'") lev("`_lv'") width(`rws')
	local _mcrn "`r(lab)'"
	local R1 "`rkey1'"		// MEC_rol = pure model role; level -> MEC_lev
	local __ctr : subinstr local sectitle " - " "v", all
	local __ctr : subinstr local __ctr " " "", all
	if `inm1' > 0 | `nummods' == 1 {		// If var is in model 1
		local a1 = `pclo' + `bymult_`bo''*`nc_at'	// by() shifts the _at index
		local a2 = `pchi' + `bymult_`bo''*`nc_at'	//   per level; 0 for over/none
		local mexp`me_num' `rpre'(_b[`prnum1_`o''`a2'._at`bog1_`bo''] - ///
							 _b[`prnum1_`o''`a1'._at`bog1_`bo''])`rsuf'
		qui mec_mlincom `mexp`me_num'', ///
			add rowname(`varname':{sf}`_mcrn') stat(`stats')
		local MEC_eqn "`MEC_eqn' `varname'"
		local MEC_rol "`MEC_rol' `R1'"
		if `nlev_me' > 1  local MEC_lev "`MEC_lev' `bocln_`bo''"
		else              local MEC_lev "`MEC_lev' ."
		local MEC_ctr "`MEC_ctr' `__ctr'"
		local MEC_nam `"`MEC_nam' `"`mcfa_`vnum'_`h''`mecd'`mcfb_`vnum'_`h''`mecd'`mecd'`bolab_`bo''`mecd'`_ou'"'"'
		local mcfams "`mcfams' `me_num'#`varname'|`R1'|`bo'|`o'"
		local ++me_num
		}
	else if `nummods' >= 2 {
		_mec_addz, matrix(_mlincom) rowname("`varname':{sf}`_mcrn'")
		}
	if "`rratios'" != "" {
		local rrok = (`inm1' > 0 | `nummods' == 1) * (1 + ("`rpre'" == ""))
		local rrq`rrg' "`rrq`rrg'' `=rowsof(_mlincom)'|`rrok'|`=`me_num' - 1'|`prnum1_`o''`a2'._at`bog1_`bo''|`prnum1_`o''`a1'._at`bog1_`bo''"
		}
	}
	*---- models 2..k marginal effects ----
	forvalues j = 2/`nummods' {
	forvalues bo = 1/`nlev_me' {
	local _lv ""
	if `nlev_me' > 1  local _lv "`bolab_`bo''"
	_mec_rowlab, out("`_ou'") mod("`mod`j'lab'") lev("`_lv'") width(`rws')
	local _mcrn "`r(lab)'"
	if `inm`j'' > 0 {		// If var is in model j
		local am1 = `m`j'a1' + `bymult_`bo''*`nc_at'	// by() shifts the _at index
		local am2 = `m`j'a2' + `bymult_`bo''*`nc_at'
		local mexp`me_num' `rpre'(_b[`prnum`j'_`o''`am2'._at`bog`j'_`bo''] - ///
							 _b[`prnum`j'_`o''`am1'._at`bog`j'_`bo''])`rsuf'
		qui mec_mlincom `mexp`me_num'', ///
			add rowname(`varname':{sf}`_mcrn') stat(`stats')
		local MEC_eqn "`MEC_eqn' `varname'"
		local MEC_rol "`MEC_rol' `rkey`j''"
		if `nlev_me' > 1  local MEC_lev "`MEC_lev' `bocln_`bo''"
		else              local MEC_lev "`MEC_lev' ."
		local MEC_ctr "`MEC_ctr' `__ctr'"
		local MEC_nam `"`MEC_nam' `"`mcfa_`vnum'_`h''`mecd'`mcfb_`vnum'_`h''`mecd'`mecd'`bolab_`bo''`mecd'`_ou'"'"'
		local mcfams "`mcfams' `me_num'#`varname'|`rkey`j''|`bo'|`o'"
		local ++me_num
		}
	else {
		_mec_addz, matrix(_mlincom) rowname("`varname':{sf}`_mcrn'")
		}
	if "`rratios'" != "" {
		local rrok = (`inm`j'' > 0) * (1 + ("`rpre'" == ""))
		local rrq`rrg' "`rrq`rrg'' `=rowsof(_mlincom)'|`rrok'|`=`me_num' - 1'|`prnum`j'_`o''`am2'._at`bog`j'_`bo''|`prnum`j'_`o''`am1'._at`bog`j'_`bo''"
		}
	}
	}
	*---- cross-model Difference (two models, var in both) ----
	if `nummods' == 2 {
	forvalues bo = 1/`nlev_me' {
	local _lv ""
	if `nlev_me' > 1  local _lv "`bolab_`bo''"
	_mec_rowlab, out("`_oD'") mod("Difference") lev("`_lv'") width(`rws')
	local _mcrn "`r(lab)'"
	if `inm1' > 0 & `inm2' > 0 {
		local a1  = `pclo' + `bymult_`bo''*`nc_at'	// by() shifts both models'
		local a2  = `pchi' + `bymult_`bo''*`nc_at'	//   _at index per level
		local am1 = `m2a1'  + `bymult_`bo''*`nc_at'
		local am2 = `m2a2'  + `bymult_`bo''*`nc_at'
		local mexp`me_num' `rpre'(_b[`prnum1_`o''`a2'._at`bog1_`bo''] - ///
							 _b[`prnum1_`o''`a1'._at`bog1_`bo'']) - ///
							(_b[`prnum2_`o''`am2'._at`bog2_`bo''] - ///
							_b[`prnum2_`o''`am1'._at`bog2_`bo''])`rsuf'
		qui mec_mlincom `mexp`me_num'', ///
			add rowname(`varname':{sf}`_mcrn') stat(`stats')
		local MEC_eqn "`MEC_eqn' `varname'"
		local MEC_rol "`MEC_rol' `rkeyD'"
		if `nlev_me' > 1  local MEC_lev "`MEC_lev' `bocln_`bo''"
		else              local MEC_lev "`MEC_lev' ."
		local MEC_ctr "`MEC_ctr' `__ctr'"
		local MEC_nam `"`MEC_nam' `"`mcfa_`vnum'_`h''`mecd'`mcfb_`vnum'_`h''`mecd'`mecd'`bolab_`bo''`mecd'`_oD'"'"'
		local mcfams "`mcfams' `me_num'#`varname'|`rkeyD'|`bo'|`o'"
		local ++me_num
		}
	else {
		_mec_addz, matrix(_mlincom) rowname("`varname':{sf}`_mcrn'")
		}

		}		// close forvalues bo (over levels) for Difference
		}		// close if nummods == 2
		}		// close forvalues o (DV categories)
		}		// close forvalues h (IV contrasts)
		local bymul = `nbocells'		// the var's k at() positions repeat per cell
		local atnum1 = `atnum1' + `numcats'*`bymul'	// advance past this var's
		local atnum2 = `atnum2' + `numcats'*`bymul'	//   k*bylevels _at positions
		}		// close if numcats>=3
	
	*rratios: the variable's ratios under its marginal effects, one row per model row
	if "`rratios'" != "" & `rrg' > 0 {
		qui est restore mec_margins
		local rr0 = rowsof(_mlincom)
		forvalues rrj = 1/`rrg' {
			gettoken rrt : rrq`rrj'
			local rrs = substr("`rrt'", 1, strpos("`rrt'", "|") - 1)
			if `rrj' == 1  _mec_rrrow, src(`rrs') head("`rrlab'")
			if `"`rrh`rrj''"' != ""  _mec_rrrow, src(`rrs') head(`"`rrh`rrj''"')
			foreach rrt of local rrq`rrj' {
				if !ustrregexm("`rrt'", "^([0-9]+)\|([0-2])\|([0-9]+)\|([^|]*)\|([^|]*)$")  continue
				local rrs = ustrregexs(1)
				local rro = ustrregexs(2)
				local rrk = ustrregexs(3)
				local rrnm = ustrregexs(4)
				local rrdn = ustrregexs(5)
				_mec_rrrow, src(`rrs') num(`rrnm') den(`rrdn') ok(`rro')
				if `rro' == 1 | (`rro' == 2 & r(ok) == 0)  local rrnote 1
				if r(ok) == 1 {
					local mexp`me_num' (_b[`rrnm']/_b[`rrdn'])
					foreach rrl in eqn rol lev {
						local rrw : word `rrk' of `MEC_`rrl''
						local MEC_`rrl' "`MEC_`rrl'' `rrw'"
						}
					local rrw : word `rrk' of `MEC_ctr'
					local rrw = cond("`rrw'" == ".", "RR", "`rrw'_RR")
					local MEC_ctr "`MEC_ctr' `rrw'"
					*the stored name carries the ratio label in its third part
					local rrw : word `rrk' of `MEC_nam'
					local rrp = strpos(`"`rrw'"', "`mecd'")
					local rrp = `rrp' + strpos(substr(`"`rrw'"', `rrp' + 1, .), "`mecd'")
					local rra = substr(`"`rrw'"', 1, `rrp')
					local rrb = substr(`"`rrw'"', `rrp' + 1, .)
					local MEC_nam `"`MEC_nam' `"`rra'`rrlab'`rrb'"'"'
					foreach rrf of local mcfams {
						if strpos("`rrf'", "`rrk'#") == 1 {
							local rrf = substr("`rrf'", strlen("`rrk'#") + 1, .)
							local mcfams "`mcfams' `me_num'#`rrf'|RR"
							}
						}
					local ++me_num
					}
				}
			}
		local rrn`i' = rowsof(_mlincom) - `rr0'
		}
}	// End of ME calculation loop

*An effect a model cannot estimate, and any Difference using it, shows as .; with none left, stop
local mecne ""
local K = `me_num' - 1
if `K' > 0 {
	local mecmx ""
	forvalues j = 1/`K' {
		local mecmx `"`mecmx' "`mexp`j''""'
		}
	local mecpfx ""
	if `nummods' > 1 {
		forvalues j = 1/`nummods' {
			forvalues o = 1/`mod1cats' {
				local mecpfx "`mecpfx' `j'|`prnum`j'_`o''"
				}
			}
		}
	_mec_nest `K' `nummods' "`mecpfx'" `mecmx'
	local mecok = 0
	local mecr = 0
	forvalues r = 1/`=rowsof(_mlincom)' {
		if _mlincom[`r',1] == .z  continue
		local ++mecr
		if `: list posof "`mecr'" in mecne' {
			forvalues c = 1/`=colsof(_mlincom)' {
				matrix _mlincom[`r',`c'] = .
				}
			}
		else if !missing(_mlincom[`r',1])  local ++mecok
		}
	if `mecok' == 0 & "`mecne'" != "" {
		di as err "None of the requested marginal effects can be estimated " /*
		*/ "from the model(s) (for example, the variables were omitted from " /*
		*/ "the model, or do not vary within groups in a fixed-effects model)."
		exit 498
		}
	}
	
*********************
// Build the table //
*********************

*Set title and sample size information for table based on # of models
if `nummods' == 1 {
	local N_title "Marginal effects (N_`mod1lab'=`N1')"
	}
if `nummods' == 2 {
	local N_title 	"Marginal effects and cross-model differences" /*
				*/	"(N_`mod1lab'=`N1') (N_`mod2lab'=`N2')"
	}
if `nummods' >= 3 {
	local mecntxt ""
	forvalues j = 1/`nummods' {
		if `j' > 1  local mecntxt "`mecntxt' "
		local mecntxt "`mecntxt'(N_`mod`j'lab'=`N`j'')"
		}
	local N_title 	"Marginal effects across models" /*
				*/	"`mecntxt'"
	}
	
*mcompare(): adjust p and CI of each set (a variable's contrasts in one model, level and outcome; or its Differences)
local mcadj = 0
if "`mcmeth'" != ""  _mec_mcadj `mcmeth' `mcfams'

*Relabel columns with nicer labels
local estimate_col 	"Estimate"
local est_col 		"Estimate"
local se_col 		"Robust_SE"
*One model keeps its own VCE: label the column by it
if `nummods' == 1 & "`mecvct'" != "Robust"  local se_col = cond("`mecvct'" == "", "SE", ustrregexra("`mecvct'", "[^A-Za-z]", "") + "_SE")
if `nummods' > 1 & inlist("`vcetype1'", "brr", "sdr")  local se_col = upper("`vcetype1'") + "_SE"
if `nummods' > 1 & inlist("`vcetype1'", "jackknife", "bootstrap")  local se_col = proper("`vcetype1'") + "_SE"
if regexm(`"`mecmorest'"', "vce\( *unconditional *\)")  local se_col "Uncond_SE"
local pvalue_col 	"P>|z|"
local pval_col 		"P>|z|"
local p_col 		"P>|z|"
local ll_col 		"CI_LL"
local ul_col 		"CI_UL"
local z_col 		"z"

local statcols `stats'
foreach s in `stats' {
	local statcols : subinstr local statcols "`s'" "``s'_col'", word
	}
matrix 	colnames _mlincom = `statcols'
local 	numcols : word count `statcols'	// for formatting table
	
mat _mecompare = _mlincom 	// Rename the table

*Add extra column to table with ME # 
if `addnums' == 1 {
	_mec_number, matrix(_mecompare) label("ME_#")
	local 	mecolnum = `numcols' + 1
	local 	colorder "`mecolnum'"
	forvalues num = 1/`numcols' {
		local colorder "`colorder' `num'"
		}
	*Reorder columns with ME# column first
	_mec_matselrc _mecompare _mecompare, col("`colorder'") 

	}

*Column spec for final table
local numspec = "%`width'.`dec'f &"			
local colspec "& %`twidth's | "
if `addnums' == 0 {
	forvalues c = 1 / `numcols' {
		local colspec "`colspec' `numspec'"
	}
}
if `addnums' == 1 {
	local colspec "`colspec' %5.0f &"
	forvalues c = 1 / `numcols' {
		local colspec "`colspec' `numspec'"
	}
}

// per-outcome role-row span for multi-model multi-outcome tables (roles x
// nlev_me levels); roles = models, plus the Difference with two models.
local mcnrolef = `nummods'
if `nummods' == 2  local mcnrolef = 3
local mcoutamp ""
local mc3lev = `mcnrolef' * `nlev_me'
// Set row spec for final table based on # models, # outcomes, var type //
if `nummods' == 1 & `mod1cats' == 1 {
	local rowspec "&-"
	*single-model over() adds (nlev_me-1) data rows per section
	local extra_amps ""
	forvalues c = 2/`nlev_me' {
		local extra_amps "`extra_amps'&"
		}
	local cvspec "`extra_amps'-"
	local bvspec "&`extra_amps'-"
	local nvspec "&&`extra_amps'"
	}

if `nummods' == 1 & `mod1cats' != 1 {
	local rowspec "&-"
	*multi-outcome: mod1cats rows per section, multiplied by over()/by() levels
	local mcnout = `mod1cats' * `nlev_me'
	local extra_amps ""
	forvalues c = 2/`mcnout' {
		local extra_amps "`extra_amps'&"
		}
	local cvspec "`extra_amps'-"
	local bvspec "&`extra_amps'-"
	local nvspec "&&`extra_amps'"
	}

if `nummods' >= 2 {
	local rowspec "&-"
	*over() gives one row per role (models, plus Difference with two) per level
	local nrole = `mcnrolef' * `nlev_me'
	local extra ""
	forvalues c = 2/`nrole' {
		local extra "`extra'&"
		}
	local cvspec "`extra'-"
	local bvspec "&`extra'-"
	local nvspec "&`extra'&"
	forvalues c = 1/`mc3lev' {	// per-extra-outcome fill = roles x nlev_me
		local mcoutamp "`mcoutamp'&"
		}
	}

forvalues i = 1/`numvars' {
	local var : word `i' of `list_ivs'
*	The variable's position in its own list; keys the per-variable macros
	local vnum = `i'
*Exact membership test, not substring
	forvalues j = 1/`nummods' {
		local inm`j' = 0
		foreach mectok of local list_ivs`j' {
			if "`mectok'" == "`var'" | ("`var'" == "cochange" & `"`cochange'"' != "")  local inm`j' = 1
			}
		}
	local numcats = 1
	if "`var'" != "cochange" | `"`cochange'"' == "" {
		fvexpand `var' `meclevif'
		local numcats : word count `r(varlist)'
		}

	
	if `numcats' == 1 { 	// continuous IVs
	*A start() list multiplies the rows of this variable by its number of bases
	local nlv_i = `nlev_me' * `nsl`i''
	local cvspec_i "`cvspec'"
	local mcoutamp_i "`mcoutamp'"
	if `nsl`i'' > 1 {
		local nrows_i = `nlv_i'
		if `nummods' == 1 & `mod1cats' != 1  local nrows_i = `mod1cats' * `nlv_i'
		if `nummods' >= 2                     local nrows_i = `mcnrolef' * `nlv_i'
		local cvspec_i ""
		forvalues c = 2/`nrows_i' {
			local cvspec_i "`cvspec_i'&"
			}
		local cvspec_i "`cvspec_i'-"
		local mcoutamp_i ""
		if `nummods' >= 2 {
			forvalues c = 1/`=`mcnrolef' * `nlv_i'' {
				local mcoutamp_i "`mcoutamp_i'&"
				}
			}
		}
	if "`totalme'" != "" {	// Total ME row(s): (subhdr) + role x level
		local totsub = cond(`nummods' >= 2 | `nlv_i' > 1, 1, 0)
		local trolef = `mcnrolef'
		local totrows = `totsub' + `trolef' * `nlv_i'
		forvalues tr = 1/`totrows' {
			local rowspec "`rowspec'&"
			}
		}
	if `mod1cats' != 1 & `nummods' >= 2 {
			forvalues c = 2/`mod1cats' {
				local rowspec "`rowspec'`mcoutamp_i'"

					if `c' == `mod1cats' {
						local rowspec "`rowspec'`cvspec_i'"
					}
			}
		}
	else {
		local rowspec "`rowspec'`cvspec_i'"
		}
	}

	if `numcats' == 2 {		// binary IVs
		if "`totalme'" != "" {	// Total ME row(s): (subhdr) + role x level
			local totsub = cond(`nummods' >= 2 | `nlev_me' > 1, 1, 0)
			local trolef = `mcnrolef'
			local totrows = `totsub' + `trolef' * `nlev_me'
			forvalues tr = 1/`totrows' {
				local rowspec "`rowspec'&"
				}
			}
		if `mod1cats' != 1 & `nummods' >= 2 {
			forvalues c = 2/`mod1cats' {
				local rowspec "`rowspec'`mcoutamp'"

					if `c' == `mod1cats' {
						local rowspec "`rowspec'`bvspec'"
					}
			}
		}
		else {
			local rowspec "`rowspec'`bvspec'"
		}

	}
	
	if `numcats' >= 3 {		// nominal IVs
		local 	fv = strpos("`var'", ".") + 1 		// find where . is
		local 	varname = substr("`var'",`fv',.) 	// strip fv prefix
		qui 	levelsof `varname' `meclevif', local(levels)
		local 	totcats : word count `levels'
		local 	ncontr = `mcncontr_`vnum''	// vs-base (k-1) or all pairs
	
		if "`meinequality'" != "" {
			local mineqsub = 0			// subheader row?
			if `mod1cats' > 1 | `nummods' >= 2 | `nlev_me' > 1  local mineqsub = 1
			local mrolef = `mcnrolef'		// rows per outcome per level (models, + Difference with two)
			local mnwt = 1				// weighted+unweighted with all
			if "`meineqtype'" == "all"  local mnwt = 2
			local mineqrows = `mnwt' * (`mineqsub' + `mod1cats' * `mrolef' * `nlev_me')
			forvalues mr = 1/`mineqrows' {
				local rowspec "`rowspec'&"
				}
			}

		if "`totalme'" != "" {		// Total ME Ineq. row(s) (summed over outcomes)
			local totsub = 0
			if `nummods' >= 2 | `nlev_me' > 1  local totsub = 1
			local trolef = `mcnrolef'
			local tnwt = 1
			if "`totmetype'" == "all"  local tnwt = 2
			local totrows = `tnwt' * (`totsub' + `trolef' * `nlev_me')
			forvalues tr = 1/`totrows' {
				local rowspec "`rowspec'&"
				}
			}

		if `mod1cats' != 1 & `nummods' >= 2 {
			forvalues h = 1/`ncontr' {		// Loop through the contrast list
			local rowspec "`rowspec'`nvspec'"
		
			forvalues c = 2/`mod1cats' {
				local rowspec "`rowspec'`mcoutamp'"
				}
			if `h' == `ncontr' {
				*Replace last & with - for line ending nominal var output
				local rowspec = substr("`rowspec'",1,length("`rowspec'")-1)
				local rowspec "`rowspec'-"
				}
			}		
		}
		
		else {
			forvalues h = 1/`ncontr' {		// Loop through the contrast list
			local rowspec "`rowspec'`nvspec'"
		
			if `h' == `ncontr' {
				*Replace last & with - for line ending nominal var output
				local rowspec = substr("`rowspec'",1,length("`rowspec'")-1)
				local rowspec "`rowspec'-"
				}
			}
		}
	}
	if "`rratios'" != "" & `rrn`i'' > 0 {
		local rowspec = substr("`rowspec'", 1, length("`rowspec'") - 1)
		forvalues c = 1/`rrn`i'' {
			local rowspec "`rowspec'&"
			}
		local rowspec "`rowspec'-"
		}
}	

local 	rowspec = substr("`rowspec'",1,length("`rowspec'")-1)
local 	rowspec "`rowspec'&"		// so end of table does not have line

*What is being predicted
if "`plab1'" != "" {
	di ""
	local mecplnb noblank
	local mecplabsame = 1
	forvalues j = 2/`nummods' {
		if "`plab`j''" != "" & "`plab`j''" != "`plab1'"  local mecplabsame = 0
		}
	if `nummods' == 1 | `mecplabsame' == 1 {
		di as text "Predicting: " as result "`plab1'"
		}
	else {
		local mecplabtxt ""
		forvalues j = 1/`nummods' {
			if "`plab`j''" == ""  continue
			if "`mecplabtxt'" != ""  local mecplabtxt "`mecplabtxt', "
			local mecplabtxt "`mecplabtxt'`plab`j'' (`mod`j'lab')"
			}
		di as text "Predicting: " as result "`mecplabtxt'"
		}
	}

*Display table
matlist _mecompare, title("`N_title'") 	///
		cspec("`colspec'") rspec("`rowspec'") nodotz underscore `mecplnb'
if "`mecne'" != ""  _mec_nenote `nummods'

if `"`cochange'"' != "" {
	di ""
	di as text "NOTE: `change2': `ccnote'."
	}

if "`mcmeth'" != ""  _mec_mcnote `mcmeth' `mcadj'

if "`rrnote'" != "" {
	di ""
	di as text "NOTE: no ratio is reported for a rate of change ({opt amount(rate)}) " /*
	*/ "or where a prediction is zero or negative."
	}

if "`groups'" != "" & "`amount'" == "sd" {
	di ""
	if "`groupsd'" != "" {
*		groupsd: each group's SD, from that group's own observations
		local mecgsdtxt "`mod1lab' uses its own `N1' observations"
		forvalues j = 2/`nummods' {
			if `j' == `nummods'  local mecgsdtxt "`mecgsdtxt' and `mod`j'lab' its own `N`j''"
			else                 local mecgsdtxt "`mecgsdtxt', `mod`j'lab' its own `N`j''"
			}
		di as text "NOTE: SD's are group-specific: `mecgsdtxt'."
		}
	else {
		qui count if `mec_sample' == 1
		local mecgrptxt "both groups"
		if `nummods' >= 3  local mecgrptxt "the groups"
		di as text "NOTE: SD's are based on all `r(N)' observations pooled " /*
		*/ "across `mecgrptxt'."
		}
	}

if "`warn_twosd'" != "" {
	di ""
	di as text "NOTE: for twosd we recommend a centered change (now the " /*
	*/ "default); you specified {opt uncentered}."
	}

*Survival routes: say which survival-time quantity the rows are on (margins' default differs by command)
local mecsl ""
forvalues j = 1/`nummods' {
	local mecsl `"`mecsl' "`mod`j''" "`cmd`j''""'
	}
_mec_survnote `"`predict'"' `"`mecexpr'`mecex'"' "`time'" `nummods' `mecsl'
if `"`mecsubspec'"' != "" {
	local mecsm = cond(`nummods' == 1, "model was", "models were")
	di ""
	di as text "NOTE: the `mecsm' fit with {cmd:svy, subpop(`mecsubpop')}, so the marginal effects " /*
	*/ "are averaged over that subpopulation, and the standard deviations and other quantities " /*
	*/ "taken from the data are computed in the subpopulation too."
	}

*One difference per outcome; under groupme each model averages over its own group
if "`groupme'" != "" {
	qui est restore `mecsys'
	`cmdqui' `marginscmd' `if' `in', `mimarginsspec' `predspec' /*
		*/ over(`mecgsamp')`mecsubspec' post
	di ""
	di as text "Average conditional difference in the outcome " /*
	*/ "(`mod2lab' - `mod1lab'),"
	di as text "each model averaged over its own sample:"
	forvalues gmo = 1/`mod1cats' {
		local gmo2 = `gmo' + `mod1cats'
*Specialized route: the same margins call returns one column per model
		if "`s2spec1'" != "" & `s2spec1' == 1 ///
			qui lincom _b[`mod2':_cons] - _b[`mod1':_cons]
		else ///
			qui lincom _b[`gmo2'._predict`g2spec'] - _b[`gmo'._predict`g1spec']
		local gme_est = r(estimate)
		local gme_se = r(se)
		local gme_z = `gme_est' / `gme_se'
		local gme_p = 2*normal(-abs(`gme_z'))
		if `mod1cats' == 1  local gmolab ""
		else                local gmolab "Pr(`out_1_`gmo'')"
		di as result "    `gmolab'" _col(26) "Estimate = " %9.`dec'f `gme_est' /*
		*/ "   SE = " %9.`dec'f `gme_se' "   p = " %6.3f `gme_p'
		}
	if `mod1cats' > 1 {
		di as text "    (differences across the outcome categories sum to 0)"
		}
	qui est restore mec_margins
	}

*Post e(b)/e(V) so coefplot, esttab and table work on the MEs; full table kept in e(table)
local K = `me_num' - 1

if `K' > 0 {

	local meckeys ""
	local mecns ""
	forvalues j = 1/`nummods' {
		local meckeys "`meckeys' `rkey`j''"
		local mecns "`mecns' `N`j''"
		}
	_mec_post `K' `nummods' `ismi' `mec_sample' "`groups'" "`store'" "`dv1name'" "`rkeyD'" "`meckeys'" "`mecns'" "`MEC_eqn'" "`MEC_rol'" `"`MEC_ctr'"' "`MEC_lev'" `"`MEC_nam'"' "`mecne'" `mecmx'
*Post the prediction label(s); per-model macros only when the models disagree
	if `"`plab1'"' != "" {
		ereturn local predict_label `"`plab1'"'
		local mecplabdiff = 0
		forvalues j = 2/`nummods' {
			if `"`plab`j''"' != "" & `"`plab`j''"' != `"`plab1'"'  local mecplabdiff = 1
			}
		if `mecplabdiff' == 1 {
			forvalues j = 1/`nummods' {
				ereturn local predict`j'_label `"`plab`j''"'
				}
		}
	}
	if `"`marginsopt'"' != ""  ereturn local marginsopt `"`marginsopt'"'
	if `mcadj' == 1  ereturn local mcompare "`mcmeth'"
	*Stash the matlist display specs for replay (strip embedded quotes)
	local __dt : subinstr local N_title `"""' "", all
	local __dt = stritrim("`__dt'")
	ereturn local dtitle `"`__dt'"'
	ereturn local dcspec `"`colspec'"'
	ereturn local drspec `"`rowspec'"'
*Copy: ereturn matrix would move the source
	ereturn matrix table = _mecompare, copy
	ereturn scalar n_vars = `mecnvars'
	ereturn scalar n_mods = `nummods'
	*Unrecoverable quantities post as 0; counts and a completeness flag are returned
	ereturn scalar k_failed = `__nmiss'
	ereturn scalar V_zeroed = `__vmiss'
	ereturn scalar k_noest = `: word count `mecne''
	if `__nmiss' == 0 & `__vmiss' == 0  ereturn scalar V_complete = 1
	else                                ereturn scalar V_complete = 0
	*names of the persistent variables mecompare created, if any
	if "`mecdv1'" != ""  ereturn local mec_dv1 "`mecdv1'"
	if "`mecdv2'" != ""  ereturn local mec_dv2 "`mecdv2'"
	}

*Label the _est_ markers at return; any estimates housekeeping can reset them, and _rc is saved/restored so the block is invisible to the caller
local __rcsave = _rc
capture label variable _est_`mecsys' "mecompare: est. sample for stored system `mecsys'"
capture label variable _est_mec_margins "mecompare: est. sample for stored margins mec_margins"
capture label variable _est__mec_src "mecompare: est. sample for source-model stash _mec_src"
local __nh : word count `mecholdn'
forvalues __h = 1/`__nh' {
	local __hv : word `__h' of `mecholdn'
	local __hw : word `__h' of `mecholdw'
	capture label variable _est_`__hv' "suest2: est. sample for private copy of `__hw'"
	}
capture error `__rcsave'

end		
	
	
capture program drop _mec_nest
program define _mec_nest, eclass
*Effects a model cannot estimate: the part from one model has no variance (or no slope), or uses a margin margins could not estimate
	version 16.0
	gettoken K 0 : 0
	gettoken nummods 0 : 0
	gettoken pfx 0 : 0
	forvalues k = 1/`K' {
		gettoken mexp`k' 0 : 0
		}
	c_local mecne ""
	*The margins each effect uses
	local cells ""
	forvalues k = 1/`K' {
		local r`k' ""
		local s `"`mexp`k''"'
		local q = strpos(`"`s'"', "_b[")
		while `q' > 0 {
			local s = substr(`"`s'"', `q' + 3, .)
			local c = strtrim(substr(`"`s'"', 1, strpos(`"`s'"', "]") - 1))
			if "`c'" != "" {
				local cells : list cells | c
				local r`k' `r`k'' `: list posof "`c'" in cells'
				}
			local q = strpos(`"`s'"', "_b[")
			}
		}
	local p : word count `cells'
	if `p' == 0  exit
	*Each margin's model (0 when no model's prefix matches)
	local grp ""
	local cs ""
	local i = 0
	foreach c of local cells {
		local ++i
		local g = (`nummods' == 1)
		foreach t of local pfx {
			local tp = substr("`t'", strpos("`t'", "|") + 1, .)
			if strpos("`c'", "`tp'") == 1  local g = substr("`t'", 1, strpos("`t'", "|") - 1)
			}
		local grp `grp' `g'
		local cs `"`cs' (C`i': _b[`c'])"'
		}
	*The margins' covariance; then each effect's slopes, which nlcom returns beside the margins when V is the identity
	tempname V vd mb b I R G Gg C D
	qui est restore mec_margins
	capture qui nlcom `cs'
	if _rc  exit
	matrix `V' = r(V)
	matrix `vd' = vecdiag(`V')
	matrix `mb' = r(b)
	matrix `b' = e(b)
	matrix `I' = I(colsof(`b'))
	capture ereturn repost b = `b' V = `I', rename
	if _rc {
		qui est restore mec_margins
		exit
		}
	local es ""
	forvalues k = 1/`K' {
		local es `"`es' (ME`k': `mexp`k'')"'
		}
	capture qui nlcom `es' `cs'
	if _rc == 0 {
		matrix `R' = r(V)
		matrix `G' = `R'[1..`K', `=`K'+1'...]
		}
	else {
		matrix `G' = J(`K', `p', .)
		forvalues k = 1/`K' {
			capture qui nlcom (ME`k': `mexp`k'') `cs'
			if _rc == 0 {
				matrix `R' = r(V)
				matrix `R' = `R'[1, 2...]
				matrix `G'[`k', 1] = `R'
				}
			}
		}
	qui est restore mec_margins
	*Flag an effect that uses a margin margins could not estimate (posted as 0 with no variance), or whose part from one model has no variance or no slope
	local gs ""
	forvalues k = 1/`K' {
		local f`k' = 0
		local m`k' ""
		foreach i of local r`k' {
			if `vd'[1,`i'] == 0 & `mb'[1,`i'] == 0  local f`k' = 1
			local g : word `i' of `grp'
			local m`k' : list m`k' | g
			}
		local gs : list gs | m`k'
		}
	foreach g of local gs {
		matrix `Gg' = J(1, `p', 0)
		forvalues i = 1/`p' {
			if "`: word `i' of `grp''" == "`g'"  matrix `Gg'[1,`i'] = 1
			}
		matrix `Gg' = `G' * diag(`Gg')
		matrix `C' = `Gg' * `V' * `Gg''
		matrix `D' = hadamard(`Gg', `Gg') * `vd''
		forvalues k = 1/`K' {
			if `f`k'' | !`: list posof "`g'" in m`k''  continue
			if missing(`D'[`k',1])  continue
			if !(`D'[`k',1] > 0) | `C'[`k',`k'] <= 1e-12*`D'[`k',1]  local f`k' = 1
			}
		}
	local ne ""
	forvalues k = 1/`K' {
		if `f`k''  local ne `ne' `k'
		}
	c_local mecne "`ne'"
end

capture program drop _mec_vfix
program define _mec_vfix, eclass
*margins can post no variance at all when one margin has none (xtreg, fe at the observed values); rebuild it from e(Jacobian)
	version 16.0
	args Vs
	capture confirm matrix `Vs'
	if _rc  exit
	capture confirm matrix e(Jacobian)
	if _rc  exit
	tempname V J
	matrix `V' = e(V)
	matrix `J' = e(Jacobian)
	if colsof(`J') != colsof(`Vs')  exit
	mata: st_local("mecok", strofreal(!any(st_matrix("`V'") :!= 0) & any(st_matrix("`J'") :!= 0)))
	if !`mecok'  exit
	matrix `V' = `J' * `Vs' * `J''
	matrix `V' = (`V' + `V'') / 2
	*A margin with no variance gets an exact zero row and column; rounding left in them makes the repost post zeros
	mata: st_local("mecmx", strofreal(max(diagonal(st_matrix("`V'")))))
	forvalues i = 1/`=rowsof(`V')' {
		if `V'[`i',`i'] > 1e-12*`mecmx'  continue
		forvalues j = 1/`=rowsof(`V')' {
			matrix `V'[`i',`j'] = 0
			matrix `V'[`j',`i'] = 0
			}
		}
	matrix rownames `V' = `: rowfullnames e(V)'
	matrix colnames `V' = `: colfullnames e(V)'
	ereturn repost V = `V'
end

capture program drop _mec_nenote
program define _mec_nenote
	args nummods
	di ""
	if `nummods' == 2  di as text "NOTE: an effect that a model cannot estimate is shown as . (for " /*
		*/ "example, the variable was omitted from that model, or does not vary within groups " /*
		*/ "in a fixed-effects model), and so is any Difference that uses it."
	else  di as text "NOTE: an effect that a model cannot estimate is shown as . (for " /*
		*/ "example, the variable was omitted from that model, or does not vary within groups " /*
		*/ "in a fixed-effects model)."
end

*noestimcheck for a fixed-effects model, unless an interaction cell is empty (an omitted term with no base level)
capture program drop _mec_noec
program define _mec_noec
	local ok 1
	foreach c in `: colnames e(b)' {
		if !strpos("`c'", "#")  continue
		local om 0
		local ba 0
		foreach u in `: subinstr local c "#" " ", all' {
			local h = substr("`u'", 1, strpos("`u'", ".") - 1)
			if ustrregexm("`h'", "o$")  local om 1
			if ustrregexm("`h'", "^[0-9]+bo?$")  local ba 1
			}
		if `om' & !`ba'  local ok 0
		}
	if `ok'  c_local mecnoec " noestimcheck"
end

capture program drop _mec_tpopt
program define _mec_tpopt
*twopart(): the parts named, each first part then its second part, else models() in pairs; duan or normal alone or after a comma
	version 16.0
	gettoken x 0 : 0
	gettoken models 0 : 0
	gettoken tp 0 : 0
	local tp = strtrim(`"`tp'"')
	local type "default"
	if strpos(`"`tp'"', ",") {
		local type = lower(strtrim(substr(`"`tp'"', strpos(`"`tp'"', ",") + 1, .)))
		local tp = strtrim(substr(`"`tp'"', 1, strpos(`"`tp'"', ",") - 1))
		if "`type'" == ""  local type "default"
		}
	else if inlist(lower(`"`tp'"'), "default", "duan", "normal") {
		local type = lower(`"`tp'"')
		local tp ""
		}
	if !inlist("`type'", "default", "duan", "normal") {
		di as err "{opt twopart()} takes {opt duan} or {opt normal}, alone or after the models' names " /*
		*/ "and a comma; for the default, type {opt twopart}."
		exit 198
		}
	local n : word count `tp'
	if `n' == 0 {
		local n : word count `models'
		if `n' < 2 | mod(`n', 2) {
			di as err "With {opt twopart}, {opt models( )} lists each two-part model's first part " /*
			*/ "and then its second part, so it needs an even number of models. To compare a " /*
			*/ "two-part model with other models, name its two parts in {opt twopart( )}."
			exit 198
			}
		}
	else if mod(`n', 2) {
		di as err "{opt twopart( )} names each two-part model's first part and then its second part, " /*
		*/ "so it needs an even number of models."
		exit 198
		}
	if `x' {
		di as err "{opt twopart} sets the prediction, so it cannot be combined with {opt groups}, " /*
		*/ "{opt predict()}, {opt engine(gsem)}, or {opt expression()} in {opt marginsopt()}."
		exit 198
		}
	c_local twopart "`type'"
	c_local mectpm "`tp'"
end

capture program drop _mec_tpchk
program define _mec_tpchk
*twopart: each pair a logit/probit first part and a glm/regress second part fit on its positive outcomes; the table's order
	version 16.0
	gettoken type 0 : 0
	gettoken tpm 0 : 0
	gettoken ismi 0 : 0
	if `ismi' == 1 {
		di as err "{opt twopart} is not available with {cmd:mi estimate} results."
		exit 198
		}
	tempname h
	_estimates hold `h', copy restore nullok
	local n = 0
	local models ""
	while `"`0'"' != "" {
		local ++n
		foreach x in mod cmd samp dv ml ca {
			gettoken `x'`n' 0 : 0
			}
		local models `models' `mod`n''
		}
	if "`tpm'" == ""  local tpm "`models'"
	local reg = 0
	local units ""
	local keys ""
	forvalues p = 1/`=`: word count `tpm''/2' {
		local a : word `=2*`p'-1' of `tpm'
		local b : word `=2*`p'' of `tpm'
		foreach m in a b {
			if !`: list posof "``m''" in models' {
				di as err "{bf:``m''} is named in {opt twopart( )} but not in {opt models( )}."
				exit 198
				}
			}
		local j : list posof "`a'" in models
		local k : list posof "`b'" in models
		local ok = inlist("`cmd`j''", "logit", "logistic", "probit", "cloglog", "hetprobit")
		if "`cmd`j''" == "glm" {
			qui estimates restore `mod`j''
			local ok = lower("`e(varfunct)'") == "bernoulli"
			}
		if !`ok' {
			di as err "With {opt twopart}, a first part must be a model of whether the outcome is positive: " /*
			*/ "{cmd:logit}, {cmd:probit}, {cmd:cloglog}, {cmd:hetprobit}, or {cmd:glm} with a binomial " /*
			*/ "family; {bf:`mod`j''} is a {cmd:`cmd`j''} model."
			exit 198
			}
		if !inlist("`cmd`k''", "glm", "regress", "poisson", "nbreg") {
			di as err "With {opt twopart}, a second part must be a {cmd:glm}, {cmd:regress}, {cmd:poisson}, or {cmd:nbreg} model; " /*
			*/ "{bf:`mod`k''} is a {cmd:`cmd`k''} model."
			exit 198
			}
		qui count if `samp`k'' == 1 & !(`samp`j'' == 1 & `dv`j'' != 0)
		if r(N) > 0 {
			di as err "The second part {bf:`mod`k''} uses `r(N)' observations that the first part " /*
			*/ "{bf:`mod`j''} does not count as positive. Fit the second part on the observations " /*
			*/ "with a positive outcome, as in {cmd:glm y x if y > 0}."
			exit 198
			}
		local t "default"
		if "`type'" != "default" & "`cmd`k''" == "regress" {
			local t "`type'"
			local reg = 1
			}
		local units `units' `j'-`k'-`t'
		local keys `keys' `=100*min(`j', `k') + `p''
		}
	if "`type'" != "default" & `reg' == 0 {
		di as err "{opt `type'} needs a {cmd:regress} model of the log of the outcome as a second part."
		exit 198
		}
	forvalues j = 1/`n' {
		if `: list posof "`mod`j''" in tpm'  continue
		if `ml`j'' != 0 {
			di as err "With {opt twopart}, the models beside the two-part models must be single-level " /*
			*/ "models; {bf:`mod`j''} is a {cmd:`cmd`j''} model."
			exit 198
			}
		local units `units' `j'
		local keys `keys' `=100*`j''
		}
*The table keeps the order of models(), a pair in its first-listed model's place
	numlist "`keys'", sort
	local out ""
	foreach q in `r(numlist)' {
		local i : list posof "`q'" in keys
		local out `out' `: word `i' of `units''
		}
	c_local mecunits "`out'"
end

capture program drop _mec_tpunits
program define _mec_tpunits
*twopart: renumbers the caller's model locals, a pair one model, and builds each model's prediction and a pair's label
	version 16.0
	gettoken units 0 : 0
	gettoken md 0 : 0
	gettoken m1n 0 : 0
	gettoken m2n 0 : 0
	gettoken rD 0 : 0
	gettoken ex 0 : 0
	if "`units'" == "" {
		di as err "{opt twopart} needs at least two models in {opt models( )}: a two-part model's first part and its second part."
		exit 198
		}
	local n = 0
	while `"`0'"' != "" {
		local ++n
		foreach x in mod N dv cmd iv fu fv ca sp sa {
			gettoken `x'`n' 0 : 0
			}
		}
	local u = 0
	local ps ""
	foreach t of local units {
		local ++u
		if strpos("`t'", "-") {
			local t = subinstr("`t'", "-", " ", .)
			local a : word 1 of `t'
			local b : word 2 of `t'
			local ty : word 3 of `t'
			c_local mod`u' "`mod`a''+`mod`b''"
			c_local mod`u'lab "`mod`a''+`mod`b''"
			c_local N`u' "`N`a''"
			c_local dv`u'name "`dv`b''"
			c_local cmd`u' "`cmd`a''/`cmd`b''"
			local l : list iv`a' | iv`b'
			c_local list_ivs`u' "`l'"
			local l : list fu`a' | fu`b'
			c_local mecfull`u' "`l'"
			local l : list fv`a' | fv`b'
			c_local fvivs`u' "`l'"
			c_local mod`u'cats 1
			c_local s2spec`u' 0
			c_local mod`u'samp "`sa`a''"
			local rk`u' = strtoname(substr("`mod`a''_`mod`b''", 1, 28))
			local o = cond("`ty'" == "default", "", "`ty'")
			local ps "`ps' predict(twopart(`mod`a'' `mod`b'') `o')"
			if "`ty'" == "default"  c_local mectpl`u' "Two-part mean of `dv`b''"
			else  c_local mectpl`u' "Two-part mean of exp(`dv`b''), `ty'"
			}
		else {
			c_local mod`u' "`mod`t''"
			c_local mod`u'lab "`mod`t''"
			c_local N`u' "`N`t''"
			c_local dv`u'name "`dv`t''"
			c_local cmd`u' "`cmd`t''"
			c_local list_ivs`u' "`iv`t''"
			c_local mecfull`u' "`fu`t''"
			c_local fvivs`u' "`fv`t''"
			c_local mod`u'cats "`ca`t''"
			c_local s2spec`u' "`sp`t''"
			c_local mod`u'samp "`sa`t''"
			c_local mectpl`u' ""
			local rk`u' = strtoname(substr("`mod`t''", 1, 28))
			local p ""
			local r `"`ex'"'
			while `"`r'"' != "" {
				gettoken k r : r
				gettoken v r : r
				if "`k'" == "`mod`t''" {
					local p `"predict(model(`mod`t'') expression(`v'))"'
					c_local mectpl`u' `"`v'"'
					}
				}
			local r `"`md'"'
			if `"`p'"' != ""  local r ""
			while `"`r'"' != "" {
				gettoken k r : r, bind
				if strpos(`"`k'"', "predict(model(`mod`t''))") == 1 | strpos(`"`k'"', "predict(model(`mod`t'') ") == 1  local p `"`p' `k'"'
				}
			if `"`p'"' == ""  local p "predict(model(`mod`t''))"
			local ps `"`ps' `p'"'
			}
		}
	forvalues j = 1/`u' {
		if "`rk`j''" == "`rD'"  local rk`j' "`rk`j''_`j'"
		forvalues q = 1/`=`j'-1' {
			if "`rk`j''" == "`rk`q''"  local rk`j' "`rk`j''_`j'"
			}
		c_local rkey`j' "`rk`j''"
		}
	c_local nummods `u'
	c_local mectpps `"`ps'"'
	if "`m1n'" != ""  c_local mod1lab "`m1n'"
	if "`m2n'" != "" & `u' >= 2  c_local mod2lab "`m2n'"
	if `u' == 1 {
		c_local mod2lab ""
		c_local rkey2 ""
		}
end

capture program drop _mec_exopt
program define _mec_exopt
*expression(): a (name: formula) part for each model, or one formula alone; refuses what sets the prediction otherwise
	version 16.0
	gettoken ex 0 : 0
	gettoken x 0 : 0
	gettoken eng 0 : 0
	gettoken mo 0 : 0
	if "`x'" != "" | lower(strtrim(`"`eng'"')) == "gsem" | strpos(lower(`"`mo'"'), "expression(") {
		di as err "{opt expression()} sets each model's prediction, so it cannot be combined with {opt predict()}, " /*
		*/ "{opt groups}, {opt time()}, {opt ownsample}, {opt engine(gsem)}, or {opt expression()} in {opt marginsopt()}."
		exit 198
		}
	local ex = strtrim(`"`ex'"')
	local l ""
	local names ""
	if !ustrregexm(`"`ex'"', "^\( *[A-Za-z_][A-Za-z0-9_]* *:")  local l `"`"."' `"`ex'"'"'
	else {
		while `"`ex'"' != "" {
			gettoken p ex : ex, match(par)
			if "`par'" != "(" | !ustrregexm(`"`p'"', "^ *([A-Za-z_][A-Za-z0-9_]*) *:(.*)$") {
				di as err "{opt expression()} takes a part for each model, (name: formula), as in " /*
				*/ "{cmd:expression((ZINB: 50*(predict(n) - 1 + predict(pr(0)))) (LogOLS: predict(duan) - 1))}."
				exit 198
				}
			local nm = ustrregexs(1)
			local f = strtrim(ustrregexs(2))
			if `: list nm in names' {
				di as err "{bf:`nm'} has two formulas in {opt expression()}."
				exit 198
				}
			local names `names' `nm'
			local l `"`l' `"`nm'"' `"`f'"'"'
			local ex = strtrim(`"`ex'"')
			}
		}
	local r `"`l'"'
	while `"`r'"' != "" {
		gettoken nm r : r
		gettoken f r : r
		if !strpos(`"`f'"', "predict(") | ustrregexm(`"`f'"', "predict\([^()]*mod[a-z]*\(") {
			di as err "A formula in {opt expression()} is made of its own model's predictions, as in " /*
			*/ "{cmd:50*(predict(n) - 1 + predict(pr(0)))}: it needs a {cmd:predict()}, and {cmd:model()} is left out."
			exit 198
			}
		}
	c_local mecexl `"`l'"'
	c_local mecex 1
end

capture program drop _mec_exchk
program define _mec_exchk
*expression(): each formula names a model of models() outside the two-part pairs; every model single-level; a formula gives one quantity
	version 16.0
	gettoken l 0 : 0
	gettoken tpm 0 : 0
	gettoken tp 0 : 0
	gettoken ismi 0 : 0
	if `ismi' == 1 {
		di as err "{opt expression()} is not available with {cmd:mi estimate} results."
		exit 198
		}
	local n = 0
	local models ""
	while `"`0'"' != "" {
		local ++n
		foreach x in mod cmd samp dv ml ca {
			gettoken `x'`n' 0 : 0
			}
		local models `models' `mod`n''
		if `ml`n'' != 0 {
			di as err "With {opt expression()}, the models must be single-level models; " /*
			*/ "{bf:`mod`n''} is a {cmd:`cmd`n''} model."
			exit 198
			}
		}
	if "`tp'" != "" & "`tpm'" == ""  local tpm "`models'"
	while `"`l'"' != "" {
		gettoken nm l : l
		gettoken f l : l
		if "`nm'" == "." {
			di as err "With two or more models, name each formula's model in {opt expression()}, as in " /*
			*/ "{cmd:expression((`mod1': }{it:formula}{cmd:) (`mod2': }{it:formula}{cmd:))}."
			exit 198
			}
		local j : list posof "`nm'" in models
		if `j' == 0 {
			di as err "{bf:`nm'} is named in {opt expression()} but not in {opt models( )}."
			exit 198
			}
		if `: list nm in tpm' {
			di as err "{bf:`nm'} is a part of a two-part model, which keeps its two-part prediction; " /*
			*/ "{opt expression()} gives formulas for the other models."
			exit 198
			}
		c_local mod`j'cats 1
		}
	if "`tp'" == "" {
		numlist "1/`n'"
		c_local mecunits "`r(numlist)'"
		}
end

capture program drop _mec_exone
program define _mec_exone, eclass
*expression() with one model: through suest2, as time() goes, so the formula's predictions are the system's
	version 16.0
	gettoken l 0 : 0
	gettoken q 0 : 0
	gettoken cm 0 : 0
	gettoken ismi 0 : 0
	gettoken m 0 : 0
	gettoken lab 0 : 0
	gettoken nm l : l
	gettoken f l : l
	if `"`l'"' != "" | !inlist("`nm'", ".", "`m'", "`lab'") {
		di as err "With one model, {opt expression()} takes one formula, alone or as ({bf:`lab'}: {it:formula})."
		exit 198
		}
	if `ismi' == 1 {
		di as err "{opt expression()} is not available with {cmd:mi estimate} results."
		exit 198
		}
	if "`e(prefix)'" != "svy"  c_local mecvct "Robust"
	if "`cm'" != "" {
		di ""
		di as text "suest2 model is: "
		di as result "    suest2 `m', nowarn"
		}
	`q' suest2 `m', nowarn
	c_local predspec `"predict(model(`m') expression(`f'))"'
	c_local mectl1 `"`f'"'
	c_local mod1cats 1
end

capture program drop _mec_vcenote
program define _mec_vcenote
*The note on standard errors when a stored model was not fit with vce(robust)
	version 16.0
	gettoken issvy 0 : 0
	gettoken ismi 0 : 0
	gettoken nummods 0 : 0
	forvalues j = 1/`nummods' {
		gettoken mod`j' 0 : 0
		gettoken cmd`j' 0 : 0
		gettoken vcetype`j' 0 : 0
		gettoken mecml`j' 0 : 0
		}
local vcerobustall = 1
local mecvcelist ""
local mecmlany = 0
local mecivany = 0
forvalues j = 1/`nummods' {
	if !inlist("`vcetype`j''", "robust", "cluster")  local vcerobustall = 0
	if `mecml`j'' == 1  local mecmlany = 1
	if `mecml`j'' == 2  local mecivany = 1
	local mecvcelist "`mecvcelist' `mod`j'' ({cmd:`cmd`j''}),"
	}
local mecvcelist = substr(trim("`mecvcelist'"), 1, length(trim("`mecvcelist'")) - 1)
if `vcerobustall' == 0 & `issvy' != 1 & `ismi' != 1 {
	di ""
	if `mecmlany' == 1 {
	di in red "NOTE: {cmd:mecompare} clusters the standard errors on the " /*
	*/ "highest-level group of the multilevel or panel model(s), so they " /*
	*/ "will differ from the models' own. Fit every model without " /*
	*/ "vce(robust); {cmd:mecompare} supplies the clustering."
	}
	else if `mecivany' == 1 {
	di in red "NOTE: with an {cmd:ivregress} model, {cmd:mecompare} computes " /*
	*/ "robust standard errors for every model itself. Fit every model " /*
	*/ "without vce(robust)."
	}
	else if `nummods' == 2 {
	di in red "{cmd:mecompare} uses vce(robust) for all models. " /*
	*/ "Standard errors from {cmd:mecompare} will differ from the " /*
	*/ "specified model(s) because vce(robust) was not used on at " /*
	*/ "least one of the models specified in the {it:models( )} " /*
	*/ "option. We strongly recommend refitting the first " /*
	*/ "({cmd:`cmd1'}) and second ({cmd:`cmd2'}) models with " /*
	*/ "vce(robust). See {help vce_option} for details on vce(robust)."
	}
	else {
	di in red "{cmd:mecompare} uses vce(robust) for all models. " /*
	*/ "Standard errors from {cmd:mecompare} will differ from the " /*
	*/ "specified model(s) because vce(robust) was not used on at " /*
	*/ "least one of the models specified in the {it:models( )} " /*
	*/ "option. We strongly recommend refitting the models " /*
	*/ "(`mecvcelist') with " /*
	*/ "vce(robust). See {help vce_option} for details on vce(robust)."
	}
	}	
end

capture program drop _mec_subpop
program define _mec_subpop
*Keep the svy subpopulation, e(subpop) = [varname] [if], in the analysis sample
	version 16.0
	gettoken mecsamp 0 : 0
	syntax [varname(default=none numeric)] [if]
	tempvar mecsp
	mark `mecsp' `if'
	if "`varlist'" != ""  qui replace `mecsp' = 0 if `varlist' == 0 | missing(`varlist')
	qui replace `mecsamp' = . if !`mecsp'
end

capture program drop _mec_survnote
program define _mec_survnote
*The note saying which quantity the survival-model rows are on
	version 16.0
	gettoken predict 0 : 0
	gettoken mecexpr 0 : 0
	gettoken time 0 : 0
	gettoken nummods 0 : 0
	forvalues j = 1/`nummods' {
		gettoken mod`j' 0 : 0
		gettoken cmd`j' 0 : 0
		}
local mecsstreg ""
local mecsmest ""
local mecscox ""
forvalues j = 1/`nummods' {
	if "`cmd`j''" == "streg"    local mecsstreg "`mecsstreg' `mod`j''"
	if "`cmd`j''" == "mestreg"  local mecsmest "`mecsmest' `mod`j''"
	if "`cmd`j''" == "stcox"    local mecscox "`mecscox' `mod`j''"
	}
if "`time'" != "" {
	local mecsurv "the {cmd:stcox} and {cmd:streg} rows are"
	if "`mecsstreg'" == ""  local mecsurv "the {cmd:stcox} rows are"
	if "`mecscox'" == ""    local mecsurv "the {cmd:streg} rows are"
	if `nummods' == 1       local mecsurv "the marginal effects are"
	di ""
	di as text "NOTE: `mecsurv' changes in the probability that the event has happened by " /*
	*/ "time `time'. See {help mecompare##survival}."
	exit
	}
if "`mecsstreg'`mecsmest'" != "" {
	local mecsext " Predicted survival times extrapolate beyond the observed follow-up when spells are censored."
	if `"`predict'`mecexpr'"' != "" {
		local mecsurv "the survival-model rows are changes in the prediction you requested"
		local mecsext ""
		}
	else if `nummods' == 1 {
		if "`mecsstreg'" != ""  local mecsurv "after {cmd:streg} the marginal effects are changes in the predicted median survival time (margins' default; after {cmd:mestreg} it is the predicted mean)"
		else                    local mecsurv "after {cmd:mestreg} the marginal effects are changes in the predicted mean survival time (margins' default; after {cmd:streg} it is the predicted median)"
		}
	else {
		if "`mecsstreg'" != ""  local mecsurv "the rows for`mecsstreg' ({cmd:streg}) are changes in the predicted median survival time"
		if "`mecsmest'" != "" & "`mecsurv'" != ""  local mecsurv "`mecsurv' and the rows for`mecsmest' ({cmd:mestreg}) in the predicted mean survival time"
		if "`mecsmest'" != "" & "`mecsurv'" == ""  local mecsurv "the rows for`mecsmest' ({cmd:mestreg}) are changes in the predicted mean survival time"
		local mecsurv "`mecsurv' (margins' defaults)"
		}
	di ""
	di as text "NOTE: `mecsurv'.`mecsext' Jones and Metzger (2019) and " /*
	*/ "Metzger and Jones (2022) recommend interpreting duration models through " /*
	*/ "survival probabilities at chosen times. For {cmd:streg} and {cmd:stcox} models, " /*
	*/ "{opt time(#)} gives the probability that the event has happened by a chosen time, " /*
	*/ "one minus the survival probability. See {help mecompare##survival}."
	}
end

capture program drop _mec_timechk
program define _mec_timechk
*time(): refuses what it cannot be combined with; a Cox model needs it; mectst flags the stcox and streg models
	version 16.0
	gettoken time 0 : 0
	gettoken pe 0 : 0
	gettoken te 0 : 0
	local te = lower("`te'")
	if "`time'" != "" & (`"`pe'"' != "" | !inlist("`te'", "", "suest2")) {
		di as err "{opt time()} sets the prediction, so it cannot be combined with {opt predict()}, " /*
		*/ "{opt expression()} in {opt marginsopt()}, {opt twopart}, or {opt engine(gsem)}."
		exit 198
		}
	tempname h
	_estimates hold `h', copy restore nullok
	local nst = 0
	local cox = 0
	local tst ""
	local snm ""
	local pnm ""
	foreach m of local 0 {
		capture qui est restore `m'
		if _rc  continue
		local nm "{bf:`m'}"
		if substr("`m'", 1, 2) == "__"  local nm "The model in memory"
		local c "`e(cmd)'"
		if "`c'" == "mi estimate"  local c "`e(cmd_mi)'"
		if ustrregexm(`"`e(cmdline_mi)'"', ":[ ]*(stcox|streg|mestreg)[ ,]")  local c = ustrregexs(1)
		local c2 "`e(cmd2)'"
		local st = inlist("stcox", "`c'", "`c2'") + 2*inlist("streg", "`c'", "`c2'")
		if `st' == 1 & "`time'" == "" {
			di as err "`nm' is a Cox model ({cmd:stcox}); give {opt time(#)}. The marginal effects " /*
			*/ "are then changes in the probability that the event has happened by that time."
			exit 198
			}
		if "`time'" == ""  continue
		local tst "`tst' `=`st' > 0'"
		if `st'  local ++nst
		if `st' == 1  local cox = 1
		if inlist("mestreg", "`c'", "`c2'") {
			di as err "`nm' is a {cmd:mestreg} model. {opt time()} gives the probability of the event " /*
			*/ "by a chosen time for {cmd:stcox} and {cmd:streg} models, not for {cmd:mestreg}."
			exit 198
			}
		local sv = "`e(prefix)'" == "svy" | ustrregexm(`"`e(cmdline_mi)'"', ":[ ]*svy[ ,:]")
		if `sv' & "`snm'" == ""  local snm "`nm'"
		if !`sv' & "`e(wtype)'" != "" & "`pnm'" == ""  local pnm "`nm'"
		}
	if "`time'" == ""  exit
	if `nst' == 0 {
		di as err "{opt time()} gives the probability of the event by a chosen time for {cmd:stcox} " /*
		*/ "and {cmd:streg} models, and none of the models is one."
		exit 198
		}
	if `cox' & "`pnm'`snm'" != "" {
		local nm = cond("`pnm'" != "", "`pnm'", "`snm'")
		local why = cond("`pnm'" != "", "weighted", "a {cmd:svy} result")
		di as err "`nm' is `why', and Cox models ({cmd:stcox}) cannot be combined with weights or {cmd:svy}."
		exit 198
		}
	c_local mectopt " time(`time')"
	c_local mectst "`tst'"
end

capture program drop _mec_timepred
program define _mec_timepred, eclass
*time(): one model also goes through suest2; stcox and streg rows on pr, the other models on their margins default
	version 16.0
	gettoken time 0 : 0
	gettoken n 0 : 0
	gettoken q 0 : 0
	gettoken cm 0 : 0
	gettoken tst 0 : 0
	gettoken m1 0 : 0
	local names `"`0'"'
	if `n' == 1 {
		local names "`m1'"
		if "`e(prefix)'" != "svy"  c_local mecvct "Robust"
		if "`cm'" != "" {
			di ""
			di as text "suest2 model is: "
			di as result "    suest2 `m1', nowarn time(`time')"
			}
		`q' suest2 `m1', nowarn time(`time')
		}
	local md `"`e(marginsdefault)'"'
	local ps ""
	local j = 0
	foreach m of local names {
		local ++j
		local tok "predict(model(`m'))"
		if `: word `j' of `tst'' {
			local tok "predict(model(`m') pr)"
			c_local mectl`j' "Pr(event by t=`time')"
			}
		else {
			local r `"`md'"'
			while `"`r'"' != "" {
				gettoken t r : r, bind
				if strpos(`"`t'"', "model(`m')") | strpos(`"`t'"', "model(`m' ")  local tok `"`t'"'
				}
			}
		local ps `"`ps' `tok'"'
		}
	c_local predspec `"`ps'"'
end

capture program drop _mec_ownchk
program define _mec_ownchk
*ownsample: refuses the options it cannot be combined with
	version 16.0
	syntax , n(integer) [g(string) t(string) o(string) e(string) c(string) m(string)]
	if `n' == 1 {
		di as err "{opt ownsample} averages each model over its own estimation sample, " /*
		*/ "so it needs two or more models in {opt models( )}."
		exit 198
		}
	local mecw ""
	local mecm = lower(`"`m'"')
	if "`g'" != ""  local mecw "{opt groups}, under which each model is already averaged over its own sample"
	else if "`t'" != ""  local mecw "{opt twopart}"
	else if `"`o'"' != ""  local mecw "{opt over()}"
	else if "`e'" == "gsem"  local mecw "{opt engine(gsem)}"
	else if `: list posof "atmeans" in c' | ustrregexm(`"`c'"', "[(] *(mean|median|p[0-9]+|min|max) *[)]") {
		local mecw "{opt atmeans}, or a statistic such as {bf:(mean)} in {opt covariates()}"
		}
	else if strpos(`"`mecm'"', "uncond")  local mecw "{opt vce(unconditional)} in {opt marginsopt()}"
	if "`mecw'" != "" {
		di as err "{opt ownsample} cannot be combined with `mecw'."
		exit 198
		}
end

capture program drop _mec_predok
program define _mec_predok
*Drops the observations a model cannot predict, as margins does; under ownsample refuses them and
*	marks each observation's pattern of samples: the sum of 2^(j-1) over the models j whose sample it is in
	version 16.0
	syntax , samp(varname) sys(name) pat(name) /*
		*/ [names(string) msamp(string) own(string) mi(integer 0) svy(integer 0)]
	if "`own'" != "" {
		local mecw ""
		if `mi'  local mecw "{cmd:mi estimate} results"
		else if `svy'  local mecw "{cmd:svy} results"
		if "`mecw'" != "" {
			di as err "{opt ownsample} cannot be combined with `mecw'."
			exit 198
			}
		}
	if `mi'  exit
	tempvar mecxb
	local mecbad ""
	local n : word count `names'
	forvalues j = 1/`n' {
		qui est restore `sys'
		local h `"`e(suest2_hold`j')'"'
		capture qui est restore `h'
		if _rc  continue
		capture drop `mecxb'
		capture qui predict double `mecxb' if `samp' == 1, xb
		if _rc  capture qui predict double `mecxb' if `samp' == 1
		if _rc  continue
		qui count if `samp' == 1 & missing(`mecxb')
		if r(N) > 0 {
			local mecnm : word `j' of `names'
			if "`mecbad'" != ""  local mecbad "`mecbad'; "
			local mecbad "`mecbad'{bf:`mecnm'}, `r(N)' observations"
			qui replace `samp' = . if `samp' == 1 & missing(`mecxb')
			}
		}
	qui est restore `sys'
	if "`own'" == ""  exit
	if "`mecbad'" != "" {
		di as err "{opt ownsample} needs every model to predict every observation in any " /*
		*/ "model's sample. Some cannot, because of missing values on their variables: `mecbad'."
		exit 459
		}
	qui gen long `pat' = 0 if `samp' == 1
	local j = 0
	foreach v of local msamp {
		local ++j
		qui replace `pat' = `pat' + 2^(`j' - 1) if `samp' == 1 & `v' == 1
		}
end

capture program drop _mec_ownpost
program define _mec_ownpost, eclass
*ownsample: model j's margin is the sum over patterns p of W_p / W_j times its margin within p, where W_p is
*	the observations of pattern p (weighted as margins weights them; suest2's model-by-model route posts no
*	e(sample), so mecompare's sample) and W_j those of model j's sample;
*	b = T b, V = T V T', posted under the names margins gives without over()
	version 16.0
	syntax , pat(varname) ncat(integer) names(string) samp(varname) [w(string)]
	local n : word count `names'
	tempname b V T b2 V2
	tempvar es
	matrix `b' = e(b)
	matrix `V' = e(V)
	local K = colsof(`b')
	local cn : colfullnames `b'
	local dfr = e(df_r)
	qui gen byte `es' = `samp' == 1 & !missing(`pat')
	forvalues j = 1/`n' {
		local W`j' = 0
		}
	qui levelsof `pat' if `es', local(pl)
	foreach p of local pl {
		qui summarize `es' if `es' & `pat' == `p' `w'
		local W_`p' = r(sum_w)
		forvalues j = 1/`n' {
			if mod(floor(`p' / 2^(`j' - 1)), 2)  local W`j' = `W`j'' + `W_`p''
			}
		}
	local tn ""
	local tkeys ""
	local nt = 0
	forvalues c = 1/`K' {
		local nm : word `c' of `cn'
		local eq ""
		local tl "`nm'"
		if strpos("`nm'", ":") {
			local eq = substr("`nm'", 1, strpos("`nm'", ":") - 1)
			local tl = substr("`nm'", strpos("`nm'", ":") + 1, .)
			}
		local tl : subinstr local tl "#" " ", all
		local out ""
		local key "`eq':"
		local p ""
		local k = 0
		foreach tok of local tl {
			if regexm("`tok'", "^([0-9]+)[a-z]*[.](.+)$") {
				local lv = regexs(1)
				local vn = regexs(2)
				if "`vn'" == "`pat'" {
					local p `lv'
					continue
					}
				if "`vn'" == "_predict"  local k = `lv'
				local key "`key'#`lv'.`vn'"
				}
			else  local key "`key'#`tok'"
			if "`out'" == ""  local out "`tok'"
			else              local out "`out'#`tok'"
			}
		local j : list posof "`eq'" in names
		if `j' == 0 & `k' > 0  local j = floor((`k' - 1) / `ncat') + 1
		if "`eq'" != "" & "`eq'" != "_"  local out "`eq':`out'"
		if `j' == 0 {
			di as err "{cmd:mecompare} could not read the margins results under {opt ownsample} (column `nm')."
			exit 498
			}
		local t : list posof "`key'" in tkeys
		if `t' == 0 {
			local tkeys "`tkeys' `key'"
			local tn "`tn' `out'"
			local ++nt
			local t = `nt'
			}
		local tc`c' = `t'
*		no pattern level: the model's sample is one pattern (margins drops a constant over() variable)
		local wc`c' = "`p'" == ""
		if "`p'" != "" {
			if mod(floor(`p' / 2^(`j' - 1)), 2)  local wc`c' = `W_`p'' / `W`j''
			}
		}
	matrix `T' = J(`nt', `K', 0)
	forvalues c = 1/`K' {
		matrix `T'[`tc`c'', `c'] = `wc`c''
		}
	matrix `b2' = `b' * `T''
	matrix `V2' = `T' * `V' * `T''
	matrix `V2' = (`V2' + `V2'') / 2
	matrix colnames `b2' = `tn'
	matrix colnames `V2' = `tn'
	matrix rownames `V2' = `tn'
	qui count if `es'
	local N = r(N)
	ereturn post `b2' `V2', esample(`es') obs(`N')
	ereturn local cmd "margins"
	if !missing(`dfr')  ereturn scalar df_r = `dfr'
end

capture program drop _mec_post
program define _mec_post, eclass
*Posts the MEs as e(b) and e(V), named by variable, model, contrast and level; store() keeps each role
	version 16.0
	foreach mecin in K nummods ismi mec_sample groups store dv1name rkeyD meckeys mecns MEC_eqn MEC_rol MEC_ctr MEC_lev MEC_nam mecne {
		gettoken `mecin' 0 : 0
		}
	forvalues j = 1/`K' {
		gettoken mexp`j' 0 : 0
		}
	forvalues j = 1/`nummods' {
		local rkey`j' : word `j' of `meckeys'
		local N`j' : word `j' of `mecns'
		}
	*Coefficient names: several models -> eq=variable, coef=model; one model -> variable only
	local eqnames ""
	local conames ""
	forvalues j = 1/`K' {
		local vj : word `j' of `MEC_eqn'
		local rj : word `j' of `MEC_rol'
		local cj : word `j' of `MEC_ctr'
		local lvj : word `j' of `MEC_lev'
		if "`cj'" == "." local cj ""
		if "`lvj'" == "." local lvj ""
		if `nummods' == 1 {
			local rawe`j' ""
			if "`cj'" == "" local rawc`j' "`vj'"
			else            local rawc`j' "`vj'_`cj'"
			if "`lvj'" != "" local rawc`j' "`rawc`j''_`lvj'"
			}
		else {					// several models: eq = variable(_contrast),
			if "`cj'" == "" local rawe`j' "`vj'"	// coef = model(_level) so
			else            local rawe`j' "`vj'_`cj'"	// coefplot can select one
			if "`lvj'" == "" local rawc`j' "`rj'"		// model across all vars
			else             local rawc`j' "`rj'_`lvj'"
			}
		}
	*Force valid, unique names capped at 32 (equation names too)
	forvalues j = 1/`K' {
		local eqj ""
		if `nummods' != 1 {
			local eqj = strtoname("`rawe`j''")
			if length("`eqj'") > 32  local eqj = substr("`eqj'",1,32)
			local ek = 0
			local eclash = 1
			while `eclash' == 1 {
				local eclash = 0
				local jm1e = `j' - 1
				forvalues q = 1/`jm1e' {
					if "`fineq`q''" == "`eqj'" & "`raweq`q''" != "`rawe`j''" ///
						local eclash = 1
					}
				if `eclash' == 1 {
					local ++ek
					local esfx "_x`ek'"
					local ecut = 32 - length("`esfx'")
					local eqj = substr(strtoname("`rawe`j''"),1,`ecut') + "`esfx'"
					}
				}
			local raweq`j' "`rawe`j''"
			}
		local occ = 0
		local tot = 0
		forvalues q = 1/`K' {
			if "`rawe`q''"=="`rawe`j''" & "`rawc`q''"=="`rawc`j''" {
				local ++tot
				if `q' <= `j' local ++occ
				}
			}
		local base = strtoname("`rawc`j''")
		if `tot' > 1 {				// number every repeat: _1, _2, ...
			local sfx "_`occ'"
			local cut = 32 - length("`sfx'")
			if length("`base'") > `cut'  local base = substr("`base'",1,`cut')
			local base "`base'`sfx'"
			}
		if length("`base'") > 32  local base = substr("`base'",1,32)
		local coj "`base'"
		local kk = 0					// safety net: truncation can still collide
		local clash = 1
		while `clash' == 1 {
			local clash = 0
			local jm1 = `j' - 1
			forvalues q = 1/`jm1' {
				if "`fineq`q''" == "`eqj'" & "`fin`q''" == "`coj'"  local clash = 1
				}
			if `clash' == 1 {
				local ++kk
				local sfx2 "_x`kk'"
				local cut2 = 32 - length("`sfx2'")
				local coj = substr("`base'",1,`cut2') + "`sfx2'"
				}
			}
		local fin`j' "`coj'"
		local fineq`j' "`eqj'"
		local conames "`conames' `coj'"
		if `nummods' != 1  local eqnames "`eqnames' `eqj'"
		}

	*-- recover b and full V via one nlcom over all MEs -------------------
	qui est restore mec_margins
	tempname __b __V
	local nlspec ""
	forvalues j = 1/`K' {
		local nlspec `"`nlspec' (ME`j': `mexp`j'')"'
		}
	*Treat missing variances from nlcom as failure; prefer whichever attempt is clean
	tempname __bA __VA __bB __VB
	local gotA = 0
	local gotB = 0
	local missA = .
	local missB = .
	capture qui nlcom `nlspec'
	if _rc == 0 {
		matrix `__bA' = r(b)
		matrix `__VA' = r(V)
		local gotA = 1
		local missA = 0
		forvalues j = 1/`K' {
			forvalues q = 1/`K' {
				if missing(`__VA'[`j',`q'])  local ++missA
				}
			}
		}
	if `gotA' == 0 | `missA' > 0 {		// retry the system rescaled
		local nlspec2 ""
		forvalues j = 1/`K' {
			local nlspec2 `"`nlspec2' (ME`j': 1000*(`mexp`j''))"'
			}
		qui est restore mec_margins
		capture qui nlcom `nlspec2'
		if _rc == 0 {
			matrix `__bB' = r(b) / 1000
			matrix `__VB' = r(V) / 1000000
			local gotB = 1
			local missB = 0
			forvalues j = 1/`K' {
				forvalues q = 1/`K' {
					if missing(`__VB'[`j',`q'])  local ++missB
					}
				}
			}
		}
	if `gotA' == 1 & `missA' == 0 {		// unscaled, clean
		matrix `__b' = `__bA'
		matrix `__V' = `__VA'
		}
	else if `gotB' == 1 & `missB' == 0 {	// rescaled, clean
		matrix `__b' = `__bB'
		matrix `__V' = `__VB'
		}
	else if `gotA' == 1 {				// best available
		matrix `__b' = `__bA'
		matrix `__V' = `__VA'
		}
	else if `gotB' == 1 {
		matrix `__b' = `__bB'
		matrix `__V' = `__VB'
		}
	else {					// fallback: per-ME estimates, diagonal V
		matrix `__b' = J(1,`K',.)
		matrix `__V' = J(`K',`K',0)
		forvalues j = 1/`K' {
			qui est restore mec_margins
			capture qui nlcom (ME`j': `mexp`j'')
			if _rc != 0 {			// retry rescaled
				qui est restore mec_margins
				capture qui nlcom (ME`j': 1000*(`mexp`j''))
				if _rc == 0 {
					matrix `__b'[1,`j'] = r(b)[1,1] / 1000
					matrix `__V'[`j',`j'] = r(V)[1,1] / 1000000
					}
				}
			else {
				matrix `__b'[1,`j'] = r(b)[1,1]
				matrix `__V'[`j',`j'] = r(V)[1,1]
				}
			}
		}

	*An effect a model cannot estimate posts as 0 with no variance
	foreach j of local mecne {
		matrix `__b'[1,`j'] = 0
		forvalues q = 1/`K' {
			matrix `__V'[`j',`q'] = 0
			matrix `__V'[`q',`j'] = 0
			}
		}

	*-- relabel with the names and post ---------------------------------
	matrix colnames `__b' = `conames'
	matrix colnames `__V' = `conames'
	matrix rownames `__V' = `conames'
	if `nummods' != 1 {			// several models: group coefs by variable
		matrix coleq `__b' = `eqnames'
		matrix coleq `__V' = `eqnames'
		matrix roweq `__V' = `eqnames'
		}

	*store(): stash each model's MEs (and differences) as stored estimates named by the table's labels
	if "`store'" != "" {
		*r() is held across the block, so the helpers leave nothing behind
		tempname mecrh
		_return hold `mecrh'
		*Stored names are the table labels (parts joined by char(30)); a level is dropped when the row has none
		local d = char(30)
		local mdot = uchar(183)
		local mn `"`MEC_nam'"'
		forvalues j = 1/`K' {
			gettoken it mn : mn
			local var`j' : word `j' of `MEC_eqn'
			local role`j' : word `j' of `MEC_rol'
			local lvj : word `j' of `MEC_lev'
			forvalues q = 1/5 {
				local pp = strpos(`"`it'"', "`d'")
				if `pp' == 0  local pp = length(`"`it'"') + 1
				local x`q'_`j' = substr(`"`it'"', 1, `pp' - 1)
				local it = substr(`"`it'"', `pp' + 1, .)
				}
			if "`lvj'" == "."  local x4_`j' ""
			_mec_fit 32 "" `"`x1_`j''"' " - " `"`x2_`j''"' ", " `"`x3_`j''"' ", " `"`x4_`j''"' ", " `"`x5_`j''"'
			local vkey`j' `"`r(lab)'"'
			}
		tempname tst
		matrix `tst' = J(1, 1, 0)
		*Roles keyed by internal tokens, never display labels
		local rolelist ""
		forvalues j = 1/`nummods' {
			local rolelist "`rolelist' `rkey`j''"
			}
		if `nummods' == 2  local rolelist "`rolelist' `rkeyD'"
		foreach R of local rolelist {
			if "`R'" == "`rkeyD'" local sfx "diff"
			else                  local sfx "`R'"
			local idx  ""
			forvalues j = 1/`K' {
				if "`role`j''" == "`R'" local idx `idx' `j'
				}
			*Two variables with the same name are told apart by the variable in parentheses
			foreach jj of local idx {
				local clash = 0
				foreach kk of local idx {
					if `"`vkey`jj''"' == `"`vkey`kk''"' & "`var`jj''" != "`var`kk''"  local clash = 1
					}
				if `clash' == 1 {
					_mec_fit 32 ")" `"`x1_`jj''"' " - " `"`x2_`jj''"' ", " `"`x3_`jj''"' ", " `"`x4_`jj''"' /*
						*/ ", " `"`x5_`jj''"' " (" "`var`jj''"
					local nk`jj' `"`r(lab)'"'
					}
				else  local nk`jj' `"`vkey`jj''"'
				}
			*Number any name still repeated, so stored matrices keep unique column names
			local vars ""
			local vplain ""
			local vtok ""
			foreach jj of local idx {
				local occ = 0
				local tot = 0
				foreach kk of local idx {
					if `"`nk`kk''"' == `"`nk`jj''"' {
						local ++tot
						if `kk' <= `jj'  local ++occ
						}
					}
				local nm `"`nk`jj''"'
				if `tot' > 1 {
					_mec_fit 27 "" `"`nm'"'
					local nm `"`r(lab)' (`occ')"'
					}
				*":" would start an equation; esttab reads a dot as factor-variable syntax when it combines estimates
				local nm : subinstr local nm ":" ";", all
				local nm : subinstr local nm "." "`mdot'", all
				local tk = strtoname(`"`nm'"')
				if `tot' > 1  local tk = substr("`tk'", 1, 28) + "_`occ'"
				*A name Stata refuses, or holds changed, becomes a valid name; one over 32 bytes first loses its end
				local held ""
				capture matrix colnames `tst' = "`nm'"
				if _rc == 0 {
					local held : colnames `tst'
					}
				if `"`held'"' != `"`nm'"' & strlen(`"`nm'"') > 32 {
					local rm = ustrlen(`"`nm'"') - strlen(`"`nm'"') + 32
					_mec_fit `rm' "" `"`nm'"'
					local nm `"`r(lab)'"'
					local held ""
					capture matrix colnames `tst' = "`nm'"
					if _rc == 0 {
						local held : colnames `tst'
						}
					}
				if `"`held'"' != `"`nm'"'  local nm "`tk'"
				local vars `"`vars' "`nm'""'
				local vplain `"`vplain' `nm'"'
				local vtok "`vtok' `tk'"
				}
			*Skip an empty role
			local nc : word count `idx'
			if `nc' == 0 {
				di ""
				di as txt "note: no estimates for `R'; `store'_`sfx' not saved."
				continue
				}
			tempname bpiece Vpiece
			matrix `bpiece' = J(1,`nc',0)
			matrix `Vpiece' = J(`nc',`nc',0)
			local a = 0
			foreach jj of local idx {
				local ++a
				matrix `bpiece'[1,`a'] = `__b'[1,`jj']
				local c = 0
				foreach kk of local idx {
					local ++c
					matrix `Vpiece'[`a',`c'] = `__V'[`jj',`kk']
					}
				}
			*The whole list is checked again, and again after posting (a factor-variable-like name can change there)
			local vplain = strtrim(`"`vplain'"')
			local usetok = 0
			capture matrix colnames `bpiece' = `vars'
			if _rc  local usetok = 1
			else {
				local held : colnames `bpiece'
				if `"`held'"' != `"`vplain'"'  local usetok = 1
				}
			if `usetok'  local vars "`vtok'"
			matrix colnames `bpiece' = `vars'
			matrix colnames `Vpiece' = `vars'
			matrix rownames `Vpiece' = `vars'
			*role-specific N (they differ under groups)
			local Nrole = `N1'
			if "`groups'" != "" {
				forvalues j = 2/`nummods' {
					if "`R'" == "`rkey`j''"  local Nrole = `N`j''
					}
				}
			tempname bkeep Vkeep
			matrix `bkeep' = `bpiece'
			matrix `Vkeep' = `Vpiece'
			ereturn post `bpiece' `Vpiece', obs(`Nrole')
			local held : colnames e(b)
			if `usetok' == 0 & `"`held'"' != `"`vplain'"' {
				matrix colnames `bkeep' = `vtok'
				matrix colnames `Vkeep' = `vtok'
				matrix rownames `Vkeep' = `vtok'
				ereturn post `bkeep' `Vkeep', obs(`Nrole')
				}
			ereturn local cmd        "mecompare"
			ereturn local properties "b V"
			if "`dv1name'" != "" ereturn local depvar "`dv1name'"
			estimates store `store'_`sfx', title("ME (`R')")
			}
		_return restore `mecrh'
		}

*e(N) = final averaging sample (pooled N1+N2 under groups)
	local Nfinal = `N1'
	local __postopt "obs(`Nfinal')"
	if `ismi' != 1 {
		capture confirm variable `mec_sample'
		if _rc == 0 {
			tempvar __esamp
			qui gen byte `__esamp' = (`mec_sample' == 1)
			qui count if `__esamp' == 1
			local Nfinal = `r(N)'
			local __postopt "esample(`__esamp') obs(`Nfinal')"
			}
		}

	*Unformed quantities: warn and post zero variance so the table survives ereturn post
	local __nmiss = 0
	forvalues j = 1/`K' {
		if missing(`__b'[1,`j'])  local ++__nmiss
		}
	if `__nmiss' > 0 {
		di ""
		di in red "note: `__nmiss' of `K' quantities could not be recovered for " /*
		*/ "e(b); those coefficients are missing and metest cannot use them."
		forvalues j = 1/`K' {
			if missing(`__b'[1,`j']) {
				matrix `__b'[1,`j'] = 0
				forvalues q = 1/`K' {
					matrix `__V'[`j',`q'] = 0
					matrix `__V'[`q',`j'] = 0
					}
				}
			}
		}
	*Count missing variances after the zeroing above
	local __vmiss = 0
	forvalues j = 1/`K' {
		forvalues q = 1/`K' {
			if missing(`__V'[`j',`q'])  local ++__vmiss
			}
		}
	if `__vmiss' > 0 {			// missing variances/covariances
		di ""
		di in red "note: `__vmiss' element(s) of the covariance matrix could not " /*
		*/ "be recovered and were set to 0; treat SEs involving those " /*
		*/ "quantities, and any metest combination of them, with caution."
		forvalues j = 1/`K' {
			forvalues q = 1/`K' {
				if missing(`__V'[`j',`q'])  matrix `__V'[`j',`q'] = 0
				}
			}
		}

	ereturn post `__b' `__V', `__postopt'
	ereturn local cmd        "mecompare"
	ereturn local title      "Marginal-effect comparison"
	ereturn local properties "b V"
	c_local __nmiss `__nmiss'
	c_local __vmiss `__vmiss'
end

* version 0.1.1 2018-11-02 | mize - long
/*
Adds blank rows (via .z) to table for clearer formatting of the table 
matinsert, matrix(_mlincom) rownumber(1) rowname(`"nominalvar:cat2_vs_cat1     "') value(.z)
* if rownumber(b) then put new row at bottom; if rownumber(t) put at top
*/
capture program drop _mec_misum
program define _mec_misum, rclass
*summarize, pooling across imputations under mi (SD = root mean within-imputation variance)
	version 16.0
	syntax varname(numeric) [if] [in] , [ MI(integer 0) WSpec(string) ]
	marksample touse, novarlist

	if `mi' == 0 {
		qui summarize `varlist' if `touse' `wspec'
		return scalar mean = r(mean)
		return scalar sd   = r(sd)
		return scalar min  = r(min)
		return scalar max  = r(max)
		return scalar N    = r(N)
		exit
		}

	local mistyle "`_dta[_mi_style]'"
	local M       "`_dta[_mi_M]'"
	if "`M'" == "" | "`M'" == "0" {		// mi flagged but no imputations
		qui summarize `varlist' if `touse' `wspec'
		return scalar mean = r(mean)
		return scalar sd   = r(sd)
		return scalar min  = r(min)
		return scalar max  = r(max)
		return scalar N    = r(N)
		exit
		}

	tempname smean svar smin smax sn
	scalar `smean' = 0
	scalar `svar'  = 0
	scalar `smin'  = 0
	scalar `smax'  = 0
	scalar `sn'    = 0
	local nused = 0
	forvalues mm = 1/`M' {
		if "`mistyle'" == "wide" {
*Wide style holds an imputed variable as _<m>_<var>
			capture confirm variable _`mm'_`varlist'
			if _rc == 0  local vv "_`mm'_`varlist'"
			else         local vv "`varlist'"
			qui summarize `vv' if `touse' `wspec'
			}
		else {
			qui summarize `varlist' if _mi_m == `mm' & `touse' `wspec'
			}
		if r(N) > 0 {
			local ++nused
			scalar `smean' = `smean' + r(mean)
			scalar `svar'  = `svar'  + r(Var)
			scalar `smin'  = `smin'  + r(min)
			scalar `smax'  = `smax'  + r(max)
			scalar `sn'    = `sn'    + r(N)
			}
		}
	if `nused' == 0 {			// nothing usable: fall back
		qui summarize `varlist' if `touse' `wspec'
		return scalar mean = r(mean)
		return scalar sd   = r(sd)
		return scalar min  = r(min)
		return scalar max  = r(max)
		return scalar N    = r(N)
		exit
		}
	return scalar mean = `smean' / `nused'
	return scalar sd   = sqrt(`svar' / `nused')
	return scalar min  = `smin' / `nused'
	return scalar max  = `smax' / `nused'
	return scalar N    = `sn' / `nused'
end

capture program drop _mec_vlparse
program define _mec_vlparse
*covariates(), start(), end(): rebuilds each option and lifts out its one value list
	version 16.0
	syntax [, covariates(string) start(string) end(string)]
local vlcovariatesvar ""
local vlcovariatesvals ""
local vlcovariatesn = 0
local vlstartvar ""
local vlstartvals ""
local vlstartn = 0
local vlendvar ""
local vlendvals ""
local vlendn = 0
foreach optn in covariates start end {
	local optstr "``optn''"
	if "`optstr'" != "" {
		local keepatm : list posof "atmeans" in optstr
		local vchk = subinword("`optstr'", "atmeans", "", .)
		local vchk = subinstr("`vchk'", char(9), " ", .)
		local vchk = itrim(trim("`vchk'"))
		local vchk = subinstr("`vchk'", " =", "=", .)
		local vchk = subinstr("`vchk'", "= ", "=", .)
		local vchk = subinstr("`vchk'", "( ", "(", .)
		local vchk = subinstr("`vchk'", " )", ")", .)
		local rebuilt ""
		local seenv ""
		local verr = 0
		local vbad ""
		while "`vchk'" != "" & `verr' == 0 {
			gettoken tok vchk : vchk, bind
			local vchk = trim("`vchk'")
			if regexm("`tok'", "^([a-zA-Z_][a-zA-Z0-9_]*)=\((.*)\)$") {
				local lvar = regexs(1)
				local lvals = regexs(2)
				capture numlist "`lvals'"
				if _rc {
					local verr = 1
					local vbad "`lvar'"
					}
				else {
					local lvals "`r(numlist)'"
					local nlv : word count `lvals'
					local ulv : list uniq lvals
					local nulv : word count `ulv'
					if `nulv' != `nlv' {
						local verr = 2
						local vbad "`lvar'"
						}
					else if `nlv' == 1  local rebuilt "`rebuilt' `lvar'=`lvals'"
					else if "`vl`optn'var'" != "" {
						local verr = 3
						local vbad "`lvar'"
						}
					else {
						local vl`optn'var "`lvar'"
						local vl`optn'vals "`lvals'"
						local vl`optn'n = `nlv'
						}
					}
				}
			else if regexm("`tok'", "^([a-zA-Z_][a-zA-Z0-9_]*)=(.+)$") {
				local lvar = regexs(1)
				local lval = regexs(2)
				local rebuilt "`rebuilt' `lvar'=`lval'"
				}
			else {
				local verr = 1
				local vbad "`tok'"
				}
			if `verr' == 0 {
				local dupv : list posof "`lvar'" in seenv
				if `dupv' > 0 {
					local verr = 4
					local vbad "`lvar'"
					}
				local seenv "`seenv' `lvar'"
				}
			}
		if `verr' == 1 {
			di as err "Invalid specification in {opt `optn'( )} at {bf:`vbad'}: each " /*
			*/ "entry must be {it:varname}=# or {it:varname}=({it:numlist}). See " /*
			*/ "{help mecompare##`optn'}."
			exit 198
			}
		if `verr' == 2 {
			di as err "The value list for {bf:`vbad'} in {opt `optn'( )} repeats a value."
			exit 198
			}
		if `verr' == 3 {
			di as err "Only one variable in {opt `optn'( )} may carry a value list; " /*
			*/ "both {bf:`vl`optn'var'} and {bf:`vbad'} do."
			exit 198
			}
		if `verr' == 4 {
			di as err "{bf:`vbad'} is listed twice in {opt `optn'( )}."
			exit 198
			}
		local `optn' = trim("`rebuilt'")
		if `keepatm' > 0  local `optn' = trim("``optn'' atmeans")
		}
	}
	foreach optn in covariates start end {
		c_local `optn' "``optn''"
		c_local vl`optn'var "`vl`optn'var'"
		c_local vl`optn'vals "`vl`optn'vals'"
		c_local vl`optn'n `vl`optn'n'
		}
end

capture program drop _mec_mocheck
program define _mec_mocheck
*marginsopt(): lifts out expression(); refuses the options mecompare sets itself
	version 16.0
	local marginsopt `"`0'"'
local mecexpr ""
local mecmorest ""
if `"`marginsopt'"' != "" {
	local mecmowork `"`marginsopt'"'
	local mecmoguard = 0
	while `"`mecmowork'"' != "" & `mecmoguard' < 200 {
		gettoken mectok mecmowork : mecmowork, bind
		local ++mecmoguard
		if regexm(`"`mectok'"', "^exp[a-z]*\((.*)\)$")  local mecexpr = regexs(1)
		else  local mecmorest `"`mecmorest' `mectok'"'
		}
	local mecmorest = trim(`"`mecmorest'"')
*Parenthesised arguments are blanked innermost first, so a token inside subpop() or vce() is not read as an option
	local mecmotest = " " + `"`mecmorest'"' + " "
	local mecmoguard = 0
	while regexm(`"`mecmotest'"', "\([^()]*\)") & `mecmoguard' < 50 {
		local mecmotest = regexr(`"`mecmotest'"', "\([^()]*\)", "<>")
		local ++mecmoguard
		}
	foreach mectok in at over predict dydx dyex eydx eyex mcompare within {
		if regexm(`"`mecmotest'"', "[ ,]`mectok'<>") {
			di ""
			if "`mectok'" == "at" {
				di as err "{opt marginsopt()} may not carry {opt at()}: {cmd:mecompare} " /*
				*/ "builds every at() set from the varlist, {opt start()}, " /*
				*/ "{opt covariates()} and {opt by()}; a further at() would shift " /*
				*/ "the sets the table reads."
				}
			else if "`mectok'" == "over" {
				di as err "{opt marginsopt()} may not carry {opt over()}: use the " /*
				*/ "{opt over()} option of {cmd:mecompare}."
				}
			else if "`mectok'" == "predict" {
				di as err "{opt marginsopt()} may not carry {opt predict()}: use the " /*
				*/ "{opt predict()} option of {cmd:mecompare}, which builds one " /*
				*/ "selector per model. Inside {opt expression()} predict() is allowed."
				}
			else if "`mectok'" == "mcompare" {
				di as err "{opt marginsopt()} may not carry {opt mcompare()}: use the " /*
				*/ "{opt mcompare()} option of {cmd:mecompare}."
				}
			else if inlist("`mectok'", "dydx", "dyex", "eydx", "eyex") {
				di as err "{opt marginsopt()} may not carry {opt `mectok'()}: " /*
				*/ "{cmd:mecompare} computes discrete changes from at() sets, " /*
				*/ "not derivatives."
				}
			else {
				di as err "{opt marginsopt()} may not carry {opt `mectok'()}: it " /*
				*/ "changes what margins posts and the table could not be read. " /*
				*/ "For pairwise contrasts of a nominal focal variable use the " /*
				*/ "{opt pwcompare} option of {cmd:mecompare}."
				}
			exit 198
			}
		}
	foreach mectok in post contrast pwcompare nose atmeans {
		if regexm(`"`mecmotest'"', "[ ,]`mectok'[ ,<]") {
			di ""
			if "`mectok'" == "post" {
				di as err "{opt marginsopt()} may not carry {opt post}: {cmd:mecompare} " /*
				*/ "posts the margins results itself."
				}
			else if "`mectok'" == "nose" {
				di as err "{opt marginsopt()} may not carry {opt nose}: every standard " /*
				*/ "error, p-value and {cmd:metest} needs e(V)."
				}
			else if "`mectok'" == "atmeans" {
				di as err "{opt marginsopt()} may not carry {opt atmeans}: give " /*
				*/ "{opt atmeans} or {opt covariates(atmeans)} to {cmd:mecompare}."
				}
			else {
				di as err "{opt marginsopt()} may not carry {opt `mectok'}: it " /*
				*/ "changes what margins posts and the table could not be read. " /*
				*/ "For pairwise contrasts of a nominal focal variable use the " /*
				*/ "{opt pwcompare} option of {cmd:mecompare}."
				}
			exit 198
			}
		}
	}
	c_local mecexpr `"`mecexpr'"'
	c_local mecmorest `"`mecmorest'"'
end

capture program drop _mec_amtlist
program define _mec_amtlist
*amount((a b ...)): repeats a variable once per amount; returns the lists and each copy's tag
	version 16.0
	syntax [, amount(string) ivs(string) cont(string) stlist(string) end(string)]
	local list_ivs "`ivs'"
	local contvars "`cont'"
local mecamt `"`amount'"'
local mecslots = 0
local mecalist = 0
while `"`mecamt'"' != "" {
	gettoken mectk mecamt : mecamt, match(mecpar)
	local ++mecslots
	local mecslot`mecslots' `"`mectk'"'
	local mecnin : word count `mectk'
	if "`mecpar'" != "" & `mecnin' == 0 {
		di as err "{opt amount()}: a list in parentheses needs at least one amount."
		exit 198
		}
	if "`mecpar'" != "" & `mecnin' > 1  local mecalist = 1
	}
if `mecalist' == 0 & `mecslots' > 0 {
	local amount ""
	forvalues k = 1/`mecslots' {
		local amount "`amount' `mecslot`k''"
		}
	local amount = trim("`amount'")
	}
if `mecalist' == 1 {
	if "`stlist'" != "" | `"`end'"' != "" {
		di as err "A list of amounts in {opt amount()} cannot be combined with a " /*
		*/ "value list in {opt start()} or with {opt end()}; use one or the other."
		exit 198
		}
	local mecnc0 : word count `contvars'
	if `mecslots' != 1 & `mecslots' != `mecnc0' {
		di as err "Incorrect specification in {opt amount( )} option: `mecslots' " /*
		*/ "entries for `mecnc0' continuous variables ({it:`contvars'}). Give one " /*
		*/ "entry for all of them or one per variable; a list in parentheses is one entry."
		exit 198
		}
	local mecivs ""
	local mecamts ""
	local mecc = 0
	local mecvi = 0
	foreach var of local list_ivs {
		local mecisc : list posof "`var'" in contvars
		if `mecisc' == 0 {
			local mecivs "`mecivs' `var'"
			local ++mecvi
			continue
			}
		local ++mecc
		local mecs = cond(`mecslots' == 1, 1, `mecc')
		local mecn : word count `mecslot`mecs''
		foreach mecam of local mecslot`mecs' {
			local mecivs "`mecivs' `var'"
			local mecamts "`mecamts' `mecam'"
			local ++mecvi
			if `mecn' > 1  local amtag`mecvi' = strtoname(lower("`mecam'"))
			}
		}
	local list_ivs = trim("`mecivs'")
	local amount = trim("`mecamts'")
	local contvars ""
	foreach var of local list_ivs {
		fvexpand `var'
		if `: word count `r(varlist)'' == 1  local contvars "`contvars' `var'"
		}
	}
	c_local amount "`amount'"
	if `mecalist' == 1 {
		c_local list_ivs "`list_ivs'"
		c_local contvars "`contvars'"
		forvalues q = 1/`mecvi' {
			c_local amtag`q' "`amtag`q''"
			}
		}
end

capture program drop _mec_mcadj
program define _mec_mcadj
*mcompare(): adjusts p and CI of the table rows in each set; sets arrive as ME#<hash>key
	version 16.0
	gettoken mcmeth 0 : 0
	local mcks ""
	foreach tk of local 0 {
		local q = substr("`tk'", 1, strpos("`tk'", "#") - 1)
		local mcfam`q' = substr("`tk'", strpos("`tk'", "#") + 1, .)
		local mcks "`mcks' `q'"
		}
	qui est restore mec_margins
	local mcdf = e(df_r)
	local mca = 1 - c(level)/100
	local mccols : colnames _mlincom
	local mcpc : list posof "pvalue" in mccols
	local mclc : list posof "ll" in mccols
	local mcuc : list posof "ul" in mccols
	*holm: each set's p-values in order times m, m-1, ..., with the running maximum
	if "`mcmeth'" == "holm" & `mcpc' > 0 {
		tempname P h
		matrix `P' = _mlincom[1...,`mcpc']
		local mcr0 = 0
		forvalues rr = 1/`=rowsof(_mlincom)' {
			if _mlincom[`rr',1] == .z  continue
			local ++mcr0
			local mcrow`mcr0' `rr'
			}
		local mcids ""
		foreach q of local mcks {
			local id : list posof "`mcfam`q''" in mcids
			if !`id' {
				local mcids `mcids' `mcfam`q''
				local id : word count `mcids'
				}
			local mcset`id' `mcset`id'' `mcrow`q''
			}
		forvalues id = 1/`: word count `mcids'' {
			local mcm : word count `mcset`id''
			if `mcm' < 2  continue
			foreach rq of local mcset`id' {
				if missing(`P'[`rq',1])  continue
				scalar `h' = 0
				foreach rj of local mcset`id' {
					if !(`P'[`rj',1] <= `P'[`rq',1])  continue
					local mcpos = 1
					foreach rk of local mcset`id' {
						if `P'[`rk',1] < `P'[`rj',1]  local ++mcpos
						}
					scalar `h' = max(`h', (`mcm' - `mcpos' + 1)*`P'[`rj',1])
					}
				matrix _mlincom[`rq',`mcpc'] = min(1, `h')
				}
			}
		}
	local mcr0 = 0
	forvalues rr = 1/`=rowsof(_mlincom)' {
		if _mlincom[`rr',1] == .z  continue
		local ++mcr0
		if "`mcfam`mcr0''" == ""  continue
		local mcm = 0
		foreach q of local mcks {
			if "`mcfam`q''" == "`mcfam`mcr0''"  local ++mcm
			}
		if `mcm' < 2  continue
		c_local mcadj 1
		if `mcpc' > 0 {
			if !missing(_mlincom[`rr',`mcpc']) {
				if "`mcmeth'" == "bonferroni"  matrix _mlincom[`rr',`mcpc'] = min(1, `mcm'*_mlincom[`rr',`mcpc'])
				else if "`mcmeth'" == "sidak"  matrix _mlincom[`rr',`mcpc'] = 1 - (1 - _mlincom[`rr',`mcpc'])^`mcm'
				}
			}
		if `mclc' > 0 & `mcuc' > 0 {
			if inlist("`mcmeth'", "bonferroni", "holm")  local mcaa = `mca'/`mcm'
			else  local mcaa = 1 - (1 - `mca')^(1/`mcm')
			*the half-width grows by the ratio of critical values (t with the df lincom used, else normal)
			if missing(`mcdf')  local mcf = invnormal(1 - `mcaa'/2) / invnormal(1 - `mca'/2)
			else  local mcf = invttail(`mcdf', `mcaa'/2) / invttail(`mcdf', `mca'/2)
			*a ratio row is adjusted on the log scale
			local mclg = substr("`mcfam`mcr0''", -3, 3) == "|RR"
			if `mclg'  matrix _mlincom[`rr',`mclc'] = ln(_mlincom[`rr',`mclc'])
			if `mclg'  matrix _mlincom[`rr',`mcuc'] = ln(_mlincom[`rr',`mcuc'])
			local mcmid = (_mlincom[`rr',`mclc'] + _mlincom[`rr',`mcuc']) / 2
			local mchw = (_mlincom[`rr',`mcuc'] - _mlincom[`rr',`mclc']) / 2
			matrix _mlincom[`rr',`mclc'] = `mcmid' - `mcf'*`mchw'
			matrix _mlincom[`rr',`mcuc'] = `mcmid' + `mcf'*`mchw'
			if `mclg'  matrix _mlincom[`rr',`mclc'] = exp(_mlincom[`rr',`mclc'])
			if `mclg'  matrix _mlincom[`rr',`mcuc'] = exp(_mlincom[`rr',`mcuc'])
			}
		}

end

capture program drop _mec_mcnote
program define _mec_mcnote
*mcompare(): the note under the table, also on replay
	version 16.0
	args mcmeth mcadj
	di ""
	local mcml = cond("`mcmeth'" == "bonferroni", "Bonferroni", "Sidak")
	local mcnt "p-values (and CIs) of the contrasts are `mcml'-adjusted"
	if "`mcmeth'" == "holm"  local mcnt "p-values of the contrasts are Holm-adjusted and CIs are Bonferroni-adjusted (Holm's method has no CIs)"
	if `mcadj' == 1  di as text "NOTE: `mcnt' within each variable and model; the Difference rows are adjusted as a set of their own."
	else  di as text "NOTE: {opt mcompare()} adjusts the contrasts of a nominal variable with " /*
		*/ "three or more categories; there are none here, so nothing was adjusted."
end

capture program drop _mec_rrrow
program define _mec_rrrow, rclass
*rratios: a heading row, or the ratio of two predictions with its test and interval on the log scale, as eform output
	version 16.0
	syntax , src(integer) [num(string) den(string) ok(integer 0) head(string)]
	tempname s r b se cv p
	matrix `s' = _mlincom[`src', 1...]
	local eq : roweq `s'
	local nm : rownames `s'
	return scalar ok = 0
	if `"`head'"' != "" {
		_mec_addz, matrix(_mlincom) rowname("`eq':{it}`head'    ")
		exit
		}
	if substr(`"`nm'"', 1, 4) != "{sf}"  local nm "{sf}`nm'"
	local good = `ok' == 2
	if `good'  local good = _b[`num'] > 0 & _b[`den'] > 0
	if `good' {
		capture qui nlcom ln(_b[`num']/_b[`den'])
		local good = _rc == 0
		}
	if `good' == 0 {
		_mec_addz, matrix(_mlincom) rowname("`eq':`nm'")
		exit
		}
	scalar `b' = r(b)[1,1]
	scalar `se' = sqrt(r(V)[1,1])
	local df = e(df_r)
	scalar `cv' = cond(missing(`df'), invnormal(1 - (100 - c(level))/200), invttail(`df', (100 - c(level))/200))
	scalar `p' = cond(missing(`df'), 2*normal(-abs(`b'/`se')), 2*ttail(`df', abs(`b'/`se')))
	local cn : colnames _mlincom
	matrix `r' = J(1, `: word count `cn'', .)
	local k = 0
	foreach c of local cn {
		local ++k
		if "`c'" == "se"           matrix `r'[1,`k'] = exp(`b')*`se'
		else if "`c'" == "zvalue"  matrix `r'[1,`k'] = `b'/`se'
		else if "`c'" == "pvalue"  matrix `r'[1,`k'] = `p'
		else if "`c'" == "ll"      matrix `r'[1,`k'] = exp(`b' - `cv'*`se')
		else if "`c'" == "ul"      matrix `r'[1,`k'] = exp(`b' + `cv'*`se')
		else                       matrix `r'[1,`k'] = exp(`b')
		}
	matrix colnames `r' = `cn'
	matrix rownames `r' = "`eq':`nm'"
	matrix _mlincom = _mlincom \ `r'
	return scalar ok = 1
end

capture program drop _mec_ccvars
program define _mec_ccvars
*cochange(): the variables that change with the one focal variable
	version 16.0
	syntax varlist(fv) [, focal(string)]
	if `: word count `focal'' != 1 {
		di as err "With {opt cochange()}, give one focal variable in the {it:varlist}; {opt cochange()} names the variables that change along with it."
		exit 198
		}
	local b ""
	foreach v in `focal' `varlist' {
		local vb = regexr("`v'", "^(c|i(b[0-9]+|bn)?)\.", "")
		local b "`b' `vb'"
		}
	if "`: list dups b'" != "" {
		di as err "{opt cochange()} repeats a variable or names the focal variable; list each variable once."
		exit 198
		}
	c_local ccvl "`varlist'"
end

capture program drop _mec_cocheck
program define _mec_cocheck
*cochange(): refuses what the co-change rows cannot carry
	version 16.0
	syntax , ivs(string) mods(string) [amount(string) by(string) mcomp(string) stlist(string) enlist(string) groupsd pwcompare]
	local ms ""
	if "`: list dups ivs'" != ""  local ms "A list of amounts in {opt amount()} cannot be combined with {opt cochange()}."
	else if "`stlist'`enlist'" != ""  local ms "A value list in {opt start()} or {opt end()} cannot be combined with {opt cochange()}."
	else if "`groupsd'`pwcompare'`mcomp'" != ""  local ms "{opt groupsd}, {opt pwcompare} and {opt mcompare()} cannot be combined with {opt cochange()}."
	foreach a of local amount {
		if inlist(lower("`a'"), "rate", "slope", "dydx") & "`ms'" == ""  local ms "{opt amount(rate)} cannot be combined with {opt cochange()}: a rate is the slope of one variable."
		}
	local nmod = length("`mods'") - length(subinstr("`mods'", "|", "", .))
	local mods : subinstr local mods "|" " | ", all
	foreach v of local ivs {
		local vb = regexr("`v'", "^(c|i(b[0-9]+|bn)?)\.", "")
		if `: list posof "`vb'" in by' > 0 & "`ms'" == ""  local ms "With {opt cochange()}, {bf:`vb'} cannot also be in {opt by()} or {opt over()}."
		local inall = 1
		local seen = 0
		local inj = 0
		foreach t of local mods {
			if "`t'" == "|" {
				if `seen'  local inall = `inall' * `inj'
				local seen = 1
				local inj = 0
				}
			else if "`t'" == "`v'"  local inj = 1
			}
		local inall = `inall' * `inj'
		if `inall' == 0 & `nmod' > 1 & "`ms'" == ""  local ms "{bf:`vb'} is not a predictor in every model; with {opt cochange()}, the focal and every co-change variable must be."
		}
	if "`ms'" != "" {
		di as err "`ms'"
		exit 198
		}
end

capture program drop _mec_conom
program define _mec_conom
*cochange(): a factor variable moves from its start() level to its end() level; a binary one from its first level to its second by default
	version 16.0
	gettoken v 0 : 0
	gettoken i 0 : 0, parse(" ,")
	syntax , levels(numlist) [start(string) end(string)]
	local start : subinstr local start "=" " ", all
	local end : subinstr local end "=" " ", all
	local ps : list posof "`v'" in start
	local pe : list posof "`v'" in end
	local lo : word 1 of `levels'
	local hi : word 2 of `levels'
	if `ps' > 0 & `pe' > 0 {
		local lo : word `=`ps' + 1' of `start'
		local hi : word `=`pe' + 1' of `end'
		}
	local bad = (`ps' + `pe' > 0 & `ps' * `pe' == 0) | (`ps' * `pe' == 0 & `: word count `levels'' > 2)
	if !`: list lo in levels' | !`: list hi in levels'  local bad = 1
	if `bad' {
		di as err "With {opt cochange()}, {bf:`v'} needs the two levels it changes between, " /*
		*/ "as in {opt start(`v'=`: word 1 of `levels'') end(`v'=`: word 2 of `levels'')}; its levels are `levels'."
		exit 198
		}
	c_local ccS`i' "`v'=`lo'"
	c_local ccE`i' "`v'=`hi'"
	c_local ccL`i' "`v' `lo' to `hi'"
end

capture program drop _mec_mipct
program define _mec_mipct, rclass
*_pctile, averaged across imputations under mi
	version 16.0
	syntax varname(numeric) [if] [in] , P(numlist min=2 max=2) /*
		*/ [ MI(integer 0) WSpec(string) ]
	marksample touse, novarlist
	local pa : word 1 of `p'
	local pb : word 2 of `p'

	if `mi' == 0 {
		qui _pctile `varlist' if `touse' `wspec', p(`pa' `pb')
		return scalar r1 = r(r1)
		return scalar r2 = r(r2)
		exit
		}

	local mistyle "`_dta[_mi_style]'"
	local M       "`_dta[_mi_M]'"
	if "`M'" == "" | "`M'" == "0" {
		qui _pctile `varlist' if `touse' `wspec', p(`pa' `pb')
		return scalar r1 = r(r1)
		return scalar r2 = r(r2)
		exit
		}

	tempname s1 s2
	scalar `s1' = 0
	scalar `s2' = 0
	local nused = 0
	forvalues mm = 1/`M' {
		if "`mistyle'" == "wide" {
			capture confirm variable _`mm'_`varlist'
			if _rc == 0  local vv "_`mm'_`varlist'"
			else         local vv "`varlist'"
			capture qui _pctile `vv' if `touse' `wspec', p(`pa' `pb')
			}
		else {
			capture qui _pctile `varlist' if _mi_m == `mm' & `touse' `wspec', p(`pa' `pb')
			}
		if _rc == 0 & !missing(r(r1)) {
			local ++nused
			scalar `s1' = `s1' + r(r1)
			scalar `s2' = `s2' + r(r2)
			}
		}
	if `nused' == 0 {
		qui _pctile `varlist' if `touse' `wspec', p(`pa' `pb')
		return scalar r1 = r(r1)
		return scalar r2 = r(r2)
		exit
		}
	return scalar r1 = `s1' / `nused'
	return scalar r2 = `s2' / `nused'
end

capture program drop _mec_catlabs
program define _mec_catlabs, rclass
	version 16
*Outcome labels, once for all numcats branches
	syntax , NCATS(integer) [OUT1(string) OUT2(string)]
	if `ncats' == 1 {
		return local out ""
		return local outD ""
		return local cat1name ""
		return local cat2name ""
		return local catDname ""
		exit
		}
	return local out `"`out1'"'
	return local cat1name "`out1' - "
	return local cat2name "`out2' - "
	if `"`out1'"' == `"`out2'"'  return local outD `"`out1'"'
	else                         return local outD ""
	if "`out1'" == "`out2'"  return local catDname "`out1' - "
	else                     return local catDname ""
end

capture program drop _mec_atvals
program define _mec_atvals, rclass
	version 16
*at() start/end values (rate/trimrange/groupsd preset earlier; twosd already 2*sd)
	syntax , VAR(string) AMount(string) [BASE(string) SD(string) /*
		*/ HALFsd(string) CENTered]
	if "`amount'" == "one" {
		local delta = 1
		local half  = 1 / 2
		}
	else if "`amount'" == "sd" {
		local delta "`sd'"
		local half  "`halfsd'"
		}
	else {
		local delta "`amount'"
		local half  = `amount' / 2
		}
	if "`base'" == "" {
		if "`centered'" == "" {
			return local startval "`var'=gen(`var')"
			return local endval   "`var'=gen(`var' + `delta')"
			}
		else {
			return local startval "`var'=gen(`var' - `half')"
			return local endval   "`var'=gen(`var' + `half')"
			}
		exit
		}
	if "`centered'" == "" {
		local endat = `base' + `delta'
		return local startval "`var'=`base'"
		return local endval   "`var'=`endat'"
		}
	else {
		local startat = `base' - `half'
		local endat   = `base' + `half'
		return local startval "`var'=`startat'"
		return local endval   "`var'=`endat'"
		}
end

capture program drop _mec_rowlab
program define _mec_rowlab, rclass
*Row label "outcome - model level", the parts sharing the width equally
	version 16.0
	syntax , [ OUT(string) MOD(string) LEV(string) WIDth(integer 30) ]
	if `"`mod'"' == "" {
		local mod `"`lev'"'
		local lev ""
		}
	_mec_fit `width' "" `"`out'"' " - " `"`mod'"' " " `"`lev'"'
	return local lab `"`r(lab)'"'
end

capture program drop _mec_fit
program define _mec_fit, rclass
*_mec_fit room tail part1 [sep part]...: each part gets an equal share of room, a part needing less keeps its text
	version 16.0
	gettoken room 0 : 0
	gettoken tail 0 : 0
	local r = `room' - ustrlen(`"`tail'"')
	local n = 0
	local tot = 0
	local sep ""
	gettoken p 0 : 0
	local more = 1
	while `more' {
		if `"`p'"' != "" {
			local ++n
			local t`n' `"`p'"'
			local g`n' ""
			if `n' > 1  local g`n' `"`sep'"'
			local r = `r' - ustrlen(`"`g`n''"')
			local L`n' = ustrlen(`"`t`n''"')
			local tot = `tot' + `L`n''
			local a`n' = .
			}
		local more = (`"`0'"' != "")
		if `more' {
			gettoken sep 0 : 0
			gettoken p 0 : 0
			}
		}
	if `tot' > `r' & `n' > 0 {
		local m = `n'
		local more = 1
		while `more' & `m' > 0 {
			local more = 0
			local sh = floor(`r' / `m')
			forvalues k = 1/`n' {
				if `a`k'' == . & `L`k'' <= `sh' {
					local a`k' = `L`k''
					local r = `r' - `L`k''
					local --m
					local more = 1
					}
				}
			}
		if `m' > 0 {
			local sh = floor(max(`r', 0) / `m')
			local ex = max(`r', 0) - `m' * `sh'
			forvalues k = 1/`n' {
				if `a`k'' == . {
					local a`k' = `sh' + (`ex' > 0)
					local --ex
					local t`k' = ustrrtrim(usubstr(`"`t`k''"', 1, `a`k''))
					*A cut that leaves "(" open ends with ")" instead
					local L = ustrlen(`"`t`k''"')
					if `L' - ustrlen(subinstr(`"`t`k''"', "(", "", .)) > `L' - ustrlen(subinstr(`"`t`k''"', ")", "", .)) {
						if usubstr(`"`t`k''"', `L', 1) == "("  local t`k' = ustrrtrim(usubstr(`"`t`k''"', 1, `L' - 1))
						else  local t`k' = usubstr(`"`t`k''"', 1, `L' - 1) + ")"
						}
					}
				}
			}
		}
	local lab ""
	forvalues k = 1/`n' {
		local lab `"`lab'`g`k''`t`k''"'
		}
	return local lab `"`lab'`tail'"'
end


capture program drop _mec_ebcheck
program define _mec_ebcheck
	*The model must carry e(b); an mi result pooled without post: has none
	version 16.0
	syntax, NAME(string)

	capture confirm matrix e(b)
	if _rc == 0  exit

	*The four mi markers; e(cmd) alone is not enough
	local ebmi = 0
	if "`e(cmd)'" == "mi estimate"        local ebmi = 1
	if "`e(prefix_mi)'" == "mi estimate"  local ebmi = 1
	if "`e(mi)'" == "mi"                  local ebmi = 1
	capture confirm scalar e(M_mi)
	if !_rc                               local ebmi = 1

	if `ebmi' == 1 {
		local ebcl `"`e(cmdline)'"'
		di as err "model {bf:`name'} was pooled without {bf:post}, so it " /*
		*/ "carries no pooled coefficient vector or covariance matrix"
		di as err "refit it as {bf:mi estimate, post:} followed by the same " /*
		*/ "estimation command, then store it again; {cmd:mecompare} reads " /*
		*/ "the predictors from e(b), on either engine"
		if trim(`"`ebcl'"') != "" {
			di as err `"for `name' that is: mi estimate, post: `ebcl'"'
			}
		di as err "note {bf:mi estimate, saving()} and a plain " /*
		*/ "{bf:mi estimate:} both leave e(b) empty, and the saved file " /*
		*/ "cannot be used to recover it"
		exit 322
		}

	*Not mi and no e(b): name what was looked for
	di as err "model {bf:`name'} carries no coefficient vector e(b), so " /*
	*/ "{cmd:mecompare} cannot read which predictors it holds"
	exit 111
end

*Base level of each factor variable in a list of e(b) column names, as name:ib#.name
capture program drop _mec_bases
program define _mec_bases, rclass
	version 16
	syntax, [cols(string asis)]
	local out ""
	local seen ""
	foreach c of local cols {
		local c = subinstr("`c'", "#", " ", .)
		foreach p of local c {
			if regexm("`p'", "^([0-9]+)(bn?)o?\.(.+)$") {
				local v = regexs(3)
				local ib = cond(regexs(2) == "bn", "ibn", "ib" + regexs(1))
				if !`: list v in seen' {
					local seen `seen' `v'
					local out `out' `v':`ib'.`v'
				}
			}
		}
	}
	return local bases `out'
end

capture program drop _mec_annotate
program define _mec_annotate, rclass
	*Annotate a plain varlist with the factor prefixes of the model; a user prefix must agree with the model
	version 16.0
	syntax, USERvars(string) MODELivs(string)
	local out ""
	foreach uv of local uservars {
		*Interaction terms pass through unchanged; the predictor check refuses them
		if strpos("`uv'", "#") {
			local out "`out' `uv'"
			continue
			}
		*Split the user prefix from the name
		local udot = strpos("`uv'", ".")
		local upre ""
		local base "`uv'"
		if `udot' > 0 {
			local upre = substr("`uv'", 1, `udot' - 1)
			local base = substr("`uv'", `udot' + 1, .)
			}
		*The user declaration: cont, fac, or none; ubase holds an explicit base level (n = no base)
		local utype ""
		local ubase ""
		if "`upre'" == "c"  local utype "cont"
		else if "`upre'" == "i"  local utype "fac"
		else if "`upre'" == "ibn" {
			local utype "fac"
			local ubase "n"
			}
		else if substr("`upre'", 1, 2) == "ib" {
			local ubase = subinstr(subinstr(substr("`upre'", 3, .), "(", "", .), ")", "", .)
			capture confirm integer number `ubase'
			if _rc | "`ubase'" == "" {
				di ""
				di as err "{bf:`uv'}: {cmd:mecompare} reads a base level only as " /*
				*/ "{bf:ib#.}, where # is the level. Base levels are set on the " /*
				*/ "stored model(s); type {bf:i.`base'} or {bf:`base'} to use " /*
				*/ "the base the model(s) set."
				exit 198
				}
			local utype "fac"
			}
		else if "`upre'" != "" {
			di ""
			di as err "{bf:`uv'}: {cmd:mecompare} reads only the prefixes " /*
			*/ "{bf:c.}, {bf:i.}, {bf:ib#.}, and {bf:ibn.} in its variable list. " /*
			*/ "Type {bf:`base'} to use the variable as the stored model(s) entered it."
			exit 198
			}
		*The model token for this name: the first factor token, and/or the bare (continuous) name
		local ftoken ""
		local ctoken ""
		foreach t of local modelivs {
			local tbase = regexr("`t'", "^i(b[0-9]+|bn)?\.", "")
			if "`tbase'" == "`base'" {
				if "`tbase'" != "`t'" {
					if "`ftoken'" == ""  local ftoken "`t'"
					}
				else  local ctoken "`t'"
				}
			}
		*Refuse a prefix that contradicts the model(s)
		if "`utype'" == "cont" & "`ftoken'" != "" {
			di ""
			di as err "{bf:`uv'} contradicts the stored model(s): {bf:`base'} was " /*
			*/ "entered as a factor variable ({bf:`ftoken'}), not as continuous. " /*
			*/ "Factor syntax is optional in {cmd:mecompare} but must match the " /*
			*/ "model(s); type {bf:i.`base'} or {bf:`base'}, or refit with {bf:c.`base'}."
			exit 198
			}
		if "`utype'" == "fac" & "`ftoken'" == "" & "`ctoken'" != "" {
			di ""
			di as err "{bf:`uv'} contradicts the stored model(s): {bf:`base'} was " /*
			*/ "entered as a continuous variable, not with a factor prefix. " /*
			*/ "Factor syntax is optional in {cmd:mecompare} but must match the " /*
			*/ "model(s); type {bf:c.`base'} or {bf:`base'}, or refit with {bf:i.`base'}."
			exit 198
			}
		if "`ubase'" != "" & "`ftoken'" != "" {
			local mbase ""
			if regexm("`ftoken'", "^ib([0-9]+|n)\.")  local mbase = regexs(1)
			if "`mbase'" != "" & "`ubase'" != "`mbase'" {
				if "`mbase'" == "n"  local mbasetxt "no base level ({bf:`ftoken'})"
				else  local mbasetxt "base level `mbase' ({bf:`ftoken'})"
				di ""
				di as err "{bf:`uv'} contradicts the stored model(s): {bf:`base'} was " /*
				*/ "entered with `mbasetxt'. The base level is set on the stored " /*
				*/ "model(s); type {bf:i.`base'} or {bf:`base'}, or refit with {bf:`uv'}."
				exit 198
				}
			}
		if "`ftoken'" != ""  local out "`out' `ftoken'"
		else  local out "`out' `base'"
		}
	return local annotated = trim(itrim("`out'"))
end

capture program drop _mec_addz
program _mec_addz, sclass

    version 11.2
    
    syntax , MATrix(string) rowname(string) [ top ]
    tempname matinsert mattemp

    capture confirm matrix `matrix'
    if (_rc == 0) {
        * ok
    }
    else {
        display as error "matrix `matrix' does not exist"
        exit 198
    }
    local nrows = rowsof(`matrix')
    local ncols = colsof(`matrix')
    local colnms : colfullnames `matrix', // quoted

    mat `matinsert' = J(1,`ncols',.z)
    mat colnames `matinsert' = `colnms'    
    mat rownames `matinsert' = "`rowname'"

    if "`top'"=="top" {
        mat `mattemp' = `matinsert' \ `matrix'
    }
    else {
        mat `mattemp' = `matrix' \ `matinsert'
    }
    mat `matrix' = `mattemp'
end	
	
	
* version 0.1.1 2018-11-02 | mize long
//  add effect number to last column
capture program drop _mec_number
program define _mec_number

    version 11.2
    syntax , matrix(string) label(string)

//  get matrix information
    capture confirm matrix `matrix'
    if (_rc == 0) {
        * ok
    }
    else {
        display as error "matrix `matrix' does not exist"
        exit 198
    }
    local nrows = rowsof(`matrix')
    local ncols = colsof(`matrix')

//  create matnum filled with .z and col label `label'
    tempname matn
    matrix `matn' = J(`nrows',1,.z)
    matrix colname `matn' = `label'

//  loop through column 1 of matrix to check if not .z
    tempname val
    local counter = 0
    forvalues i = 1(1)`nrows' {

        scalar `val' = `matrix'[`i',1]
        if `val'!=.z {
            local ++counter
            matrix `matn'[`i',1] = `counter'
        }
    }
//  attach column to matrx
    matrix `matrix' = `matrix', `matn'

end


// Below is a private copy of Nick Cox's matselrc command //
// Putting here so that mecompare.ado can call it even if users do not 
// have matselrc installed. v0.2.45: renamed _mec_matselrc so that loading
// mecompare.ado cannot replace a user's own or installed matselrc 

* NJC 1.1.0 20 Apr 2000  (STB-56: dm79)
capture program drop _mec_matselrc
program def _mec_matselrc
* NJC 1.0.0 14 Oct 1999 
        version 6.0
        gettoken m1 0 : 0, parse(" ,")
        gettoken m2 0 : 0, parse(" ,") 
	
	if "`m1'" == "," | "`m2'" == "," | "`m1'" == "" | "`m2'" == "" { 
		di in r "must name two matrices" 
		exit 198
	} 
	
        syntax , [ Row(str) Col(str) Names ]
        if "`row'`col'" == "" {
                di in r "nothing to do"
                exit 198
        }

        tempname A B 
        mat `A' = `m1' /* this will fail if `matname' not a matrix */
	local cols = colsof(`A') 
	local rows = rowsof(`A') 

        if "`col'" != "" {
		if "`names'" != "" { local colnum 1 } 
		else { 
	                capture numlist "`col'", int r(>0 <=`cols')
			if _rc == 0 { local col "`r(numlist)'" } 
                	else if _rc != 121 { 
				local rc = _rc 
				error `rc' 
			} 	
			local colnum = _rc == 0 
		}	
		/* colnum = 1 for numbers, 0 for names */ 

		tokenize `col' 
		local ncols : word count `col' 
		if `colnum' { 
			mat `B' = `A'[1..., `1'] 
			local j = 2 
			while `j' <= `ncols' { 
                		mat `B' = `B' , `A'[1..., ``j'']
				local j = `j' + 1 
			} 	
		} 
		else {
			mat `B' = `A'[1..., "`1'"] 
			local j = 2 
			while `j' <= `ncols' { 
                		mat `B' = `B' , `A'[1..., "``j''"]
				local j = `j' + 1 
			} 	
		} 
		mat `A' = `B' 	
		local cols = colsof(`A')  		
        }
	
	if "`row'" != "" {
		if "`names'" != "" { local rownum 0 } 
		else { 
	                capture numlist "`row'", int r(>0 <=`rows')
			if _rc == 0 { local row "`r(numlist)'" } 
                	else if _rc != 121 { 
				local rc = _rc 
				error `rc' 
			} 	
			local rownum = _rc == 0   
		} 	
		/* rownum = 1 for numbers, 0 for names */ 

		tokenize `row' 
		local nrows : word count `row' 
		if `rownum' { 
			mat `B' = `A'[`1', 1...] 
			local j = 2 
			while `j' <= `nrows' { 
                		mat `B' = `B' \ `A'[``j'', 1...]
				local j = `j' + 1 
			} 	
		} 
		else {
			mat `B' = `A'["`1'", 1...] 
			local j = 2 
			while `j' <= `nrows'  { 
                		mat `B' = `B' \ `A'["``j''", 1...]
				local j = `j' + 1 
			} 	
		} 
		mat `A' = `B' 	
        }
	
        mat `m2' = `A'
end
	

exit
	
	
	