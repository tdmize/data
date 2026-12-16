*! _irt_setup v1.0.0 Trenton Mize 2026-12-15 | called by irt_me and irt_coef
* Finds the model, the latent variable, and its items, and passes them back

capture program drop _irt_setup
program define _irt_setup
	version 16.0
	syntax [anything(name=want)], cmd(string) [model(string) latent(string)]

	if "`model'" != "" {
		quietly estimates restore `model'
		}
	else if inlist("`e(cmd)'", "irt_me", "irt_coef") {
		capture quietly estimates restore _irt_src
		if _rc {
			di as err "The results in memory are a previous {cmd:`e(cmd)'} " /*
			*/ "table, and its model is no longer stored. Refit the model or " /*
			*/ "name stored estimates in {opt model( )}."
			exit 301
			}
		}
	if "`e(cmd)'" != "gsem" {
		di as err "{cmd:`cmd'} needs a model fit with {cmd:irt} or {cmd:gsem}. " /*
		*/ "Fit the model, or name stored estimates in {opt model( )}."
		exit 301
		}
	if "`e(lclass)'" != "" {
		di as err "{cmd:`cmd'} does not support latent class models ({opt lclass( )})."
		exit 498
		}

*Latent variables, and the items that depend on each
	tempname b
	matrix `b' = e(b)
	local names : colfullnames `b'
	local alldv "`e(depvar)'"
	local dv : list uniq alldv
	foreach c of local names {
		if ustrregexm("`c'", "^/var\((e\.)?([^)]+)\)") {
			local l = ustrregexs(2)
			if !`: list l in dv' local lats : list lats | l
			}
		}
	if "`latent'" == "" {
		if `: word count `lats'' > 1 {
			di as err "The model has more than one latent variable (`lats'). " /*
			*/ "Name one in {opt latent( )}."
			exit 198
			}
		local latent "`lats'"
		}
	else if !`: list latent in lats' {
		di as err "{bf:`latent'} is not a latent variable in the model. " /*
		*/ "Latent variables: `lats'."
		exit 198
		}
	foreach c of local names {
		local eq = substr("`c'", 1, strpos("`c'", ":") - 1)
		local nm = substr("`c'", strpos("`c'", ":") + 1, .)
		local nm : subinstr local nm "#" " ", all
		foreach p of local nm {
			if ustrregexrf("`p'", "^(c|o|co)\.", "") == "`latent'" {
				local eq = ustrregexrf("`eq'", "^[0-9]+[bno]*\.", "")
				local loads : list loads | eq
				}
			}
		}
	local all : list dv & loads
	if "`want'" == "" local want "`all'"
	local bad : list want - all
	if "`bad'" != "" {
		di as err "Not items of the latent variable {bf:`latent'}: `bad'. Its items are: `all'."
		exit 198
		}

	c_local latent "`latent'"
	c_local items "`want'"
end
