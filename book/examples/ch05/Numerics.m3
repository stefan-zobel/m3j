(* Roots and integrals of functions that are given as procedures. *)

MODULE Numerics EXPORTS Main;

IMPORT IO, Fmt, Math;

TYPE Function = PROCEDURE (x: LONGREAL): LONGREAL;

CONST Tolerance = 1.0D-12;

(* Root returns a root of f between lo and hi, by bisection.  f (lo) and
   f (hi) must not have the same sign. *)
PROCEDURE Root (f: Function; lo, hi: LONGREAL): LONGREAL =
  VAR fLo := f (lo);
  BEGIN
    <* ASSERT fLo * f (hi) <= 0.0D0 *>
    WHILE hi - lo > Tolerance DO
      WITH mid = (lo + hi) / 2.0D0,
           fMid = f (mid) DO
        IF (fMid < 0.0D0) = (fLo < 0.0D0) THEN
          lo := mid;
          fLo := fMid;
        ELSE
          hi := mid;
        END;
      END;
    END;
    RETURN (lo + hi) / 2.0D0;
  END Root;

(* Solve returns an x between lo and hi with f (x) = y. *)
PROCEDURE Solve (f: Function; y, lo, hi: LONGREAL): LONGREAL =

  PROCEDURE Difference (x: LONGREAL): LONGREAL =
    BEGIN
      RETURN f (x) - y;
    END Difference;

  BEGIN
    RETURN Root (Difference, lo, hi);
  END Solve;

(* Integral returns the integral of f from a to b, by Simpson's rule with
   n intervals; n must be even. *)
PROCEDURE Integral (f: Function; a, b: LONGREAL; n: CARDINAL := 1000)
  : LONGREAL =
  VAR
    h := (b - a) / FLOAT (n, LONGREAL);
    sum := f (a) + f (b);
  BEGIN
    <* ASSERT n MOD 2 = 0 *>
    FOR i := 1 TO n - 1 DO
      WITH x = a + FLOAT (i, LONGREAL) * h DO
        IF i MOD 2 = 1 THEN
          sum := sum + 4.0D0 * f (x);
        ELSE
          sum := sum + 2.0D0 * f (x);
        END;
      END;
    END;
    RETURN sum * h / 3.0D0;
  END Integral;

PROCEDURE CosMinusX (x: LONGREAL): LONGREAL =
  BEGIN
    RETURN Math.cos (x) - x;
  END CosMinusX;

PROCEDURE Square (x: LONGREAL): LONGREAL =
  BEGIN
    RETURN x * x;
  END Square;

(* Normal is the density of the standard normal distribution. *)
PROCEDURE Normal (x: LONGREAL): LONGREAL =
  BEGIN
    RETURN Math.exp (-x * x / 2.0D0) / Math.sqrt (2.0D0 * Math.Pi);
  END Normal;

(* Cumulative is its distribution function, the integral of Normal from
   minus infinity to x. *)
PROCEDURE Cumulative (x: LONGREAL): LONGREAL =
  BEGIN
    RETURN 0.5D0 + Integral (Normal, 0.0D0, x);
  END Cumulative;

PROCEDURE Show (what: TEXT; x: LONGREAL) =
  BEGIN
    IO.Put (Fmt.Pad (what, 30, align := Fmt.Align.Left)
              & Fmt.LongReal (x, Fmt.Style.Fix, 8) & "\n");
  END Show;

BEGIN
  Show ("x with cos x = x", Root (CosMinusX, 0.0D0, 1.0D0));
  Show ("square root of 2", Solve (Square, 2.0D0, 0.0D0, 2.0D0));
  Show ("integral of sin from 0 to pi", Integral (Math.sin, 0.0D0, Math.Pi));
  Show ("P(-1 < Z < 1)", Integral (Normal, -1.0D0, 1.0D0));
  Show ("x with P(Z < x) = 0.975", Solve (Cumulative, 0.975D0, 0.0D0, 5.0D0));
END Numerics.
