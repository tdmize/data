*! desctable v2.0.1 Trenton Mize & Bianca Manago 2026-12-17 | history: CHANGELOG-desctable.md (repo)

capture program drop desctable
program define desctable, rclass
	version 14.1
	syntax varlist(min=1 numeric fv) [if] [in], FILEname(string) 				///
		[STATs(string) DECimals(integer 2) listwise group(varname numeric) 		///
		total BINaryboth title(string) NOTEs(string asis) VARNAMEs PERCent COMMAs 	///
		modify font(string) FONTSize(real 11) NOTESIze(real 9) txtindent(integer 1) 	///
		SINGleborder noBORDer SHEETname(string)]

*Check the options before touching the data or the Excel file
	if !inrange(`decimals', 0, 5) {
		di as err "{opt decimals( )} must be an integer from 0 to 5."
		exit 198
		}
	if !inrange(`txtindent', 0, 15) {
		di as err "{opt txtindent( )} must be an integer from 0 to 15."
		exit 198
		}
	if "`total'" != "" & "`group'" == "" {
		di as err "{opt total} requires {opt group( )}."
		exit 198
		}
	if `"`font'"' == "" local font "Times New Roman"
	if `"`sheetname'"' == "" local sheetname "Descriptives Table"
	if strlen(`"`sheetname'"') > 31 {
		di as err "{opt sheetname( )} can have at most 31 characters."
		exit 198
		}

	local valid "mean sd freq n nmiss sum variance median min max range iqr cv semean"
	local valid "`valid' skewness kurtosis p1 p5 p10 p25 p50 p75 p90 p95 p99"
	local valid "`valid' svymean svysd svysemean mimean misemean misvymean misvysemean"
	if "`stats'" == "" local stats "mean sd"
	foreach s in `=lower("`stats'")' {
		if inlist("`s'", "v", "var") local s "variance"
		if "`s'" == "med" local s "median"
		if "`s'" == "r" local s "range"
		if inlist("`s'", "sk", "skew") local s "skewness"
		if inlist("`s'", "k", "kur", "kurt") local s "kurtosis"
		if !`: list s in valid' {
			di as err "{bf:`s'} is not allowed in {opt stats( )}. Choose from: `valid'"
			exit 198
			}
		local statlist "`statlist' `s'"
		}
	local statlist : list uniq statlist
	local ns : word count `statlist'
	forvalues s = 1/`ns' {
		local stat : word `s' of `statlist'
		local p_`stat' = `s'
		}

*Excel file, with or without .xlsx in the name
	if lower(substr(`"`filename'"', -5, .)) == ".xlsx" {
		local filename = substr(`"`filename'"', 1, strlen(`"`filename'"') - 5)
		}
	mata: st_local("file", _desctable_path(st_local("filename") + ".xlsx"))
	mata: st_local("locked", strofreal(_desctable_locked(st_local("file"))))
	if `locked' {
		di as err `"`file' cannot be changed. If it is open in Excel, close it and try again."'
		exit 603
		}

