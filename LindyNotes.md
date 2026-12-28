A test should have only one fault. 

Three type of equalities:
    1. Numeric equality (1 = 1.0). For Julia "==".
    2. Hash equality (key = key). For Julia "isequal()".
    3. Bit storage equality (0101 = 0101). For Julia "===". 

NaN (non-finite value) --> under IEEE 754 floating-point standard, NaN is unordered. NaN > 0.02 or NaN -0.02 both return false.

A value that signals a bug is most useful at the moment it first appears, while you still know which asset, date and step produced it. 

Binary can't store most decimal fractions exactly. 

Arithmetic returns: What fraction of my starting dollar did I gain or lose? Log returns: what continuous decay rate, applied at every single instant to the remaining balance, turns $start_bal into $end_bal?