*! lca_entropy v2.0.0 Trenton Mize 2026-12-17 | history: CHANGELOG-lca_entropy.md (repo)

capture program drop lca_entropy
program define lca_entropy, rclass
	version 15
	syntax [, MODels(string) CLASSes noWEIGHTs DECimals(integer 3)]

	if !inrange(`decimals', 1, 8) {
		di as err "{opt decimals( )} must be an integer from 1 to 8."
		exit 198
		}
	local fmt "%`=`decimals' + 3'.`decimals'f"

	local names "."
	if `"`models'"' != "" {
		est_expand `"`models'"'
		local names "`r(names)'"
		}
	local nm : word count `names'
	if `nm' > 1 & "`classes'" != "" {
		di as err "{opt classes} can only be used with one model."
		exit 198
		}

*Entropy for each model; the active estimates are put back after each one
	tempname hold row table ctable
	foreach m of local names {
		if "`m'" != "." {
			_estimates hold `hold', restore nullok
			qui estimates restore `m'
			}
		capture noisily _lca_entropy_calc, `classes' `weights'
		if _rc {
			if "`m'" != "." di as err "The error is for model {bf:`m'}."
			exit _rc
			}
		matrix `row' = r(k_classes), r(N), r(aic), r(bic), r(entropy)
		matrix `table' = nullmat(`table') \ `row'
		local K = r(k_classes)
		local N = r(N)
		local weighted "`weighted'`r(weighted)'"
		if !r(converged) local noconv "`noconv' `m'"
		if "`classes'" != "" {
			matrix `ctable' = r(classes)
			local clabs "`r(clabs)'"
			}
		if "`m'" != "." _estimates unhold `hold'
		}
	matrix colnames `table' = k_classes N aic bic entropy
	matrix rownames `table' = `names'

*One model
	if `nm' == 1 {
		di as txt "Entropy = " as res `fmt' `table'[1,5]
		if "`classes'" != "" {
			local w = 12
			foreach l of local clabs {
				local w = max(`w', strlen("`l'") + 1)
				}
			di _n as txt %-`w's "Class" " {c |}" %10s "Size" %14s "Assigned (n)" %18s "Avg. probability"
			di as txt "{hline `=`w' + 1'}{c +}{hline 42}"
			forvalues k = 1/`K' {
				di as txt %-`w's "`: word `k' of `clabs''" " {c |}" as res 	///
					%10.`decimals'f `ctable'[`k',1] %14.0fc `ctable'[`k',2]		///
					%18.`decimals'f `ctable'[`k',3]
				}
			return matrix classes = `ctable'
			}
		return scalar entropy = `table'[1,5]
		return scalar N = `N'
		return scalar k_classes = `K'
		}

*Several models
	else {
		di _n as txt %-16s "Model" " {c |}" %9s "Classes" %11s "N" %13s "AIC" %13s "BIC" %11s "Entropy"
		di as txt "{hline 17}{c +}{hline 57}"
		forvalues i = 1/`nm' {
			local m : word `i' of `names'
			if "`m'" == "." local m "(active)"
			di as txt %-16s abbrev("`m'", 16) " {c |}" as res 						///
				%9.0f `table'[`i',1] %11.0fc `table'[`i',2] %13.2fc `table'[`i',3] 	///
				%13.2fc `table'[`i',4] %11.`decimals'f `table'[`i',5]
			}
		}

	mata: st_local("one", strofreal(any(st_matrix("`table'")[., 1] :== 1)))
	if `one' di as txt "Note: entropy is not defined for a model with one class."
	if "`weighted'" != "" di as txt "Note: entropy is weighted with the weights used to fit the model."
	if "`noconv'" != "" {
		if `nm' == 1 di as txt "Note: the model did not converge."
		else di as txt "Note: did not converge:`noconv'"
		}
	return matrix table = `table'
end

*Entropy for the active estimates
capture program drop _lca_entropy_calc
program define _lca_entropy_calc, rclass
	version 15
	syntax [, CLASSes noWEIGHTs]

	if "`e(cmd)'" != "gsem" | "`e(lclass)'" == "" {
		di as err "{cmd:lca_entropy} requires a latent class model fit with {cmd:gsem} and the " ///
			"{opt lclass( )} option, or with {cmd:fmm}."
		exit 301
		}

