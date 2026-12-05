# Saga: core

Build X_eTaL-data-structures' core structures (docs/plan.md, saga 2):
the flat structures, each one vector or a few, whose whole-array forms
suit X_eTaL best, each page measuring the batch form against one item
at a time.

Steps:
1. rational-gcd -- Rational's lowest terms by a private whole-array
   Euclid (decided with the user 2026-12-04), Numbers' g_cd asked for
   in a new docs/xetal-libraries-asks.md; Rational's costs re-measured.
2. prefix -- libs/Prefix: prefix sums and difference arrays (range
   sums and range updates by scans), the baseline for range structures.
3. fenwick -- libs/Fenwick: a binary indexed tree over one vector,
   built in one pass; one-item updates measured against DS3 and DS4,
   batch updates as one a_mend.
4. segment-tree -- libs/SegmentTree: flat heap-layout segment tree for
   range sums, minima and maxima; a sparse table for static minima;
   the lazy form if the measurements make it worth it.
5. bitset -- libs/BitSet: sets of 1 to n as Int words (X_eTaL-libraries'
   Bits), union, intersection, rank and select.
6. bloom -- libs/Bloom: a Bloom filter over a BitSet with k hashes, its
   measured false-positive rate against the formula; then archive.
