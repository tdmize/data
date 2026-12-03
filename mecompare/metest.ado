*! metest v0.6.0 Trenton Mize 2026-12-02  | history: CHANGELOG-mecompare.md (repo)
* Tests and combines estimates by their number in the table, or by name.
* A number is the n-th non-omitted column of e(b) -- the ME # after mecompare,
* but well defined after any e-class command. Expressions without "=" go to
* nlcom (+ - * / and nonlinear functions); with "=" they go to test (chained
* and multiple equalities). A literal number is written with a leading #.
* Number-to-coefficient mapping and the result table adapted from SPost13
* mlincom. Replaces melincom.

capture program drop metest
program define metest, rclass

	version 16
	*Stata 16 or later, including the version the caller sets
	if _caller() < 16 {
		di as err "{cmd:metest} requires version 16 or later; this call " /*
		*/ "runs under version `=_caller()', set by a {cmd:version} " /*
		*/ "statement. Set version 16 or later."
		exit 9
	}
	tempname newmat b rb rV

*Gather the expression up to the first comma (= is kept in the expression)
*	bind keeps a parenthesised group whole, so a comma inside min(1,2) does
*	not read as the start of the options
	gettoken token 0 : 0, parse(",= ") bind
	while `"`token'"' != "" & `"`token'"' != "," {
		local expression `"`expression'`token'"'
		local exprlist `"`exprlist' `token'"'
		gettoken token 0 : 0, parse(",= ") bind
		}
*	bind returns a parenthesised group WITH its spaces, so (1 - 2) would
*	reach r(expression) spaced where it never was before. The decoder
*	re-spaces the operators itself and no coefficient name contains a
*	space, so stripping them keeps the macro exactly as it has always been
	local expression = subinstr(`"`expression'"'," ","",.)

	if `"`0'"' != "" {
		local 0 `",`0'"'
		syntax [, ///
			STATS(string asis) STATistics(string asis) ALLstats ///
			Details NOTABle ///
			clear add save ///
			ROWNames(string asis) label(string asis) PWCompare SEQuential REFerence REVerse MCOMPare(string) pwrow ///
			DECimals(integer 3) WIDth(integer 9) title(string) ///
			LABWidth(integer 0) TWIDth(integer 0) Level(cilevel) ///
			]
		}
	else {
		local decimals 3
		local width 9
		local level = c(level)
		}
*	With no options the syntax block never runs, so twidth is undefined --
*	and an empty macro is not "0". Normalise it here.
	if "`twidth'" == ""   local twidth 0
	if "`labwidth'" == "" local labwidth 0
	if `labwidth' > 0     local twidth = `labwidth'

	if `"`label'"' == ""  local label `"`rownames'"'		// synonyms
	local pwo = trim("`pwcompare' `sequential' `reference'")
*	one quoted label loses its quotes; a list keeps them
	local nlw : word count `label'
	if `nlw' == 1 & "`pwo'" == ""  local label : word 1 of `label'
	if "`save'" == "save"  local add "add"				// synonyms
	if "`details'" == "details"  local quietly ""
	else                         local quietly "quietly"
	if "`notable'" == "notable" & "`pwrow'" == ""  local quietly ""
	if "`stats'" != "" & "`statistics'" == ""  local statistics `"`stats'"'
*labwidth() is the documented name; twidth() is kept as a synonym. 32 is the
*	maximum: Stata REJECTS a matrix row name longer than 32 characters, so a
*	wider column would add blank space rather than more text.
	if `labwidth' > 32 | `twidth' > 32 {
		display as error "{opt labwidth()} may be at most 32."
		exit 198
		}
	if `labwidth' > 0     local twidth = `labwidth'