*Rows of the table
	local nr = 0
	local nv = 0
	foreach v of local varlist {
		local pre ""
		local name "`v'"
		if regexm("`v'", "^(.*)[.]([^.]*)$") {
			local pre = regexs(1)
			local name = regexs(2)
			}
		if strpos("`v'", "#") | !(inlist("`pre'", "", "c", "i") | regexm("`pre'", "^i?b")) {
			di as err "{bf:`v'} is not allowed. Use {bf:i.} for binary and nominal variables " ///
				"and no prefix for continuous variables."
			exit 198
			}
		local lab ""
		if "`varnames'" == "" local lab : variable label `name'
		if `"`lab'"' == "" local lab "`name'"
		local vars "`vars' `name'"
		local ++nv
		local ++nr
		local row`nv' = `nr'
		local type`nr' "c"
		local rname "`name'"

		if !inlist("`pre'", "", "c") {
			capture assert `name' == floor(`name') if `name' < .
			if _rc {
				di as err "{bf:`name'} has values that are not integers and cannot be used with {bf:i.}"
				exit 452
				}
			qui levelsof `name', local(levels`nv')
			local nlev : word count `levels`nv''
			if `nlev' == 0 {
				di as err "{bf:`name'} has no nonmissing values."
				exit 2000
				}
			if `nlev' == 2 & "`binaryboth'" == "" {
				local hi : word 2 of `levels`nv''
				if "`levels`nv''" != "0 1" {		// Name the category if not coded 0/1
					local cat : label (`name') `hi'
					local lab `"`lab' (`cat')"'
					}
				local levels`nv' "`hi'"
				local type`nr' "p"
				local rname "`hi'.`name'"
				}
			else {
				local type`nr' "h"
				foreach l of local levels`nv' {
					local ++nr
					local cat : label (`name') `l'
					local lab`nr' `"    `cat'"'
					local type`nr' "p"
					local rname "`rname' `l'.`name'"
					}
				}
			}
		local lab`row`nv'' `"`lab'"'
		local rnames "`rnames' `rname'"
		}

*Sample: samp is if/in; touse adds listwise and group(), and excludes imputed data
	local svyset "svymean svysd svysemean"
	local miset "mimean misemean"
	local misvyset "misvymean misvysemean"
	foreach f in svy mi misvy {
		local need`f' : list statlist & `f'set
		}
	marksample samp, novarlist
	if "`needsvy'`needmi'`needmisvy'" != "" {
		tempname hold
		_estimates hold `hold', restore nullok
		}
	qui mi query
	local style "`r(style)'"
	if "`needmi'`needmisvy'" != "" & inlist("`style'", "wide", "flongsep") {
		preserve
		qui mi convert mlong, clear
		local style "mlong"
		local converted "yes"
		}
	tempvar touse complete
	qui gen byte `touse' = `samp'
	if inlist("`style'", "mlong", "flong") {
		qui replace `touse' = 0 if _mi_m > 0
		}
	if "`group'" != "" {
		capture assert `group' == floor(`group') if `group' < .
		if _rc {
			di as err "{bf:`group'} has values that are not integers and cannot be used in {opt group( )}."
			exit 452
			}
		qui count if `touse' & `group' >= .
		if r(N) > 0 {
			di in yellow "`r(N)' observations are missing on {bf:`group'} and are not in the table."
			}
		markout `touse' `group'
		}
	if "`listwise'" != "" markout `touse' `vars'
	qui count if `touse'
	if r(N) == 0 error 2000
	local N = r(N)
	local nfmt = cond("`commas'" == "", "%15.0f", "%15.0fc")

*Columns of the table
	local ng = 0
	if "`group'" != "" {
		qui levelsof `group' if `touse', local(glevels)
		local vallab : value label `group'
		foreach l of local glevels {
			local ++ng
			local gif`ng' "& `group' == `l'"
			local glab : label (`group') `l'
			if "`vallab'" == "" local glab "`group' = `l'"
			qui count if `touse' `gif`ng''
			local ghead`ng' `"`glab' (n = `=strtrim(string(r(N), "`nfmt'"))')"'
			local eqs "`eqs' `group'_`l'"
			}
		if "`total'" != "" {
			local ++ng
			local gif`ng' "& `group' < ."
			local ghead`ng' `"Total (n = `=strtrim(string(`N', "`nfmt'"))')"'
			local eqs "`eqs' total"
			}
		}
	else local ng = 1
	local nc = `ns'*`ng'

*Messages about the sample size
	if "`listwise'" != "" {
		di in yellow "With the {opt listwise} option, the sample size reported at the top of the table"
		di in yellow "is the # of complete observations for the variables specified"
		di in yellow "(i.e. # of obs with no missing data)."
		}
	qui gen byte `complete' = `touse'
	markout `complete' `vars'
	qui count if `touse' & !`complete'
	local ninc = r(N)
	if `ninc' > 0 {
		di in yellow "Sample size reported at the top of the table is # of total observations in the data."
		if "`needmi'`needmisvy'" != "" {
			di in yellow "Most statistics reported by {cmd:desctable} utilize only complete observations;"
			di in yellow "any {cmd:mi} statistic also utilizes imputed data."
			di _newline in yellow "To view the # of complete, incomplete, and imputed observations use {stata mi describe:mi describe}."
			}
		else {
			local uvars : list uniq vars
			foreach v of local uvars {
				qui count if `touse' & `v' >= .
				if r(N) > 0 local missvars "`missvars' `v'"
				}
			di _newline in red "The sample size varies across variables in the table due to missing data."
			di in red "`ninc' observations have some missing data on variables in the table."
			di in red " - Variables with missing data are:"
			di in yellow "   `missvars'"
			di _newline in yellow "Use the {opt stats(n)} option to show the # of non-missing obs for each variable."
			di in yellow "Use the {opt listwise} option to exclude observations with any missing data."
			}
		}

