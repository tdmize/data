*! irt_coef v2.0.0 Trenton Mize 2026-12-15 | history: CHANGELOG-irt_coef.md (repo)

capture program drop irt_coef
program define irt_coef, eclass
	version 16.0
	local cmdline `"irt_coef `0'"'
	syntax [varlist(default=none)] [, MODel(string) LATent(string) SORT 		///
		STATistics(string) DECimals(numlist >=0 <=7 integer max=1) 			///
		LABWidth(numlist >=13 <=32 integer max=1) 							///
		STATWidth(numlist >=9 <=20 integer max=1) noROWnum Level(cilevel) 	///
		TITle(string) STORE(name) HELP]

	if "`statistics'" == "" local statistics "coef stdcoef se pvalue"
	if "`statistics'" == "all" local statistics "coef coefse stdcoef se z pvalue ll ul"
	foreach s of local statistics {
		if !inlist("`s'", "coef", "coefse", "stdcoef", "se", "z", "pvalue", "ll", "ul") {
			di as err "{bf:`s'} is not allowed in {opt statistics( )}. Choose from: " /*
			*/ "coef coefse stdcoef se z pvalue ll ul, or all."
			exit 198
			}
		}

	_irt_setup `varlist', cmd(irt_coef) model(`model') latent(`latent')
	local alldv "`e(depvar)'"
	foreach v of local items {
		local j : list posof "`v'" in alldv
		local fam : word 1 of `e(family`j')'
		if !(inlist("`fam'", "bernoulli", "ordinal") | ("`fam'" == "gaussian" & "`e(link`j')'" == "identity")) {
			local no "`no' `v'"
			}
		}
	if "`no'" != "" {
		if "`varlist'" != "" | "`: list items - no'" == "" {
			di as err "{cmd:irt_coef} is for binary (1pl, 2pl), graded response, and continuous items. " /*
			*/ "These items have no y*:`no'. Use {cmd:irt_me} for their marginal effects."
			exit 498
			}
		local items : list items - no
		local note "NOTE: items without a y* are left out:`no'."
		}

	tempvar touse wt
	tempname b V tab
	quietly generate byte `touse' = e(sample)
	if `"`e(wexp)'"' != "" {
		quietly generate double `wt' `e(wexp)' if `touse'
		local wtopt "wt(`wt')"
		}
	local df = cond(e(df_r) < ., e(df_r), 0)
	if `"`title'"' == "" local title "y*-standardized coefficients for `latent' (N=`e(N)')"

	_irt_engine, do(coef) latent(`latent') touse(`touse') items(`items') `wtopt' ///
		b(`b') v(`V') tab(`tab') `sort' stats(`statistics') 					///
		dec(`=cond("`decimals'" == "", 3, real("0`decimals'"))') 				///
		labw(`=cond("`labwidth'" == "", 0, real("0`labwidth'"))') 				///
		statw(`=cond("`statwidth'" == "", 0, real("0`statwidth'"))') `rownum' 	///
		level(`level') df(`df') title(`title')

	if "`note'" != "" di _n as text "`note'"
	if "`help'" != "" {
		di ""
		di as text "Coef     : coefficient (discrimination) as estimated"
		di as text "Std Coef : change in y*, in SDs, for a one SD increase in `latent'"
		di as text "SE, test : for the standardized coefficient"
		}

	local N = e(N)
	quietly estimates store _irt_src
	capture label variable _est__irt_src "irt_coef: estimation sample of the stored model"
	if `df' local dof "dof(`df')"
	ereturn post `b' `V', esample(`touse') obs(`N') `dof'
	ereturn matrix table = `tab'
	ereturn local latent "`latent'"
	ereturn local items "`items'"
	ereturn local title "`title'"
	ereturn local cmdline `"`cmdline'"'
	ereturn local cmd "irt_coef"
	if "`store'" != "" quietly estimates store `store'
end