*pwcompare, sequential, reference, reverse and mcompare(): checked before anything runs
	if `: word count `pwo'' > 1 {
		display as error "Specify only one of {opt pwcompare}, {opt sequential}, or {opt reference}."
		exit 198
		}
	if "`reverse'" != "" & "`pwo'" == "" {
		display as error "{opt reverse} requires {opt pwcompare}, {opt sequential}, or {opt reference}."
		exit 198
		}
	if `"`mcompare'"' != "" & "`pwo'" == "" {
		display as error "{opt mcompare()} requires {opt pwcompare}, {opt sequential}, or {opt reference}."
		exit 198
		}
	if "`pwo'" != "" & trim(`"`expression'"') == "" {
		display as error "{opt `pwo'} needs a list of the estimates to " /*
		*/ "compare, e.g. {cmd:metest 1 2 3, `pwo'} or " /*
		*/ "{cmd:metest 1/3, `pwo'}."
		exit 198
		}
	local mcmeth ""
	if `"`mcompare'"' != "" {
		local mcm = lower(trim(`"`mcompare'"'))
		if strlen("`mcm'") >= 3 & strpos("bonferroni", "`mcm'") == 1  local mcmeth "bonferroni"
		if strlen("`mcm'") >= 3 & strpos("sidak", "`mcm'") == 1       local mcmeth "sidak"
		if strlen("`mcm'") >= 3 & strpos("holm", "`mcm'") == 1        local mcmeth "holm"
		if "`mcmeth'" == "" {
			display as error "{opt mcompare()} takes {bf:bonferroni}, {bf:sidak}, or {bf:holm}."
			exit 198
			}
		}

	local matrix  _metest			// estimate rows (nlcom)
	local matrixt _metest_test		// equality-test rows (test)

*-----------------------------------------------------------------------------
* No expression: clear the saved table, or redisplay it
*-----------------------------------------------------------------------------
	if trim(`"`expression'"') == "" {
		if "`clear'" == "clear" {
			capture matrix drop `matrix'
			capture matrix drop `matrixt'
			exit
			}
		capture confirm matrix `matrix'
		local haveest = (_rc == 0)
		capture confirm matrix `matrixt'
		local havetst = (_rc == 0)
		if `haveest' == 0 & `havetst' == 0 {
			display as error "{cmd:metest} requires an expression. Refer " /*
			*/ "to an estimate by its number in the table or by its " /*
			*/ "coefficient name, e.g. {cmd:metest 1 - 2} or " /*
			*/ "{cmd:metest _b[age:m1] - _b[age:m2]}. There is no saved " /*
			*/ "table to redisplay; use {cmd:metest, clear} to clear one."
			exit 198
			}
		if "`notable'" == "" {
			_metest_show `matrix', decimals(`decimals') width(`width') /*
			*/ twidth(`twidth') title(`"`title'"')
			local ttitle `"`title'"'
			if `"`title'"' == ""  local ttitle "Tests of equality"
			_metest_show `matrixt', decimals(`decimals') width(`width') /*
			*/ twidth(`twidth') title(`"`ttitle'"')
			}
		exit
		}

*	clear is an option, not an expression
	if trim(`"`expression'"') == "clear" {
		display as error "{cmd:clear} is an option, not an expression. " /*
		*/ "Type {cmd:metest, clear} to clear the saved table."
		exit 198
		}

	if "`clear'" == "clear" {
		capture matrix drop `matrix'
		capture matrix drop `matrixt'
		}

*-----------------------------------------------------------------------------
* Estimates in memory + the ME # -> coefficient map
*-----------------------------------------------------------------------------
	capture confirm matrix e(b)
	if _rc > 0 {
		display as error "{cmd:metest} must be run after an estimation " /*
		*/ "command that leaves {cmd:e(b)} -- normally {cmd:mecompare}. " /*
		*/ "There are no estimation results in memory."
		exit 301
		}
