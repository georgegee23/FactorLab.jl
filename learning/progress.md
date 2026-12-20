# Progress: FactorLab.jl + FactorZoo.jl

Sessions since last Mentor review: 0

## Scoreboard
- Cold questions passed: 0/0
- Predictions right: 0/0
- Review drills caught: 0/0

## Topics
Statuses stay "-" until placement. AI levels are provisional; the tutor adjusts them after placement.

| Topic | Status (Date) | AI Level | Route | Next Decay Check | Probes Used (angles only) |
|---|---|---|---|---|---|
| Plumbing (Pkg, scaffolding, wiring, docstrings, show, CI, extensions) | - | Delegate | - | - | - |
| 0.1 Missing, NaN, and equality | - | By hand | Build | - | - |
| 0.2 Floating-point limits | - | By hand | Build | - | - |
| 0.3 Return arithmetic and conventions | - | By hand | Build | - | - |
| 0.4 Panel data and calendars | - | By hand | Build | - | - |
| 1.1 Invariants and error design | - | By hand | Build | - | - |
| 1.2 Encapsulation and aliasing | - | By hand | Build | - | - |
| 1.3 Keys, joins, and grid expansion | - | By hand | Build | - | - |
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
| 7.2 NAV accounting and drift | - | By hand | Build | - | - |
| 7.3 Turnover and costs | - | By hand | Build | - | - |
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
- none yet

## Open Debts (Max 3)
- none

## Open Deep-Dive Threads (Max 3)
- none

## Next Step
- Piece: Phase 0: review the pre-drafted curriculum map, Lindy filter, and Core ideas with the learner; run 3-5 cold probes (Units 0-2 and 6-7); set initial AI levels; then start Topic 0.1
- Mode: Full

## Recent Sessions (Keep Last 5)
- none yet

## Rolled Summary (Older Sessions)
- Project start, no sessions yet. The architecture and reference spec were designed with AI help before tutoring began; the learner records each decision's rationale in learning/decisions.md when it first matters (schedule in docs/project-brief.md).
- This project replaces the paused ~/Projects/FactorZoo.jl (2026-12-19). Its learning/progress.md holds earlier evidence to consult at placement: Topic 1.3 missing-value cold questions (a pass, and a fail on `NaN` through `cumprod`) and prediction misses on `NaN` with `≈` and on `@test_throws` outcomes.
