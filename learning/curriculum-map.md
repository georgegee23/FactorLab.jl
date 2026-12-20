# Curriculum Map: FactorLab.jl + FactorZoo.jl

Track: code-quant
Goal: Build, verify, and judge a factor-research and backtesting toolkit in Julia, without depending on AI to know whether it is right.
Lindy core:
- Point-in-time discipline: no value may use information from after its decision moment.
- Explicit data contracts: missing versus invalid data, and loud failures over silent fixes.
- Specs as runnable assertions, checked by independent oracles.
- Stable interfaces over storage details.
- Statistical honesty: baselines, controls, overlapping observations, and trial counts.
Perishable plumbing (delegate early): Pkg and workspace mechanics, module and export wiring, DataFrames mini-language syntax, Tables.jl interface details, docstring formatting, show methods, CI, package-extension wiring, benchmark harness setup.

## Unit 0: Setup and Foundations
Build piece: workspace scaffold (Plumbing); the Unit 0 entries in learning/decisions.md (schedule in docs/project-brief.md).

### Topic: 0.1 Missing, NaN, and equality in Julia
- Core idea (Build route required): yes
- Prerequisites: none
- Target misconceptions: `missing` and `NaN` are interchangeable markers for absent data; `skipmissing` is a safe default.
- Typical AI failure modes: wraps every aggregation in `skipmissing`, silently changing sample sizes; compares test outputs with `==` or `isapprox`, then "fixes" the resulting errors by dropping missing values before comparing.
- Placement probes:
  - Predict the result of `[1.0, missing, NaN] .== [1.0, missing, NaN]`, then of `isequal.` on the same vectors. Which equality would you use to compare test outputs, and why?
  - A factor's cross-sectional mean is computed with `mean(skipmissing(x))`. Describe a dataset where this gives a plausible but wrong value.

### Topic: 0.2 Floating-point limits
- Core idea (Build route required): no
- Prerequisites: none
- Target misconceptions: a standard deviation printed as `1e-17` reflects real variation; decimals that look equal are equal floats.
- Typical AI failure modes: guards a division with `sigma != 0` only; compares floats with `==` in tests.
- Placement probes:
  - Without running them, is `std([0.1, 0.2, 0.3] .- [0.0, 0.1, 0.2])` exactly zero? Is `(0.1 + 0.2) - 0.3`? What determines each answer?
  - What does `eps(1.0)` measure, and how does `eps(1e9)` compare?

### Topic: 0.3 Return arithmetic and conventions
- Core idea (Build route required): no
- Prerequisites: none
- Target misconceptions: the average simple return is the growth rate; a price change is a return.
- Typical AI failure modes: computes returns from unadjusted prices; mixes log and simple returns when compounding; annualizes with the wrong number of periods per year.
- Placement probes:
  - Simple returns over three periods are +10%, -10%, +10%. What is the compounded return, and why isn't it +10%?
  - Name two events that make raw price changes differ from total returns, and the direction each one pushes a momentum signal.
  - When is adding log returns valid, and what goes wrong if you average simple returns over time to estimate growth?

### Topic: 0.4 Panel data and calendars
- Core idea (Build route required): no
- Prerequisites: none
- Target misconceptions: a row offset is a time offset; today's index members form a valid historical universe.
- Typical AI failure modes: lags the raw table, gaps and all; builds the universe from current constituents.
- Placement probes:
  - In a long panel keyed by (date, asset), what does "lag by one row within each asset" return when the asset has no row for one trading day? How would a wide date × asset layout behave?
  - What is survivorship bias, and which panel-construction choices can introduce it before any factor is computed?

## Unit 1: Panel Container
Build piece: docs/spec.md §2 (ingestion, invariants) and §4 (read and column-management API); TestUtils.compare_panels and TestUtils.synthetic_panel.
Oracle pieces (always by hand): compare_panels, synthetic_panel, and the unit's hand panels.

### Topic: 1.1 Invariants by construction and error design
- Core idea (Build route required): yes
- Prerequisites: 0.1
- Target misconceptions: validation belongs in each function that uses the data; returning `missing` for bad input is safer than throwing.
- Typical AI failure modes: catches an exception and continues with partial data; converts `NaN` to `missing` at load time without reporting it.
- Placement probes:
  - Why validate once in the constructor instead of in every function? What does an inner constructor prevent that an outer one alone doesn't?
  - Give one input problem that should throw and one condition that should produce `missing`. What rule separates them?

