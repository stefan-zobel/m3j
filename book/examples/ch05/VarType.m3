(* The actual of a VAR parameter must have the type of the formal. *)

MODULE VarType EXPORTS Main;

IMPORT IO, Fmt;

PROCEDURE Double (VAR n: INTEGER) =
  BEGIN
    n := 2 * n;
  END Double;

VAR count: CARDINAL := 21;

BEGIN
  Double (count);
  IO.Put (Fmt.Int (count) & "\n");
END VarType.