*What each statistic for continuous variables is after summarize
	local x_mean "r(mean)"
	local x_sd "r(sd)"
	local x_sum "r(sum)"
	local x_variance "r(Var)"
	local x_min "r(min)"
	local x_max "r(max)"
	local x_range "r(max) - r(min)"
	local x_cv "r(sd)/r(mean)"
	local x_semean "r(sd)/sqrt(r(N))"
	local x_skewness "r(skewness)"
	local x_kurtosis "r(kurtosis)"
	local x_median "r(p50)"
	local x_iqr "r(p75) - r(p25)"
	foreach p in 1 5 10 25 50 75 90 95 99 {
		local x_p`p' "r(p`p')"
		}
	local simple "mean sd freq n nmiss sum variance min max range cv semean `svyset' `miset' `misvyset'"
	if "`: list statlist - simple'" != "" local detail ", detail"

*Calculate the statistics
	tempname R T S
	matrix `R' = J(`nr', `nc', .)
	forvalues i = 1/`nv' {
		local v : word `i' of `vars'
		local top = `row`i''
		local first = `top' + ("`type`top''" == "h")
		local items "`v'"
		if "`levels`i''" != "" {					// One 0/1 variable per category
			local items ""
			foreach l of local levels`i' {
				tempvar x
				qui gen byte `x' = `v' == `l' if `v' < .
				local items "`items' `x'"
				}
			}

		forvalues g = 1/`ng' {
			local c0 = (`g' - 1)*`ns'
			local on "`touse' `gif`g''"
			qui count if `on' & `v' >= .
			if "`p_nmiss'" != "" matrix `R'[`top', `c0' + `p_nmiss'] = r(N)
			qui count if `on' & `v' < .
			local n = r(N)
			if "`p_n'" != "" matrix `R'[`top', `c0' + `p_n'] = `n'

			if "`levels`i''" == "" & `n' > 0 {
				qui summarize `v' if `on' `detail'
				foreach stat of local statlist {
					if "`x_`stat''" != "" matrix `R'[`top', `c0' + `p_`stat''] = `x_`stat''
					}
				}
			if "`levels`i''" != "" {				// Categories with no one are left blank
				local j = `first'
				foreach x of local items {
					qui count if `on' & `x' == 1
					if r(N) > 0 {
						if "`p_freq'" != "" matrix `R'[`j', `c0' + `p_freq'] = r(N)
						if "`p_mean'" != "" matrix `R'[`j', `c0' + `p_mean'] = r(N)/`n'
						}
					local ++j
					}
				}

			foreach f in svy mi misvy {
				if "`need`f''" == "" continue
				if "`f'" != "svy" local on "`samp' `gif`g''"
				local use ""
				local rows ""
				local j = `first' - 1
				foreach x of local items {
					local ++j
					if "`levels`i''" != "" {		// 0% is blank and 100% is 1
						qui count if `on' & `x' == 1
						if r(N) == 0 continue
						qui count if `on' & `x' == 0
						if r(N) == 0 {
							if "`p_`f'mean'" != "" matrix `R'[`j', `c0' + `p_`f'mean'] = 1
							continue
							}
						}
					else {
						qui count if `on' & `x' < .
						if r(N) == 0 continue
						}
					local use "`use' `x'"
					local rows "`rows' `j'"
					}
				if "`use'" == "" continue

				if "`f'" == "svy"   qui svy, subpop(if `on'): mean `use'
				if "`f'" == "mi"    qui mi estimate: mean `use' if `on'
				if "`f'" == "misvy" qui mi estimate: svy, subpop(if `on'): mean `use'
				matrix `T' = r(table)
				local k = 0
				foreach j of local rows {
					local ++k
					if "`p_`f'mean'" != "" matrix `R'[`j', `c0' + `p_`f'mean'] = `T'[1, `k']
					}
				if "`levels`i''" == "" {
					if "`p_`f'semean'" != "" matrix `R'[`top', `c0' + `p_`f'semean'] = `T'[2, 1]
					if "`f'" == "svy" & "`p_svysd'" != "" {
						qui estat sd
						matrix `S' = r(sd)
						matrix `R'[`top', `c0' + `p_svysd'] = `S'[1, 1]
						}
					}
				}
			}
		if "`levels`i''" != "" drop `items'
		}
	if "`converted'" != "" restore

