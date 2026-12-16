*! _irt_engine v1.0.0 Trenton Mize 2026-12-15 | called by irt_me and irt_coef

capture program drop _irt_engine
program define _irt_engine, rclass
	version 16.0
	syntax , do(string) latent(string) touse(varname) b(name) v(name) tab(name) ///
		[items(string) wt(string) points(name) vlab(string) scale(real 1) 	///
		atmeans totalme groupme sort stats(string) dec(integer 3) 	///
		labw(integer 0) statw(integer 0) norownum level(real 95) df(real 0) 	///
		title(string) pred(string)]
	mata: _irt_`do'()
	foreach m in mean sd {
		if "`r_`m''" != "" return local `m' `"`r_`m''"'
		}
end

version 16.0
set matastrict on
mata:

struct irt_m {
	real rowvector   b, glev, gw, off, ntri
	real matrix      V, T, X
	string scalar    gvar
	string rowvector lat, item, fam, link
	real scalar      G, L, f, atm
	real colvector   h, w
	pointer(real rowvector) rowvector vals
}

// position of a name in a list (0 if absent)
real scalar irt_pos(string rowvector s, string scalar x)
{
	real rowvector i
	i = selectindex(s :== x)
	return(cols(i) ? i[1] : 0)
}

// strips c., o., and co. from a name
string scalar irt_base(string scalar p)
{
	return(ustrregexrf(p, "^(c|o|co)\.", ""))
}

// group number when a part of a name is a level of the group variable
real scalar irt_grp(struct irt_m scalar M, string scalar p)
{
	if (M.gvar == "") return(0)
	if (!ustrregexm(p, "^([0-9]+)[bno]*\.(.+)$")) return(0)
	if (ustrregexs(2) != M.gvar) return(0)
	return(selectindex(M.glev :== strtoreal(ustrregexs(1)))[1])
}

// reads the model in e(): what each coefficient is, and the data it needs
// T: type, item, outcome, group, latent, covariate, other
//    1 item equation  2 cutpoint  3 guessing  4 ln(sigma)  5 latent equation
//    6 mean  7 variance  8 covariance  9 error variance of an item
struct irt_m scalar irt_read(string scalar latent, string scalar touse, string scalar wt)
{
	struct irt_m scalar M
	string matrix    S
	string rowvector dv, part, ob, xv
	string scalar    eq, p, q, rest, term
	real scalar      i, k, K, gr, la, it, ou, oc
	real rowvector   o
	real matrix      A
	real colvector   d

	M.b = st_matrix("e(b)")
	M.V = st_matrix("e(V)")
	S   = st_matrixcolstripe("e(b)")
	K   = cols(M.b)
	M.T = J(K, 7, 0)
	M.atm = 0
	M.gvar = st_global("e(groupvar)")
	M.glev = (M.gvar == "" ? . : st_matrix("e(groupvalue)")[1, .])
	M.G = cols(M.glev)

	dv = tokens(st_global("e(depvar)"))
	M.item = M.fam = M.link = ob = J(1, 0, "")
	M.ntri = M.off = J(1, 0, .)
	M.vals = J(1, 0, NULL)
	for (i = 1; i <= cols(dv); i++) {
		if (irt_pos(M.item, dv[i])) continue
		q = strofreal(i)
		part   = tokens(st_global("e(family" + q + ")"))
		M.item = M.item, dv[i]
		M.fam  = M.fam,  part[1]
		M.link = M.link, st_global("e(link" + q + ")")
		M.ntri = M.ntri, (cols(part) > 1 ? strtoreal(part[2]) : 1)
		o = J(1, 0, .)
		if (part[1] == "ordinal")     o = st_matrix("e(cat" + q + ")")[1, .]
		if (part[1] == "multinomial") o = st_matrix("e(out" + q + ")")[1, .]
		if (cols(o)) o = select(o, o :< .)
		M.vals = M.vals, &(o * 1)
		p = st_global("e(offset" + q + ")")
		if (p != "") ob = ob, ("=" + p)
		M.off = M.off, (p != "" ? cols(ob) : 0)
	}

	M.lat = J(1, 0, "")
	for (k = 1; k <= K; k++) {
		if (S[k, 1] != "/") continue
		p = ustrregexrf(S[k, 2], "#[0-9]+[bno]*\..*$", "")
		if (!ustrregexm(p, "^var\((e\.)?(.+)\)$")) continue
		p = ustrregexs(2)
		if (!irt_pos(M.item, p) & !irt_pos(M.lat, p)) M.lat = M.lat, p
	}
	M.L = cols(M.lat)
	M.f = irt_pos(M.lat, latent)

