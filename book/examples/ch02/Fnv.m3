(* The 64-bit FNV-1a hash of a few texts, computed with Word. *)

MODULE Fnv EXPORTS Main;

IMPORT IO, Fmt, Text, Word;

CONST
  Offset = 16_CBF29CE484222325;
  Prime = 16_100000001B3;

PROCEDURE Hash (t: TEXT): Word.T =
  VAR h := Offset;
  BEGIN
    FOR i := 0 TO Text.Length (t) - 1 DO
      h := Word.Xor (h, ORD (Text.GetChar (t, i)));
      h := Word.Times (h, Prime);
    END;
    RETURN h;
  END Hash;

PROCEDURE Show (t: TEXT) =
  VAR h := Hash (t);
  BEGIN
    IO.Put (Fmt.Pad (Fmt.Unsigned (h), 16, '0') & "  "
              & Fmt.Pad (Fmt.Int (h), 21) & "  \"" & t & "\"\n");
  END Show;

BEGIN
  IO.Put ("Offset = " & Fmt.Int (Offset) & "\n");
  Show ("");
  Show ("a");
  Show ("hello");
  Show ("Modula-3");
END Fnv.
