(* A value outside of its subrange. *)

MODULE Range EXPORTS Main;

IMPORT IO, Fmt;

VAR
  day: [1 .. 31] := 30;
  n := 2;

BEGIN
  day := day + n;
  IO.Put (Fmt.Int (day) & "\n");
END Range.
