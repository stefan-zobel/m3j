(* Nested blocks and the scope of names. *)

MODULE Blocks EXPORTS Main;

IMPORT IO, Fmt;

VAR n := 1;

PROCEDURE Show (where: TEXT; value: INTEGER) =
  BEGIN
    IO.Put (where & ": " & Fmt.Int (value) & "\n");
  END Show;

PROCEDURE P () =
  VAR n := 2;                   (* hides the n of the module *)
  BEGIN
    Show ("in P", n);
    VAR n := 3;                 (* a block statement; hides the n of P *)
    BEGIN
      Show ("in the block", n);
    END;
    Show ("in P again", n);
  END P;

BEGIN
  P ();
  Show ("in the module", n);
  FOR n := 10 TO 11 DO          (* the FOR declares its own n *)
    Show ("in the FOR", n);
  END;
  Show ("after the FOR", n);
END Blocks.