*Column headings, title, and notes
	local h_mean = cond("`percent'" == "", "Mean/Prop.", "Mean/Pct.")
	local h_sd "SD"
	local h_freq "Freq."
	local h_n "n"
	local h_nmiss "Missing"
	local h_sum "Sum"
	local h_variance "Var."
	local h_median "Median"
	local h_min "Min."
	local h_max "Max."
	local h_range "Range"
	local h_iqr "IQR"
	local h_cv "SD/Mean"
	local h_semean "SE(Mean)"
	local h_skewness "Skew."
	local h_kurtosis "Kurtosis"
	local h_p1 "1st Perc."
	foreach p in 5 10 25 50 75 90 95 99 {
		local h_p`p' "`p'th Perc."
		}
	local h_svymean "Svy. Mean"
	local h_svysd "Svy. SD"
	local h_svysemean "Svy. SE(Mean)"
	local h_mimean "MI Mean"
	local h_misemean "MI SE(Mean)"
	local h_misvymean "MI Svy. Mean"
	local h_misvysemean "MI Svy. SE(Mean)"

	if `"`title'"' == "" {
		local title "Table #: Descriptive Statistics (N = `=strtrim(string(`N', "`nfmt'"))')"
		}
	while `"`notes'"' != "" {						// Join notes given as several strings
		gettoken piece notes : notes
		local notetext `"`notetext' `piece'"'
		}
	local notetext = strtrim(`"`notetext'"')