### Topic: 1.2 Encapsulation and aliasing
- Core idea (Build route required): no
- Prerequisites: 1.1
- Target misconceptions: assigning a column to a variable copies it; an immutable struct has immutable contents.
- Typical AI failure modes: returns internal columns from accessor functions; mutates a shared column in place "for speed".
- Placement probes:
  - After `v = df[!, :x]; v[1] = 0.0`, has `df` changed? What about after `v = df[:, :x]; v[1] = 0.0`?
  - Two panels share a column vector after a no-copy transform. Describe a bug that would only show up weeks later, and the rule that prevents it.

### Topic: 1.3 Keys, joins, and grid expansion
- Core idea (Build route required): yes
- Prerequisites: 0.4, 1.1
- Target misconceptions: a left join never adds rows; rows with no data can be left out because they carry nothing.
- Typical AI failure modes: joins on non-unique keys, duplicating rows; skips grid expansion, so later lags shift across gaps.
- Placement probes:
  - A left join of fundamentals onto prices returns more rows than the price table had. What does that tell you about the keys, and how would you detect it automatically?
  - For a stock that lists halfway through the sample, how do the `:full` and `:listed` grids differ, and which later computations does the choice affect?

### Topic: 1.4 Calendar alignment at ingestion
- Core idea (Build route required): no
- Prerequisites: 1.3
- Target misconceptions: moving a date to the nearest trading day is harmless.
- Typical AI failure modes: snaps dates to the nearest calendar date, sometimes an earlier one; keeps the last of two colliding rows without saying so.
- Placement probes:
  - A filing is dated on a Saturday, and the calendar has trading days only. Which way may it move, and what bias appears if it moves the other way?
  - Rolling two filings onto the same date creates a duplicate key. Why throw instead of keeping the later one automatically?

### Topic: 1.5 Test oracles: panel comparison and synthetic panels
- Core idea (Build route required): no (oracle piece: always by hand)
- Prerequisites: 0.1, 0.2
- Target misconceptions: a test written in the same pass as the code is an independent check; a whole-panel norm tolerance is good enough.
- Typical AI failure modes: treats `missing` like a number inside tolerance comparisons; generates synthetic data without the edge cases that matter (gaps, ties, constant cross-sections).
- Placement probes:
  - Why shouldn't the same author write a function and its only test in one pass? Name two kinds of independent oracle for a panel transformation.
  - A comparison helper passes whenever the whole-panel error norm is small. What kind of bug slips through?

## Unit 2: Time-Series Verbs
Build piece: docs/spec.md §4 (time-series verbs); TestUtils.lookahead_canary.
Oracle pieces (always by hand): lookahead_canary, the unit's hand panels, and the planted-beta synthetic panel.

### Topic: 2.1 Windows within an asset, and causality
- Core idea (Build route required): yes
- Prerequisites: 1.3
- Target misconceptions: lagging by one row is lagging by one period; grouping by asset is enough to prevent leakage.
- Typical AI failure modes: uses a centered or forward-looking window; lags after sorting by date, so values cross asset boundaries.
- Placement probes:
  - Which rows does a 3-period lag read for row t, and what does it return for an asset's first two rows? What changes if the panel isn't calendar-complete?
  - How could a grouped rolling computation leak one asset's values into another's, and what test would catch it?

### Topic: 2.2 Forward returns and execution timing
- Core idea (Build route required): yes
- Prerequisites: 0.3, 2.1
- Target misconceptions: if no future data enters the signal, there is no lookahead; a forward return is just a negative lag of returns.
- Typical AI failure modes: an off-by-one window that includes the return on row t; partially compounds windows that contain missing returns.
- Placement probes:
  - A signal uses day t's close, and its forward return is measured from day t's close. Why is that optimistic even though the signal uses no future data?
  - With horizon 5 and execution lag 1, which return rows does the forward return on row t compound?

### Topic: 2.3 Rolling statistics with gaps and min_obs
- Core idea (Build route required): no
- Prerequisites: 2.1, 0.2
- Target misconceptions: missing values inside a window can be treated as zero returns; sample and population standard deviations are interchangeable.
- Typical AI failure modes: counts the window in observations instead of calendar rows; ignores `min_obs`.
- Placement probes:
  - A 12-period rolling volatility with `min_obs = 8` has 3 missing returns in its window. What is computed, and what does that assume about the missing periods?
  - When does the choice between sample and population standard deviation matter, and how would you find out which one a function uses?

