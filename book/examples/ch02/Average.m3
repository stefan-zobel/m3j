(* The average of a few integers: an error. *)

MODULE Average EXPORTS Main;

IMPORT IO, Fmt;

VAR sum := 3 + 4 + 6;

BEGIN
  IO.Put (Fmt.Real (sum / 3.0) & "\n");
END Average.
