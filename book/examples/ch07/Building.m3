(* Building a text piece by piece. *)

MODULE Building EXPORTS Main;

IMPORT IO, Fmt, Text, TextWr, Wr, Thread;

<*FATAL Wr.Failure, Thread.Alerted*>

PROCEDURE Squares (n: CARDINAL): TEXT =
  VAR wr := TextWr.New ();
  BEGIN
    FOR i := 1 TO n DO
      IF i > 1 THEN Wr.PutText (wr, ", ") END;
      Wr.PutText (wr, Fmt.Int (i * i));
    END;
    RETURN TextWr.ToText (wr);
  END Squares;

BEGIN
  IO.Put (Squares (10) & "\n");
  IO.Put (Fmt.F ("%s has %s characters\n", "Squares (1000)",
                 Fmt.Int (Text.Length (Squares (1000)))));
  IO.Put (Fmt.F ("[%-8s] [%8s] [%08s]\n", "left", "right", Fmt.Int (42)));
END Building.