	for (k = 1; k <= K; k++) {
		eq   = S[k, 1]
		part = tokens(subinstr(S[k, 2], "#", " "))
		gr = la = it = oc = 0
		ou = 1
		rest = term = ""
		if (substr(eq, 1, 1) == "/") {
			for (i = 1; i <= cols(part); i++) {
				if (irt_grp(M, part[i])) gr = irt_grp(M, part[i])
				else                     rest = irt_base(part[i])
			}
			if (eq != "/") {
				it = irt_pos(M.item, substr(eq, 2, .))
				if (ustrregexm(rest, "^cut([0-9]+)$")) M.T[k, .] = (2, it, 1, gr, 0, 0, strtoreal(ustrregexs(1)))
				if (rest == "logitc")                  M.T[k, .] = (3, it, 1, gr, 0, 0, 0)
				if (rest == "logs")                    M.T[k, .] = (4, it, 1, gr, 0, 0, 0)
			}
			else if (ustrregexm(rest, "^var\((e\.)?(.+)\)$")) {
				p = ustrregexs(2)
				la = irt_pos(M.lat, p)
				if (la) M.T[k, .] = (7, 0, 0, gr, la, 0, 0)
				else    M.T[k, .] = (9, irt_pos(M.item, p), 0, gr, 0, 0, 0)
			}
			else if (ustrregexm(rest, "^mean\((.+)\)$")) {
				M.T[k, .] = (6, 0, 0, gr, irt_pos(M.lat, ustrregexs(1)), 0, 0)
			}
			else if (ustrregexm(rest, "^cov\((e\.)?(.+),(e\.)?(.+)\)$")) {
				p = ustrregexs(2)
				q = ustrregexs(4)
				if (irt_pos(M.lat, p) & irt_pos(M.lat, q)) M.T[k, .] = (8, 0, 0, gr, irt_pos(M.lat, p), 0, irt_pos(M.lat, q))
			}
			continue
		}
		if (M.b[k] == 0 & M.V[k, k] == 0) continue

		for (i = 1; i <= cols(part); i++) {
			p = irt_base(part[i])
			if (irt_grp(M, part[i]))        gr = irt_grp(M, part[i])
			else if (irt_pos(M.lat, p))     la = irt_pos(M.lat, p)
			else if (p == "_cons" | p == "_one") continue
			else term = term + (term == "" ? "" : "#") + part[i]
		}
		if (term != "") {
			oc = irt_pos(ob, term)
			if (!oc) {
				ob = ob, term
				oc = cols(ob)
			}
		}
		if (irt_pos(M.lat, eq)) {
			if (la & oc) {
				errprintf("the model has a latent variable predicted by an interaction with another latent variable, which is not supported\n")
				exit(498)
			}
			M.T[k, .] = (5, 0, 0, gr, irt_pos(M.lat, eq), oc, la)
			continue
		}
		it = irt_pos(M.item, eq)
		if (!it) {
			if (ustrregexm(eq, "^([0-9]+)[bno]*\.(.+)$")) {
				p  = ustrregexs(1)
				it = irt_pos(M.item, ustrregexs(2))
				ou = selectindex(*M.vals[it] :== strtoreal(p))[1]
			}
		}
		M.T[k, .] = (1, it, ou, gr, la, oc, 0)
	}

	if (cols(ob) == 0 & M.G == 1) {
		M.X = J(1, 0, .)
		M.h = M.w = M.gw = 1
		return(M)
	}

