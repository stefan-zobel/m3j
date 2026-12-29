MODULE Main;

(* Each line shows a constant expression as the compiler folds it and the
   same expression computed from variables, and whether the two agree. *)

IMPORT IO, Fmt, Text;

CONST
  Inf = 1.0d308 * 10.0d0;
  NaN = Inf - Inf;
  RInf = 1.0e38 * 10.0e0;
  RNaN = RInf - RInf;

VAR
  n := NaN;  one := 1.0d0;  zero := 0.0d0;  mzero := -0.0d0;
  rn := RNaN;  rone := 1.0e0;

PROCEDURE B (name: TEXT;  folded, computed: BOOLEAN) =
  BEGIN
    IO.Put (name & " " & Fmt.Bool (folded) & " " & Fmt.Bool (computed));
    IF folded = computed THEN IO.Put (" same\n") ELSE IO.Put (" differs\n") END;
  END B;

PROCEDURE Show (x: LONGREAL): TEXT =
  BEGIN
    IF x # x THEN RETURN "NaN" END;
    IF x = 0.0d0 AND 1.0d0 / x < 0.0d0 THEN RETURN "-0" END;
    RETURN Fmt.LongReal (x);
  END Show;

PROCEDURE L (name: TEXT;  folded, computed: LONGREAL) =
  VAR f := Show (folded);  c := Show (computed);
  BEGIN
    IO.Put (name & " " & f & " " & c);
    IF Text.Equal (f, c) THEN IO.Put (" same\n") ELSE IO.Put (" differs\n") END;
  END L;

PROCEDURE R (name: TEXT;  folded, computed: REAL) =
  BEGIN
    L (name, FLOAT (folded, LONGREAL), FLOAT (computed, LONGREAL));
  END R;

BEGIN
  B ("NaN = NaN", NaN = NaN, n = n);
  B ("NaN # NaN", NaN # NaN, n # n);
  B ("NaN = 1", NaN = 1.0d0, n = one);
  B ("NaN # 1", NaN # 1.0d0, n # one);
  B ("NaN < 1", NaN < 1.0d0, n < one);
  B ("NaN <= 1", NaN <= 1.0d0, n <= one);
  B ("NaN > 1", NaN > 1.0d0, n > one);
  B ("NaN >= 1", NaN >= 1.0d0, n >= one);
  B ("1 < NaN", 1.0d0 < NaN, one < n);
  B ("1 >= NaN", 1.0d0 >= NaN, one >= n);
  B ("REAL NaN = NaN", RNaN = RNaN, rn = rn);
  B ("REAL NaN # NaN", RNaN # RNaN, rn # rn);
  B ("REAL NaN <= 1", RNaN <= 1.0e0, rn <= rone);
  B ("REAL NaN >= 1", RNaN >= 1.0e0, rn >= rone);
  B ("REAL NaN < 1", RNaN < 1.0e0, rn < rone);
  B ("REAL NaN > 1", RNaN > 1.0e0, rn > rone);
  B ("0 = -0", 0.0d0 = -0.0d0, zero = mzero);
  B ("0 < -0", 0.0d0 < -0.0d0, zero < mzero);

  IF NaN <= 1.0d0 THEN IO.Put ("IF NaN <= 1 taken\n")
  ELSE IO.Put ("IF NaN <= 1 not taken\n") END;
  IF NaN # NaN THEN IO.Put ("IF NaN # NaN taken\n")
  ELSE IO.Put ("IF NaN # NaN not taken\n") END;

  L ("MIN (NaN, 1)", MIN (NaN, 1.0d0), MIN (n, one));
  L ("MIN (1, NaN)", MIN (1.0d0, NaN), MIN (one, n));
  L ("MAX (NaN, 1)", MAX (NaN, 1.0d0), MAX (n, one));
  L ("MAX (1, NaN)", MAX (1.0d0, NaN), MAX (one, n));
  L ("MIN (0, -0)", MIN (0.0d0, -0.0d0), MIN (zero, mzero));
  L ("MIN (-0, 0)", MIN (-0.0d0, 0.0d0), MIN (mzero, zero));
  L ("MAX (0, -0)", MAX (0.0d0, -0.0d0), MAX (zero, mzero));
  L ("MAX (-0, 0)", MAX (-0.0d0, 0.0d0), MAX (mzero, zero));
  R ("REAL MIN (NaN, 1)", MIN (RNaN, 1.0e0), MIN (rn, rone));
  R ("REAL MAX (NaN, 1)", MAX (RNaN, 1.0e0), MAX (rn, rone));
  R ("REAL MAX (1, NaN)", MAX (1.0e0, RNaN), MAX (rone, rn));
END Main.