*	A number is the n-th non-omitted column of e(b); only the wording of the
*	messages depends on which command produced the estimates.
	local ismec = ("`e(cmd)'" == "mecompare")
	if `ismec' {
		local whatnum "marginal effect"
		local whatsrc "the last {cmd:mecompare} table"
		local whatcol "the {it:ME #} column"
		local whatleg "{cmd:mecompare, coeflegend}"
		}
	else {
		local whatnum "coefficient"
		local whatsrc "the estimates in memory (from {bf:`e(cmd)'})"
		local whatcol "the coefficient list"
		local whatleg "{cmd:matrix list e(b)}"
		}

	matrix `b' = e(b)
	local orignms : colfullnames `b'
	local menames ""				// ME # n  ->  word n of menames
	local menone ""				// after mecompare: 0 with no variance, not estimated
	tempname mnV
	if `ismec'  matrix `mnV' = e(V)
	local mnc = 0
	foreach var of local orignms {
		local ++mnc
		_ms_parse_parts `var'
		if (!`r(omit)') {
			local menames `menames' `var'
			if `ismec' {
				if `b'[1,`mnc'] == 0 & `mnV'[`mnc',`mnc'] == 0  local menone `menone' `: word count `menames''
				}
			}
		}
	local nme : word count `menames'

