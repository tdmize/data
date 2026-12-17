# CHANGELOG -- desctable

## v2.0.1 -- 17dec2026, dotted line in the heading row

With `group()`, the dotted lines between the groups stopped below the group headings in 2.0.0. They now include
the heading row, as in 1.0.5.

Gate: `test_desctable_v06`.

## v2.0.0 -- 17dec2026, new engine; error fixes and new options

The command was rewritten. Every statistic is calculated before the Excel file is touched, and the file is
opened once rather than once per cell.

**Errors fixed (all gave wrong results without a message).**

- Nominal variables with `if` or `listwise`: if a category had no one in the sample, the categories below it
  got the wrong rows.
- Nominal variables with `group()`: if a variable was missing for an entire group, the groups after it got
  the wrong columns.
- `svymean`, `mimean`, and `misvymean` for binary variables not coded 0/1 reported the mean, not the proportion.
- `mi set` data in the mlong and flong styles: the N and the regular statistics counted the imputed data.
- `svysemean` with `if` or `group()` now uses `subpop()`.
- The N in the title with `group()` counted observations that were missing on the group variable.
- Binary variables: a group at 100% was blank, and `fvset base` changed the category reported.

**Other fixes.** The random-number sequence, stored estimates, and the user's matrices are no longer changed.
`group()` works without value labels and when `if` excludes a group. `noborder` works, and there is no dotted
line after the last group. `decimals(0)` shows zeros. `ib#.` prefixes and labels with quotation marks work.
Errors now stop a do-file, and an error no longer removes an existing Excel file. `filename()` can include
`.xlsx`. Font names are saved correctly.

**New options.** `total`, `binaryboth`, `percent`, `commas`, and `modify`.

**New statistics.** `svysd` and `nmiss`. `freq` now includes binary variables. The `mi` statistics can be used
with `group()`.

**Behavior to know about.** The group headings include the n of each group. Binary variables not coded 0/1 have
the category reported added to their label. `listwise` does not affect the `mi` statistics. Columns are sized
to fit, and the row for the notes is tall enough to show them. Results are returned in `r(table)`, `r(N)`, and
`r(filename)`. Requires Stata 14.1, as before.

Gate: `test_desctable_v05`.
