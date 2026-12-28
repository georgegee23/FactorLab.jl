# Progress: FactorLab.jl + FactorZoo.jl

Sessions since last Mentor review: 3 (last review 2026-12-23, closing Unit 0)

## Scoreboard
- Cold questions passed: 4/14 (2026-12-28: 0.1 `skipmissing` on both sides of a test, fail. 2026-12-23: Unit 1 entry check, 0 of 3: 1.2 aliasing, 1.3 join, 1.1 constructors; 0.1 recheck, `missing` in `sum`, `.>` and `filter`, pass; 0.4 entry check on survivorship, partial (one construction choice of several), fail. 2026-12-22: 0.3 total return across a 2-for-1 split and a $0.50 dividend, fail. 2026-12-21: 0.2 entry probe 1, `std` of rounded differences and `(0.1 + 0.2) - 0.3` not zero, pass; entry probe 2 on `eps` answered from a lookup, not counted. 2026-12-20: 0.1 `mean(skipmissing(x))` case, fail. 2026-12-19 placement: P2 0.4 lag across a gap, pass; P3 7.2 drift weights, pass, REPL as calculator; P1 0.1, P4 7.3, P5 0.3 fail)
- Predictions right: 34/40
- Review drills caught: 0/0

## Topics
Placement done 2026-12-19 (5 probes). Levels for later units stay provisional until each unit's entry check.

**Core ideas (adopted 2026-12-19, all five from docs/project-brief.md; Build route once):** (1) missingness contract (0.1, 1.1); (2) point-in-time alignment (1.3, 2.1, 2.2, 8.2); (3) cross-sectional numerics (4.3, 4.4); (4) backtest accounting (7.2, 7.3); (5) overlapping-observation inference (6.2, 6.4).

**Agreement notes:** Calculator rule for cold questions (2026-12-19): write the whole setup first, then use the REPL or a calculator once for the arithmetic; rerunning after changing the setup makes it not cold. Learner's stated priority (2026-12-19): less ceremony, more learning by building. Pruned at the 2026-12-23 Mentor review: no Sprint/Full question (Full by default); scoreboard predictions as counts only; review drills and deep-dive threads kept, dormant until there is Pair-level code.

