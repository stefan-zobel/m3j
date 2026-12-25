(* A nested procedure cannot be assigned to a variable. *)

MODULE Escape EXPORTS Main;

IMPORT IO, Fmt;

TYPE Counter = PROCEDURE (): INTEGER;

PROCEDURE MakeCounter (): Counter =
  VAR count := 0;

  PROCEDURE Next (): INTEGER =
    BEGIN
      INC (count);
      RETURN count;
    END Next;

  BEGIN
    RETURN Next;
  END MakeCounter;

VAR c := MakeCounter ();

BEGIN
  IO.Put (Fmt.Int (c ()) & "\n");
END Escape.
