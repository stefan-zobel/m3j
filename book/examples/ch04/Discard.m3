(* Calling a procedure that returns a value, as a statement. *)

MODULE Discard EXPORTS Main;

IMPORT IO, Text;

VAR t := "Modula-3";

BEGIN
  Text.Length (t);
  IO.Put (t & "\n");
END Discard.