### Topic: 2.4 Bounded forward-fill
- Core idea (Build route required): no
- Prerequisites: 2.1
- Target misconceptions: forward-filling is harmless because the value was once true.
- Typical AI failure modes: fills without a staleness limit; fills backward to cover the start of a series.
- Placement probes:
  - Why can forward-filling a quarterly book value be acceptable while forward-filling a daily price across a two-week trading halt is dangerous? What does `max_gap` encode?

### Topic: 2.5 Rolling regression: beta and residual volatility
- Core idea (Build route required): no
- Prerequisites: 2.3
- Target misconceptions: beta is the correlation with the market.
- Typical AI failure modes: regresses without an intercept; aligns the x and y windows differently when one series has gaps.
- Placement probes:
  - What does a rolling beta measure, and what happens to the estimate when the market barely moves during the window?
  - How do total volatility, beta, and residual volatility relate in a one-factor market model?

### Topic: 2.6 Metamorphic testing: the lookahead canary
- Core idea (Build route required): no (oracle piece: always by hand)
- Prerequisites: 2.1, 1.5
- Target misconceptions: if every unit test passes, there is no lookahead; the canary also catches same-bar execution.
- Typical AI failure modes: perturbs only prices, not universe or fundamental columns; compares with a tolerance instead of bit-identity.
- Placement probes:
  - The canary perturbs data after date t and checks outputs up to t. Name a lookahead bug it catches and a timing mistake it cannot catch.
  - Why must the perturbation keep the missing-value pattern unchanged?

## Unit 3: Elementwise Transforms and Joins
Build piece: docs/spec.md §4 (elementwise and join primitives).

### Topic: 3.1 Missing-aware elementwise transforms
- Core idea (Build route required): no
- Prerequisites: 0.1
- Target misconceptions: propagating `missing` is always the right rule for a transformation.
- Typical AI failure modes: calls the function on missing inputs; catches a `DomainError` and returns `missing` silently.
- Placement probes:
  - If `f` is never called on rows with a missing input, what are you assuming about `f`? Give a transformation where that assumption is wrong.
  - Why throw on a non-finite output instead of converting it to `missing`?

### Topic: 3.2 Safe ratios and domain rules
- Core idea (Build route required): no
- Prerequisites: 3.1
- Target misconceptions: any positive denominator is safe; a negative ratio is always an error.
- Typical AI failure modes: returns `Inf` for zero denominators; applies the positivity rule to the wrong side of the ratio.
- Placement probes:
  - For book-to-market, earnings yield, and gross profitability, which part of each ratio can legitimately be negative, and what should happen when it is?
  - Why is clipping a tiny positive denominator not a fix for extreme ratios, and what handles them instead?

### Topic: 3.3 Panel joins and series broadcast
- Core idea (Build route required): no
- Prerequisites: 1.3
- Target misconceptions: matching on dates aligns data of different frequencies.
- Typical AI failure modes: inner-joins and drops unmatched keys silently; broadcasts a daily series onto month-end rows by matching dates.
- Placement probes:
  - Attaching a daily market-return series to a monthly panel "works" if you match on dates. Why is that a problem, and what should happen instead?
  - Why does `join_panel` require identical calendars instead of joining on whatever dates overlap?

## Unit 4: Cross-Sectional Verbs
Build piece: docs/spec.md §4 (cross-sectional verbs, guardrails).

### Topic: 4.1 Per-date estimation with universe masks
- Core idea (Build route required): no
- Prerequisites: 1.3
- Target misconceptions: masking the output is the same as excluding rows from estimation.
- Typical AI failure modes: computes statistics over the whole column, then masks; uses a universe flag built with information from after the date.
- Placement probes:
  - Why must a stock outside the universe on date t be excluded from the mean and standard deviation, not just from the output?
  - How would a universe defined with information from after date t bias a backtest?

### Topic: 4.2 Winsorization and quantile definitions
- Core idea (Build route required): no
- Prerequisites: 4.1
- Target misconceptions: winsorizing the whole panel at once is equivalent to winsorizing each date; "quantile" has one definition.
- Typical AI failure modes: winsorizes over the full sample, which leaks future information; trims (drops) outliers instead of clipping them.
- Placement probes:
  - What is the difference between winsorizing at each date's 1st and 99th percentiles and at the whole panel's? Which one leaks information?
  - Why can two libraries' quantile functions return different values on the same data?

