*! desctab v2.0.0 Trenton Mize & Bianca Manago 2026-12-17 | abbreviation for desctable

capture program drop desctab
program define desctab, rclass
	version 14.1
	desctable `0'
	return add
end
