(* IO.Put takes a text, and an integer is not one. *)

MODULE Mixed EXPORTS Main;

IMPORT IO;

BEGIN
  FOR n := 1 TO 3 DO
    IO.Put (n * n);
  END;
END Mixed.