*Number of classes; all combinations if more than one latent class variable
	tempname klev
	matrix `klev' = e(lclass_k_levels)
	local j = 0
	foreach v in `e(lclass)' {
		local new ""
		local ++j
		forvalues i = 1/`=max(1, `: word count `clabs'')' {
			local l : word `i' of `clabs'
			forvalues k = 1/`=`klev'[1,`j']' {
				local new "`new' `l'`=cond("`l'" == "", "", "#")'`k'.`v'"
				}
			}
		local clabs "`new'"
		}
	local K : word count `clabs'

*Estimation sample and weights
	tempvar touse w h
	local N = e(N)
	qui gen byte `touse' = e(sample)
	if `"`e(subpop)'"' != "" {
		local N = e(N_sub)
		local subpop `"`e(subpop)'"'
		gettoken 0 : subpop, parse(",")
		syntax [varname(default=none)] [if/]
		if "`varlist'" != "" qui replace `touse' = 0 if `varlist' == 0 | missing(`varlist')
		if `"`if'"' != "" qui replace `touse' = 0 if !(`if')
		}
	local wtype "`e(wtype)'"
	if "`wtype'" == "fweight" & "`weights'" != "" {
		di as err "{opt noweights} is not allowed with frequency weights."
		exit 198
		}
	qui gen double `w' = 1
	if "`wtype'" != "" & "`weights'" == "" qui replace `w' `e(wexp)'

	if "`wtype'" == "fweight" {
		qui sum `w' if `touse', meanonly
		local found = r(sum)
		}
	else {
		qui count if `touse'
		local found = r(N)
		}
	if `found' != `N' {
		di as err "The data in memory are not the data used to fit the model: `found' of the " ///
			"`N' observations were found."
		di as err "If the estimates were loaded with {cmd:estimates use}, see {help estimates_esample:estimates esample}."
		exit 459
		}

*Posterior probabilities and entropy
	qui gen double `h' = 0 if `touse'
	forvalues k = 1/`K' {
		tempvar p`k'
		qui predict double `p`k'' if `touse', classposteriorpr class(`: word `k' of `clabs'')
		qui replace `h' = `h' - cond(`p`k'' > 0, `p`k''*ln(`p`k''), 0) if `touse'
		local plist "`plist' `p`k''"
		}
	qui count if `touse' & missing(`h')
	if r(N) {
		di as err "Posterior probabilities could not be calculated for `r(N)' of the `N' observations."
		exit 459
		}
	qui sum `h' [iw=`w'] if `touse', meanonly
	return scalar entropy = 1 - r(mean)/ln(`K')

*Size, number assigned, and average probability of each class
	if "`classes'" != "" {
		tempvar pmax
		tempname C
		qui egen double `pmax' = rowmax(`plist') if `touse'
		matrix `C' = J(`K', 3, .)
		forvalues k = 1/`K' {
			qui sum `p`k'' [iw=`w'] if `touse', meanonly
			matrix `C'[`k',1] = r(mean)
			qui count if `touse' & `p`k'' == `pmax'
			matrix `C'[`k',2] = r(N)
			if r(N) {
				qui sum `p`k'' [iw=`w'] if `touse' & `p`k'' == `pmax', meanonly
				matrix `C'[`k',3] = r(mean)
				if "`wtype'" == "fweight" matrix `C'[`k',2] = r(sum_w)
				}
			qui replace `pmax' = . if `p`k'' == `pmax'		// Count ties once
			}
		matrix rownames `C' = `clabs'
		matrix colnames `C' = size n_assigned avgprob
		return matrix classes = `C'
		return local clabs "`clabs'"
		}

	return scalar k_classes = `K'
	return scalar N = `N'
	return scalar aic = -2*e(ll) + 2*e(rank)
	return scalar bic = -2*e(ll) + ln(`N')*e(rank)
	return scalar converged = cond(missing(e(converged)), 1, e(converged))
	if inlist("`wtype'", "pweight", "iweight") & "`weights'" == "" return local weighted "yes"
end