| Topic | Status (Date) | AI Level | Route | Next Decay Check | Probes Used (angles only) |
|---|---|---|---|---|---|
| Plumbing (Pkg, scaffolding, wiring, docstrings, show, CI, extensions) | - | Delegate | - | - | - |
| 0.1 Missing, NaN, and equality | needs review (2026-12-28) | By hand | Build | cold Q at a later session start, fresh angle | `skipmissing` on both sides of a test hides shifted rows, and a test that accepts the correct result (cold Q 2026-12-28, fail: 4-element answer instead of 3; `@testset out == expected`, which checks nothing); `mean(skipmissing(x))` gives a plausible wrong value (cold Q 2026-12-20, fail: one-value date, no values, no fix); `missing` in a boolean context: `sum`, `.>`, `filter` (cold Q 2026-12-23, pass) | | `.==` vs `isequal` on `[1.0, missing, NaN]`, and which equality for test outputs (placement, fail); explain-back of `==` / `isequal` / `===` and the choice for missing positions in `compare_panels` (pass, after L1 on the `Dict` question) |
| 0.2 Floating-point limits | in progress (2026-12-21) | By hand | Build | at Topic 1.5 entry | `std([0.1, 0.2, 0.3] .- [0.0, 0.1, 0.2])` and `(0.1 + 0.2) - 0.3` exactly zero? (entry, pass); `eps(1.0)` vs `eps(1e9)` (entry, content right but formula looked up, not cold) |
| 0.3 Return arithmetic and conventions | in progress (2026-12-23) | By hand | Build | cold Q next session | compounded return of +10/−10/+10 (placement, fail: gave the growth-factor expression, no number; `− 1` added after feedback); total return across a split plus dividend, and the raw-price return in a momentum ranking (cold Q 2026-12-22, fail: dividend taken off the base, 3.03% instead of 3.00%; split-adjusted base used as the raw close); +50%/−50%: compounded, mean, log-sum (working, 2026-12-23: log sum given with wrong sign and not converted back, fixed after L1); split and dividend vs total return, effect on raw-price momentum (pass); annualizing mean and vol, √12 from independence (pass) |
| 0.4 Panel data and calendars | in progress (2026-12-23) | Pair | Spec | cold Q at a later session start | row lag vs calendar lag across a missing row, long vs wide (placement, pass); survivorship bias and construction choices (entry check 2026-12-23, partial: named current constituents only; after L1 named dropping stocks with gaps and dropping delisting returns) |
| 1.1 Invariants and error design | in progress (2026-12-27) | By hand | Build | cold Q at a later session start | automatic constructor bypassing a checking function (entry, fail) |
| 1.2 Encapsulation and aliasing | - | By hand | Build | - | `df[!, :x]` vs `df[:, :x]` then `v[1] = 0.0` (entry, fail: both results right, reason wrong: credited `!` with the mutation) |
| 1.3 Keys, joins, and grid expansion | - | By hand | Build | - | join of returns and book (entry, fail: named the date with `book` missing; no row count, nothing on duplicate keys or a check) |
| 1.4 Calendar alignment at ingestion | - | By hand | Build | - | - |
| 1.5 Test oracles (oracle piece) | - | By hand | Build | - | - |
| 2.1 Windows and causality | - | By hand | Build | - | - |
| 2.2 Forward returns and execution timing | - | By hand | Build | - | - |
| 2.3 Rolling statistics | - | By hand | Build | - | - |
| 2.4 Bounded forward-fill | - | By hand | Build | - | - |
| 2.5 Rolling regression | - | Pair | Spec | - | - |
| 2.6 Lookahead canary (oracle piece) | - | By hand | Build | - | - |
| 3.1 Missing-aware transforms | - | Pair | Spec | - | - |
| 3.2 Safe ratios | - | Pair | Spec | - | - |
| 3.3 Panel joins and series broadcast | - | Pair | Spec | - | - |
| 4.1 Per-date estimation and universes | - | Pair | Spec | - | - |
| 4.2 Winsorization and quantiles | - | Pair | Spec | - | - |
| 4.3 Z-scores and the dispersion guard | - | By hand | Build | - | - |
| 4.4 Ranks with ties | - | By hand | Build | - | - |
| 4.5 Neutralization by regression | - | Pair | Spec | - | - |
| 5.1 Composing a factor | - | By hand | Build | - | - |
| 5.2 Momentum conventions | - | By hand | Build | - | - |
| 6.1 Rank IC and ICIR | - | Pair | Spec | - | - |
| 6.2 Overlap and Newey-West | - | By hand | Build | - | - |
| 6.3 Quantile portfolios and turnover | - | Pair | Spec | - | - |
| 6.4 Fama-MacBeth | - | By hand | Build | - | - |
| 6.5 Positive and negative controls (oracle piece) | - | By hand | Build | - | - |
| 7.1 Signals to weights | - | Pair | Spec | - | - |
| 7.2 NAV accounting and drift | placement pass (2026-12-19) | By hand | Build | - | end weights after +20%/−10% from 50/50 (placement, pass; REPL as calculator) |
| 7.3 Turnover and costs | needs review (2026-12-19) | By hand | Build | - | two-sided turnover and cost for replacing half of four equal holdings (placement, fail: asked for the definition; charged each trade as a full unit) |
| 7.4 Execution timing and missing returns | - | By hand | Build | - | - |
| 8.1 Volatility factors | - | Pair | Spec | - | - |
| 8.2 Point-in-time fundamentals | - | By hand | Build | - | - |
| 8.3 Ratio factors and composites | - | Pair | Spec | - | - |
| 9.1 Profiling and data assembly | - | By hand | Build | - | - |
| 9.2 Pre-registration, holdout, trials | - | By hand | Build | - | - |
| 9.3 Controls and replication | - | By hand | Build | - | - |
| 9.4 Computational essay | - | By hand | Build | - | - |
| 10.1 Measure before optimizing | - | Pair | Spec | - | - |
| 10.2 Masked kernels and equivalence | - | Pair | Spec | - | - |

