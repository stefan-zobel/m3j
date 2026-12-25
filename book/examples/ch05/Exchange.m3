(* VAR parameters. *)

MODULE Exchange EXPORTS Main;

IMPORT IO, Fmt;

PROCEDURE Swap (VAR a, b: INTEGER) =
  VAR t := a;
  BEGIN
    a := b;
    b := t;
  END Swap;

PROCEDURE DivMod (x, y: INTEGER; VAR quotient, remainder: INTEGER) =
  BEGIN
    quotient := x DIV y;
    remainder := x MOD y;
  END DivMod;

VAR x := 1; y := 2; q, r: INTEGER;

BEGIN
  Swap (x, y);
  IO.Put ("x = " & Fmt.Int (x) & ", y = " & Fmt.Int (y) & "\n");
  DivMod (100, 7, q, r);
  IO.Put ("100 = 7 * " & Fmt.Int (q) & " + " & Fmt.Int (r) & "\n");
END Exchange.
