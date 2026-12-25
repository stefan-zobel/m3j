(* Counts the lines, words and characters of the standard input, like the
   Unix program wc.  A word is a sequence of characters other than blanks
   and tabs. *)

MODULE Wc EXPORTS Main;

IMPORT IO, Fmt, Text;

(* CountWords returns the number of words in the line s. *)
PROCEDURE CountWords (s: TEXT): INTEGER =
  VAR
    words := 0;
    inWord := FALSE;
  BEGIN
    FOR i := 0 TO Text.Length (s) - 1 DO
      WITH c = Text.GetChar (s, i) DO
        IF c = ' ' OR c = '\t' THEN
          inWord := FALSE;
        ELSIF NOT inWord THEN
          INC (words);
          inWord := TRUE;
        END;
      END;
    END;
    RETURN words;
  END CountWords;

VAR lines, words, chars := 0;

BEGIN
  TRY
    WHILE NOT IO.EOF () DO
      WITH line = IO.GetLine () DO
        INC (lines);
        INC (words, CountWords (line));
        INC (chars, Text.Length (line) + 1);   (* + 1 for the newline *)
      END;
    END;
  EXCEPT
    IO.Error => IO.Put ("the input cannot be read\n");
  END;
  IO.Put (Fmt.Int (lines) & " lines, " & Fmt.Int (words) & " words, "
            & Fmt.Int (chars) & " characters\n");
END Wc.
