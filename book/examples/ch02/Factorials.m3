(* Factorials, until they no longer fit into an INTEGER. *)

MODULE Factorials EXPORTS Main;

IMPORT IO, Fmt;

VAR f := 1;

BEGIN
  FOR n := 1 TO 22 DO
    f := f * n;
    IF n >= 19 THEN
      IO.Put (Fmt.Int (n) & "! = " & Fmt.Int (f) & "\n");
    END;
  END;
END Factorials.
