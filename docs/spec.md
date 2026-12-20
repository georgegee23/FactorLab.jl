# Reference Spec: FactorLab.jl and FactorZoo.jl

This spec defines what correct means for the project. The learner builds it unit by unit under the tutor's loop (see `docs/project-brief.md`), so it states requirements only: no build protocol and no milestone order.

- **`FactorLab.jl`**: reusable panel, evaluation, and backtesting machinery. It is finance-aware but factor-agnostic: `PanelData`, time-series and cross-sectional primitives, factor evaluation, and a vectorized backtester.
- **`FactorZoo.jl`**: definitions of specific financial factors and their data-specific edge cases, built strictly on `FactorLab.jl`'s public API.

Priorities for v1: epistemic safety, readability, and clean abstraction boundaries, with a zero-breakage path to high-performance array kernels only where profiling proves they are needed.

## Design Principles

- **No unrequested abstractions or premature optimization:** stick to the architecture and scope below. Do not invent factor registries, macro DSLs, DAG engines, abstract factor types, or matrix kernels.
- **Zero silent failures:** never swallow errors, silently drop rows, silently forward-fill, silently overwrite columns, or hide `NaN`/`Inf` behind fallbacks. Every data-changing decision is either an error, or explicitly requested and reported.
- **No magic defaults:** every modeling parameter is a required keyword argument with no default, including window lengths, lag lengths (`k`), `horizon`, `skip`, `min_obs`, winsorization bounds, `n_quantiles`, `cost_bps`, `execution_lag`, `nw_lags`, `max_gap`, `report_lag`, `den_rule`, `grid`, `weight_col`, `on_missing_return`, and `periods_per_year`. Defaults are allowed only for column names, `calendar=nothing`, `universe=nothing`, and safety switches whose default is the strict behavior (`overwrite=false`, `nan_policy=:error`, `off_calendar=:error`, `drop_unmatched=false`, `allow_uncovered=false`).

---

## 1. Two-Package Architecture and Boundary Rules

### One-way dependency
- `FactorZoo.jl` depends on `FactorLab.jl`. `FactorLab.jl` never depends on or refers to `FactorZoo.jl`.
- **Where code belongs:** anything reusable across factors, including evaluation and backtesting, belongs in FactorLab. The definition of a specific factor and that factor's edge cases (negative book equity, accounting lags, annualization) belong in FactorZoo.

### Encapsulation
- `PanelData` storage is private: `p.df` and `p.calendar` throw everywhere, including inside FactorLab (see Section 2). FactorLab internals reach storage only through the internal accessors `_df(p)` and `_calendar(p)`.
- FactorZoo builds every factor by composing FactorLab's public functions. It never uses `getfield`, `_df`, `_calendar`, `Val(:validated)`, or DataFrames.
- If a factor cannot be expressed with the public API, **add the missing generic primitive to FactorLab first**, with its own FactorLab tests, then use it from FactorZoo.
- **No hardcoded vendor schemas:** every FactorZoo factor takes its input and output column names as keyword arguments with documented defaults (e.g., `ret_col::Symbol = :ret`, `out_col::Symbol = :mom_12_1`).
- **Plain functions:** each FactorZoo factor is a plain function `f(p::PanelData; kwargs...) -> PanelData`. No registry, no abstract factor type.

---

## 2. Core Data Model and Invariants (FactorLab)

### Two-layer boundary
- **I/O layer (Tables.jl):** ingestion accepts any Tables.jl source (`DataFrame`, Arrow, DuckDB results, CSV, a NamedTuple of vectors). Outputs (`to_table`, evaluation results, backtest ledgers) are Tables.jl-compatible. The public API never exposes storage types.
- **Encapsulated core (`PanelData`):** a validated, canonically sorted, calendar-complete long-format `DataFrame`, plus its calendar, inside an immutable struct:

```julia
struct PanelData{D}
    df::DataFrame
    calendar::Vector{D}      # sorted and unique; keeps dates with no rows (grid = :listed)
    date_col::Symbol
    asset_col::Symbol
    PanelData(::Val{:validated}, df::DataFrame, calendar::Vector{D},
              date_col::Symbol, asset_col::Symbol) where {D} =
        new{D}(df, calendar, date_col, asset_col)
end

# Storage is private: `p.df` and `p.calendar` throw everywhere, including inside FactorLab.
Base.getproperty(p::PanelData, s::Symbol) =
    s in (:df, :calendar) ? error("PanelData storage is private; use FactorLab's public API") :
                            getfield(p, s)
Base.propertynames(::PanelData, private::Bool=false) = (:date_col, :asset_col)

# FactorLab-internal accessors: never exported, never used outside FactorLab/src.
_df(p::PanelData) = getfield(p, :df)
_calendar(p::PanelData) = getfield(p, :calendar)
```

