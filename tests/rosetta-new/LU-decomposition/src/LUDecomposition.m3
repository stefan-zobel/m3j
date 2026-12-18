(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task LU decomposition: https://rosettacode.org/wiki/LU_decomposition *)

MODULE LUDecomposition EXPORTS Main;

IMPORT IO, Fmt;

(* PA = LU by Doolittle's method with partial pivoting: for every column the
   row with the greatest element (in absolute value) at or below the
   diagonal is swapped up, which the permutation matrix P records. L has
   ones on its diagonal. The product LU is compared with PA. *)

TYPE Matrix = REF ARRAY OF ARRAY OF LONGREAL;

PROCEDURE New (n: CARDINAL): Matrix =
  VAR m := NEW (Matrix, n, n);
  BEGIN
    FOR i := 0 TO n - 1 DO FOR j := 0 TO n - 1 DO m[i, j] := 0.0D0 END END;
    RETURN m
  END New;

PROCEDURE Mul (a, b: Matrix): Matrix =
  VAR n := NUMBER (a^); c := New (n);
  BEGIN
    FOR i := 0 TO n - 1 DO
      FOR j := 0 TO n - 1 DO
        FOR k := 0 TO n - 1 DO c[i, j] := c[i, j] + a[i, k] * b[k, j] END
      END
    END;
    RETURN c
  END Mul;

PROCEDURE Decompose (a: Matrix; VAR l, u, p: Matrix) =
  VAR
    n := NUMBER (a^);
    perm := NEW (REF ARRAY OF INTEGER, n);
    w := New (n);
    best, t: INTEGER;
    row: ARRAY [0 .. 15] OF LONGREAL;
  BEGIN
    w^ := a^;
    FOR i := 0 TO n - 1 DO perm[i] := i END;
    FOR k := 0 TO n - 1 DO
      best := k;
      FOR i := k + 1 TO n - 1 DO
        IF ABS (w[i, k]) > ABS (w[best, k]) THEN best := i END
      END;
      IF best # k THEN
        SUBARRAY (row, 0, n) := w[k];
        w[k] := w[best];
        w[best] := SUBARRAY (row, 0, n);
        t := perm[k]; perm[k] := perm[best]; perm[best] := t
      END;
      FOR i := k + 1 TO n - 1 DO
        w[i, k] := w[i, k] / w[k, k];          (* the factor, kept for L *)
        FOR j := k + 1 TO n - 1 DO w[i, j] := w[i, j] - w[i, k] * w[k, j] END
      END
    END;
    l := New (n);
    u := New (n);
    p := New (n);
    FOR i := 0 TO n - 1 DO
      p[i, perm[i]] := 1.0D0;
      FOR j := 0 TO n - 1 DO
        IF j < i THEN l[i, j] := w[i, j]
        ELSE
          u[i, j] := w[i, j];
          IF i = j THEN l[i, j] := 1.0D0 END
        END
      END
    END
  END Decompose;

PROCEDURE Show (name: TEXT; m: Matrix) =
  BEGIN
    IO.Put (name & "\n");
    FOR i := 0 TO LAST (m^) DO
      FOR j := 0 TO LAST (m[0]) DO
        IO.Put (Fmt.Pad (Fmt.LongReal (m[i, j] + 0.0D0, Fmt.Style.Fix, 5), 11))
      END;
      IO.Put ("\n")
    END
  END Show;

PROCEDURE Demo (a: Matrix) =
  VAR l, u, p, pa, lu: Matrix; err := 0.0D0;
  BEGIN
    Decompose (a, l, u, p);
    Show ("A", a);
    Show ("L", l);
    Show ("U", u);
    Show ("P", p);
    pa := Mul (p, a);
    lu := Mul (l, u);
    FOR i := 0 TO LAST (a^) DO
      FOR j := 0 TO LAST (a^) DO err := MAX (err, ABS (pa[i, j] - lu[i, j])) END
    END;
    IO.Put ("LU = PA to within 1e-12: " & Fmt.Bool (err < 1.0D-12) & "\n\n")
  END Demo;

PROCEDURE M (READONLY rows: ARRAY OF ARRAY OF LONGREAL): Matrix =
  VAR m := New (NUMBER (rows));
  BEGIN
    m^ := rows;
    RETURN m
  END M;

BEGIN
  Demo (M (ARRAY OF ARRAY OF LONGREAL {
    ARRAY OF LONGREAL {1.0D0, 3.0D0, 5.0D0},
    ARRAY OF LONGREAL {2.0D0, 4.0D0, 7.0D0},
    ARRAY OF LONGREAL {1.0D0, 1.0D0, 0.0D0}}));
  Demo (M (ARRAY OF ARRAY OF LONGREAL {
    ARRAY OF LONGREAL {11.0D0, 9.0D0, 24.0D0, 2.0D0},
    ARRAY OF LONGREAL {1.0D0, 5.0D0, 2.0D0, 6.0D0},
    ARRAY OF LONGREAL {3.0D0, 17.0D0, 18.0D0, 1.0D0},
    ARRAY OF LONGREAL {2.0D0, 5.0D0, 7.0D0, 1.0D0}}))
END LUDecomposition.
