(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Held-Karp algorithm:
   https://rosettacode.org/wiki/Held%E2%80%93Karp_algorithm *)

MODULE HeldKarp EXPORTS Main;

IMPORT IO, Fmt, Word;

(* The shortest round trip through all cities, by dynamic programming over
   the subsets: cost[S, j] is the least cost of a path from city 0 through
   the cities of S that ends in j (j in S). A subset is a bit set in an
   integer; with n cities there are 2^(n-1) subsets of the cities but 0.
   For a few cities the result is checked against trying every order. *)

CONST Infinity = LAST (INTEGER) DIV 2;

TYPE
  Matrix = REF ARRAY OF ARRAY OF INTEGER;

PROCEDURE Solve (d: Matrix; VAR tour: ARRAY OF INTEGER): INTEGER =
  VAR
    n := NUMBER (d^);
    full := Word.LeftShift (1, n - 1) - 1;       (* the cities 1 .. n-1 *)
    cost := NEW (Matrix, full + 1, n);
    parent := NEW (Matrix, full + 1, n);
    best, c, prev, bit, j, s, last: INTEGER;
  BEGIN
    FOR set := 0 TO full DO
      FOR k := 0 TO n - 1 DO cost[set, k] := Infinity; parent[set, k] := -1 END
    END;
    FOR k := 1 TO n - 1 DO
      cost[Word.LeftShift (1, k - 1), k] := d[0, k]
    END;
    FOR set := 1 TO full DO
      FOR k := 1 TO n - 1 DO
        bit := Word.LeftShift (1, k - 1);
        IF Word.And (set, bit) # 0 AND set # bit THEN
          prev := Word.Xor (set, bit);
          best := Infinity;
          FOR m := 1 TO n - 1 DO
            IF Word.And (prev, Word.LeftShift (1, m - 1)) # 0 AND cost[prev, m] # Infinity THEN
              c := cost[prev, m] + d[m, k];
              IF c < best THEN best := c; parent[set, k] := m END
            END
          END;
          cost[set, k] := best
        END
      END
    END;
    best := Infinity;
    last := -1;
    FOR k := 1 TO n - 1 DO
      c := cost[full, k] + d[k, 0];
      IF c < best THEN best := c; last := k END
    END;
    (* follow the parents back *)
    s := full;
    j := last;
    tour[0] := 0;
    FOR i := n - 1 TO 1 BY -1 DO
      tour[i] := j;
      WITH p = parent[s, j] DO
        s := Word.Xor (s, Word.LeftShift (1, j - 1));
        j := p
      END
    END;
    RETURN best
  END Solve;

(* Every order of the cities 1 .. n-1, for the check. *)
PROCEDURE BruteForce (d: Matrix): INTEGER =
  VAR
    n := NUMBER (d^);
    perm := NEW (REF ARRAY OF INTEGER, n);
    used := NEW (REF ARRAY OF BOOLEAN, n);
    best := Infinity;

  PROCEDURE Extend (k, sofar: INTEGER) =
    BEGIN
      IF sofar >= best THEN RETURN END;
      IF k = n THEN
        best := MIN (best, sofar + d[perm[n - 1], 0]);
        RETURN
      END;
      FOR c := 1 TO n - 1 DO
        IF NOT used[c] THEN
          used[c] := TRUE;
          perm[k] := c;
          Extend (k + 1, sofar + d[perm[k - 1], c]);
          used[c] := FALSE
        END
      END
    END Extend;

  BEGIN
    FOR c := 0 TO n - 1 DO used[c] := FALSE END;
    perm[0] := 0;
    Extend (1, 0);
    RETURN best
  END BruteForce;

PROCEDURE Show (title: TEXT; d: Matrix; check: BOOLEAN) =
  VAR tour := NEW (REF ARRAY OF INTEGER, NUMBER (d^)); cost := Solve (d, tour^);
      sum := 0;
  BEGIN
    IO.Put (title & "\n  tour:");
    FOR i := 0 TO LAST (tour^) DO IO.Put (" " & Fmt.Int (tour[i])) END;
    IO.Put (" 0\n  cost: " & Fmt.Int (cost));
    FOR i := 0 TO LAST (tour^) DO
      INC (sum, d[tour[i], tour[(i + 1) MOD NUMBER (tour^)]])
    END;
    IF sum # cost THEN IO.Put (" (the tour costs " & Fmt.Int (sum) & "!)") END;
    IF check THEN IO.Put (", by trying every order: " & Fmt.Int (BruteForce (d))) END;
    IO.Put ("\n")
  END Show;

VAR
  small := NEW (Matrix, 4, 4);
  cities: Matrix;
  x, y: ARRAY [0 .. 15] OF INTEGER;
  seed := 17;

PROCEDURE Rand (n: INTEGER): INTEGER =
  BEGIN
    seed := (seed * 1103515245 + 12345) MOD 2147483648;
    RETURN seed DIV 65536 MOD n
  END Rand;

BEGIN
  small^ := ARRAY [0 .. 3] OF ARRAY [0 .. 3] OF INTEGER {
    ARRAY [0 .. 3] OF INTEGER {0, 10, 15, 20},
    ARRAY [0 .. 3] OF INTEGER {10, 0, 35, 25},
    ARRAY [0 .. 3] OF INTEGER {15, 35, 0, 30},
    ARRAY [0 .. 3] OF INTEGER {20, 25, 30, 0}};
  Show ("Four cities:", small, TRUE);

  (* cities on a grid, with the Manhattan distance; asymmetric by a toll *)
  FOR i := 0 TO 15 DO x[i] := Rand (100); y[i] := Rand (100) END;
  FOR n := 9 TO 16 BY 7 DO
    cities := NEW (Matrix, n, n);
    FOR i := 0 TO n - 1 DO
      FOR j := 0 TO n - 1 DO
        cities[i, j] := ABS (x[i] - x[j]) + ABS (y[i] - y[j]);
        IF i < j THEN INC (cities[i, j], 3) END
      END
    END;
    Show (Fmt.Int (n) & " cities on a grid:", cities, n < 10)
  END
END HeldKarp.