### Topic: 4.3 Z-scores and the dispersion guard
- Core idea (Build route required): yes
- Prerequisites: 0.2, 4.1
- Target misconceptions: checking `sigma > 0` before dividing is enough.
- Typical AI failure modes: divides by a rounding-artifact `sigma`, producing enormous z-scores; mixes sample and population standard deviations across functions.
- Placement probes:
  - Predict what happens to the z-scores of five values that are equal except in the last bit. What should the function return, and why?
  - Why is `sigma > 0` not a sufficient check before dividing?

### Topic: 4.4 Ranks with ties
- Core idea (Build route required): yes
- Prerequisites: 4.1
- Target misconceptions: ties are too rare to matter.
- Typical AI failure modes: uses ordinal ranks (for example from `sortperm`), splitting tied values across quantiles arbitrarily; returns 0.5 for a constant cross-section.
- Placement probes:
  - Three of ten stocks share a factor value. What ranks do they get with average-rank tie handling, and how would ordinal ranking change a quantile sort?
  - Why should a cross-section where every value is equal produce missing ranks instead of 0.5?

### Topic: 4.5 Neutralization by regression
- Core idea (Build route required): no
- Prerequisites: 4.1, 2.5
- Target misconceptions: demeaning within sectors and then regressing on size equals one regression on size plus sector dummies.
- Typical AI failure modes: neutralizes in sequential steps; adds a dummy for every group plus an intercept, then hides the rank deficiency with a pseudo-inverse.
- Placement probes:
  - When do "demean within sectors, then regress on size" and "one regression on size plus sector dummies" give different residuals?
  - What makes a cross-sectional regression rank-deficient on a given date, and why return `missing` instead of a pseudo-inverse solution?

## Unit 5: First Factor, End to End
Build piece: FactorZoo momentum (docs/spec.md §5; boundary rules in §1; FactorZoo tests in §6).

### Topic: 5.1 Composing a factor from public functions
- Core idea (Build route required): no
- Prerequisites: Units 1-4
- Target misconceptions: reaching into internals once is harmless.
- Typical AI failure modes: reads storage directly, or duplicates a verb's logic instead of adding a primitive; leaves temporary columns behind, or names them so they can collide with the learner's columns.
- Placement probes:
  - A factor needs a step FactorLab doesn't provide. Why add a generic primitive to FactorLab instead of writing the logic inside the factor?
  - What does the encapsulation test protect against six months from now?

### Topic: 5.2 Momentum conventions
- Core idea (Build route required): no
- Prerequisites: 0.3, 2.3
- Target misconceptions: a label like "12-1" tells you exactly which returns are compounded, without checking the source's convention.
- Typical AI failure modes: includes the most recent month; builds momentum from unadjusted prices.
- Placement probes:
  - Which returns does your 12-1 momentum compound, why is the most recent month skipped, and where would you check the convention instead of recalling it?
  - What happens to a momentum signal built from prices that aren't adjusted for splits?

## Unit 6: Factor Evaluation
Build piece: docs/spec.md §4 (evaluation).
Oracle pieces (always by hand): the planted-IC and planted-slope synthetic panels, and the shuffled-date negative control.

### Topic: 6.1 Rank IC and ICIR
- Core idea (Build route required): no
- Prerequisites: 4.4, 2.2
- Target misconceptions: a high mean IC alone makes a factor tradable.
- Typical AI failure modes: computes IC as a Pearson correlation of raw values; pairs the factor on row t with returns that start at t.
- Placement probes:
  - A factor's mean rank IC is 0.03. Is that large? What else do you need to know to judge it?
  - Why use a rank correlation for IC rather than a Pearson correlation, and what does each one miss?

### Topic: 6.2 Overlapping observations and Newey-West errors
- Core idea (Build route required): yes
- Prerequisites: 6.1
- Target misconceptions: overlapping observations add independent information.
- Typical AI failure modes: uses a default lag count unrelated to the horizon; ignores the overlap entirely.
- Placement probes:
  - With monthly data and a 12-month forward-return horizon, why are naive t-statistics too large? What property of the IC series causes it?
  - How should the Newey-West lag count relate to the horizon, and what happens if it is set too low?

