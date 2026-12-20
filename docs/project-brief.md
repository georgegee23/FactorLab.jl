# Project Brief: FactorLab.jl + FactorZoo.jl

Written for the lindy-tutor-mentor skill, code-quant track. Read it together with `AGENTS.md`, `learning/progress.md`, and `learning/curriculum-map.md`.

## The project
The learner builds two Julia packages to the reference spec in `docs/spec.md`:
- **`FactorLab.jl`**: a validated panel-data container, time-series and cross-sectional operations, factor evaluation, and a backtester.
- **`FactorZoo.jl`**: specific factors (momentum, volatility, fundamentals) built only from FactorLab's public API.

The two products are the working packages and the learner's ability to build, verify, and judge them without AI. When they conflict, understanding wins, unless the learner declares Ship mode.

## Phase 0 notes
- `learning/curriculum-map.md` and `learning/progress.md` are pre-drafted. At Phase 0, review them with the learner instead of drafting new ones: the Lindy filter in the map's header, the proposed Core ideas below, and the topic list.
- **Diagnostic placement:** 3–5 cold probes from the curriculum map, covering at least missing-value semantics (Unit 0), panel alignment (Units 1–2), and evaluation or backtest accounting (Units 6–7). Then set the initial AI levels; the ones in `learning/progress.md` are provisional.
- **Mastered foundations:** if placement shows Topics 0.2–0.4 are already mastered, start them at Pair or Delegate and move on to Unit 1. Topic 0.1 is a Core idea and still takes the Build route.
- **Unit entry check:** when entering any later unit, use 2–3 of that unit's placement probes to confirm its AI levels before its first piece.
- **Assumed starting point (unverified):** the learner writes basic Julia functions and uses git.
- **Borrowed rationale:** the architecture in `docs/spec.md` was designed with heavy AI help before tutoring began. Treat each part of its rationale as borrowed until the learner has written the matching decision entry (schedule below).

## Project rules (on top of the skill)
1. `docs/spec.md` defines correct. Changing it needs a `learning/decisions.md` entry (choice, alternatives, reason and falsifier) agreed in session.
2. Oracle pieces are always By hand, whatever the topic's AI level: `TestUtils.compare_panels`, `TestUtils.synthetic_panel`, `TestUtils.lookahead_canary`, each unit's hand-computed panels, and the Unit 6 positive and negative controls.
3. Work follows unit order, and the topic order within each unit.
4. Real data starts in Unit 9. Any earlier use, including Explore mode, first creates `learning/analysis-rules.md` and follows it.
5. The spec's design principles apply to the learner's own code: zero silent failures, no magic defaults, no unrequested abstractions.

## Core vs. Plumbing in this project
- **Core:** ingestion and validation (calendar alignment, grid expansion, NaN policy); access functions that copy or share columns, because aliasing changes numbers later; every verb; evaluation; backtest accounting; every factor; the TestUtils oracles; any data-loading script in Unit 9.
- **Plumbing:** `Project.toml`, `[sources]`, and workspace setup; folder scaffolding; module, include, and export wiring; docstring formatting; `Base.show`; error-message wording; CI; git configuration; package-extension wiring; benchmark harness setup.

## Proposed Core ideas (the learner decides)
These are the silent-failure concepts, where a mistake still produces a plausible number. Each must complete the Build route once.
1. **Missingness and finiteness contract:** `missing` means no data or not computable; non-finite values are errors; nothing is skipped or filled silently. (Topics 0.1, 1.1)
2. **Point-in-time alignment:** calendar-complete grids, causal windows, forward returns with an execution lag, and fundamentals dated by availability. (Topics 1.3, 2.1, 2.2, 8.2)
3. **Cross-sectional numerics:** the dispersion guard and tied ranks. (Topics 4.3, 4.4)
4. **Backtest accounting:** weight drift, two-sided turnover, and costs. (Topics 7.2, 7.3)
5. **Inference with overlapping observations:** Newey-West lags versus horizon, and Fama-MacBeth. (Topics 6.2, 6.4)

