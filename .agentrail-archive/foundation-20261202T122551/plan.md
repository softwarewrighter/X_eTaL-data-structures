# Saga: foundation

Build X_eTaL-data-structures' foundation (docs/plan.md, saga 1): the
repository scaffold, the first library, and the live site on GitHub
Pages, then the first structures behind it.

Steps:
1. scaffold -- pins (XETAL_COMMIT bee71d5, LIBRARIES_COMMIT c7e812e),
   scripts adapted from X_eTaL-libraries, gate, template, CLAUDE.md,
   README, CHANGES, docs/plan.md, docs/xetal-asks.md.
2. stack -- libs/Stack: array-backed persistent stack, generic over
   element type and rows, min-stack, laws as Check reports, a demo.
3. site -- site/: the live demo (adapted from X_eTaL-libraries'
   Yew/WASM site), just pages / publish / serve-pages, gh-pages
   published and GitHub Pages enabled.
4. queue -- libs/Ring (circular buffer by a_mend) and libs/Queue
   (two-stack persistent queue and deque); cost of a_mend measured.
5. indexed-list -- libs/IndexedList: singly linked list as index
   arrays with a free list (SICP's list without recursive types, DS1).
6. rational -- libs/Rational: SICP 2.1.1 rational numbers as a tuple
   of numerator and denominator arrays (one value or a batch).
7. interval -- libs/Interval: SICP 2.1.4 interval arithmetic,
   vectorized; then archive the saga.