*-----------------------------------------------------------------------------
* pwcompare, sequential, reference: later minus earlier in the list; reverse flips them
*-----------------------------------------------------------------------------
	if "`pwo'" != "" {
		tempname pwT pwcv
		local pwn ""
		foreach t of local exprlist {
			if regexm(`"`t'"', "^[0-9]+/[0-9]+$") {
				numlist "`t'"
				local t `r(numlist)'
				}
			foreach u of local t {
				local k = 0
				capture confirm integer number `u'
				if _rc == 0 {
					if `u' >= 1 & `u' <= `nme'  local k = `u'
					}
				else {
					local nm = subinstr(subinstr(`"`u'"', "_b[", "", 1), "]", "", 1)
					local k : list posof "`nm'" in menames
					}
				if `k' == 0 {
					display as error "{bf:`u'} is neither a `whatnum' number " /*
					*/ "nor a coefficient name in `whatsrc'. With " /*
					*/ "{opt `pwo'}, list the estimates to compare, e.g. " /*
					*/ "{cmd:metest 1 2 3, `pwo'} or {cmd:metest 1/3, `pwo'}."
					exit 198
					}
				if `: list posof "`k'" in menone' {
					display as error "{bf:`u'} could not be estimated by " /*
					*/ "{cmd:mecompare}, so it cannot be tested."
					exit 498
					}
				local dup : list posof "`k'" in pwn
				if `dup' > 0 {
					display as error "{bf:`u'} is listed twice."
					exit 198
					}
				local pwn `pwn' `k'
				}
			}
		local pwk : word count `pwn'
		if `pwk' < 2 {
			display as error "{opt `pwo'} needs at least two estimates to compare."
			exit 198
			}
		if `"`label'"' != "" {
			local nlab : word count `label'
			if `nlab' != `pwk' {
				local lw = cond(`nlab' == 1, "label", "labels")
				display as error "{opt rownames()} has `nlab' `lw' for " /*
				*/ "`pwk' estimates; with {opt `pwo'} give one label per estimate."
				exit 198
				}
			if strpos(`"`label'"', ":") > 0 {
				display as error "With {opt `pwo'}, the labels in " /*
				*/ "{opt rownames()} cannot contain a colon."
				exit 198
				}
			}
		forvalues i = 1/`pwk' {
			local n`i' : word `i' of `pwn'
			if `"`label'"' != ""  local l`i' : word `i' of `label'
			}
		local pwm = cond("`pwo'" == "pwcompare", `pwk'*(`pwk' - 1)/2, `pwk' - 1)
		local pwlv = `level'/100
		if inlist("`mcmeth'", "bonferroni", "holm")  scalar `pwcv' = invnormal(1 - (1 - `pwlv')/(2*`pwm'))
		if "`mcmeth'" == "sidak"  scalar `pwcv' = invnormal(1 - (1 - `pwlv'^(1/`pwm'))/2)
		local pwst ""
		if `"`statistics'"' != ""  local pwst `"statistics(`statistics')"'
		local pwadd "`add'"
		forvalues i = 1/`=`pwk' - 1' {
			forvalues j = `=`i' + 1'/`pwk' {
				if "`pwo'" == "sequential" & `j' > `i' + 1  continue
				if "`pwo'" == "reference" & `i' > 1  continue
				local jj = cond("`reverse'" == "", `j', `i')
				local ii = cond("`reverse'" == "", `i', `j')
*				without rownames() the row is labeled as metest a - b would be, with vs for the minus
				local pwlab ""
				if `"`label'"' != "" {
					local pa `"`l`jj''"'
					local pb `"`l`ii''"'
					local na = ustrlen(`"`pa'"')
					local nb = ustrlen(`"`pb'"')
*					a row label holds 32 characters: 14 a side around " vs ", a shorter label leaving its room to the other
					if `na' + `nb' > 28 {
						local wa = max(14, 28 - `nb')
						local wb = 28 - min(`na', `wa')
						local pa = trim(usubstr(`"`pa'"', 1, `wa'))
						local pb = trim(usubstr(`"`pb'"', 1, `wb'))
						}
					local pwlab `"rownames("`pa' vs `pb'")"'
					}
				metest `n`jj'' - `n`ii'', `pwadd' notable pwrow `pwlab' /*
				*/ level(`level') `pwst' `allstats' `details'
				local pwadd "add"
				if "`mcmeth'" != "" {
					local r = rowsof(`matrix')
					local cols : colnames `matrix'
					local pc : list posof "pvalue" in cols
					local lc : list posof "ll" in cols
					local uc : list posof "ul" in cols
					if `pc' > 0 & "`mcmeth'" == "bonferroni"  matrix `matrix'[`r',`pc'] = min(1, `pwm'*r(pvalue))
					if `pc' > 0 & "`mcmeth'" == "sidak"  matrix `matrix'[`r',`pc'] = 1 - (1 - r(pvalue))^`pwm'
					if `lc' > 0  matrix `matrix'[`r',`lc'] = r(estimate) - `pwcv'*r(se)
					if `uc' > 0  matrix `matrix'[`r',`uc'] = r(estimate) + `pwcv'*r(se)
					}
				}
			}
		local r1 = rowsof(`matrix') - `pwm' + 1
*		holm: the call's p-values in order times m, m-1, ..., with the running maximum
		local cols : colnames `matrix'
		local pc : list posof "pvalue" in cols
		if "`mcmeth'" == "holm" & `pc' > 0 {
			tempname P h
			matrix `P' = `matrix'[1...,`pc']
			local rN = rowsof(`matrix')
			forvalues q = `r1'/`rN' {
				if missing(`P'[`q',1])  continue
				scalar `h' = 0
				forvalues j = `r1'/`rN' {
					if !(`P'[`j',1] <= `P'[`q',1])  continue
					local pos = 1
					forvalues k = `r1'/`rN' {
						if `P'[`k',1] < `P'[`j',1]  local ++pos
						}
					scalar `h' = max(`h', (`pwm' - `pos' + 1)*`P'[`j',1])
					}
				matrix `matrix'[`q',`pc'] = min(1, `h')
				}
			}
		matrix `pwT' = `matrix'[`r1'...,1...]
		if "`notable'" == "" {
			_metest_show `matrix', decimals(`decimals') width(`width') /*
			*/ twidth(`twidth') title(`"`title'"')
			local ttitle `"`title'"'
			if `"`title'"' == ""  local ttitle "Tests of equality"
			_metest_show `matrixt', decimals(`decimals') width(`width') /*
			*/ twidth(`twidth') title(`"`ttitle'"')
			if "`mcmeth'" != "" {
				di ""
				local mcml = cond("`mcmeth'" == "bonferroni", "Bonferroni", "Sidak")
				local mcnt "p-values (and CIs) are `mcml'-adjusted"
				if "`mcmeth'" == "holm"  local mcnt "p-values are Holm-adjusted and CIs Bonferroni-adjusted (Holm's method has no CIs)"
				if `pwm' > 1  di as text "NOTE: `mcnt' for the `pwm' comparisons."
				else  di as text "NOTE: there is one comparison, so nothing was adjusted."
				}
			}
		capture error 0
		return matrix table = `pwT'
		exit
		}


*-----------------------------------------------------------------------------
* Decode the expression
*-----------------------------------------------------------------------------
	local lc `"`expression'"'
	foreach c in ( ) + - * / = {
		local lc = subinstr(`"`lc'"',"`c'"," `c' ",.)
		}
*	Separately: a comma cannot go in a foreach list
	local lc = subinstr(`"`lc'"',","," , ",.)

	local lcstr ""			// expression handed to nlcom / test
	local lbltoks ""		// tokens (operators + names) for the row label
	local iseq = 0			// does it contain an equality?
	local neq = 0			// number of ME terms
	local eqlist ""			// equation part of each term, to compact the label
	local colist ""			// coefficient part of each term
	local ncolon = 0		// terms that carry an equation
	local fvlist ""			// variable of each factor-level term (2.race -> race)
	local nfv = 0			// terms that are factor levels

	local nfn = 0			// function names seen
	local ntok : word count `lc'
	forvalues t = 1/`ntok' {
		local e : word `t' of `lc'
		local tn = `t' + 1
		local nxt ""
		if `tn' <= `ntok'  local nxt : word `tn' of `lc'

		if inlist(`"`e'"',"(",")","+","-","*","/",",") {
			local lcstr  `"`lcstr'`e'"'
			local lbltoks `"`lbltoks' `e'"'
			}
		else if `"`e'"' == "=" {
			local iseq = 1
			local lcstr   `"`lcstr' = "'
			local lbltoks `"`lbltoks' ="'
			}
*		A name followed by ( is a function; nlcom decides whether it exists
		else if `"`nxt'"' == "(" {
			local lcstr  `"`lcstr'`e'"'
			local lbltoks `"`lbltoks' `e'"'
			local ++nfn
			}
		else {
*			#2 is the literal two; a bare integer is the ME #; a number that is
*			not whole cannot be an ME # so it is always a literal.
			local isconst = 0
			local ctok `"`e'"'
			if substr(`"`e'"',1,1) == "#" {
				local ctok = substr(`"`e'"',2,.)
				capture confirm number `ctok'
				if _rc != 0 {
					display as error "{bf:`e'} is not a number. The " /*
					*/ "{bf:#} prefix marks a literal value, e.g. " /*
					*/ "{cmd:#2} for the number two."
					exit 198
					}
				local isconst = 1
				}
			else {
				capture confirm number `e'
				if _rc == 0 & real(`"`e'"') != int(real(`"`e'"'))  local isconst = 1
				}

			if `isconst' == 1 {
				local lcstr   `"`lcstr'`ctok'"'
				local lbltoks `"`lbltoks' `ctok'"'
				continue
				}

			capture confirm number `e'
			if _rc == 0 {
				local i = int(real("`e'"))
				if `i' < 1 | `i' > `nme' {
					display as error "There is no `whatnum' numbered " /*
					*/ "{bf:`e'} in `whatsrc', which has `nme'. Use a " /*
					*/ "number from `whatcol', a coefficient name, or " /*
					*/ "{bf:#`e'} for the literal number `e'."
					exit 198
					}
				local bnm : word `i' of `menames'
				}
			else {
*				Otherwise a coefficient name, with or without _b[ ]
				local bnm = subinstr(`"`e'"',"_b[","",.)
				local bnm = subinstr(`"`bnm'"',"]","",.)
				local okname = 0
				foreach mn of local menames {
					if "`mn'" == "`bnm'"  local okname = 1
					}
				if `okname' == 0 {
					display as error "{bf:`e'} is neither a `whatnum' " /*
					*/ "number nor a coefficient name in `whatsrc'. Type " /*
					*/ "`whatleg' to list the names."
					exit 198
					}
				}
			local mnk : list posof "`bnm'" in menames
			if `: list posof "`mnk'" in menone' {
				display as error "{bf:`e'} could not be estimated by " /*
				*/ "{cmd:mecompare}, so it cannot be tested."
				exit 498
				}
			local lcstr   `"`lcstr'_b[`bnm']"'
			local lbltoks `"`lbltoks' `bnm'"'
			local ++neq
			local eqp = ""
			local cop = "`bnm'"
			if strpos("`bnm'",":") > 0 {
				local eqp = substr("`bnm'",1,strpos("`bnm'",":")-1)
				local cop = substr("`bnm'",strpos("`bnm'",":")+1,.)
				local ++ncolon
				}
			local eqlist `"`eqlist' `eqp'"'
			local colist `"`colist' `cop'"'
			if strpos("`cop'",".") > 0 {
				local fvlist `"`fvlist' `=substr("`cop'",strpos("`cop'",".")+1,.)'"'
				local ++nfv
				}
			}
		}

*-----------------------------------------------------------------------------
* Default row label: the expression with names substituted for ME #s. Whatever
*	every term shares -- the variable if they come from one variable, else the
*	model -- is factored out and heads its own row. Fall back to the expression
*	as typed when the result will not fit a matrix row name.
*-----------------------------------------------------------------------------
	if `"`label'"' == "" {
*		Every term must carry an equation before either side can be factored.
		local sameeq = (`ncolon' == `neq' & `neq' > 0)
		local eq1 : word 1 of `eqlist'
		foreach eqp of local eqlist {
			if "`eqp'" != "`eq1'"  local sameeq = 0
			}
		if "`eq1'" == ""  local sameeq = 0
		local sameco = (`ncolon' == `neq' & `neq' > 0 & `sameeq' == 0)
		local co1 : word 1 of `colist'
		foreach cop of local colist {
			if "`cop'" != "`co1'"  local sameco = 0
			}
		if "`co1'" == ""  local sameco = 0
		local head ""
		if `sameeq'       local head `"`eq1'"'
		else if `sameco'  local head `"`co1'"'
*		Levels of one factor variable: named by level, the variable heading the row unless an equation does
		local samefv = (`nfv' == `neq' & `neq' > 0 & `sameco' == 0 & (`sameeq' | `ncolon' == 0))
		local fv1 : word 1 of `fvlist'
		foreach f of local fvlist {
			if "`f'" != "`fv1'"  local samefv = 0
			}
		capture confirm name `fv1'
		if _rc  local samefv = 0
		if `samefv' & !`sameeq'  local head `"`fv1'"'

*		Build the label at abbreviation level `k' and shorten the NAMES until
*		it fits, so the shape of the test always survives.
		local k = 0
		local fits = 0
		while `fits' == 0 {
			local body ""
			local nlb : word count `lbltoks'
			forvalues q = 1/`nlb' {
				local t : word `q' of `lbltoks'
				local qn = `q' + 1
				local tnx ""
				if `qn' <= `nlb'  local tnx : word `qn' of `lbltoks'
*				Parentheses and commas bind tight: abs(x), min(a,b), (a - b)
				if inlist(`"`t'"',"(",")",",") {
					local body `"`body'`t'"'
					}
				else if `"`t'"' == "-" & "`pwrow'" != ""  local body `"`body' vs "'
				else if inlist(`"`t'"',"+","-","*","/","=") {
					local body `"`body' `t' "'
					}
*				A function name is not a coefficient: no abbrev, no eq strip
				else if `"`tnx'"' == "(" {
					local body `"`body'`t'"'
					}
				else {
					local nm `"`t'"'
					if `sameeq'       local nm = subinstr(`"`nm'"',"`eq1':","",1)
					else if `sameco'  local nm = subinstr(`"`nm'"',":`co1'","",1)
					else              local nm = subinstr(`"`nm'"',":","_",.)
					if `samefv'       local nm = regexr(subinstr(`"`nm'"',".`fv1'","",1),"bn$","")
					if `k' > 0        local nm = abbrev(`"`nm'"',`k')
					local body `"`body'`nm'"'
					}
				}
			local body = trim(itrim(`"`body'"'))
			if length(`"`body'"') <= 32 | `k' == 4   local fits = 1
			else if `k' == 0                         local k = 16
			else                                     local k = `k' - 2
			}
*		Still too long: the expression as typed, which is short and exact.
		if length(`"`body'"') > 32  local body = trim(itrim(`"`expression'"'))
		if length(`"`body'"') > 32  local body ""
		if `"`head'"' != "" & `"`body'"' != ""  local label `"`head':`body'"'
		else                                   local label `"`body'"'
		}

*-----------------------------------------------------------------------------
* Run it: test for equalities, nlcom otherwise
*-----------------------------------------------------------------------------
	if `iseq' == 1 & `nfn' > 0 {
		display as error "an expression with {cmd:=} is passed to " /*
		*/ "{help test}, which tests linear combinations and cannot " /*
		*/ "evaluate a function. Drop the {cmd:=} to have {help nlcom} " /*
		*/ "estimate the quantity instead."
		exit 198
		}

	if `iseq' == 1 {
		`quietly' test `lcstr'
		if "`r(chi2)'" != "" {
			local tstat = r(chi2)
			local teststat "chi2"
			}
		else {
			local tstat = r(F)
			local teststat "F"
			}
		local tdf = r(df)
		local tp  = r(p)

		return scalar `teststat' = `tstat'
		return scalar df    = `tdf'
		return scalar pvalue = `tp'

		matrix `newmat' = (`tstat', `tdf', `tp')
		matrix colnames `newmat' = `teststat' df pvalue
		local usematrix "`matrixt'"
		}
	else {
		`quietly' nlcom (`lcstr')
		matrix `rb' = r(b)
		matrix `rV' = r(V)
		local est = `rb'[1,1]
		local se  = sqrt(`rV'[1,1])
		local z   = `est' / `se'
		local p   = 2*normal(-abs(`z'))
		local cv  = invnormal(1 - (1 - `level'/100)/2)
		local ll  = `est' - `cv'*`se'
		local ul  = `est' + `cv'*`se'

		return scalar estimate = `est'
		return scalar se       = `se'
		return scalar zvalue   = `z'
		return scalar pvalue   = `p'
		return scalar ll       = `ll'
		return scalar ul       = `ul'

*		Which statistics to show. Resolve synonyms and "all" in ONE pass,
*		then build the row, so the requested order is preserved.
		local want `"`statistics'"'
		if "`allstats'" == "allstats"  local want "all"
		if `"`want'"' == ""            local want "estimate se pvalue"
		local slist ""
		foreach s of local want {
			local s = lower("`s'")
			if      inlist("`s'","est","estimate","coef","b")  local slist "`slist' estimate"
			else if inlist("`s'","se","stderr")                local slist "`slist' se"
			else if inlist("`s'","z","zvalue")                 local slist "`slist' zvalue"
			else if inlist("`s'","p","pvalue")                 local slist "`slist' pvalue"
			else if inlist("`s'","ll","lb")                    local slist "`slist' ll"
			else if inlist("`s'","ul","ub")                    local slist "`slist' ul"
			else if "`s'" == "all"  local slist "estimate se zvalue pvalue ll ul"
			else {
				display as error "invalid statistic specified: {bf:`s'}. " /*
				*/ "Valid statistics are {opt estimate}, {opt se}, " /*
				*/ "{opt zvalue}, {opt pvalue}, {opt ll}, {opt ul}, or " /*
				*/ "{opt all}."
				exit 198
				}
			}
		local colnms ""
		foreach s of local slist {
			if      "`s'" == "estimate"  local sv = `est'
			else if "`s'" == "se"        local sv = `se'
			else if "`s'" == "zvalue"    local sv = `z'
			else if "`s'" == "pvalue"    local sv = `p'
			else if "`s'" == "ll"        local sv = `ll'
			else if "`s'" == "ul"        local sv = `ul'
			matrix `newmat' = nullmat(`newmat'), `sv'
			local colnms "`colnms' `s'"
			}
		local colnms = trim(itrim(`"`colnms'"'))
		matrix colnames `newmat' = `colnms'
		local usematrix "`matrix'"
		}

*-----------------------------------------------------------------------------
* Row number: continuous across BOTH tables, so row 3 is always row 3
*-----------------------------------------------------------------------------
	local nrows = 0
	capture confirm matrix `matrix'
	if _rc == 0  local nrows = `nrows' + rowsof(`matrix')
	capture confirm matrix `matrixt'
	if _rc == 0  local nrows = `nrows' + rowsof(`matrixt')
	local n = `nrows' + 1
	if `"`label'"' == ""  local label "`n'"
*	a label longer than 32 characters after any heading is cut to 32
	local lp = ustrpos(`"`label'"', ":")
	if ustrlen(usubstr(`"`label'"', `lp' + 1, .)) > 32  local label = trim(usubstr(`"`label'"', 1, `lp' + 32))
*	Stata parses matrix row names, and a label built from factor-variable
*	names (1.collgrad) is rejected once other tokens are present. Try the
*	descriptive label, then a sanitised form, then the row number.
	capture matrix rowname `newmat' = `"`label'"'
	if _rc != 0 {
		local labsafe = subinstr(`"`label'"',".","_",.)
		capture matrix rowname `newmat' = `"`labsafe'"'
		if _rc == 0  local label `"`labsafe'"'
		else {
			matrix rowname `newmat' = "`n'"
			local label "`n'"
			}
		}

*	chi2 and F results cannot share one accumulated table.
	if `iseq' == 1 & "`add'" == "add" {
		capture confirm matrix `matrixt'
		if _rc == 0 {
			local prevc : colnames `matrixt'
			local prev1 : word 1 of `prevc'
			if "`prev1'" != "`teststat'" {
				display as error "the saved test table reports " /*
				*/ "{bf:`prev1'} but this test reports {bf:`teststat'}. " /*
				*/ "Run {cmd:metest, clear} first."
				exit 198
				}
			}
		}

