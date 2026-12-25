(* An initial value is evaluated once for each variable it initializes. *)

MODULE Twice EXPORTS Main;

IMPORT IO, Fmt;

VAR calls := 0;

PROCEDURE Next (): INTEGER =
  BEGIN
    INC (calls);
    RETURN calls;
  END Next;

PROCEDURE Show () =
  VAR a, b := Next ();
  BEGIN
    IO.Put ("a = " & Fmt.Int (a) & ", b = " & Fmt.Int (b) & "\n");
  END Show;

BEGIN
  Show ();
  Show ();
END Twice.
