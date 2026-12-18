# Rosetta Code tasks without a Modula-3 solution

Solutions of our own for 104 tasks of [Rosetta Code](https://rosettacode.org)
that had no solution in Modula-3, for the differential tests
(`tools/diff_test.py`, `tests/diff/rosetta-new.list`). They were chosen for
data structures, algorithms and concurrency:

- data structures: trees (AVL, k-d, suffix tree, eertree), queues, lists,
  sets, tables, deep and polymorphic copies, pickles, bit streams, and a
  tree of generic modules (parametric polymorphism);
- graphs: shortest paths, strongly connected components, spanning trees,
  matchings, cliques, colouring, topological order, the travelling salesman;
- sorting and searching, strings and dynamic programming, compression and
  checksums (CRC-32, MD5, SHA-256), UTF-8;
- puzzles and search: N queens, knight's tour, Sudoku, Hidato, nonograms,
  the 15 puzzle, mazes, the zebra puzzle;
- parsers and interpreters: expressions, a lexer and an AST interpreter of
  the compiler tasks, a Turing machine, Markov algorithms, Quine-McCluskey;
- geometry, cellular automata and numerics;
- concurrency: channels, barriers, semaphores, a rendezvous, generators.

Every task is a cm3 package, `NAME/src`, named after the task (with `-` for
spaces and `/`). The programs use only `libm3` and `m3core`, so that cm3
builds them, and their output does not depend on the moment or the machine:
random numbers come from a generator in the program, and the output of the
programs with threads does not depend on the order the threads run in. The
two compiler tasks read `NAME/input.txt` from standard input.

Where a construct makes cm3 fail, the program avoids it; the comment says
so. The programs are distributed under the MIT license, like the rest of
m3j; see the head of each unit.
