(* The four conversions from reals to integers. *)

MODULE Rounding EXPORTS Main;

IMPORT IO, Fmt;

PROCEDURE Show (x: REAL) =
  BEGIN
    IO.Put (Fmt.Pad (Fmt.Real (x, Fmt.Style.Fix, 1), 6)
              & Fmt.Pad (Fmt.Int (TRUNC (x)), 7)
              & Fmt.Pad (Fmt.Int (FLOOR (x)), 7)
              & Fmt.Pad (Fmt.Int (CEILING (x)), 9)
              & Fmt.Pad (Fmt.Int (ROUND (x)), 7) & "\n");
  END Show;

BEGIN
  IO.Put ("     x  TRUNC  FLOOR  CEILING  ROUND\n");
  Show (2.3);
  Show (2.7);
  Show (-2.3);
  Show (-2.7);
END Rounding.
