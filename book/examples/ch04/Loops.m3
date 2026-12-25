(* Variants of the FOR statement. *)

MODULE Loops EXPORTS Main;

IMPORT IO, Fmt;

TYPE Color = {Red, Green, Blue};

CONST ColorNames = ARRAY Color OF TEXT {"red", "green", "blue"};

VAR
  n := 3;
  none := 0;

BEGIN
  FOR i := 10 TO 0 BY -3 DO IO.Put (Fmt.Int (i) & " ") END;
  IO.Put ("\n");
  FOR c := 'a' TO 'e' DO IO.PutChar (c) END;
  IO.Put ("\n");
  FOR c := FIRST (Color) TO LAST (Color) DO
    IO.Put (ColorNames[c] & " ");
  END;
  IO.Put ("\n");
  FOR i := 1 TO none DO IO.Put ("never\n") END;
  FOR i := 1 TO n DO
    n := 10;                    (* does not change the number of steps *)
    IO.Put (Fmt.Int (i) & " ");
  END;
  IO.Put ("\n");
END Loops.