`Val(:validated)` marks constructor calls whose inputs FactorLab has already validated. It is a convention, not a security boundary: only FactorLab code may call it, and FactorZoo's tests verify that FactorZoo never does. Every verb passes the calendar through unchanged, so `dates(p)` survives any chain of verbs.

### Return convention
A return column holds **simple total returns**, including dividends: the value on row `(asset, t)` is the return realized from `t-1` to `t`. Unadjusted price changes are not valid returns. No simple return can be below `-1`: `check_returns(p, col)` (Section 4) throws on any such value, naming the first offending `(asset, date)`. Every function with a return-column argument (`ret_col`, and `mkt_col` in `idio_vol`) calls it, in FactorLab and FactorZoo alike. Functions that take a generic `col` can't know it holds returns, so they don't.

### Ingestion

```julia
ingest(table; date_col::Symbol=:date, asset_col::Symbol=:asset, grid::Symbol,
       calendar=nothing, off_calendar::Symbol=:error, nan_policy::Symbol=:error)
    -> (panel::PanelData, report::IngestReport)

# Same keywords; returns only the panel and emits one @warn summarizing the
# report if any rows were dropped or rolled, or any values converted.
PanelData(table; kwargs...)
```

`IngestReport` records: input rows, output rows, number of assets, number of calendar dates, rows dropped off-calendar, rows rolled forward, rows dropped beyond the calendar's end, and non-finite values converted per column.

### Mandatory invariants (enforced at construction)
1. **Keys:** `date_col != asset_col`; neither key column contains `missing`; both are narrowed with `disallowmissing!`.
2. **Unique composite keys:** duplicate `(asset, date)` pairs throw, including duplicates created by `off_calendar=:roll_forward`.
3. **Column types and finite floats:** every column's element type must be concrete, or a `Union` of `Missing` with one concrete type (key columns may not contain `missing` at all). Anything else, such as `Any` or `Union{Float64, String}`, throws, naming the column, so no `NaN` can hide in an untyped column. Every floating-point column is then scanned. With `nan_policy=:error`, any `NaN`, `Inf`, or `-Inf` throws, naming the column and the first offending `(asset, date)`. With `nan_policy=:to_missing`, non-finite values become `missing` and per-column counts go into the report. Never silent.
4. **Calendar:**
   - `calendar === nothing` → `sort!(unique(dates))` from the input.
   - A supplied `calendar` must contain no `missing`, be unique, and be sorted; otherwise throw.
   - Input dates not on the calendar: `off_calendar=:error` throws; `:drop` drops those rows (counted); `:roll_forward` moves each row to the next calendar date on or after its date (counted). Rows with no later calendar date are dropped and counted separately. Rows are never moved to an earlier date, because that would be lookahead.
5. **Grid expansion (`grid` is required):**
   - `:full`: every asset × every calendar date.
   - `:listed`: each asset from its first to its last observed calendar date.
   - Missing dates inside the grid become explicit `missing` rows. Values are **never** forward-filled during expansion. Pre-IPO and post-delisting periods are `missing` rows under `:full` and absent under `:listed`.
6. **Canonical sort:** always by `[asset_col, date_col]`. Because the grid is calendar-complete within each asset's range, a row offset of `k` within an asset group equals an exact `k`-period calendar shift.
7. **Non-empty:** zero input rows, or zero rows left after `off_calendar` handling, throw `ArgumentError`.

### Missingness vs. error contract
- **`missing` means "no data or not computable":** absent observations (pre-IPO, delisted, halted, vendor gap); fewer than `min_obs` valid values; zero or near-zero dispersion (see guardrails); a denominator that violates `den_rule`; a value beyond `max_gap` in `ffill_ts`.
- **Hard error:** any `NaN`, `Inf`, or `-Inf` produced by a transformation, and any at ingestion under `nan_policy=:error`. `NaN` never represents missing data in the DataFrame layer.

### Time alignment and anti-lookahead
- Row `(asset, t)` holds only information known at or before the decision point on date `t`.
- Backward-looking verbs (`lag_ts`, `rolling_*`, `ffill_ts`) are strictly causal: they use rows `<= t` only.
- Forward-looking verbs are explicitly named (`lead_ts`, `fwd_return`) and are used only for evaluation and backtesting, never as factor inputs.
- **Execution timing:** a signal on row `t` is traded at `t + execution_lag` (`execution_lag::Int >= 0`, always required), and the position earns returns from row `t + execution_lag + 1` onward. `execution_lag = 0` means trading at the same timestamp the signal was computed from; it is valid only if the return column already begins after the decision point, and docstrings must say so. The lookahead canary cannot detect same-bar execution; the required `execution_lag` is the guard against it.
- **Fundamentals:** accounting rows must be dated by when the data became available (filing or announcement date), not by fiscal period end. Fundamental factors take an explicit `report_lag::Int` (in calendar periods) for data that is only dated by period end.

