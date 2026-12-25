(* A table of the squares and cubes of the numbers from 1 to 10. *)

MODULE Squares EXPORTS Main;

IMPORT IO, Fmt;

BEGIN
  FOR n := 1 TO 10 DO
    IO.Put (Fmt.Pad (Fmt.Int (n), 4) & Fmt.Pad (Fmt.Int (n * n), 6)
              & Fmt.Pad (Fmt.Int (n * n * n), 8) & "\n");
  END;
END Squares.