## Independent oracles
- **Hand panels:** 3 assets × 6–8 dates with one calendar gap, one late listing, one delisting, one tie, and one constant cross-section. The learner computes expected outputs by hand or in a spreadsheet they build.
- **Invariants:** row counts, key uniqueness, sort order, no output before the first valid input, and weights summing to their documented totals.
- **Metamorphic tests:** the lookahead canary; scale invariance (z-scores and ranks don't change when a factor is multiplied by a positive constant); permutation invariance (shuffling asset order changes nothing).
- **Synthetic known answers:** a planted beta (Unit 2), and a planted IC and planted Fama-MacBeth slopes (Unit 6).
- **Analytic results:** buy-and-hold compounding, and the identity `net_ret = gross_ret - turnover * cost_bps / 10_000`.
- **Reference implementation:** in Unit 10, the DataFrame-based code is the oracle for any fast kernel.
- **Published results:** in Unit 9, magnitudes come from sources read during the project, never from memory.

## Unit guide

| Unit | Build piece (`docs/spec.md` section) | Core ideas | Oracles to emphasize | Data |
|---|---|---|---|---|
| 0. Setup and foundations | Workspace scaffold (Plumbing); Unit 0 decision entries | 1, 2 | REPL predictions | none |
| 1. Panel container | §2 Ingestion and invariants; §4 Read and column-management API; `compare_panels`, `synthetic_panel` | 1, 2 | hand panels; invariants | synthetic |
| 2. Time-series verbs | §4 Time-series verbs; `lookahead_canary` | 2 | hand panels; canary; planted beta | synthetic |
| 3. Elementwise and joins | §4 Elementwise and join primitives | 1, 2 | hand panels; row-count invariants | synthetic |
| 4. Cross-sectional verbs | §4 Cross-sectional verbs and guardrails | 3 | hand cross-sections; scale and permutation invariance | synthetic |
| 5. First factor | §5 Momentum, end to end | 2 | canary; hand panel | synthetic |
| 6. Factor evaluation | §4 Evaluation | 5 | planted IC and slopes; shuffled-date negative control | synthetic |
| 7. Backtester | §4 Backtester | 4, 2 | buy-and-hold; accounting identity; canary | synthetic |
| 8. Factor suite | §5 Volatility, fundamentals, composite (needs a new row-wise primitive) | 2, 1 | canary; hand ratio cases | synthetic |
| 9. Capstone study | Real-data factor study, written up in `learning/essays/` | all | controls; published benchmarks | real |
| 10. Profiling (optional) | §4 Matrix escape hatch; `ext/` extensions | 1 | DataFrame code as reference | large synthetic or real |

## When a unit is done
- Every topic in the unit is at least `solid`, and its Core-idea topics have completed the Build route.
- The learner's tests cover the unit's spec behaviors and the matching failure-mode tests (`docs/spec.md` §6), and they caught the promotion plant on Spec-route topics.
- From Unit 2 on, the lookahead canary passes for every factor, signal, weight, and backtest function built so far.
- Decisions made during the unit are in `learning/decisions.md`.
- A Mentor review closes the unit.

## Decisions the learner records, just in time
The architecture came out of discussions with several AI assistants. The learner writes each decision in `learning/decisions.md`, in their own words, when it first matters: choice, alternatives considered, reason, and falsifier.

| When | Decision |
|---|---|
| Unit 0 | **Language:** why Julia rather than Python for this project, and what would make the learner switch. |
| Unit 0 | **Missing vs. invalid values:** why `missing` marks absent data and non-finite values are errors, instead of `NaN` as a missing marker. |
| Unit 1 | **Storage:** why a validated long DataFrame inside `PanelData`, instead of TimeSeries.jl, DimensionalData arrays, or matrices with masks. |
| Unit 1 | **Grid:** why a calendar-complete grid, and when `:listed` is the better choice than `:full`. |
| Unit 1 | **Test comparisons:** why tests compare element by element with matching missing positions, instead of with a whole-array norm. |
| Unit 2 | **Execution timing:** why `execution_lag` is always required, and what `execution_lag = 0` assumes. |
| Unit 2 | **Fills:** why bounded forward-fill is the only allowed fill. |
| Unit 5 | **Packages:** why two packages with an enforced boundary, instead of one package with a submodule. |
| Unit 7 | **Costs:** why two-sided turnover with costs charged per unit traded. |
| Unit 8 | **Fundamentals:** why accounting data is dated by availability, and how `report_lag` and `max_gap` encode it. |
| Unit 10 | **Performance:** why matrix kernels waited until profiling showed a need. |

## Unit 9: additions to the analysis rules
When `learning/analysis-rules.md` is created from the skill's reference, the learner adds these items to its quant finance checklist:
- Fundamentals are dated by availability, and every fundamental result states its `report_lag` and `max_gap`.
- Every result states its `execution_lag`, `horizon`, `nw_lags`, `cost_bps`, the turnover definition, and the trial count.
- Universe membership is point-in-time; the universe source and rebuild rule are logged.
- Delisting handling is stated; results that use `on_missing_return = :exit_flat` are labeled survivorship-biased.
- Return columns are spot-checked by hand against an independent source on a few (asset, date) rows, including a split date and a dividend date.
- Published magnitudes used for replication come from sources read during the project, cited, never recalled.

## Setup and hygiene
- Use Julia ≥ 1.11, as the spec requires. Revise.jl speeds up the edit-and-run loop.
- `CLAUDE.md` contains only `@AGENTS.md`, so Claude Code loads the project rules whatever its version or setup. Keep that line if you add anything else to `CLAUDE.md`.
- Licensed data (for example CRSP or Compustat) stays out of external AI tools. In chats, use synthetic or public data with the same shape.
