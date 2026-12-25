(* The towers of Hanoi: a recursive procedure. *)

MODULE Hanoi EXPORTS Main;

IMPORT IO, Fmt;

VAR moves := 0;

(* Move moves n discs from the peg from to the peg to, using the peg via. *)
PROCEDURE Move (n: CARDINAL; from, to, via: CHAR) =
  BEGIN
    IF n > 0 THEN
      Move (n - 1, from, via, to);
      INC (moves);
      IO.Put ("disc " & Fmt.Int (n) & ": " & Fmt.Char (from) & " -> "
                & Fmt.Char (to) & "\n");
      Move (n - 1, via, to, from);
    END;
  END Move;

BEGIN
  Move (3, 'A', 'C', 'B');
  IO.Put (Fmt.Int (moves) & " moves\n");
END Hanoi.
