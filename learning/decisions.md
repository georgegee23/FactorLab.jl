# Decisions Log

## Profiling Passes (Structure Only, No Outcomes)
- none yet

## Holdout and Split Commitments (Record After Profiling, Before Any Outcome Is Examined)
- none yet

## Hypotheses (Record Before Looking)
- none yet

## Trial Counts (Every Variant, Including Explore Runs)
- none yet

## Results-Changing Decisions
- **2026-12-20 | Missing vs. invalid values**
  - Choice: missing means unknown, NaN means computation didn't deliver a value. If there are too few values, return missing. When FactorLab meets a NaN, it throws an error [naming the column, asset and date] (option c). FactorLab throws an error on Inf too; isfinite catches both.
  - Alternatives considered: (a) keep NaN and let it flow; (b) convert NaN to missing; return NaN when there are too few values; NaN as the general missing marker.
  - Reason and falsifier: The error tells me [the] asset, so I can trace the zero price back to [its] origin. A zero-price NaN and a day with no trade both become missing, so they are treated the same. [Evidence, PlayArea runs 2026-12-20: `mean` of a vector with NaN is NaN; `NaN > 0.02` is false; `sort` puts NaN last.] Falsifier: I'd switch if missing made the code too slow since NaN allows for pure Float64 vectors: 10x slower than pure Float64 [on the same computation, measured when profiling in Unit 10].
- **2026-12-21 | Language: Julia**
  - Choice: Julia [for FactorLab and FactorZoo].
  - Alternatives considered: Python [with pandas or polars]. Python has larger community, more state of the art and maintained libraries, faster startup time, and more example code for AI to train on. Python is faster to compile but Julia has faster compute. [Claude, *believe*: "faster compute" holds for code you write yourself, such as loops; work done inside a C or Rust library (NumPy, polars) runs about as fast in Python. To measure in Unit 10.]
  - Reason and falsifier: Python using NaN for both missing and NaN values. [Checked 2026-12-21 (*read*, pandas "Working with missing data" and polars "Missing data" user guides): true for pandas' default NumPy float columns; pandas' `pd.NA` for nullable dtypes is not the default; polars keeps `null` separate from `NaN` but skips nulls in `mean` and `sum`.] Julia code is easy to read, all code can be written in it and we don't have to reach at other libraries to optimize (makes it easier for human to follow), Julia syntax is also closer to math. Falsifier: I'd switch if DataFrames or StatsBase had no release in 12 months. [Checked 2026-12-21 (*ran*, GitHub releases): DataFrames v1.8.3 on 2026-11-08, StatsBase v0.34.14 on 2026-11-19, so the choice stands.]