### Topic: 6.3 Quantile portfolios, spreads, and turnover
- Core idea (Build route required): no
- Prerequisites: 4.4
- Target misconceptions: equal and value weights should give similar spreads; a monotone pattern across quantiles proves the factor works.
- Typical AI failure modes: assigns quantiles from ordinal ranks; value-weights with same-date market caps.
- Placement probes:
  - Equal-weighted quantile spreads are much larger than value-weighted ones. What might that tell you about where the effect lives?
  - How do rank autocorrelation and quantile turnover relate to the transaction costs a factor would face?

### Topic: 6.4 Fama-MacBeth regressions
- Core idea (Build route required): yes
- Prerequisites: 4.5, 6.2
- Target misconceptions: one pooled regression over the whole panel is equivalent.
- Typical AI failure modes: pools all periods into one regression; drops rank-deficient dates without counting them.
- Placement probes:
  - Describe the two steps of Fama-MacBeth in words. Why are the per-period slopes treated as a time series?
  - What does a consistently nonzero intercept in the cross-sectional regressions suggest?

### Topic: 6.5 Positive and negative controls
- Core idea (Build route required): no (oracle piece: always by hand)
- Prerequisites: 6.1, 1.5
- Target misconceptions: passing unit tests means the evaluation is correct.
- Typical AI failure modes: plants an effect aligned to the wrong date, so the pipeline can't see it by construction; calls a weak recovery a pass without a tolerance chosen in advance.
- Placement probes:
  - Design a synthetic panel where a factor has a known IC. What should your evaluation report, and how do you decide in advance what counts as close enough?
  - What should a factor built from shuffled dates show, and what would you conclude if it shows a strong effect?

## Unit 7: Backtester
Build piece: docs/spec.md §4 (backtester).
Oracle pieces (always by hand): the buy-and-hold and accounting-identity checks, and the unit's hand panels.

### Topic: 7.1 From signals to weights
- Core idea (Build route required): no
- Prerequisites: 6.3
- Target misconceptions: long-short returns are directly comparable to long-only returns.
- Typical AI failure modes: normalizes long-short legs without documenting the gross exposure; value-weights with same-date market caps.
- Placement probes:
  - For a dollar-neutral portfolio whose legs sum to +1 and -1, what is the gross exposure, and how does it affect comparisons with a long-only portfolio?
  - Why must a value-weighting column be lagged?

### Topic: 7.2 NAV accounting and weight drift
- Core idea (Build route required): yes
- Prerequisites: 0.3
- Target misconceptions: applying the starting weights to every period's returns gives a buy-and-hold result.
- Typical AI failure modes: rebalances to target every period without saying so, so weights never drift; applies costs inconsistently between gross and net NAV.
- Placement probes:
  - Two stocks start at 50% weight. One rises 20% and the other falls 10%. What are the weights before the next rebalance?
  - Why does averaging each period's stock returns with the starting weights describe a different portfolio than buy-and-hold? Which of the two is rebalancing?

### Topic: 7.3 Turnover and transaction costs
- Core idea (Build route required): yes
- Prerequisites: 7.2
- Target misconceptions: turnover has one standard definition; building the first portfolio is free.
- Typical AI failure modes: pairs one-sided turnover with a cost formula meant for two-sided turnover; measures turnover against the previous targets instead of the drifted weights.
- Placement probes:
  - A long-only portfolio replaces half its holdings. What is its two-sided turnover, and what cost does 10 bps per unit traded imply? How would the formula change with one-sided turnover?
  - Why does the first rebalance from cash have nonzero turnover, and why must it be counted?

### Topic: 7.4 Execution timing, schedules, and missing returns
- Core idea (Build route required): no
- Prerequisites: 2.2, 7.2
- Target misconceptions: the signal date is the trade date; dropping delisted stocks is neutral.
- Typical AI failure modes: trades on the signal date; renormalizes weights over the remaining stocks when a return is missing, without saying so.
- Placement probes:
  - What separates the signal date, the trade date, and the first return a position earns?
  - A held stock stops trading. List the ways to handle its missing return and the bias each one introduces.

## Unit 8: Factor Suite
Build piece: FactorZoo volatility, fundamental, and composite factors (docs/spec.md §5). The composite needs a new row-wise FactorLab primitive, designed in this unit.

### Topic: 8.1 Volatility factors
- Core idea (Build route required): no
- Prerequisites: 2.3, 2.5, 3.3
- Target misconceptions: downside deviation is the standard deviation of the negative returns.
- Typical AI failure modes: annualizes with the wrong number of periods per year; estimates idiosyncratic volatility against a market series misaligned by one period.
- Placement probes:
  - How does downside deviation differ from the standard deviation of only the negative returns?
  - Idiosyncratic volatility depends on the market model you choose. Which choices change its value?

