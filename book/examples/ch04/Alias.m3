(* WITH names a variable, not only a value. *)

MODULE Alias EXPORTS Main;

IMPORT IO, Fmt;

VAR
  total := 10;
  copy := 0;

BEGIN
  WITH t = total DO
    INC (t, 5);                 (* changes total *)
    copy := t;
  END;
  WITH v = total + 1 DO
    copy := v;                  (* v is a value; it cannot be assigned *)
  END;
  IO.Put (Fmt.Int (total) & " " & Fmt.Int (copy) & "\n");
END Alias.