---

## 3. Workspace Layout and Dependency Policy

```text
factor-workspace/
├── Project.toml                  # optional root: [workspace] projects = ["FactorLab", "FactorZoo"]
├── FactorLab/
│   ├── Project.toml
│   ├── src/
│   │   ├── FactorLab.jl          # module definition, includes, exports
│   │   ├── types.jl              # PanelData + getproperty guard + _df, _calendar, IngestReport, result structs
│   │   ├── validation.jl         # key, calendar, finiteness, argument, and invariant checks
│   │   ├── ingest.jl             # ingest, PanelData(table; ...), calendar handling, grid expansion
│   │   ├── access.jl             # colnames, column, dates, assets, to_table, select_cols, drop_cols, rename_col, show
│   │   ├── timeseries.jl         # lag_ts, lead_ts, fwd_return, rolling_mean, rolling_vol, rolling_return,
│   │   │                         # ffill_ts, rolling_beta, rolling_resid_vol
│   │   ├── elementwise.jl        # transform_col, ratio_col
│   │   ├── joins.jl              # join_panel, attach_series
│   │   ├── crosssection.jl       # winsorize_cs, zscore_cs, rank_cs, neutralize_cs
│   │   ├── evaluation.jl         # rank_ic, ic_summary, quantile_returns, factor_turnover, fama_macbeth
│   │   ├── backtest.jl           # weights_quantile, weights_long_short, run_backtest
│   │   ├── testutils.jl          # submodule FactorLab.TestUtils: compare_panels, synthetic_panel, lookahead_canary
│   │   └── internal/
│   │       └── matrix_kernels.jl # reserved for profiled bottlenecks (empty in v1)
│   ├── ext/                      # package extensions (Unit 10 only)
│   └── test/
│       ├── runtests.jl
│       ├── test_ingest.jl
│       ├── test_access.jl
│       ├── test_testutils.jl
│       ├── test_timeseries.jl
│       ├── test_elementwise_joins.jl
│       ├── test_crosssection.jl
│       ├── test_evaluation.jl
│       └── test_backtest.jl
└── FactorZoo/
    ├── Project.toml              # FactorLab linked via [sources]
    ├── src/
    │   ├── FactorZoo.jl          # module definition, includes, exports
    │   ├── momentum.jl           # price momentum, short-term reversal
    │   ├── volatility.jl         # realized, downside, and idiosyncratic volatility
    │   └── fundamentals.jl       # value, profitability, and quality ratios (schema-agnostic)
    └── test/
        ├── runtests.jl
        ├── test_encapsulation.jl
        └── test_factors.jl
```

- **Julia >= 1.11.** Link the packages through `[sources]` so the link is recorded in `Project.toml`:

```toml
# FactorZoo/Project.toml (excerpt)
[deps]
FactorLab = "<FactorLab UUID>"

[sources]
FactorLab = {path = "../FactorLab"}

[compat]
FactorLab = "0.1"
julia = "1.11"
```

- Every dependency has a `[compat]` bound.
- **FactorLab `[deps]`:** `DataFrames`, `Tables`, `Statistics`, `StatsBase`, `Dates`, `LinearAlgebra`, `Random` (used by `TestUtils`). Test-only: `Test`.
- **FactorZoo `[deps]`:** `FactorLab`, plus `Statistics`/`Dates` only if strictly needed. Never `DataFrames`. Test-only: `Test`.
- **Forbidden in core `[deps]`:** plotting (`Makie`, `Plots`), optimizers (`JuMP`), file and database drivers (`DuckDB`, `Arrow`, `Parquet2`), `DimensionalData`, `Fastback`. These may appear only as `[weakdeps]`/`ext/` in Unit 10.

---

## 4. Public API and Implementation Rules (FactorLab)

### Rules for every transformation verb
1. Takes `p::PanelData` as its first argument.
2. Never mutates its input. Returns a new `PanelData(Val(:validated), ...)` that keeps canonical sort order and grid completeness. Use `copycols=false` (or equivalent) so unchanged columns are shared, not copied. Because columns are shared, **in-place mutation of any column vector is forbidden everywhere in FactorLab**.
3. Verbs that create a single column take `out_col::Symbol` (required) and `overwrite::Bool=false`. If `out_col` already exists, throw unless `overwrite=true`. Key columns can never be overwritten.
4. Cross-sectional and evaluation verbs take `universe::Union{Nothing,Symbol}=nothing`, naming a `Bool` or `Union{Missing,Bool}` column. Rows where it is `false` or `missing` are excluded from estimation and get `missing` in `out_col`.
5. Float outputs are `Union{Missing,Float64}`. Any non-finite output throws, naming the verb, the column, and the first offending `(asset, date)`.
6. Invalid arguments throw `ArgumentError` (e.g., `window < 1`, `skip < 0` (which would read future rows), `min_obs > window`, `min_obs < 2` for any statistic that needs dispersion, `min_obs < 3` for rolling regressions, winsorization bounds outside `0 < lower < upper < 1`).