*Write the Excel file; merge cells with putexcel because its xl() name differs by Stata version
	local toprow = cond("`group'" == "", 3, 2)
	local noterow = `nr' + 5
	mata: _desctable_write("`R'")
	mata: st_local("last", numtobase26(`nc' + 2))
	qui putexcel set "`file'", sheet("`sheetname'") modify
	qui putexcel B`toprow':`last'`toprow', merge
	if "`group'" != "" & `ns' > 1 {
		forvalues g = 1/`ng' {
			mata: st_local("left", numtobase26(3 + (`g' - 1)*`ns'))
			mata: st_local("right", numtobase26(2 + `g'*`ns'))
			qui putexcel `left'3:`right'3, merge
			}
		}
	if `"`notetext'"' != "" qui putexcel B`noterow':`last'`noterow', merge
	capture putexcel clear

	di _newline as txt "Descriptive statistics table has been saved as:"
	di as txt `"  {browse "`file'"}"'

	capture matrix rownames `R' = `rnames'
	forvalues g = 1/`ng' {
		local cnames "`cnames' `statlist'"
		forvalues s = 1/`ns' {
			local ceqs "`ceqs' `: word `g' of `eqs''"
			}
		}
	capture matrix colnames `R' = `cnames'
	if "`group'" != "" capture matrix coleq `R' = `ceqs'
	return local filename `"`file'"'
	return scalar N = `N'
	return matrix table = `R'
end

version 14.1
mata:

// Full path of the Excel file
string scalar _desctable_path(string scalar file)
{
	return(pathisabs(file) ? file : pathjoin(pwd(), file))
}

// 1 if the file exists but cannot be written, as when it is open in Excel
real scalar _desctable_locked(string scalar file)
{
	real scalar fh

	if (!fileexists(file)) return(0)
	fh = _fopen(file, "rw")
	if (fh < 0) return(1)
	fclose(fh)
	return(0)
}

// Write the table; labels and options are read from the locals in desctable
void _desctable_write(string scalar Rname)
{
	class xl scalar		b
	real matrix			R
	real rowvector		w, span
	real scalar			i, j, g, nr, nc, ns, ng, top, bot, last, c1, c2
	real scalar			fs, nfs, ind, dec, isint, ispct, len, need, lines
	string scalar		file, sheet, font, line, dot, comma, stat, fmt, sfmt
	string scalar		title, notes
	string rowvector	stats
	string colvector	sheets, labs, heads

	R     = st_matrix(Rname)
	nr    = rows(R)
	nc    = cols(R)
	stats = tokens(st_local("statlist"))
	ns    = cols(stats)
	ng    = nc/ns
	file  = st_local("file")
	sheet = st_local("sheetname")
	font  = st_local("font")
	title = st_local("title")
	notes = st_local("notetext")
	fs    = strtoreal(st_local("fontsize"))
	nfs   = strtoreal(st_local("notesize"))
	ind   = strtoreal(st_local("txtindent"))
	dec   = strtoreal(st_local("decimals"))
	comma = st_local("commas")
	line  = (st_local("singleborder") == "" ? "double" : "thin")
	top   = strtoreal(st_local("toprow"))
	bot   = nr + 4
	last  = nc + 2
	span  = (2, last)

	labs = J(nr, 1, "")
	for (i=1; i<=nr; i++) labs[i] = st_local("lab" + strofreal(i))
	heads = J(ng, 1, "")
	if (st_local("group") != "") {
		for (g=1; g<=ng; g++) heads[g] = st_local("ghead" + strofreal(g))
	}

	// New workbook, or an empty sheet in the existing one with modify
	if (fileexists(file) & st_local("modify") == "") unlink(file)
	if (fileexists(file)) {
		b.load_book(file)
		sheets = b.get_sheets()
		if (anyof(sheets, sheet)) {
			if (rows(sheets) == 1) b.add_sheet("desctable_temp")
			b.delete_sheet(sheet)
			b.add_sheet(sheet)
			if (rows(sheets) == 1) b.delete_sheet("desctable_temp")
		}
		else b.add_sheet(sheet)
	}
	else {
		b.set_error_mode("off")
		b.create_book(file, sheet, "xlsx")
		if (b.get_last_error() != 0) {
			errprintf("%s could not be created. Check that the folder exists.\n", file)
			exit(603)
		}
		b.set_error_mode("on")
	}
	b.set_mode("open")
	b.set_sheet(sheet)

	// Contents
	b.put_string(top, 2, title)
	b.put_string(5, 2, labs)
	for (j=1; j<=nc; j++) {
		b.put_string(4, 2+j, st_local("h_" + stats[mod(j-1, ns) + 1]))
		for (i=1; i<=nr; i++) {
			if (R[i,j] < .) b.put_number(4+i, 2+j, R[i,j])
		}
	}
	for (g=1; g<=ng; g++) {
		if (heads[g] != "") b.put_string(3, 3 + (g-1)*ns, heads[g])
	}
	if (notes != "") b.put_string(bot+1, 2, notes)

	// Fonts, alignment, and borders
	b.set_font((top, bot), span, font, fs)
	b.set_font_bold(top, span, "on")
	b.set_horizontal_align((top, bot), 2, "left")
	b.set_horizontal_align((4, bot), (3, last), "right")
	b.set_text_indent((4, bot), (3, last), ind)
	for (i=1; i<=nr; i++) {
		if (st_local("type" + strofreal(i)) == "h") {
			b.set_font_italic(4+i, 2, "on")
			b.set_font_underline(4+i, 2, "on")
		}
	}
	b.set_bottom_border(top, span, line)
	b.set_bottom_border(4, span, "thin")
	b.set_bottom_border(bot, span, line)
	if (heads[1] != "") {
		b.set_horizontal_align(3, (3, last), "center")
		for (g=1; g<=ng; g++) {
			c2 = 2 + g*ns
			b.set_font_underline(3, (c2 - ns + 1, c2), "on")
			if (g < ng & st_local("border") == "") {
				b.set_right_border((4, bot), c2, "dotted")
				b.set_right_border(3, (c2 - ns + 1, c2), "dotted")	// All cells: merging copies the first
			}
		}
	}

	// Number formats, and the width each column needs
	w = J(1, last, 0)
	w[2] = .95*max(udstrlen(labs)) + 1
	dot  = (dec > 0 ? "." + dec*"0" : "")
	for (j=1; j<=nc; j++) {
		stat  = stats[mod(j-1, ns) + 1]
		isint = anyof(("n", "freq", "nmiss"), stat)
		len   = .95*udstrlen(st_local("h_" + stat))
		for (i=1; i<=nr; i++) {
			ispct = (st_local("percent") != "" & st_local("type" + strofreal(i)) == "p" &
				anyof(("mean", "svymean", "mimean", "misvymean"), stat))
			if (ispct)				fmt = "0" + dot + "%"
			else if (isint | !dec)	fmt = (comma == "" ? "0" : "#,##0")
			else					fmt = (comma == "" ? "#" : "#,###") + dot
			b.set_number_format(4+i, 2+j, fmt)
			sfmt = "%20." + strofreal(isint ? 0 : dec) + "f" + (comma == "" ? "" : "c")
			if (R[i,j] < .) len = max((len, strlen(strtrim(strofreal(R[i,j], sfmt))) + 2*ispct))
		}
		w[2+j] = max((8, len + 1.3*ind + 1))
	}
	for (g=1; g<=ng; g++) {
		c1   = 3 + (g-1)*ns
		c2   = 2 + g*ns
		need = .95*udstrlen(heads[g]) + 2
		len  = sum(w[|1,c1 \ 1,c2|])
		if (len < need) w[|1,c1 \ 1,c2|] = w[|1,c1 \ 1,c2|]*(need/len)
	}
	need = min((udstrlen(title) + 2, 60))
	if (sum(w) < need) w[2] = w[2] + need - sum(w)
	w = w*(fs/11)
	for (j=2; j<=last; j++) b.set_column_width(j, j, min((w[j], 100)))

	// Notes, with the row tall enough to show all of the text
	if (notes != "") {
		b.set_font(bot+1, span, font, nfs)
		b.set_horizontal_align(bot+1, span, "left")
		b.set_vertical_align(bot+1, span, "top")
		b.set_text_wrap(bot+1, span, "on")
		lines = ceil(.95*udstrlen(notes)*(nfs/11)/sum(w))
		b.set_row_height(bot+1, bot+1, min((lines*nfs*1.35 + 3, 400)))
	}
	b.close_book()
}
end
