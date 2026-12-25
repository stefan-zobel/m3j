(* NARROW with the wrong type. *)

MODULE Narrow EXPORTS Main;

IMPORT IO, Fmt;

VAR r: REFANY := NEW (REF INTEGER);

BEGIN
  IO.Put (Fmt.Bool (ISTYPE (r, REF INTEGER)) & "\n");
  WITH c = NARROW (r, REF CHAR) DO
    c^ := 'x';
  END;
END Narrow.