### Read and column-management API
- `colnames(p)`, `dates(p)` (a copy of the stored calendar, including dates that have no rows under `grid = :listed`), `assets(p)`.
- `column(p, col)` returns a **copy** of a column.
- `check_returns(p, col)` throws if any non-missing value is below `-1`, naming the first offending `(asset, date)`; otherwise it returns `nothing`.
- `to_table(p)` returns a **copy** as a Tables.jl column table (a NamedTuple of vectors).
- `select_cols(p, cols)` (keys always kept), `drop_cols(p, cols)` (keys cannot be dropped), `rename_col(p, old => new)` (keys cannot be renamed; name collisions throw unless `overwrite=true`).
- `Base.show(io, p::PanelData)` prints a summary (asset count, date range, columns) and never dumps storage.
- Result structs (`ICResult`, `FamaMacBethResult`, `BacktestResult`) expose their tables as documented fields that are Tables.jl column tables.

### Time-series verbs (within each asset; causal unless named `lead`/`fwd`)
- `lag_ts(p, col; k::Int, out_col)` and `lead_ts(p, col; k::Int, out_col)`, with `k >= 1`.
- `fwd_return(p, ret_col; horizon::Int, execution_lag::Int, out_col)`: on row `t`, the compounded return `prod(1 .+ r[s]) - 1` over rows `s = t+execution_lag+1, ..., t+execution_lag+horizon`. `missing` if any of those returns is `missing` (never partially compounded) or the window runs past the asset's last row.
- `rolling_mean(p, col; window::Int, min_obs::Int, out_col)` and `rolling_vol(p, col; window::Int, min_obs::Int, out_col)` (sample standard deviation) over rows `t-window+1, ..., t`, using the non-missing values when at least `min_obs` are present.
- `rolling_return(p, ret_col; window::Int, skip::Int, min_obs::Int, out_col)`: compounds the returns on rows `t-skip-window+1, ..., t-skip`. If at least `min_obs` are non-missing, it compounds those (missing periods contribute nothing; document this); otherwise `missing`. Requires `skip >= 0`, because a negative `skip` would read future rows.
- `ffill_ts(p, col; max_gap::Int, out_col)`: carries the last non-missing value forward at most `max_gap` rows and never fills before an asset's first observation. This is the **only** sanctioned fill.
- `rolling_beta(p, y_col, x_col; window::Int, min_obs::Int, out_col)` and `rolling_resid_vol(p, y_col, x_col; window::Int, min_obs::Int, out_col)`: OLS with intercept on rows where both columns are present, with `min_obs >= 3`. Residual volatility is `sqrt(SSR / (n - 2))`, where `n` is the number of rows used. Zero or near-zero variance of `x` in the window → `missing`.

### Elementwise and join primitives
- `transform_col(p, in_cols::Vector{Symbol}, f; out_col)`: computes `f(row values...)` per row. If any input is `missing`, `f` is not called and the output is `missing`. `f` may return `missing` explicitly to mark a value as not computable. Non-finite outputs throw.
- `ratio_col(p, num_col, den_col; den_rule::Symbol, out_col)`: `den_rule = :positive` makes `den <= 0` → `missing`; `den_rule = :nonzero` makes `den == 0` → `missing`. Never produces `Inf` or `NaN`.
- `attach_series(p, series_table; date_col::Symbol, value_col::Symbol, out_col, allow_uncovered::Bool=false, drop_unmatched::Bool=false)`: broadcasts a date-indexed series (e.g., a market return) to every asset on each date. Calendar dates missing from the series throw unless `allow_uncovered=true` (then `missing`). Series dates not on the calendar throw unless `drop_unmatched=true` (then counted in a `@warn`). Duplicate series dates throw.
- `join_panel(p, other::PanelData; cols::Vector{Symbol}, drop_unmatched::Bool=false, overwrite::Bool=false)`: left-joins `cols` from `other` onto `p`'s keys. Requires `dates(p) == dates(other)`. Keys present in `other` but not in `p` throw unless `drop_unmatched=true` (then counted in a `@warn`). Column-name collisions throw unless `overwrite=true`.

