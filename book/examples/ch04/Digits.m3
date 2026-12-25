(* Counting the digits of a number with WHILE and with REPEAT. *)

MODULE Digits EXPORTS Main;

IMPORT IO, Fmt;

PROCEDURE WithWhile (n: CARDINAL): CARDINAL =
  VAR count := 0;
  BEGIN
    WHILE n > 0 DO
      n := n DIV 10;
      INC (count);
    END;
    RETURN count;
  END WithWhile;

PROCEDURE WithRepeat (n: CARDINAL): CARDINAL =
  VAR count := 0;
  BEGIN
    REPEAT
      n := n DIV 10;
      INC (count);
    UNTIL n = 0;
    RETURN count;
  END WithRepeat;

BEGIN
  FOR n := 0 TO 100 BY 25 DO
    IO.Put (Fmt.Pad (Fmt.Int (n), 3) & ": " & Fmt.Int (WithWhile (n)) & " "
              & Fmt.Int (WithRepeat (n)) & "\n");
  END;
END Digits.
