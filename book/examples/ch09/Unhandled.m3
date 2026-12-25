(* An exception that nobody handles. *)

MODULE Unhandled EXPORTS Main;

IMPORT IO, Fmt;

EXCEPTION Negative;

PROCEDURE Root (n: INTEGER): INTEGER RAISES {Negative} =
  VAR r := 0;
  BEGIN
    IF n < 0 THEN RAISE Negative END;
    WHILE (r + 1) * (r + 1) <= n DO INC (r) END;
    RETURN r;
  END Root;

BEGIN
  IO.Put (Fmt.Int (Root (50)) & "\n");
  IO.Put (Fmt.Int (Root (-50)) & "\n");
END Unhandled.