### Cross-sectional verbs (per date, respecting `universe`)
- `winsorize_cs(p, col; lower::Float64, upper::Float64, min_obs::Int, out_col, universe=nothing)`: clips to the `lower`/`upper` cross-sectional quantiles computed with `Statistics.quantile` (default definition).
- `zscore_cs(p, col; min_obs::Int, out_col, universe=nothing)`.
- `rank_cs(p, col; min_obs::Int, out_col, universe=nothing)`: tied (average) ranks rescaled to `[0, 1]` as `(r - 1) / (n - 1)`. A cross-section where all values are equal → all `missing`.
- `neutralize_cs(p, col; groups::Union{Nothing,Symbol}, controls::Vector{Symbol}, min_obs::Int, out_col, universe=nothing)`: residuals from one OLS regression of `col` on an intercept, `controls`, and reference-coded group dummies (one dummy for each group present on that date except one; the residuals don't depend on which group is left out). Pass `groups=nothing` or `controls=Symbol[]` explicitly to leave either out.
  - Only complete rows enter the fit: a row with `missing` in `col`, in any control, or in `groups`, or outside the `universe`, is excluded and gets `missing`.
  - Rows in a group with only one complete row on that date are excluded and get `missing`, because their residual would be zero by construction.
  - A date needs at least `min_obs` complete rows and more rows than estimated coefficients. Otherwise, or if the design is rank-deficient, every row on that date gets `missing`.

### Guardrails
- **Dispersion guard:** before dividing by a dispersion (z-scores, regressions, correlations), require `count >= min_obs`, `!allequal(x)`, `isfinite(mu) && isfinite(sigma)`, and `sigma > sqrt(eps(Float64)) * maximum(abs, x)`. Otherwise the whole cross-section or window is `missing`. This also catches near-constant vectors whose computed `sigma` is only a rounding artifact.
- **Rolling windows and gaps:** windows are defined over calendar rows, so gaps reduce the observation count against `min_obs`; they never shift the window.
- **Sort preservation:** `transform` on a `GroupedDataFrame` preserves parent row order. Never wrap a `combine` output in `PanelData` without re-validating every invariant. Provide a non-exported `check_invariants(p)` for tests.
- **Matrix escape hatch (Unit 10 only, after profiling):** a profiled bottleneck may use dense matrices in `src/internal/matrix_kernels.jl`: column-major `(Asset, Time)` layout, `Matrix{Float64}` plus a `BitMatrix` mask, `NaN` written to masked-out slots as a tripwire, `isfinite` enforced inside the mask, and conversion back to `PanelData` at the function boundary.

### Evaluation
Evaluation verbs take the **period return column** and build forward returns internally from explicit `horizon` and `execution_lag` (via `fwd_return`), so execution timing can never be skipped or applied twice.

**Newey-West convention** (used by `ic_summary` and `fama_macbeth`): for a series `x` of length `T` with mean `xbar`, the long-run variance is `S = g(0) + 2 * (w(1) * g(1) + ... + w(L) * g(L))`, with `L = nw_lags`, Bartlett weights `w(l) = 1 - l / (L + 1)`, and autocovariances `g(l) = sum((x[t] - xbar) * (x[t-l] - xbar) for t in l+1:T) / T`. Dividing by `T`, not `T - l`, keeps `S` non-negative. The standard error of the mean is `sqrt(S / T)`. `nw_lags = 0` reduces this to the plain standard error with a `1/T` variance, and is valid when `horizon == 1`. Dates with missing values are dropped first, lags then count positions in the remaining series, and the result reports how many dates were dropped.

- `rank_ic(p, factor_col; ret_col, horizon::Int, execution_lag::Int, min_obs::Int, universe=nothing) -> ICResult`: per-date Spearman correlation using tied ranks. `ICResult` stores the IC series table (`date, ic, n_obs`) plus `horizon` and `execution_lag`.
- `ic_summary(r::ICResult; nw_lags::Int)`: mean IC, IC standard deviation, ICIR, hit rate, Newey-West t-statistic, number of dates used, and number of dates with `missing` IC. Throws if `nw_lags < r.horizon - 1`, because overlapping forward returns are autocorrelated.
- `quantile_returns(p, factor_col; ret_col, horizon::Int, execution_lag::Int, n_quantiles::Int, weight_col::Union{Nothing,Symbol}, min_obs::Int, universe=nothing)`: per-date mean forward return by quantile, plus the top-minus-bottom spread. `weight_col=nothing` (passed explicitly) means equal weights; otherwise weights come from that column, which must be known at `t` (e.g., lagged market cap). When `weight_col` is given, rows with a `missing` weight are removed from that date's cross-section before ranking, as if outside the universe; non-positive weights throw. Requires `min_obs >= n_quantiles`. A quantile that ends up empty on a date (possible with heavy ties) gets a `missing` mean return for that date, and so does the spread.
  - **Quantile assignment** (shared by all quantile functions): `q = ceil(Int, n_quantiles * r / n)`, where `r` is the tied (average) rank and `n` is the number of valid values. Equal factor values always share a quantile, so heavy ties can leave a quantile empty; each function states what it returns then.
- `factor_turnover(p, factor_col; rebalance_dates::AbstractVector, n_quantiles::Int, min_obs::Int, universe=nothing)`: for each rebalance date, the factor's rank autocorrelation with the previous rebalance date, and top- and bottom-quantile turnover as `sum(abs.(Δw))` of equal-weighted quantile portfolios (two-sided, the backtester's definition, without drift). If the top or bottom quantile is empty on either date of a pair, that quantile's turnover is `missing` for the pair; the rank autocorrelation follows the dispersion guard.
- `fama_macbeth(p, factor_cols::Vector{Symbol}; ret_col, horizon::Int, execution_lag::Int, nw_lags::Int, min_obs::Int, universe=nothing) -> FamaMacBethResult`: per-date cross-sectional OLS with intercept, then time-series means of the slopes with Newey-West t-statistics. Throws if `nw_lags < horizon - 1`. Rank-deficient dates, and dates with no more complete rows than coefficients, are excluded and **counted in the result**, never skipped silently.