*	Column sets that differ cannot be stacked.
	if `iseq' == 0 & "`add'" == "add" {
		capture confirm matrix `matrix'
		if _rc == 0 {
			local prevs : colnames `matrix'
			if "`prevs'" != "`colnms'" {
				display as error "the saved table reports {bf:`prevs'} but " /*
				*/ "this call reports {bf:`colnms'}. Ask for the same " /*
				*/ "{opt statistics()}, or run {cmd:metest, clear} first."
				exit 198
				}
			}
		}

	capture confirm matrix `usematrix'
	if _rc == 0 & "`add'" == "add"  matrix `usematrix' = `usematrix' \ `newmat'
	else {
		if "`add'" != "add" {
			capture matrix drop `matrix'
			capture matrix drop `matrixt'
			}
		matrix `usematrix' = `newmat'
		}

	if "`notable'" == "" {
		_metest_show `matrix', decimals(`decimals') width(`width') /*
		*/ twidth(`twidth') title(`"`title'"')
		local ttitle `"`title'"'
		if `"`title'"' == ""  local ttitle "Tests of equality"
		_metest_show `matrixt', decimals(`decimals') width(`width') /*
		*/ twidth(`twidth') title(`"`ttitle'"')
		}

*	Do not leak the last capture's return code to the caller.
	capture error 0

	return local expression `"`expression'"'
	return local label      `"`label'"'

end

* Displays one saved table, sized so it stays inside an 80-column line.
capture program drop _metest_show
program define _metest_show

	version 16
	syntax anything(name=mat) [, DECimals(integer 3) WIDth(integer 9) /*
		*/ TWidth(integer 0) title(string) ]

	capture confirm matrix `mat'
	local ok = (_rc == 0)
	capture error 0
	if `ok' == 0  exit

*	A user-supplied width always wins and may be any width.
	local tw = `twidth'
	if `tw' == 0 {
		local tw = 70 - colsof(`mat')*(`width'+1)
		if `tw' > 32  local tw = 32
		if `tw' < 12  local tw = 12
		}

	matlist `mat', format(%`width'.`decimals'f) title(`"`title'"') twidth(`tw')

end

exit