## Open Holes
- 0.3 (2026-12-22): "as the balance decays, one needs a higher and higher decay rate" for a negative log return. The rate is constant; the dollar loss shrinks with the balance. Corrected by being told, so not patched. To patch: predict, then run, the balance and dollar loss at equal time steps under a constant continuous rate.
- Patched 2026-12-28 by prediction: `==` on vectors with `missing`. The 2026-12-19 hole came back inside a vector: predicted Pass for `@test out == expected` with equal vectors (it is an Error, value `missing`), then `missing` for a pair with one real mismatch (it is `false`). After L1, explained that one `false` settles the answer and predicted three new cases right.
- Patched 2026-12-28 by prediction: a wrong message in `@test_throws` is a Fail, not an Error (hole carried over from the old project).
- Patched 2026-12-19 by experiment: `missing == missing` is `missing`, not `true` (`missing | true` and `missing & false` predicted right); `isequal` is the hashing/`Dict` equality, not `isapprox(...; nans = true)` (L1 on the `Dict` question).

## Open Debts (Max 3)
- none

## Open Deep-Dive Threads (Max 3)
- none

## Next Step
- Piece: finish Topic 1.1 on the toy `Panel` in PlayArea.jl. In progress: the `@testset`, 4 pass and 1 fail on 2026-12-28 (line 87 expects "ret column has", the code says "ret has"). Still to do there: a second non-concrete type (`Union{Float64, String}`); what bug a bare "Missing value" text would let through (asked twice, not answered); the accepted table with `missing` in `ret`; a test for every `throw`. Then the empty-table test, seen failing before the check is written. Then the remaining spec §2 invariants (calendar, grid, canonical sort) and the real `PanelData` in FactorLab/src.
- Topic 1.2 starts from an open gap: `p.df.date[2] = 1` still edits a panel from inside. Topic 1.3 starts with the entry-check join table, worked by hand (row count not yet given to the learner).
- Cold questions owed: 0.1 recheck (fresh angle); 0.3 recheck; 0.4 recheck (survivorship construction choices, fresh wording).
- Unfinished from 2026-12-22 (Topic 0.3): `per_period_return(r)` has a signature that accepts `missing` and an empty body, now in PlayArea_2026-12-22.jl. Owed before code: the spec (normal case, plus every unusual input with its outcome and reason) and two hand cases, one with a length other than 2 and one unusual input. The learner decides whether to finish it or drop it.
- From Unit 1: predictions about size need a number (row counts, number of `missing`, timings). Agreed at the 2026-12-23 Mentor review.
- Pattern to watch: skips the final conversion step (growth factor without `− 1` at placement; log-return sum not converted back on 2026-12-23). Also one-line explanations that restate an error message or result instead of the reason. Also skips questions (the `compare_panels` question twice, the 0.2 explain-back, the Mentor-review transfer question, Sprint/Full four times).
- 0.2 still owes, at the Topic 1.5 entry before building `compare_panels`: the explain-back on why the dispersion guard scales its threshold by `maximum(abs, x)` (skipped 2026-12-21; the learner said "I am good with this topic", not taken as evidence), and the parked prediction `isequal(0.1 + 0.2, 0.3)`.
- Working agreement: the learner writes predictions (in chat or as comments in PlayArea.jl); Claude runs them and shows raw output.
- Data parked until Unit 9 (2026-12-20): the learner's files are in data/ (git-ignored). Claude has not read them; confirm license and employer policy before any AI reads them, and create learning/analysis-rules.md before any use.
- Mode: Full by default; the learner says "sprint" to switch (2026-12-23). The tutor no longer asks.

