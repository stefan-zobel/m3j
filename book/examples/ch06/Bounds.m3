(* An index outside the bounds of an array. *)

MODULE Bounds EXPORTS Main;

IMPORT IO, Fmt;

VAR
  squares: ARRAY [1 .. 10] OF INTEGER;
  sum := 0;

BEGIN
  FOR i := 1 TO 10 DO squares[i] := i * i END;
  FOR i := 0 TO 10 DO INC (sum, squares[i]) END;
  IO.Put (Fmt.Int (sum) & "\n");
END Bounds.
