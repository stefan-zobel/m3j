(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Strassen's algorithm:
   https://rosettacode.org/wiki/Strassen%27s_algorithm *)

MODULE Strassen EXPORTS Main;

IMPORT IO, Fmt, Word;

(* Strassen's algorithm multiplies two n x n matrices (n a power of 2) with
   seven products of half size instead of eight; below a small size the
   ordinary product is used. The results are compared with the ordinary
   product. Values within 1e-9 of 0 are shown as 0. *)

TYPE Matrix = REF ARRAY OF ARRAY OF LONGREAL;

CONST Leaf = 4;

PROCEDURE New (n: CARDINAL): Matrix =
  VAR m := NEW (Matrix, n, n);
  BEGIN
    FOR i := 0 TO n - 1 DO FOR j := 0 TO n - 1 DO m[i, j] := 0.0D0 END END;
    RETURN m
  END New;

PROCEDURE Plain (a, b: Matrix): Matrix =
  VAR n := NUMBER (a^); c := New (n);
  BEGIN
    FOR i := 0 TO n - 1 DO
      FOR k := 0 TO n - 1 DO
        FOR j := 0 TO n - 1 DO c[i, j] := c[i, j] + a[i, k] * b[k, j] END
      END
    END;
    RETURN c
  END Plain;

PROCEDURE Add (a, b: Matrix; sign: LONGREAL): Matrix =
  VAR n := NUMBER (a^); c := New (n);
  BEGIN
    FOR i := 0 TO n - 1 DO
      FOR j := 0 TO n - 1 DO c[i, j] := a[i, j] + sign * b[i, j] END
    END;
    RETURN c
  END Add;

(* The quarter (qi, qj) of m. *)
PROCEDURE Part (m: Matrix; qi, qj: [0 .. 1]): Matrix =
  VAR h := NUMBER (m^) DIV 2; c := New (h);
  BEGIN
    FOR i := 0 TO h - 1 DO
      FOR j := 0 TO h - 1 DO c[i, j] := m[qi * h + i, qj * h + j] END
    END;
    RETURN c
  END Part;

PROCEDURE Put (m, part: Matrix; qi, qj: [0 .. 1]) =
  VAR h := NUMBER (part^);
  BEGIN
    FOR i := 0 TO h - 1 DO
      FOR j := 0 TO h - 1 DO m[qi * h + i, qj * h + j] := part[i, j] END
    END
  END Put;

PROCEDURE Mul (a, b: Matrix): Matrix =
  VAR
    n := NUMBER (a^);
    a11, a12, a21, a22, b11, b12, b21, b22, m1, m2, m3, m4, m5, m6, m7, c: Matrix;
  BEGIN
    IF n <= Leaf THEN RETURN Plain (a, b) END;
    a11 := Part (a, 0, 0); a12 := Part (a, 0, 1); a21 := Part (a, 1, 0); a22 := Part (a, 1, 1);
    b11 := Part (b, 0, 0); b12 := Part (b, 0, 1); b21 := Part (b, 1, 0); b22 := Part (b, 1, 1);
    m1 := Mul (Add (a11, a22, 1.0D0), Add (b11, b22, 1.0D0));
    m2 := Mul (Add (a21, a22, 1.0D0), b11);
    m3 := Mul (a11, Add (b12, b22, -1.0D0));
    m4 := Mul (a22, Add (b21, b11, -1.0D0));
    m5 := Mul (Add (a11, a12, 1.0D0), b22);
    m6 := Mul (Add (a21, a11, -1.0D0), Add (b11, b12, 1.0D0));
    m7 := Mul (Add (a12, a22, -1.0D0), Add (b21, b22, 1.0D0));
    c := New (n);
    Put (c, Add (Add (m1, m4, 1.0D0), Add (m7, m5, -1.0D0), 1.0D0), 0, 0);
    Put (c, Add (m3, m5, 1.0D0), 0, 1);
    Put (c, Add (m2, m4, 1.0D0), 1, 0);
    Put (c, Add (Add (m1, m2, -1.0D0), Add (m3, m6, 1.0D0), 1.0D0), 1, 1);
    RETURN c
  END Mul;

(* Strassen without a leaf of the ordinary product: all the way down. *)
PROCEDURE MulAll (a, b: Matrix): Matrix =
  VAR c: Matrix;
  BEGIN
    IF NUMBER (a^) = 1 THEN
      c := New (1);
      c[0, 0] := a[0, 0] * b[0, 0];
      RETURN c
    END;
    WITH a11 = Part (a, 0, 0), a12 = Part (a, 0, 1), a21 = Part (a, 1, 0), a22 = Part (a, 1, 1),
         b11 = Part (b, 0, 0), b12 = Part (b, 0, 1), b21 = Part (b, 1, 0), b22 = Part (b, 1, 1),
         m1 = MulAll (Add (a11, a22, 1.0D0), Add (b11, b22, 1.0D0)),
         m2 = MulAll (Add (a21, a22, 1.0D0), b11),
         m3 = MulAll (a11, Add (b12, b22, -1.0D0)),
         m4 = MulAll (a22, Add (b21, b11, -1.0D0)),
         m5 = MulAll (Add (a11, a12, 1.0D0), b22),
         m6 = MulAll (Add (a21, a11, -1.0D0), Add (b11, b12, 1.0D0)),
         m7 = MulAll (Add (a12, a22, -1.0D0), Add (b21, b22, 1.0D0)) DO
      c := New (NUMBER (a^));
      Put (c, Add (Add (m1, m4, 1.0D0), Add (m7, m5, -1.0D0), 1.0D0), 0, 0);
      Put (c, Add (m3, m5, 1.0D0), 0, 1);
      Put (c, Add (m2, m4, 1.0D0), 1, 0);
      Put (c, Add (Add (m1, m2, -1.0D0), Add (m3, m6, 1.0D0), 1.0D0), 1, 1);
      RETURN c
    END
  END MulAll;

PROCEDURE Show (m: Matrix) =
  VAR x: LONGREAL;
  BEGIN
    FOR i := 0 TO LAST (m^) DO
      FOR j := 0 TO LAST (m[0]) DO
        x := m[i, j];
        IF ABS (x) < 1.0D-9 THEN x := 0.0D0 END;
        IO.Put (Fmt.Pad (Fmt.LongReal (x, Fmt.Style.Fix, 4), 12))
      END;
      IO.Put ("\n")
    END
  END Show;

PROCEDURE MaxDiff (a, b: Matrix): LONGREAL =
  VAR d := 0.0D0;
  BEGIN
    FOR i := 0 TO LAST (a^) DO
      FOR j := 0 TO LAST (a[0]) DO d := MAX (d, ABS (a[i, j] - b[i, j])) END
    END;
    RETURN d
  END MaxDiff;

PROCEDURE M (READONLY rows: ARRAY OF ARRAY OF LONGREAL): Matrix =
  VAR m := New (NUMBER (rows));
  BEGIN
    m^ := rows;
    RETURN m
  END M;

PROCEDURE Demo (title: TEXT; a, b: Matrix) =
  VAR s := MulAll (a, b);
  BEGIN
    IO.Put (title & "\n");
    Show (s);
    IO.Put ("  as the ordinary product, to within 1e-9: "
              & Fmt.Bool (MaxDiff (s, Plain (a, b)) < 1.0D-9) & "\n\n")
  END Demo;

VAR
  seed: Word.T := 9;
  x, y: Matrix;

PROCEDURE Rand (): LONGREAL =
  BEGIN
    seed := Word.Plus (Word.Times (seed, 6364136223846793005), 1442695040888963407);
    RETURN FLOAT (Word.RightShift (seed, 54), LONGREAL) - 512.0D0
  END Rand;

BEGIN
  Demo ("A * B:",
        M (ARRAY OF ARRAY OF LONGREAL {ARRAY OF LONGREAL {1.0D0, 2.0D0},
                                       ARRAY OF LONGREAL {3.0D0, 4.0D0}}),
        M (ARRAY OF ARRAY OF LONGREAL {ARRAY OF LONGREAL {5.0D0, 6.0D0},
                                       ARRAY OF LONGREAL {7.0D0, 8.0D0}}));
  Demo ("C * D:",
        M (ARRAY OF ARRAY OF LONGREAL {
          ARRAY OF LONGREAL {1.0D0, 1.0D0, 1.0D0, 1.0D0},
          ARRAY OF LONGREAL {2.0D0, 4.0D0, 8.0D0, 16.0D0},
          ARRAY OF LONGREAL {3.0D0, 9.0D0, 27.0D0, 81.0D0},
          ARRAY OF LONGREAL {4.0D0, 16.0D0, 64.0D0, 256.0D0}}),
        M (ARRAY OF ARRAY OF LONGREAL {
          ARRAY OF LONGREAL {4.0D0, -3.0D0, 4.0D0 / 3.0D0, -1.0D0 / 4.0D0},
          ARRAY OF LONGREAL {-13.0D0 / 3.0D0, 19.0D0 / 4.0D0, -7.0D0 / 3.0D0, 11.0D0 / 24.0D0},
          ARRAY OF LONGREAL {3.0D0 / 2.0D0, -2.0D0, 7.0D0 / 6.0D0, -1.0D0 / 4.0D0},
          ARRAY OF LONGREAL {-1.0D0 / 6.0D0, 1.0D0 / 4.0D0, -1.0D0 / 6.0D0, 1.0D0 / 24.0D0}}));
  Demo ("E * F:",
        M (ARRAY OF ARRAY OF LONGREAL {
          ARRAY OF LONGREAL {1.0D0, 2.0D0, 3.0D0, 4.0D0},
          ARRAY OF LONGREAL {5.0D0, 6.0D0, 7.0D0, 8.0D0},
          ARRAY OF LONGREAL {9.0D0, 10.0D0, 11.0D0, 12.0D0},
          ARRAY OF LONGREAL {13.0D0, 14.0D0, 15.0D0, 16.0D0}}),
        M (ARRAY OF ARRAY OF LONGREAL {
          ARRAY OF LONGREAL {1.0D0, 0.0D0, 0.0D0, 0.0D0},
          ARRAY OF LONGREAL {0.0D0, 1.0D0, 0.0D0, 0.0D0},
          ARRAY OF LONGREAL {0.0D0, 0.0D0, 1.0D0, 0.0D0},
          ARRAY OF LONGREAL {0.0D0, 0.0D0, 0.0D0, 1.0D0}}));

  (* random integer matrices of 128 x 128: the products are exact *)
  x := New (128);
  y := New (128);
  FOR i := 0 TO 127 DO
    FOR j := 0 TO 127 DO x[i, j] := Rand (); y[i, j] := Rand () END
  END;
  IO.Put ("two random integer matrices of 128 x 128: the same product by Strassen: "
            & Fmt.Bool (MaxDiff (Mul (x, y), Plain (x, y)) = 0.0D0) & "\n")
END Strassen.
