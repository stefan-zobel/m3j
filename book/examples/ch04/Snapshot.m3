(* WITH does not take a copy of a variable. *)

MODULE Snapshot EXPORTS Main;

IMPORT IO, Fmt;

VAR pos := 10;

BEGIN
  WITH start = pos DO
    INC (pos, 5);
    IO.Put ("moved by " & Fmt.Int (pos - start) & "\n");
  END;
END Snapshot.