### Backtester
- `weights_quantile(p, factor_col; quantile::Int, n_quantiles::Int, weight_col::Union{Nothing,Symbol}, min_obs::Int, out_col, universe=nothing)`: long-only weights summing to 1 within the chosen quantile; `missing` elsewhere. If the chosen quantile is empty on a date, every weight on that date is `missing`. `weight_col` is handled as in `quantile_returns`.
- `weights_long_short(p, factor_col; n_quantiles::Int, weight_col::Union{Nothing,Symbol}, min_obs::Int, out_col, universe=nothing)`: the top quantile's weights sum to `+1` and the bottom quantile's to `-1` (dollar-neutral, gross exposure 2). Document this. If either leg is empty on a date, every weight on that date is `missing`. `weight_col` is handled as in `quantile_returns`.
- `run_backtest(p, weight_col; ret_col, rebalance_dates::AbstractVector, execution_lag::Int, cost_bps::Real, on_missing_return::Symbol) -> BacktestResult`:
  - Target weights are read from `weight_col` on each rebalance date `t` and traded at `t + execution_lag`; positions earn returns from row `t + execution_lag + 1` onward. A `missing` target weight means the asset is not held. Weights on other dates are ignored. Rebalance dates must be on the calendar, sorted, and unique, and every `t + execution_lag` must fall inside the calendar; otherwise throw.
  - The portfolio starts in cash, so the first rebalance's turnover is `sum(abs.(w_target))`. The equity curve starts at the first execution date.
  - Between rebalances, weights drift: `w[i,s] = w[i,s-1] * (1 + r[i,s]) / (1 + R[s])`, where `R[s] = sum_i w[i,s-1] * r[i,s]` and cash earns zero in v1. If `1 + R[s] <= 0` (the portfolio is wiped out), throw with the date instead of producing `Inf`, `NaN`, or flipped signs.
  - **Turnover** per trade date = `sum_i abs(w_target[i] - w_drifted[i])` (two-sided, as a fraction of NAV). **Cost** = `turnover * cost_bps / 10_000`, charged on the trade date: `net_ret = gross_ret - cost`.
  - A held asset with a `missing` return, or with no row at all on that date (possible under `grid = :listed` after its last observed date), is handled by `on_missing_return`: `:error` throws with the `(asset, date)`; `:exit_flat` books a zero return for that period and closes the position (the exit counts toward turnover and cost), and the forced exit is counted in the result. Document that `:exit_flat` is survivorship-biased until delisting returns exist.
  - A rebalance date with no valid target weights moves the portfolio to cash and is counted in the result.
  - `BacktestResult` holds an equity-curve table (`date, gross_ret, net_ret, turnover, cost, gross_nav, net_nav`), a holdings ledger (`date, asset, w_target, w_drifted, trade`), the forced-exit count, and the count of rebalance dates without valid targets. v1 ignores cash returns and financing or borrow costs; document this.

---

## 5. FactorZoo Factors (v1)

Every factor is a plain function `f(p::PanelData; kwargs...) -> PanelData`, composed only from FactorLab's public functions (Section 1). Column names are keywords with documented defaults; every modeling parameter is a required keyword. Each docstring states exactly which rows the factor reads.
- **Output:** each factor returns the input panel plus exactly one new column, `out_col`. It takes `overwrite::Bool=false` and passes it only to the step that writes `out_col`.
- **Temporary columns:** intermediate steps write to fresh names from `gensym`, so they can't collide with existing columns, and the factor removes them with `drop_cols` before returning.
- **Returns:** every return-column argument is checked with `check_returns` first (Section 2).