### Topic: 8.2 Point-in-time fundamentals
- Core idea (Build route required): yes
- Prerequisites: 1.4, 2.4, 3.3
- Target misconceptions: the fiscal period end is when the market knew the number.
- Typical AI failure modes: dates fundamentals by period end; forward-fills without a staleness limit.
- Placement probes:
  - A 10-K for a fiscal year ending in December is filed in March. If your data is dated December 31, what bias appears in a value factor?
  - Which two settings turn period-end fundamentals into point-in-time values on a monthly grid, and what does each one protect against?

### Topic: 8.3 Ratio factors and composites
- Core idea (Build route required): no
- Prerequisites: 3.2, 4.3
- Target misconceptions: a negative book-to-market marks a very cheap stock.
- Typical AI failure modes: averages unstandardized components; computes a composite on rows where most components are missing, with no minimum-count rule.
- Placement probes:
  - Why do composites usually standardize each component before combining them? What goes wrong if one component is missing far more often than the others?
  - Why are firms with negative book equity usually excluded from book-to-market sorts instead of given a negative value?

## Unit 9: Capstone Study on Real Data
Build piece: a real-data factor study, written up as a computational essay in learning/essays/. Read learning/analysis-rules.md before touching any data.

### Topic: 9.1 Profiling and point-in-time data assembly
- Core idea (Build route required): no
- Prerequisites: Units 1-8
- Target misconceptions: looking at the return distribution before choosing a holdout is harmless.
- Typical AI failure modes: fills or drops rows while loading without logging it; assembles a survivor-only universe.
- Placement probes:
  - Which checks belong in a structure-only profiling pass, and which already count as looking at outcomes?
  - How would you check whether your stock universe has survivorship bias?

### Topic: 9.2 Pre-registration, holdout, and trial counts
- Core idea (Build route required): no
- Prerequisites: 6.2
- Target misconceptions: trying variants until one works is fine as long as each test is done honestly.
- Typical AI failure modes: suggests "improvements" after seeing results without counting trials; peeks at the holdout to choose parameters.
- Placement probes:
  - Why write down the hypothesis, metric, baseline, and failure criterion before looking? What does a trial count let a reader adjust for?
  - How should a holdout be chosen for a time-series factor study?

### Topic: 9.3 Controls and replication on real data
- Core idea (Build route required): no
- Prerequisites: 6.5, 9.2
- Target misconceptions: matching the published sign is enough.
- Typical AI failure modes: quotes published magnitudes from memory; explains away a too-good result instead of auditing the pipeline.
- Placement probes:
  - Your momentum spread is twice the published magnitude. What are the first three things you check?
  - Name a negative and a positive control for a real-data factor study.

### Topic: 9.4 The computational essay
- Core idea (Build route required): no
- Prerequisites: 9.3
- Target misconceptions: the limits section is a formality.
- Typical AI failure modes: writes the narrative for the learner; states conclusions more strongly than the evidence allows.
- Placement probes:
  - What belongs in the limits section of a factor study, and what evidence would make you believe the opposite of your conclusion?

## Unit 10: Profiling and Extensions (Optional)
Build piece: docs/spec.md §4 (matrix escape hatch) and ext/ extensions, only after Unit 9.

### Topic: 10.1 Measure before optimizing
- Core idea (Build route required): no
- Prerequisites: Unit 8 code
- Target misconceptions: vectorized code is always faster in Julia.
- Typical AI failure modes: rewrites code before measuring; benchmarks with untyped global variables.
- Placement probes:
  - Why profile before rewriting a function as a matrix kernel, and what would you measure?
  - What does a type instability look like in Julia, and how do you find one?

### Topic: 10.2 Masked matrix kernels with an equivalence oracle
- Core idea (Build route required): no
- Prerequisites: 10.1, 1.5
- Target misconceptions: a kernel that matches the reference on random data is equivalent.
- Typical AI failure modes: lets the NaN tripwire values leak into results; loses the missing pattern when converting back to a panel.
- Placement probes:
  - Why is a cross-section contiguous in memory with an (Asset, Time) layout in Julia, and would the same hold in NumPy's default layout?
  - How do you show a fast kernel is equivalent to the reference implementation, including missing patterns and edge cases?
