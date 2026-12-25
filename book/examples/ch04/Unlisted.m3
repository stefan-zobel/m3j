(* A CASE statement without a label for the value and without ELSE. *)

MODULE Unlisted EXPORTS Main;

IMPORT IO;

PROCEDURE Describe (n: INTEGER) =
  BEGIN
    CASE n OF
    | 0 => IO.Put ("none\n");
    | 1 => IO.Put ("one\n");
    | 2 .. 9 => IO.Put ("a few\n");
    END;
  END Describe;

BEGIN
  Describe (1);
  Describe (5);
  Describe (12);
END Unlisted.
