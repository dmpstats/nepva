# Note: burn-in and the initial population age distribution

**Files changed:** `R/functions-runpva.R`, `R/functions-maincalcs.R`, `R/functions-preprocessing.R`, `man/nepva.sim.Rd`, `man/inits.burned.Rd`.

**Goal:** make the burn-in step consistent with how the initial population is specified (`inipop.inputformat`, `inipop.vals`, `inipop.splitimmat`).

## Behaviour change 1: Burn-in is skipped when `inipop.splitimmat = TRUE`

- **Documentation:** according to PVA_Tool_Rpackage_Guidance.pdf, the burn-in is only applicable when `inipop.splitimmat = FALSE`. In that case a single value per subpopulation (`inipop.vals`) has to be split across age classes. The value is either the total number of individuals (`inipop.inputformat = "all.individuals"`) or the number of breeders (`inipop.inputformat %in% c("breeding.adults", "breeding.pairs")`).
- **Old behaviour:** `nepva.sim()` function ran the burn-in whenever `nburn >= 1`, even if the user had specified `inipop.splitimmat = TRUE` and supplied counts for each immature age via `inipop.immatvals`.
- **Change:** the condition in `nepva.sim()` is now `nburn < 1 || inipop.splitimmat`. Numbers at age from user-supplied values (`inipop.origcounts`) are used as-is, and `nbyage.burned` is `NULL`.
    - If `inipop.splitimmat = TRUE`, a message about burn-in being skipped is printed if `silent = FALSE`.

## Behaviour change 2: Burn-in now preserves the input `inipop.vals`

- **Old behaviour:** `inits.burned()` function multiplied the burn-in age proportions by `inipop.totals`, the sum of `inipop.counts` (derived from the input values and the stable age distribution). The initial counts at age that came out of the burn-in therefore did not match `inipop.vals`, whatever the `inipop.inputformat`.
- **Change:** `inits.burned()` now takes `inipop.vals` and `inipop.inputformat` instead of `inipop.totals`. It uses only the proportions at age from the final burn-in year, and rescales them so that the quantity specified by the user is preserved:

| `inipop.inputformat` | What is preserved | How starting counts at age are obtained |
|---|---|---|
| `all.individuals` | Total across ages | `inipop.vals * p`, with largest-remainder rounding so the integer counts sum exactly to the input. |
| `breeding.adults` | Count in the final (breeding adult) age class | `inipop.vals * p / p[na]`, rounded. |
| `breeding.pairs` | Count in the final (breeding adult) age class | As above, with `inipop.vals` doubled to get the number of breeders. |

Here `p` is the vector of burn-in proportions at age (one per subpopulation and simulation run) and `na` is the number of age classes.


## Supporting changes

- `inipop.inputformat`, `inipop.splitimmat` and `inipop.vals` are now arguments of `nepva.sim()`, passed through from `nepva.calcs.main()`.
- `nepva.preprocess()` no longer sets `inipop.inputformat` and `inipop.splitimmat` to `NULL`, so they reach `nepva.sim`.
- `inits.burned()` uses `match.arg()` on `inipop.inputformat`.
- Roxygen and Rd documentation updated (including the `inipop.splitimmat` entry in `nepva.sim.Rd`).
- Some code was reformatted. This is cosmetic, but adds noise to the diff.

## Points to be aware of

- **Rounding differs by format.** `all.individuals` preserves the total exactly. For the breeder formats the adult count is exact, but the total population is not fixed, because the other ages are rounded independently.
- **Deviations from previous runs.** Results will change for anyone who used the burn-in, because the starting counts now match the input.
- **Breaking change.** `inits.burned()` is exported and `inipop.totals` was replaced, so any external caller must be updated.
- **Preprocessing.** `inipop.counts` from preprocessing is no longer used to derive the burn-in totals. It is still the burn-in's starting state (`inipop.origcounts`).
