*! irt_me v2.0.0 Trenton Mize 2026-12-15 | history: CHANGELOG-irt_me.md (repo)

capture program drop irt_me
program define irt_me, eclass
	version 16.0
	local cmdline `"irt_me `0'"'
	syntax [varlist(default=none)] [, MODel(string) LATent(string) 			///
		AMOunt(string) CENTERed UNCENTered START(numlist) END(numlist) RANGE 	///
		ATMeans TOTALme GROUPMe SORT STATistics(string) 				///
		DECimals(numlist >=0 <=7 integer max=1) 							///
		LABWidth(numlist >=13 <=32 integer max=1) 							///
		STATWidth(numlist >=9 <=20 integer max=1) noROWnum Level(cilevel) 	///
		TITle(string) STORE(name) HELP]

*Check the options before touching the model
	if "`centered'" != "" & "`uncentered'" != "" {
		di as err "Specify only one of {opt centered} or {opt uncentered}."
		exit 198
		}
	if "`range'" != "" & "`amount'`start'`end'" != "" {
		di as err "{opt range} cannot be combined with {opt amount( )}, {opt start( )}, or {opt end( )}."
		exit 198
		}
	if "`end'" != "" & "`start'" == "" {
		di as err "{opt end( )} needs {opt start( )}, the value the change begins from."
		exit 198
		}
	if "`end'" != "" & "`amount'`uncentered'" != "" {
		di as err "With {opt start( )} and {opt end( )}, {opt amount( )} and {opt uncentered} do not apply."
		exit 198
		}
	if "`end'" != "" & `: word count `start'' != `: word count `end'' {
		di as err "{opt start( )} and {opt end( )} must list the same number of values."
		exit 198
		}
	if "`range'" != "" local amount "p1-p99"
	if "`amount'" == "" local amount "sd"
	local amount = lower("`amount'")
	local namt : word count `amount'
	if `namt' > 1 & "`start'" != "" {
		di as err "Only one amount is allowed in {opt amount( )} with {opt start( )}."
		exit 198
		}

	if "`statistics'" == "" local statistics "start end estimate se pvalue"
	if "`statistics'" == "all" local statistics "start end estimate se z pvalue ll ul"
	foreach s of local statistics {
		local found ""
		foreach f in start end estimate se z pvalue ll ul {
			if "`found'" == "" & substr("`f'", 1, strlen("`s'")) == lower("`s'") local found "`f'"
			}
		if lower("`s'") == "s" local found "se"
		if "`found'" == "" {
			di as err "{bf:`s'} is not allowed in {opt statistics( )}. Choose from: " /*
			*/ "start end estimate se z pvalue ll ul, or all."
			exit 198
			}
		local stats "`stats' `found'"
		}

*The model, the latent variable, and the items
	_irt_setup `varlist', cmd(irt_me) model(`model') latent(`latent')
	local alldv "`e(depvar)'"
	local cat = 0
	local mean = 0
	foreach v of local items {
		local j : list posof "`v'" in alldv
		local fam : word 1 of `e(family`j')'
		local trials : word 2 of `e(family`j')'
		if !inlist("`fam'", "bernoulli", "3pl", "ordinal", "multinomial", "gaussian", "poisson", "nbinomial") & ///
			!inlist("`fam'", "binomial", "beta", "gamma", "lognormal") {
			di as err "Item {bf:`v'}: {cmd:irt_me} does not support the `fam' family."
			exit 498
			}
		if "`fam'" == "binomial" & "`trials'" != "" & real("`trials'") == . {
			di as err "Item {bf:`v'}: a binomial item needs the same number of trials for everyone."
			exit 498
			}
		if inlist("`fam'", "bernoulli", "3pl", "ordinal", "multinomial") local cat = 1
		else local mean = 1
		}
	local ng = 1
	if "`e(groupvar)'" != "" local ng = colsof(e(groupvalue))
	if "`groupme'" != "" & `ng' != 2 {
		di as err "{opt groupme} needs a model with two groups."
		exit 198
		}

	tempvar touse wt theta
	quietly generate byte `touse' = e(sample)
	if `"`e(wexp)'"' != "" {
		quietly generate double `wt' `e(wexp)' if `touse'
		local wtopt "wt(`wt')"
		local aw "[aw = `wt']"
		}

