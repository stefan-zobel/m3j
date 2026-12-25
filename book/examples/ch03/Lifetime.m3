(* A variable of a procedure lives for one call, one of a module for the
   whole program. *)

MODULE Lifetime EXPORTS Main;

IMPORT IO, Fmt;

VAR total := 0;                 (* a variable of the module *)

PROCEDURE Count () =
  VAR local := 0;               (* a variable of the procedure *)
  BEGIN
    INC (local);
    INC (total);
    IO.Put ("local = " & Fmt.Int (local) & ", total = " & Fmt.Int (total)
              & "\n");
  END Count;

BEGIN
  FOR i := 1 TO 3 DO Count () END;
END Lifetime.