	// covariates and groups: one row per distinct pattern, with its share of the sample
	xv = J(1, 0, "")
	for (i = 1; i <= cols(ob); i++) {
		if (substr(ob[i], 1, 1) == "=") {
			p = st_tempname()
			k = _stata("quietly generate double " + p + " " + ob[i] + " if " + touse)
		}
		else {
			k = _stata("fvrevar " + ob[i] + " if " + touse, 1)
			p = st_global("r(varlist)")
		}
		if (k) exit(k)
		xv = xv, p
	}
	if (M.G > 1) xv = xv, M.gvar
	if (wt != "") xv = xv, wt
	A = st_data(., xv, touse)
	if (wt != "") {
		d = A[., cols(A)]
		A = (cols(A) > 1 ? A[|1, 1 \ ., cols(A) - 1|] : J(rows(A), 0, .))
	}
	else d = J(rows(A), 1, 1)
	d = select(d, rowmissing(A) :== 0)
	A = select(A, rowmissing(A) :== 0)
	if (rows(A) == 0) {
		errprintf("the estimation sample is not in memory, and it is needed for this model's covariates or groups\n")
		exit(459)
	}
	if (cols(A)) {
		o = order(A, 1..cols(A))'
		A = A[o', .]
		d = d[o']
		o = (1 \ (rows(A) > 1 ? rowsum(A[|2, 1 \ ., .|] :!= A[|1, 1 \ rows(A) - 1, .|]) :> 0 : J(0, 1, .)))'
		k = cols(o)
		M.w = panelsum(d, (selectindex(o)', (cols(selectindex(o)) > 1 ? (selectindex(o)[|2 \ .|] :- 1)' \ k : k)))
		A = A[selectindex(o)', .]
	}
	M.w = M.w / sum(M.w)
	M.h = J(rows(A), 1, 1)
	if (M.G > 1) {
		for (i = 1; i <= M.G; i++) M.h = M.h + (i - 1) * (A[., cols(A)] :== M.glev[i])
	}
	M.X = (cols(ob) ? A[|1, 1 \ ., cols(ob)|] : J(rows(A), 0, .))
	M.gw = J(1, M.G, 0)
	for (i = 1; i <= M.G; i++) M.gw[i] = sum(M.w :* (M.h :== i))
	return(M)
}

// means (one row per pattern) and covariances (one matrix per group) of the latent variables
void irt_lat(struct irt_m scalar M, real rowvector b, real matrix MU, pointer(real matrix) rowvector Sg)
{
	real scalar    g, k, l, t
	real matrix    B, P, A, E
	real colvector r

	MU = J(rows(M.h), M.L, 0)
	Sg = J(1, M.G, NULL)
	for (g = 1; g <= M.G; g++) {
		B = P = J(M.L, M.L, 0)
		E = J(rows(M.h), M.L, 0)
		for (k = 1; k <= cols(b); k++) {
			t = M.T[k, 1]
			if (t < 5 | t == 9) continue
			if (M.T[k, 4] & M.T[k, 4] != g) continue
			l = M.T[k, 5]
			if (t == 5 & M.T[k, 7])  B[l, M.T[k, 7]] = b[k]
			if (t == 5 & !M.T[k, 7]) E[., l] = E[., l] + b[k] * (M.T[k, 6] ? M.X[., M.T[k, 6]] : J(rows(E), 1, 1))
			if (t == 6)              E[., l] = E[., l] :+ b[k]
			if (t == 7)              P[l, l] = b[k]
			if (t == 8) {
				P[l, M.T[k, 7]] = b[k]
				P[M.T[k, 7], l] = b[k]
			}
		}
		A = luinv(I(M.L) - B)
		r = selectindex(M.h :== g)
		if (length(r)) MU[r, .] = E[r, .] * A'
		Sg[g] = &(A * P * A')
	}
}

// mean and SD of the focal latent variable over the whole sample
real rowvector irt_msd(struct irt_m scalar M, real matrix MU, pointer(real matrix) rowvector Sg)
{
	real scalar g, m, v

	m = sum(M.w :* MU[., M.f])
	v = sum(M.w :* (MU[., M.f] :- m):^2)
	for (g = 1; g <= M.G; g++) v = v + M.gw[g] * (*Sg[g])[M.f, M.f]
	return((m, sqrt(v)))
}

// intercepts (A) and loadings (one block of L columns per equation) of an item in group g
void irt_eqs(struct irt_m scalar M, real rowvector b, real scalar j, real scalar g, real matrix X,
	real matrix A, real matrix Lm, real rowvector cut, real rowvector anc)
{
	real scalar    k, n, ne, c
	real colvector x

	n  = rows(X)
	ne = (M.fam[j] == "multinomial" ? cols(*M.vals[j]) : 1)
	A  = J(n, ne, 0)
	Lm = J(n, ne * M.L, 0)
	cut = J(1, max((cols(*M.vals[j]) - 1, 0)), .)
	anc = (0, 0, 0)
	for (k = 1; k <= cols(b); k++) {
		if (M.T[k, 2] != j) continue
		if (M.T[k, 4] & M.T[k, 4] != g) continue
		if (M.T[k, 1] == 1) {
			x = b[k] * (M.T[k, 6] ? X[., M.T[k, 6]] : J(n, 1, 1))
			c = M.T[k, 3]
			if (M.T[k, 5]) {
				c = (c - 1) * M.L + M.T[k, 5]
				Lm[., c] = Lm[., c] + x
			}
			else A[., c] = A[., c] + x
		}
		if (M.T[k, 1] == 2) cut[M.T[k, 7]] = b[k]
		if (M.T[k, 1] == 3) anc[1] = invlogit(b[k])
		if (M.T[k, 1] == 4) anc[2] = exp(2 * b[k])
		if (M.T[k, 1] == 9) anc[3] = b[k]
	}
	if (M.off[j]) A[., 1] = A[., 1] + X[., M.off[j]]
}

// variance of each equation's linear predictor that is due to the latent variables
real matrix irt_var(struct irt_m scalar M, real matrix Lm, pointer(real matrix) rowvector Sg, real scalar fix)
{
	real scalar    g, e, ne
	real matrix    v, S, Q
	real colvector r

	ne = cols(Lm) / M.L
	v  = J(rows(Lm), ne, 0)
	if (M.atm) return(v)
	for (g = 1; g <= M.G; g++) {
		r = selectindex(M.h :== g)
		if (!length(r)) continue
		S = *Sg[g]
		if (fix) {
			S[M.f, .] = J(1, M.L, 0)
			S[., M.f] = J(M.L, 1, 0)
		}
		for (e = 1; e <= ne; e++) {
			Q = Lm[r, ((e - 1) * M.L + 1)..(e * M.L)]
			v[r, e] = rowsum((Q * S) :* Q)
		}
	}
	return(v)
}

real matrix irt_F(string scalar link, real matrix E)
{
	if (link == "probit")  return(normal(E))
	if (link == "cloglog") return(1 :- exp(-exp(E)))
	return(invlogit(E))
}

// evenly spaced points on the normal curve, fine enough for the steepest curve of the item
real scalar irt_step(struct irt_m scalar M, real scalar j, real matrix v)
{
	real scalar s
	s = sqrt(max(v))
	if (M.fam[j] == "multinomial") s = 2 * s
	if (M.link[j] == "cloglog")    s = 2 * s
	return(s > 0 ? min((.3, .7 / s)) : .3)
}

// average predictions of an item in group g: one row per point in P, one column per outcome
// P: kind (0 shift, 1 value), constant, multiple of the SD
real matrix irt_item(struct irt_m scalar M, real rowvector b, real scalar j, real scalar g, real matrix P,
	real matrix MU, pointer(real matrix) rowvector Sg, real rowvector ms, real scalar step)
{
	real matrix      A, Lm, U, U2, E, v, R, X, Z, H, D, mx, S
	real colvector   w, r, W
	real rowvector   cut, anc, z, om, q, sub
	real scalar      p, e, ne, K, c, d, n, gg, val, nd
	string scalar    fam
	pointer(real matrix) rowvector pH

	X = (M.atm ? M.w' * M.X : M.X)
	U = (M.atm ? M.w' * MU  : MU)
	w = (M.atm ? 1 : M.w)
	n = rows(U)
	fam = M.fam[j]
	irt_eqs(M, b, j, g, X, A = ., Lm = ., cut = ., anc = .)
	ne = cols(A)
	K  = max((cols(*M.vals[j]), 1))
	R  = J(rows(P), K, 0)
	z  = (M.atm ? 0 : range(-7, 7, step)')
	om = normalden(z)
	om = om / sum(om)

	for (p = 1; p <= rows(P); p++) {
		val = P[p, 2] + (P[p, 3] ? P[p, 3] * ms[2] : 0)
		U2  = U
		U2[., M.f] = (P[p, 1] ? J(n, 1, val) : U[., M.f] :+ val)
		if (M.atm & !P[p, 1]) U2[., M.f] = J(n, 1, ms[1] + val)
		E = A
		for (e = 1; e <= ne; e++) E[., e] = A[., e] + rowsum(Lm[., ((e - 1) * M.L + 1)..(e * M.L)] :* U2)

		if (fam != "multinomial") {
			v = irt_var(M, Lm, Sg, P[p, 1])
			if (M.link[j] == "identity") R[p, 1] = w' * E
			else if (M.link[j] == "log") R[p, 1] = w' * exp(E + v / 2 :+ (fam == "lognormal" ? anc[2] / 2 : 0))
			else if (fam == "ordinal") {
				q = J(1, K + 1, 1)
				q[K + 1] = 0
				for (c = 1; c < K; c++) q[c + 1] = (w' * irt_F(M.link[j], (E :- cut[c]) :+ sqrt(v) * z)) * om'
				R[p, .] = q[|1 \ K|] - q[|2 \ K + 1|]
			}
			else {
				R[p, 1] = (w' * irt_F(M.link[j], E :+ sqrt(v) * z)) * om'
				if (fam == "3pl")      R[p, 1] = anc[1] + (1 - anc[1]) * R[p, 1]
				if (fam == "binomial") R[p, 1] = M.ntri[j] * R[p, 1]
			}
			continue
		}

		sub = J(1, 0, .)
		for (d = 1; d <= M.L; d++) {
			if (M.atm | (P[p, 1] & d == M.f)) continue
			for (e = 1; e <= ne; e++) {
				if (any(Lm[., (e - 1) * M.L + d] :!= 0)) {
					sub = sub, d
					break
				}
			}
		}
		nd = cols(sub)
		Z  = J(1, 0, .)
		W  = 1
		for (d = 1; d <= nd; d++) {
			Z = Z # J(cols(z), 1, 1), J(rows(Z), 1, 1) # z'
			W = W # om'
		}
		for (gg = 1; gg <= M.G; gg++) {
			r = (M.atm ? 1 : selectindex(M.h :== gg))
			if (!length(r) | (M.atm & gg > 1)) continue
			if (nd) {
				S = (*Sg[gg])[sub, sub]
				symeigensystem(S, D = ., q = .)
				S = D * diag(sqrt(q :* (q :> 0))) * D'
			}
			pH = J(1, ne, NULL)
			for (e = 1; e <= ne; e++) {
				H = E[r, e]
				if (nd) H = H :+ (Lm[r, (e - 1) * M.L :+ sub] * S) * Z'
				pH[e] = &(H * 1)
				mx = (e == 1 ? H : (H :> mx) :* H + (H :<= mx) :* mx)
			}
			D = J(rows(mx), cols(mx), 0)
			for (e = 1; e <= ne; e++) D = D + exp(*pH[e] - mx)
			for (e = 1; e <= ne; e++) R[p, e] = R[p, e] + (w[r]' * (exp(*pH[e] - mx) :/ D)) * W
		}
	}
	return(R)
}

// a level's value label, or other text when it has none
string scalar irt_lab(string scalar var, real scalar x, string scalar other)
{
	string scalar l, s

	if (_st_varindex(var) < .) {
		l = st_varvaluelabel(var)
		if (l != "") {
			if (st_vlexists(l)) {
				s = st_vlmap(l, x)
				if (s != "") return(s)
			}
		}
	}
	return(other + strofreal(x))
}

// SE, test, and CI columns for a set of estimates
real matrix irt_inf(real colvector b, real matrix V, real scalar df, real scalar level)
{
	real colvector s, z, p
	real scalar    c

	s = sqrt(diagonal(V))
	z = b :/ s
	p = (df ? 2 * ttail(df, abs(z)) : 2 * normal(-abs(z)))
	c = (df ? invttail(df, (100 - level) / 200) : invnormal(1 - (100 - level) / 200))
	return((b, s, z, p, b - c * s, b + c * s))
}

// column widths that just fit, for tables that would not fit the line
real rowvector irt_wd(real matrix S, string rowvector cn, real rowvector dec)
{
	real scalar    c
	real rowvector w

	w = strlen(cn)
	for (c = 1; c <= cols(S); c++) w[c] = 1 + max((w[c], max(strlen(strofreal(S[., c], "%20." + strofreal(dec[c]) + "f")))))
	return(w)
}

// prints a table laid out as mecompare's: hd 1 = heading row, sep 1 = line above the row
void irt_show(string colvector lab, real colvector num, real colvector hd, real colvector sep, real matrix S,
	string rowvector cn, real rowvector dec, real scalar lw, real rowvector sw, real scalar rn)
{
	real scalar i, c, wd

	wd = (rn ? 6 : 0) + sum(sw :+ 1)
	printf("\n{txt}%s {c |}", " " * lw)
	if (rn) printf(st_local("do") == "coef" ? "     #" : "  ME #")
	for (c = 1; c <= cols(S); c++) printf(" %" + strofreal(sw[c]) + "s", cn[c])
	printf("\n{hline %g}{c +}{hline %g}\n", lw + 1, wd)
	for (i = 1; i <= rows(lab); i++) {
		if (sep[i]) printf("{txt}{hline %g}{c +}{hline %g}\n", lw + 1, wd)
		if (hd[i]) {
			printf("{txt}%s {c |}\n", usubstr(lab[i], 1, lw) + " " * max((0, lw - ustrlen(lab[i]))))
			continue
		}
		printf("{txt}%s {c |}{res}", " " * max((0, lw - ustrlen(lab[i]))) + usubstr(lab[i], 1, lw))
		if (rn) printf("%6.0f", num[i])
		for (c = 1; c <= cols(S); c++) {
			if (S[i, c] >= .) printf(" " * (sw[c] + 1))
			else printf(" %" + strofreal(sw[c]) + "." + strofreal(dec[c]) + "f", S[i, c])
		}
		printf("\n")
	}
}

// Marginal effects
void _irt_me()
{
	struct irt_m scalar M
	real matrix      P, MU, J0, J, T, TS, T0, I, VP, V, S, Tb, v, Lm, A, U
	real rowvector   it, ms, bb, st, en, cut, anc, dec, key, ks, gs, sw
	real colvector   p0, sgn, B, num, hd, sep
	real scalar      a, g, k, t, c, x, nv, np, K, G, n, hk, i, df, scl, lw, ls, many, d, r, tot, big
	real matrix      pos
	string rowvector nm, vl, gl, sn, cn
	string colvector lab, nms, eqs
	string scalar    s, gm
	pointer(real matrix) rowvector Sg, hold

	M = irt_read(st_local("latent"), st_local("touse"), st_local("wt"))
	M.atm = (st_local("atmeans") != "")
	nm = tokens(st_local("items"))
	it = J(1, cols(nm), .)
	for (a = 1; a <= cols(nm); a++) it[a] = irt_pos(M.item, nm[a])
	P   = st_matrix(st_local("points"))
	nv  = rows(P) / 2
	gm  = st_local("groupme")
	G   = M.G
	if (gm != "") P = P \ (0, 0, 0)
	np  = rows(P)
	scl = strtoreal(st_local("scale"))
	df  = strtoreal(st_local("df"))
	irt_lat(M, M.b, MU = ., Sg = NULL)
	ms = irt_msd(M, MU, Sg)

	// predictions at every point, in one column: item, group, point, outcome
	pos = J(cols(it) * G, 1, 0)
	st  = J(1, cols(it) * G, .3)
	p0  = J(0, 1, .)
	for (a = 1; a <= cols(it); a++) {
		for (g = 1; g <= G; g++) {
			i = (a - 1) * G + g
			irt_eqs(M, M.b, it[a], g, M.X, A = ., Lm = ., cut = ., anc = .)
			st[i] = irt_step(M, it[a], irt_var(M, Lm, Sg, 0))
			pos[i] = rows(p0)
			p0 = p0 \ vec(irt_item(M, M.b, it[a], g, P, MU, Sg, ms, st[i])')
		}
	}

	// their derivatives with respect to each coefficient
	K = cols(M.b)
	J = J(rows(p0), K, 0)
	for (k = 1; k <= K; k++) {
		if (M.V[k, k] == 0 | M.T[k, 1] == 0 | M.T[k, 1] == 9) continue
		hk = 1e-5 * max((1, abs(M.b[k])))
		hold = J(1, 2, NULL)
		for (t = 1; t <= 2; t++) {
			bb = M.b
			bb[k] = bb[k] + (t == 1 ? hk : -hk)
			J0 = p0
			if (M.T[k, 1] >= 5 & M.T[k, 1] < 9) {
				irt_lat(M, bb, U = ., Sg = NULL)
				ms = irt_msd(M, U, Sg)
			}
			else U = MU
			for (a = 1; a <= cols(it); a++) {
				if (M.T[k, 2] & M.T[k, 2] != it[a]) continue
				for (g = 1; g <= G; g++) {
					if (M.T[k, 2] & M.T[k, 4] & M.T[k, 4] != g) continue
					i = (a - 1) * G + g
					v = vec(irt_item(M, bb, it[a], g, P, U, Sg, ms, st[i])')
					J0[|pos[i] + 1, 1 \ pos[i] + rows(v), 1|] = v
				}
			}
			hold[t] = &(J0 * 1)
			irt_lat(M, M.b, MU = ., Sg = NULL)
			ms = irt_msd(M, MU, Sg)
		}
		J[., k] = (*hold[1] - *hold[2]) / (2 * hk)
	}
	VP = J * M.V * J'

	// item order: as listed, or by the size of the effect
	key = 1..cols(it)
	ks  = J(1, cols(it), 0)
	for (a = 1; a <= cols(it); a++) {
		x = max((cols(*M.vals[it[a]]), 1))
		i = pos[(a - 1) * G + 1]
		B = p0[|i + x + 1 \ i + 2 * x|] - p0[|i + 1 \ i + x|]
		ks[a] = (x == 1 ? B : sum(abs(B)) / 2)
	}
	if (st_local("sort") != "") key = order(ks', 1)'

	// each reported row is a weighted sum of the predictions
	// I: item, outcome (0 = Total ME, -1 = only one), value, group (G+1 = difference), block
	T = TS = J(0, rows(p0), 0)
	I = J(0, 5, .)
	gs = (G == 2 ? (1, 2, 3) : 1..G)
	tot = (st_local("totalme") != "")
	for (a = 1; a <= cols(it); a++) {
		i = key[a]
		x = max((cols(*M.vals[it[i]]), 1))
		for (c = (x > 1 & tot ? 0 : 1); c <= x; c++) {
			for (d = 1; d <= nv; d++) {
				Tb = J(G, rows(p0), 0)
				T0 = J(cols(gs), rows(p0), 0)
				for (g = 1; g <= G; g++) {
					r = pos[(i - 1) * G + g] + (2 * d - 2) * x
					if (c) {
						T0[g, r + c]     = 1
						Tb[g, r + c]     = -scl
						Tb[g, r + x + c] = scl
					}
					else {
						sgn = sign(p0[|r + x + 1 \ r + 2 * x|] - p0[|r + 1 \ r + x|])
						Tb[|g, r + 1 \ g, r + x|]         = -scl * sgn' / 2
						Tb[|g, r + x + 1 \ g, r + 2 * x|] = scl * sgn' / 2
					}
				}
				if (G == 2) Tb = Tb \ Tb[1, .] - Tb[2, .]
				T  = T \ Tb
				TS = TS \ T0
				I  = I \ (J(cols(gs), 1, (it[i], (x == 1 ? -1 : c), d)), gs', J(cols(gs), 1, 1))
			}
		}
	}
	if (gm != "") {
		for (a = 1; a <= cols(it); a++) {
			i = key[a]
			x = max((cols(*M.vals[it[i]]), 1))
			for (c = 1; c <= x; c++) {
				Tb = J(1, rows(p0), 0)
				Tb[pos[(i - 1) * G + 1] + (np - 1) * x + c] = 1
				Tb[pos[(i - 1) * G + 2] + (np - 1) * x + c] = -1
				T  = T \ Tb
				TS = TS \ J(1, rows(p0), 0)
				I  = I \ (it[i], (x == 1 ? -1 : c), 0, 1, 3)
			}
		}
	}
	B = T * p0
	V = T * VP * T'
	_makesymmetric(V)
	n = rows(B)

	// differences that the model holds at zero
	for (r = 1; r <= n; r++) {
		if (abs(B[r]) > 1e-9 | V[r, r] > 1e-14) continue
		B[r] = 0
		V[r, .] = J(1, n, 0)
		V[., r] = J(n, 1, 0)
	}

	// the two predictions behind each effect
	st = en = J(1, n, .)
	for (r = 1; r <= n; r++) {
		if (!any(TS[r, .])) continue
		st[r] = TS[r, .] * p0
		en[r] = st[r] + B[r] / scl
	}

	// labels
	vl = tokens(st_local("vlab"), "|")
	if (cols(vl)) vl = strtrim(select(vl, vl :!= "|"))
	gl = J(1, G + 1, "Difference")
	for (g = 1; g <= G & G > 1; g++) gl[g] = irt_lab(M.gvar, M.glev[g], M.gvar + "=")
	lab = nms = eqs = J(n, 1, "")
	many = 0
	for (r = 1; r <= n; r++) {
		s = ""
		if (nv > 1 & I[r, 5] < 3) s = vl[I[r, 3]]
		if (G > 1 & I[r, 5] < 3)  s = s + (s == "" ? "" : " - ") + gl[I[r, 4]]
		lab[r] = s
		eqs[r] = M.item[I[r, 1]]
		if (I[r, 5] == 3) eqs[r] = substr(eqs[r], 1, 24) + "_groupme"
		if (I[r, 2] >= 0 | s != "") many = 1
	}
	big = 13
	for (r = 1; r <= n; r++) {
		s = (I[r, 2] == 0 ? "Total ME" : (I[r, 2] > 0 ? irt_lab(M.item[I[r, 1]], (*M.vals[I[r, 1]])[I[r, 2]], "Outcome ") : ""))
		big = max((big, ustrlen(s) + ustrlen(lab[r]) + (s != "" & lab[r] != "" ? 3 : 0), ustrlen(eqs[r])))
	}
	S  = (st', en', irt_inf(B, V, df, strtoreal(st_local("level"))))
	sn = tokens(st_local("stats"))
	cn = ("Start", "End", "Estimate", "SE", (df ? "t" : "z"), (df ? "P>|t|" : "P>|z|"), "CI_LL", "CI_UL")
	it = J(1, cols(sn), .)
	for (c = 1; c <= cols(sn); c++) it[c] = irt_pos(("start", "end", "estimate", "se", "z", "pvalue", "ll", "ul"), sn[c])
	dec = J(1, cols(sn), strtoreal(st_local("dec")))
	for (c = 1; c <= cols(sn); c++) if (it[c] == 6) dec[c] = max((3, min((dec[c], 4))))
	sw = J(1, cols(sn), (strtoreal(st_local("statw")) ? strtoreal(st_local("statw")) : 9))
	lw = strtoreal(st_local("labw"))
	ls = c("linesize")
	i  = (st_local("rownum") == "" ? 6 : 0)
	big = min((big, 32))
	if (!lw & !strtoreal(st_local("statw")) & big + 2 + i + sum(sw :+ 1) > ls) {
		sw = irt_wd(S[., it], cn[it], dec)
		if (min((big, 17)) + 2 + i + sum(sw :+ 1) > ls) sw = sw :- 1
	}
	if (!lw) lw = max((13, min((big, ls - 2 - i - sum(sw :+ 1)))))
	for (r = 1; r <= n; r++) {
		s = (I[r, 2] == 0 ? "Total ME" : (I[r, 2] > 0 ? irt_lab(M.item[I[r, 1]], (*M.vals[I[r, 1]])[I[r, 2]], "Outcome ") : ""))
		nms[r] = ustrtrim(s + " " + lab[r])
		if (s != "" & lab[r] != "") s = ustrrtrim(usubstr(s, 1, max((6, lw - 3 - ustrlen(lab[r]))))) + (substr(lab[r], 1, 1) == "+" ? " " : " - ") + lab[r]
		else                        s = s + lab[r]
		lab[r] = s
		nms[r] = (nms[r] == "" ? "ME" : ustrleft(ustrtoname(ustrregexra(nms[r], "-(?=[0-9.])", "neg")), 28))
	}

	// names of e(b): the item alone when every item has one row
	if (!many) {
		nms = eqs
		eqs = J(n, 1, "")
	}
	for (r = 2; r <= n; r++) {
		if (anyof(eqs[|1 \ r - 1|] + J(r - 1, 1, ":") + nms[|1 \ r - 1|], eqs[r] + ":" + nms[r])) nms[r] = nms[r] + "_" + strofreal(r)
	}
	st_matrix(st_local("b"), B')
	st_matrixcolstripe(st_local("b"), (eqs, nms))
	st_matrix(st_local("v"), V)
	st_matrixcolstripe(st_local("v"), (eqs, nms))
	st_matrixrowstripe(st_local("v"), (eqs, nms))
	st_matrix(st_local("tab"), S)
	st_matrixrowstripe(st_local("tab"), (eqs, nms))
	st_matrixcolstripe(st_local("tab"), (J(8, 1, ""), ("start" \ "end" \ "estimate" \ "se" \ "z" \ "pvalue" \ "ll" \ "ul")))
	st_local("r_mean", strofreal(ms[1], "%18.0g"))
	st_local("r_sd", strofreal(ms[2], "%18.0g"))

	// display
	printf("\n{txt}Predicting: {res}%s\n", st_local("pred"))
	printf("{txt}%s\n", st_local("title"))
	for (k = 1; k <= 2; k++) {
		num = hd = sep = J(0, 1, .)
		Tb = J(0, cols(sn), .)
		nm = J(1, 0, "")
		for (r = 1; r <= n; r++) {
			if ((k == 1) != (I[r, 5] < 3)) continue
			t = (r == 1 ? 1 : (I[r, 1] != I[r - 1, 1] | I[r, 5] != I[r - 1, 5]))
			x = (lab[r] != "")
			if (t & x) {
				nm  = nm, M.item[I[r, 1]]
				num = num \ .
				hd  = hd \ 1
				sep = sep \ (cols(nm) > 1)
				Tb  = Tb \ J(1, cols(sn), .)
			}
			c = 0
			if (t & !x & r > 1) c = (lab[r - 1] != "" & I[r, 5] == I[r - 1, 5])
			nm  = nm, (x ? lab[r] : M.item[I[r, 1]])
			num = num \ r
			hd  = hd \ 0
			sep = sep \ c
			Tb  = Tb \ S[r, it]
		}
		if (!cols(nm)) continue
		if (k == 2) {
			printf("\n{txt}Group differences in the prediction (%s - %s) at the same values of %s\n", gl[1], gl[2], M.lat[M.f])
			c = selectindex(it :> 2)
			Tb = Tb[., c]
			irt_show(nm', num, hd, sep, Tb, cn[it[c]], dec[c], lw, sw[c], st_local("rownum") == "")
		}
		else irt_show(nm', num, hd, sep, Tb, cn[it], dec, lw, sw, st_local("rownum") == "")
	}
}

// Standardized coefficients
real colvector irt_std(struct irt_m scalar M, real rowvector b, real rowvector it, real scalar what)
{
	real scalar    a, g, ve, m, s
	real matrix    MU, A, Lm, v
	real rowvector cut, anc
	real colvector R, w, e
	pointer(real matrix) rowvector Sg

	irt_lat(M, b, MU = ., Sg = NULL)
	R = J(0, 1, .)
	for (a = 1; a <= cols(it); a++) {
		for (g = 1; g <= M.G; g++) {
			irt_eqs(M, b, it[a], g, M.X, A = ., Lm = ., cut = ., anc = .)
			w = M.w :* (M.h :== g)
			w = w / sum(w)
			m = sum(w :* Lm[., M.f])
			if (what == 1) {
				R = R \ m
				continue
			}
			e  = A + rowsum(Lm :* MU)
			v  = irt_var(M, Lm, Sg, 0)
			ve = (M.link[it[a]] == "logit" ? pi()^2 / 3 : (M.link[it[a]] == "cloglog" ? pi()^2 / 6 : 1))
			if (M.fam[it[a]] == "gaussian") ve = anc[3]
			s  = sum(w :* (MU[., M.f] :- sum(w :* MU[., M.f])):^2) + (*Sg[g])[M.f, M.f]
			R  = R \ m * sqrt(s) / sqrt(sum(w :* v) + sum(w :* (e :- sum(w :* e)):^2) + ve)
		}
	}
	return(R)
}

void _irt_coef()
{
	struct irt_m scalar M
	real matrix      J1, J2, V, S
	real rowvector   it, bb, o, dec
	real colvector   r1, r2, num, hd, sep
	real scalar      a, g, k, hk, n, df, lw, r
	string rowvector nm
	string colvector lab, eqs, nms, sh
	string scalar    s

	M  = irt_read(st_local("latent"), st_local("touse"), st_local("wt"))
	nm = tokens(st_local("items"))
	it = J(1, cols(nm), .)
	for (a = 1; a <= cols(nm); a++) it[a] = irt_pos(M.item, nm[a])
	r1 = irt_std(M, M.b, it, 1)
	if (st_local("sort") != "" ) {
		r2 = irt_std(M, M.b, it, 2)
		o  = J(1, cols(it), .)
		for (a = 1; a <= cols(it); a++) o[a] = r2[(a - 1) * M.G + 1]
		it = it[order(o', 1)']
		r1 = irt_std(M, M.b, it, 1)
	}
	r2 = irt_std(M, M.b, it, 2)
	n  = rows(r1)
	J1 = J2 = J(n, cols(M.b), 0)
	for (k = 1; k <= cols(M.b); k++) {
		if (M.V[k, k] == 0 | M.T[k, 1] == 0) continue
		hk = 1e-5 * max((1, abs(M.b[k])))
		bb = M.b
		bb[k] = M.b[k] + hk
		J1[., k] = irt_std(M, bb, it, 1)
		J2[., k] = irt_std(M, bb, it, 2)
		bb[k] = M.b[k] - hk
		J1[., k] = (J1[., k] - irt_std(M, bb, it, 1)) / (2 * hk)
		J2[., k] = (J2[., k] - irt_std(M, bb, it, 2)) / (2 * hk)
	}
	V = J2 * M.V * J2'
	_makesymmetric(V)
	df = strtoreal(st_local("df"))

	eqs = nms = sh = J(0, 1, "")
	num = hd = sep = J(0, 1, .)
	S = (r1, sqrt(diagonal(J1 * M.V * J1')), irt_inf(r2, V, df, strtoreal(st_local("level"))))
	for (a = 1; a <= cols(it); a++) {
		for (g = 1; g <= M.G; g++) {
			s   = (M.G > 1 ? irt_lab(M.gvar, M.glev[g], M.gvar + "=") : "")
			eqs = eqs \ (M.G > 1 ? M.item[it[a]] : "")
			nms = nms \ (M.G > 1 ? ustrleft(ustrtoname(s), 28) : M.item[it[a]])
			if (M.G > 1 & g == 1) {
				sh  = sh \ M.item[it[a]]
				num = num \ .
				hd  = hd \ 1
				sep = sep \ (a > 1)
			}
			sh  = sh \ (M.G > 1 ? s : M.item[it[a]])
			num = num \ rows(nms)
			hd  = hd \ 0
			sep = sep \ 0
		}
	}
	st_matrix(st_local("b"), r2')
	st_matrixcolstripe(st_local("b"), (eqs, nms))
	st_matrix(st_local("v"), V)
	st_matrixcolstripe(st_local("v"), (eqs, nms))
	st_matrixrowstripe(st_local("v"), (eqs, nms))
	st_matrix(st_local("tab"), S)
	st_matrixrowstripe(st_local("tab"), (eqs, nms))
	st_matrixcolstripe(st_local("tab"), (J(8, 1, ""), ("coef" \ "coef_se" \ "stdcoef" \ "se" \ "z" \ "pvalue" \ "ll" \ "ul")))

	nm  = ("coef", "coefse", "stdcoef", "se", "z", "pvalue", "ll", "ul")
	o   = J(1, 0, .)
	for (k = 1; k <= cols(tokens(st_local("stats"))); k++) o = o, irt_pos(nm, tokens(st_local("stats"))[k])
	dec = J(1, cols(o), strtoreal(st_local("dec")))
	for (k = 1; k <= cols(o); k++) if (o[k] == 6) dec[k] = max((3, min((dec[k], 4))))
	lab = ("Coef" \ "Coef SE" \ "Std Coef" \ "SE" \ (df ? "t" : "z") \ (df ? "P>|t|" : "P>|z|") \ "CI_LL" \ "CI_UL")
	lw  = strtoreal(st_local("labw"))
	if (!lw) lw = max((13, min((32, max(ustrlen(sh))))))
	V = J(rows(sh), 8, .)
	for (r = 1; r <= rows(sh); r++) if (!hd[r]) V[r, .] = S[num[r], .]
	printf("\n{txt}%s\n", st_local("title"))
	irt_show(sh, num, hd, sep, V[., o], lab[o]', dec, lw, J(1, cols(o), (strtoreal(st_local("statw")) ? strtoreal(st_local("statw")) : 9)), st_local("rownum") == "")
}
end
