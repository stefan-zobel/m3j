(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Fast Fourier transform:
   https://rosettacode.org/wiki/Fast_Fourier_transform *)

MODULE FFT EXPORTS Main;

IMPORT IO, Fmt, Math;

(* The iterative radix-2 Cooley-Tukey transform: the input is put in
   bit-reversed order, then butterflies of growing size combine it. The
   inverse transform conjugates the twiddle factors and divides by n. The
   results are shown to 4 decimals, with values below 1e-9 shown as 0 (the
   last bits of sin and cos may differ between libraries). A convolution of
   two polynomials by the transform is checked against the direct one. *)

TYPE
  Complex = RECORD re, im: LONGREAL END;
  Vector = REF ARRAY OF Complex;

PROCEDURE Mul (READONLY a, b: Complex): Complex =
  BEGIN
    RETURN Complex {a.re * b.re - a.im * b.im, a.re * b.im + a.im * b.re}
  END Mul;

PROCEDURE Transform (v: Vector; inverse: BOOLEAN) =
  VAR
    n := NUMBER (v^);
    j := 0;
    bit: INTEGER;
    t, u, w, wn: Complex;
    angle: LONGREAL;
    len := 2;
  BEGIN
    FOR i := 1 TO n - 1 DO           (* the bit-reversal permutation *)
      bit := n DIV 2;
      WHILE j >= bit AND bit > 0 DO DEC (j, bit); bit := bit DIV 2 END;
      INC (j, bit);
      IF i < j THEN t := v[i]; v[i] := v[j]; v[j] := t END
    END;
    WHILE len <= n DO
      angle := 2.0D0 * Math.Pi / FLOAT (len, LONGREAL);
      IF NOT inverse THEN angle := -angle END;
      wn := Complex {Math.cos (angle), Math.sin (angle)};
      FOR start := 0 TO n - 1 BY len DO
        w := Complex {1.0D0, 0.0D0};
        FOR k := 0 TO len DIV 2 - 1 DO
          u := v[start + k];
          t := Mul (w, v[start + k + len DIV 2]);
          v[start + k] := Complex {u.re + t.re, u.im + t.im};
          v[start + k + len DIV 2] := Complex {u.re - t.re, u.im - t.im};
          w := Mul (w, wn)
        END
      END;
      len := 2 * len
    END;
    IF inverse THEN
      FOR i := 0 TO n - 1 DO
        v[i].re := v[i].re / FLOAT (n, LONGREAL);
        v[i].im := v[i].im / FLOAT (n, LONGREAL)
      END
    END
  END Transform;

PROCEDURE F (x: LONGREAL): TEXT =
  BEGIN
    IF ABS (x) < 1.0D-9 THEN x := 0.0D0 END;
    RETURN Fmt.Pad (Fmt.LongReal (x, Fmt.Style.Fix, 4), 8)
  END F;

PROCEDURE Show (title: TEXT; v: Vector) =
  BEGIN
    IO.Put (title & "\n");
    FOR i := 0 TO LAST (v^) DO
      IO.Put ("  " & F (v[i].re) & " " & F (v[i].im) & "i\n")
    END
  END Show;

VAR
  v := NEW (Vector, 8);
  a := ARRAY [0 .. 3] OF INTEGER {3, 2, 0, 5};        (* 3 + 2x + 5x^3 *)
  b := ARRAY [0 .. 3] OF INTEGER {1, 0, 4, 1};        (* 1 + 4x^2 + x^3 *)
  fa, fb: Vector;
  direct: ARRAY [0 .. 7] OF INTEGER;
  ok := TRUE;

BEGIN
  FOR i := 0 TO 7 DO
    IF i < 4 THEN v[i] := Complex {1.0D0, 0.0D0} ELSE v[i] := Complex {0.0D0, 0.0D0} END
  END;
  Transform (v, FALSE);
  Show ("The transform of 1 1 1 1 0 0 0 0:", v);
  Transform (v, TRUE);
  Show ("and back:", v);

  (* the product of two polynomials by pointwise multiplication *)
  fa := NEW (Vector, 8);
  fb := NEW (Vector, 8);
  FOR i := 0 TO 7 DO
    fa[i] := Complex {0.0D0, 0.0D0};
    fb[i] := Complex {0.0D0, 0.0D0};
    direct[i] := 0
  END;
  FOR i := 0 TO 3 DO
    fa[i].re := FLOAT (a[i], LONGREAL);
    fb[i].re := FLOAT (b[i], LONGREAL);
    FOR j := 0 TO 3 DO INC (direct[i + j], a[i] * b[j]) END
  END;
  Transform (fa, FALSE);
  Transform (fb, FALSE);
  FOR i := 0 TO 7 DO fa[i] := Mul (fa[i], fb[i]) END;
  Transform (fa, TRUE);
  IO.Put ("(3 + 2x + 5x^3) * (1 + 4x^2 + x^3) by the transform:");
  FOR i := 0 TO 6 DO
    WITH c = ROUND (fa[i].re) DO
      IO.Put (" " & Fmt.Int (c));
      IF c # direct[i] THEN ok := FALSE END
    END
  END;
  IO.Put ("\n  the same as multiplied directly: " & Fmt.Bool (ok) & "\n")
END FFT.
