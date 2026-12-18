(* RegEx.Execute from each start in a text, with the default length and
   with a given one. The default length, LAST (CARDINAL), added to a start
   after the first character overflowed (a range error in cm3). *)

MODULE Main;

IMPORT IO, Fmt, RegEx;

PROCEDURE Find (pat: RegEx.Pattern; t: TEXT; start: CARDINAL;
                len: CARDINAL := LAST (CARDINAL)) =
  BEGIN
    IO.Put (Fmt.Int (RegEx.Execute (pat, t, start, len)) & " ");
  END Find;

VAR b, bc: RegEx.Pattern;

BEGIN
  TRY
    b := RegEx.Compile ("b");
    bc := RegEx.Compile ("bc$");
  EXCEPT
    RegEx.Error (msg) => IO.Put ("error " & msg & "\n");
  END;
  FOR s := 0 TO 4 DO Find (b, "abcb", s) END;
  IO.Put ("\n");
  Find (b, "abcb", 1, 1);
  Find (b, "abcb", 2, 1);
  Find (b, "abcb", 2, 2);
  Find (bc, "abcbc", 2);
  Find (bc, "abcbc", 3, 1);
  IO.Put ("\n");
END Main.