## Recent Sessions (Keep Last 5)
- **2026-12-28** (in progress) | Piece: Topic 1.1, the `@testset` for the toy `Panel` | Cold Q: 0.1 `skipmissing` on both sides of a test, fail | Max hint: L1 (could any value of the `missing` make "all true" come out true?) | Predictions: 7/10 (misses: Pass for `@test` with a `missing` result; `missing` for a vector pair with a real mismatch; Fail for `dupkeys`, whose text matched) | Note: chose `isequal` for the test line after the hole was reopened. Fixed two of three `@test_throws` texts; asked on their own initiative what happens with a non-concrete type other than `Any`. Mode: Full.
- **2026-12-26/27** | Piece: Topic 1.1, type and key checks on the toy `Panel` | Cold Q: none asked | Max hint: L2 (the left side of `||` must be a yes/no question) | Predictions: 0/1 (said `ret = Any[0.01, NaN, 0.03]` throws; it was accepted, because `names(df, Union{Missing, AbstractFloat})` selects by declared type); three asked for on the type check, none written | Note: added a type check on every column (one concrete type, `missing` allowed) and a `missing`-key check that runs before the duplicate check. First chose to reject all-`missing` columns, then accepted them as the spec does, after seeing the code reject one and accept an equal one with a different declared type. All cases run by Claude pass in a fresh session except the empty table, which is still accepted. Slips: a non-Boolean on the left of `||` (third time this unit), an inverted condition, leftover variable names; two of these made `Panel` reject every table. Agreed remedy: run `Panel(good)` first, in a fresh session. Test design: the first key table had three faults and threw for the wrong one; the learner noted "A test should have only one fault". Started the `@testset`. Mode: Full.
- **2026-12-23/25** | Piece: Unit 1 entry check, then Topic 1.1 on a toy `Panel` (PlayArea.jl, git-ignored until 2026-12-27) | Cold Q: entry check 0 of 3; 1.1, 1.2 and 1.3 stay By hand, Build | Max hint: L2 (inner-constructor pattern shown on another struct; checkers check, only the constructor builds) | Predictions: 1/1 (editing the original table breaks the panel's keys before `copy`); none written for the finite check | Note: built an inner constructor that throws on duplicate keys and on `NaN`/`Inf` in any float column, accepts `missing`, stores a copy, and names column, value, asset and date. The learner wrote the three finite-check test cases; `ret1` (with `missing`) caught a real bug, `isfinite(missing) ||` throwing `TypeError`. Split the checks into `valid_column` and `validate_columns` on their own initiative. Slips fixed after a run: constructor under another name, `new` outside the struct, row number reported as if it were the date. All 7 cases pass in a fresh session (2026-12-25). Mode: Full.
- **2026-12-23** | Piece: Mentor review closing Unit 0 | Note: top pattern: stops one step short of the checkable form (missing `− 1`, unconverted log sum, "too slow" without a threshold, one-liners that restate). Calibration: REPL predictions 23/24 but almost all yes/no or exact values; cold questions 4/9, failed on completeness; from Unit 1, predictions about size need a number. Lindy: nothing perishable in the roadmap. Transfer question skipped. Pruned: Sprint/Full question, the long predictions line; drills and deep-dive threads kept dormant.
- **2026-12-23** | Piece: Topic 0.3 return arithmetic, 0.4 entry check | Cold Q: 0.1 recheck (`missing` in `sum`, `.>`, `filter`), pass | Max hint: L1 (sign and back-conversion of the log-return sum; survivorship construction steps) | Predictions: 3/3 in the cold Q | Note: 0.1 to solid. 0.3: compounding and mean right, log sum wrong sign and not converted; split, dividend and annualizing right without hints. 0.4 survivorship: definition and current-constituents choice right, other construction steps only after L1. Pulled the learner's commits e27a15f (notes) and 454c4c4 (Symbolics, Nemo in the root environment, no `[compat]`). Mode: Full (assumed).
- **2026-12-22** (logged on a second machine, merged 2026-12-28; the 2026-12-23 session did not have this entry) | Piece: Topic 0.3 return arithmetic (split and dividend, compounding, log vs. simple, constant per-period return); `per_period_return` started, not finished | Cold Q: 0.3 split plus dividend, fail | Max hint: L1 (treat it as an account: what do you own at the close, and what is it worth?) | Predictions: 3/4 | Note: after L1, got 103/100 - 1 = 3.00% and raw 51/100 - 1 = -49%. Said correctly that `check_returns` misses the raw-price error (no reason given) and proposed a share-count check. Wrote `exp(x) - 1` to go from log to simple (dropped the minus sign on the result). Said `ln` is concave on the gain side too. Solved (1+g)^2 = 0.75 as -0.134, noting it is one of two roots; PlayArea.jl has the equation in Symbolics. Explained +50%/-50% by the unequal dollar bases. Several two-part questions came back half answered; the constant-return question took three asks. To check in Unit 9: whether the return column uses the cash dividend or a `1 - D/P` price adjustment. Mode: Full (assumed; not answered).
- **2026-12-20/21** | Piece: Topic 0.1 decision entry "missing vs. invalid values" (learning/decisions.md, learner's words; Claude transcribed, its additions in brackets) | Cold Q: 0.1 `skipmissing` case, fail | Max hint: L2 (a bad value is most useful where it first appears; choice among keep / convert / throw) | Predictions: 16/16 | Note: chose throw on `NaN` and `Inf`, checked with `isfinite`; falsifier: switch to `NaN` if `missing` is 10x slower than pure Float64 on the same computation. Experiments showed `NaN` compares `false` and sorts last (top quantile), `Inf` passes `isnan` and only turns into `NaN` at the z-score step. First working answer said "return NaN" for too few values. Said "I don't know" once on the full entry; split into parts it went through. `returns_raw.jls` (identical copy already in data/) removed from the project root; data parked. 2026-12-21: wrote the "Language: Julia" entry (learner's words, Claude's checks in brackets); falsifier "no DataFrames or StatsBase release in 12 months" checked against GitHub releases and holds. Learner asked which language breaks less; Claude answered *believe*: different failure modes, and dependency count, pinning and tests matter more. Learner corrected the compile note to "Python is faster to compile but Julia has faster compute" (Claude's bracket: true for your own loops, not for work inside C or Rust libraries). `@time` demo: first call slower (43.9% compilation), direction predicted right, no number given. Topic 0.2 entry: probe 1 pass; probe 2 looked up; explain-back skipped and moved to the 1.5 entry. Mode: Full.

## Rolled Summary (Older Sessions)
- 2026-12-19: Phase 0 placement (cold questions 2/5) and Topic 0.1 experiments (predictions 7/8, max hint L1). All five Core ideas kept, levels accepted (0.4 to Pair/Spec), calculator rule added, both 0.1 holes patched by experiment.
- Project start, no sessions yet. The architecture and reference spec were designed with AI help before tutoring began; the learner records each decision's rationale in learning/decisions.md when it first matters (schedule in docs/project-brief.md).
- This project replaces the paused ~/Projects/FactorZoo.jl (2026-12-19). Its learning/progress.md holds earlier evidence to consult at placement: Topic 1.3 missing-value cold questions (a pass, and a fail on `NaN` through `cumprod`), a right prediction that `[NaN, 1.1] ≈ [NaN, 1.1]` is `false` (corrected 2026-12-19: this line first called it a miss), and a miss on `@test_throws` outcomes (a wrong exception type is a Fail, not an Error; that hole was open when the project paused).
