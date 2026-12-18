(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Matrix chain multiplication:
   https://rosettacode.org/wiki/Matrix_chain_multiplication *)

MODULE MatrixChain EXPORTS Main;

IMPORT IO, Fmt;

(* Matrix i has dims[i] rows and dims[i+1] columns. cost[i, j] is the least
   number of scalar multiplications for the product of matrices i .. j,
   split[i, j] where its last multiplication splits it. The order is shown
   with parentheses; the cost of the order is checked by a recursion that
   tries every split. *)

TYPE Matrix = REF ARRAY OF ARRAY OF INTEGER;

PROCEDURE Solve (READONLY dims: ARRAY OF INTEGER; VAR split: Matrix): INTEGER =
  VAR n := NUMBER (dims) - 1; cost := NEW (Matrix, n, n); c: INTEGER;
  BEGIN
    split := NEW (Matrix, n, n);
    FOR i := 0 TO n - 1 DO cost[i, i] := 0 END;
    FOR len := 2 TO n DO
      FOR i := 0 TO n - len DO
        WITH j = i + len - 1 DO
          cost[i, j] := LAST (INTEGER);
          FOR k := i TO j - 1 DO
            c := cost[i, k] + cost[k + 1, j] + dims[i] * dims[k + 1] * dims[j + 1];
            IF c < cost[i, j] THEN cost[i, j] := c; split[i, j] := k END
          END
        END
      END
    END;
    RETURN cost[0, n - 1]
  END Solve;

PROCEDURE Order (split: Matrix; i, j: INTEGER): TEXT =
  BEGIN
    IF i = j THEN RETURN "A" & Fmt.Int (i + 1) END;
    RETURN "(" & Order (split, i, split[i, j]) & Order (split, split[i, j] + 1, j) & ")"
  END Order;

PROCEDURE Recursive (READONLY dims: ARRAY OF INTEGER; i, j: INTEGER): INTEGER =
  VAR best := LAST (INTEGER);
  BEGIN
    IF i = j THEN RETURN 0 END;
    FOR k := i TO j - 1 DO
      best := MIN (best, Recursive (dims, i, k) + Recursive (dims, k + 1, j)
                           + dims[i] * dims[k + 1] * dims[j + 1])
    END;
    RETURN best
  END Recursive;

PROCEDURE Show (READONLY dims: ARRAY OF INTEGER) =
  VAR split: Matrix; cost := Solve (dims, split);
  BEGIN
    IO.Put ("dimensions:");
    FOR i := 0 TO LAST (dims) DO IO.Put (" " & Fmt.Int (dims[i])) END;
    IO.Put ("\n  order: " & Order (split, 0, LAST (dims) - 1) & "\n  cost:  "
              & Fmt.Int (cost));
    IF NUMBER (dims) <= 13 THEN
      IO.Put (", by trying every split: " & Fmt.Int (Recursive (dims, 0, LAST (dims) - 1)))
    END;
    IO.Put ("\n")
  END Show;

BEGIN
  Show (ARRAY OF INTEGER {5, 6, 3, 1});
  Show (ARRAY OF INTEGER {1, 5, 25, 30, 100, 70, 2, 1, 100, 250, 1, 1000, 2});
  Show (ARRAY OF INTEGER {1000, 1, 500, 12, 1, 700, 2500, 3, 2, 5, 14, 10});
  Show (ARRAY OF INTEGER {10, 30, 5, 60})
END MatrixChain.