### Momentum and reversal (`momentum.jl`)
- `momentum(p; ret_col=:ret, lookback::Int, skip::Int, min_obs::Int, out_col=:mom)`: compounds the total returns on rows `t-lookback+1, ..., t-skip`, which is `rolling_return` with `window = lookback - skip`. Requires `lookback > skip >= 0`.
- `short_term_reversal(p; ret_col=:ret, lookback::Int, min_obs::Int, out_col=:strev)`: minus the compounded return on rows `t-lookback+1, ..., t`, so recent losers score high.

### Volatility (`volatility.jl`)
Each volatility factor takes a required `periods_per_year::Union{Nothing,Int}`; `nothing` means no annualization, and annualizing multiplies by `sqrt(periods_per_year)`.
- `realized_vol(p; ret_col=:ret, window::Int, min_obs::Int, periods_per_year, out_col=:vol)`: `rolling_vol` of returns (sample standard deviation).
- `downside_vol(p; ret_col=:ret, window::Int, min_obs::Int, periods_per_year, out_col=:downside_vol)`: downside deviation with a zero target and a `1/n` denominator, `sqrt(mean(min.(r, 0) .^ 2))` over the `n` non-missing returns in the window (`n >= min_obs`). It composes as `transform_col`, then `rolling_mean`, then `transform_col`.
- `idio_vol(p; ret_col=:ret, mkt_col::Symbol, window::Int, min_obs::Int, periods_per_year, out_col=:idio_vol)`: `rolling_resid_vol` of `ret_col` on a market return added with `attach_series`.

### Fundamentals (`fundamentals.jl`)
Accounting inputs are dated by availability, or by period end with an explicit `report_lag` (Section 2). Each fundamental factor takes required `report_lag::Int` and `max_gap::Int`. It first applies `lag_ts` with `k = report_lag` (skipped when `report_lag == 0`) and then `ffill_ts` with `max_gap` to every accounting input, and then computes its ratio. Market caps are used as given and must be known at `t`.
- `book_to_market(p; book_col=:book_equity, mcap_col=:mcap, report_lag, max_gap, out_col=:bm)`: non-positive book equity becomes `missing` (through `transform_col`), then `ratio_col(book, mcap; den_rule=:positive)`.
- `gross_profitability(p; gp_col=:gross_profit, assets_col=:total_assets, report_lag, max_gap, out_col=:gp_at)`: `ratio_col` with `den_rule=:positive`; negative gross profit is a valid value.
- `earnings_yield(p; earnings_col=:earnings, mcap_col=:mcap, report_lag, max_gap, out_col=:ey)`: `ratio_col` with `den_rule=:positive`; negative earnings give a valid negative yield.

v1 requires `book_to_market` and at least one of the other two.

### Composite (optional in v1)
- `composite(p, cols::Vector{Symbol}; signs::Vector{Int}, lower::Float64, upper::Float64, min_obs::Int, min_components::Int, out_col=:composite, universe=nothing)`: each component is winsorized (`winsorize_cs`), z-scored (`zscore_cs`), and multiplied by its sign (`+1` or `-1`). The composite is the mean of the non-missing standardized components when at least `min_components` are present, and `missing` otherwise.
- `transform_col` can't express this, because it skips any row with a missing input. The composite needs a new generic row-wise primitive in FactorLab, which the learner designs in Unit 8 and adds to this spec through `learning/decisions.md` first.

---

## 6. Testing and Verification

### `FactorLab.TestUtils` (submodule in `src/`, reused by FactorZoo)
It has no `Test` dependency; its functions return structured results that tests assert on.
- `compare_panels(pa, pb; atol=1e-10, rtol=sqrt(eps(Float64)))`: checks calendars, key columns, column names, exact key alignment, identical `missing` masks, absence of `NaN`/`Inf`, elementwise `isapprox` on floating-point columns, and `isequal` on every other column (`Bool`, integers, strings, dates). Returns `ok`, a reason, and the exact `(asset, date, col)` of every mismatch.
- `synthetic_panel(; n_assets::Int, n_dates::Int, seed::Int, ...)`: returns a Tables.jl column table, with options to inject calendar gaps, late listings, delistings, ties, and constant cross-sections.
- `lookahead_canary(f, p; t, check_cols::Vector{Symbol}, seed::Int)`: perturbs **every non-key column** strictly after date `t` (floats get a small change that preserves sign and finiteness, Bools flip, the `missing` pattern is preserved; `universe` columns are included), runs `f` on the original and perturbed panels, and checks that `check_cols` are bit-identical (`isequal`) on every row dated on or before `t`. `f` returns a `PanelData` or a Tables.jl table with a date column (then pass `date_col`). It applies to every factor, signal, weight, and backtest output. Forward-looking evaluation outputs are excluded by construction.

