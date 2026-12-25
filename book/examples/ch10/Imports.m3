(* The forms of IMPORT. *)

MODULE Imports EXPORTS Main;

IMPORT IO;
IMPORT Text AS T;
FROM Fmt IMPORT Int, Pad;

VAR name := "Modula-3";

BEGIN
  IO.Put (Pad (Int (T.Length (name)), 4) & "\n");
END Imports.