*The changes: each is a start and an end point (kind: 0 shift, 1 value; constant; # of SDs)
	tempname P b V tab
	local scale = 1
	local lo = cond("`uncentered'" == "", -.5, 0)
	local hi = `lo' + 1
	local ctr = cond("`uncentered'" == "", " (centered)", " (uncentered)")
	if "`end'" != "" {
		local k : word count `start'
		forvalues i = 1/`k' {
			local s : word `i' of `start'
			local e : word `i' of `end'
			matrix `P' = nullmat(`P') \ (1, `s', 0) \ (1, `e', 0)
			local vlab "`vlab'|`s' to `e'"
			}
		if `k' == 1 local what " `s' to `e'"
		}
	else {
	foreach a of local amount {
		local c = 0
		local m = 0
		local alab ""
		if inlist("`a'", "one", "1") {
			local c = 1
			local alab "+ 1"
			}
		else if "`a'" == "sd" {
			local m = 1
			local alab "+ SD"
			}
		else if inlist("`a'", "twosd", "2sd") {
			local m = 2
			local alab "+ 2SD"
			}
		else if inlist("`a'", "rate", "slope", "dydx") {
			if `namt' > 1 {
				di as err "{opt amount(`a')} cannot be combined with other amounts."
				exit 198
				}
			local c = .001
			local scale = 1000
			local lo = -.5
			local hi = .5
			local ctr ""
			local alab "(rate of change)"
			}
		else if real("`a'") < . {
			local c = real("`a'")
			local alab "+ `a'"
			}
		else if inlist("`a'", "trimrange", "range") | ustrregexm("`a'", "^p([0-9.]+)-p([0-9.]+)$") {
			if "`start'" != "" {
				di as err "{opt start( )} cannot be combined with {opt amount(`a')}."
				exit 198
				}
			local p1 = 5
			local p2 = 95
			if ustrregexm("`a'", "^p([0-9.]+)-p([0-9.]+)$") {
				local p1 = real(ustrregexs(1))
				local p2 = real(ustrregexs(2))
				}
			capture confirm variable `theta'
			if _rc {
				if "`e(cmd2)'" == "irt" quietly predict double `theta' if `touse', latent
				else quietly predict double `theta' if `touse', latent(`latent')
				}
			if "`a'" == "range" {
				quietly summarize `theta', meanonly
				local s = r(min)
				local e = r(max)
				local alab "min to max"
				}
			else {
				if !(`p1' > 0 & `p2' < 100 & `p1' < `p2') {
					di as err "{opt amount(`a')}: the percentiles must lie between 0 and 100, the first below the second."
					exit 198
					}
				_pctile `theta' `aw', percentiles(`p1' `p2')
				local s = r(r1)
				local e = r(r2)
				local alab "p`p1' to p`p2'"
				}
			matrix `P' = nullmat(`P') \ (1, `s', 0) \ (1, `e', 0)
			local at = strtrim(string(`s', "%9.2f")) + " to " + strtrim(string(`e', "%9.2f"))
			local vlab "`vlab'|`alab'"
			local what " `alab', `at'"
			local pnote "`pnote' `alab' is `at'."
			continue
			}
		else {
			di as err "{bf:`a'} is not allowed in {opt amount( )}. Choose from: one, sd, twosd, " /*
			*/ "a number, rate, trimrange, range, or p#-p#."
			exit 198
			}
		if "`start'" == "" {
			matrix `P' = nullmat(`P') \ (0, `lo'*`c', `lo'*`m') \ (0, `hi'*`c', `hi'*`m')
			local vlab "`vlab'|`alab'"
			}
		else {
			foreach s of local start {
				matrix `P' = nullmat(`P') \ (1, `s' + `lo'*`c', `lo'*`m') \ (1, `s' + `hi'*`c', `hi'*`m')
				local vlab "`vlab'|at `s'"
				}
			}
		local what " `alab'`ctr'"
		if `: word count `start'' == 1 local what "`what' at `start'"
		}
		}
	if `namt' > 1 local what "`ctr'"

	if `"`title'"' == "" {
		local how ", averaged over `latent'"
		if "`start'" != "" | strpos("`what'", " to ") local how ""
		if "`atmeans'" != "" local how = cond("`how'" == "", "", ", at the mean of `latent'")
		local title "Marginal effects of `latent'`what'`how' (N=`e(N)')"
		}
	local pred = cond(`cat', "Pr(item)", "") + cond(`cat' & `mean', " or ", "") + cond(`mean', "E(item)", "")
	local df = cond(e(df_r) < ., e(df_r), 0)

	_irt_engine, do(me) latent(`latent') touse(`touse') items(`items') `wtopt' 	///
		b(`b') v(`V') tab(`tab') points(`P') vlab(`vlab') scale(`scale') 		///
		`atmeans' `totalme' `groupme' `sort' stats(`stats') 			///
		dec(`=cond("`decimals'" == "", 3, real("0`decimals'"))') 				///
		labw(`=cond("`labwidth'" == "", 0, real("0`labwidth'"))') 				///
		statw(`=cond("`statwidth'" == "", 0, real("0`statwidth'"))') `rownum' 	///
		level(`level') df(`df') title(`title') pred(`pred')
	local mean_latent = r(mean)
	local sd_latent = r(sd)

	if `namt' > 1 & "`pnote'" != "" di _n as text "NOTE: for `latent',`pnote'"
	if "`help'" != "" {
		di ""
		di as text "Start    : prediction at the start of the change in `latent'"
		di as text "End      : prediction at the end of the change in `latent'"
		di as text "Estimate : End - Start, the marginal effect"
		if `ng' == 2 di as text "Difference : first group's marginal effect - second group's"
		if strpos("`how'", "averaged") di as text "Averaged : over the normal distribution the model assumes for `latent'"
		if "`totalme'" != "" di as text "Total ME : sum of the absolute effects on the item's categories, divided by 2"
		}

*Keep the model for the next call, then post the marginal effects
	local N = e(N)
	quietly estimates store _irt_src
	capture label variable _est__irt_src "irt_me: estimation sample of the stored model"
	if `df' local dof "dof(`df')"
	ereturn post `b' `V', esample(`touse') obs(`N') `dof'
	ereturn matrix table = `tab'
	ereturn scalar mean_latent = `mean_latent'
	ereturn scalar sd_latent = `sd_latent'
	ereturn local latent "`latent'"
	ereturn local items "`items'"
	ereturn local predict_label "`pred'"
	ereturn local title "`title'"
	ereturn local cmdline `"`cmdline'"'
	ereturn local cmd "irt_me"
	if "`store'" != "" quietly estimates store `store'
end