### Required failure-mode tests
- **Ingestion:** duplicate keys throw; missing keys throw; non-finite floats throw under `:error`, and are converted and counted under `:to_missing`; `off_calendar` `:error`/`:drop`/`:roll_forward` behave as specified (rolling never moves a date earlier; collisions after rolling throw); an unsorted or duplicate `calendar` throws; `:full` and `:listed` produce exactly the expected rows; gaps become `missing` and are never forward-filled; `IngestReport` counts are exact; zero surviving rows and columns with non-concrete element types (such as `Any`) throw; under `:listed`, `dates(p)` still returns calendar dates that have no rows.
- **Access and encapsulation:** `p.df` and `p.calendar` throw; `propertynames` hides both; mutating the output of `column` or `to_table` does not change `p`; `out_col` collisions throw unless `overwrite=true`; key columns cannot be dropped, renamed, or overwritten; `check_returns` names the first value below `-1`.
- **Time-series:** gaps reduce observation counts instead of shifting windows; nothing bleeds across assets; `fwd_return` is `missing` on trailing rows and whenever a constituent return is `missing`; `execution_lag` shifts the window by exactly that many rows; `ffill_ts` stops after `max_gap` and never fills before an asset's first observation; zero-variance `x` gives `missing` in `rolling_beta` and `rolling_resid_vol`; `rolling_resid_vol` uses `n - 2` degrees of freedom and rejects `min_obs < 3`; a return below `-1` throws in every function with a return-column argument; a negative `skip` throws.
- **Elementwise and joins:** `ratio_col` follows `den_rule`; `transform_col` never calls `f` on missing inputs; non-finite outputs throw; `join_panel` with different calendars throws; unmatched keys throw unless `drop_unmatched=true`; `attach_series` coverage and duplicate rules hold.
- **Cross-sectional:** cross-sections with 0, 1, or `min_obs - 1` valid values return all `missing`; constant and near-constant vectors (`fill(0.1, 5)`, `[1.0, 1.0 + eps(), 1.0]`) return all `missing`; `universe` exclusion works; ranks handle ties; `neutralize_cs` with an intercept and every group present is not rank-deficient (reference coding), excludes incomplete rows and single-row groups, and returns `missing` on a date with no more complete rows than coefficients.
- **Evaluation:** a factor equal to the realized forward return yields IC = 1; `ic_summary` and `fama_macbeth` throw when `nw_lags < horizon - 1`; `fama_macbeth` recovers known slopes on synthetic data; rank-deficient dates are counted; quantile assignment keeps ties together; an empty quantile gives `missing` for that date's mean and spread; Newey-West results match a hand computation with Bartlett weights and autocovariances divided by `T`, and `nw_lags = 0` with `horizon = 1` is accepted; `factor_turnover` gives `missing` turnover for a pair of dates where the quantile is empty on either date.
- **Backtest:** a zero-cost, equal-weight buy-and-hold matches analytical compounded returns; `net_ret == gross_ret - turnover * cost_bps / 10_000` on every date (turnover is zero on dates without trades); first-rebalance turnover from cash is correct; drift matches the formula; `execution_lag` delays trades exactly; both `on_missing_return` modes behave as specified, including for a held asset whose row is absent; `1 + R[s] <= 0` throws; an empty leg leaves that date without valid targets.
- **Lookahead canary:** every factor, signal, weight, and backtest output passes, with `universe` perturbed too.
- **FactorZoo:** the runtime guard makes any `p.df` fail; in addition, `test_encapsulation.jl` scans `FactorZoo/src` for the regexes `\.df\b` and `\.calendar\b`, and for `getfield`, `_df`, `_calendar`, `Val(:validated)`, and `DataFrames`. Every factor passes the canary and matches a hand-computed case, including `downside_vol` on a window with gaps and a fundamental factor with nonzero `report_lag` and `max_gap`; `composite` respects `min_components`; each factor returns the input columns plus exactly `out_col`, leaves no temporary columns, and throws on an existing `out_col` unless `overwrite=true`; non-positive book equity and invalid denominators give `missing`, never `NaN` or `Inf`; gaps are handled safely. Tests build inputs as NamedTuples of vectors or with `TestUtils.synthetic_panel`.

---

## 7. Backlog (not in v1)

Delisting returns; survivorship-bias checks; risk-free rate, financing, and short-borrow costs; non-linear transaction costs and market impact.
