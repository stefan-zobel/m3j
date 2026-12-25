(* DIV and MOD with negative operands. *)

MODULE Division EXPORTS Main;

IMPORT IO, Fmt;

PROCEDURE Show (x, y: INTEGER) =
  BEGIN
    IO.Put (Fmt.Pad (Fmt.Int (x), 4) & Fmt.Pad (Fmt.Int (y), 4)
              & Fmt.Pad (Fmt.Int (x DIV y), 6)
              & Fmt.Pad (Fmt.Int (x MOD y), 6) & "\n");
  END Show;

BEGIN
  IO.Put ("   x   y   DIV   MOD\n");
  Show (7, 2);
  Show (-7, 2);
  Show (7, -2);
  Show (-7, -2);
END Division.
