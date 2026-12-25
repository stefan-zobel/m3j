(* = compares references, not contents. *)

MODULE Identity EXPORTS Main;

IMPORT IO, Fmt, Text;

VAR
  answer := "yes";
  first := "y";
  input := first & "es";

BEGIN
  IO.Put ("= says " & Fmt.Bool (input = answer) & ", Text.Equal says "
            & Fmt.Bool (Text.Equal (input, answer)) & "\n");
END Identity.
