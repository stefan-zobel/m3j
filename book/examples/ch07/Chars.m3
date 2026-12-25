(* Classifying and converting characters with ASCII. *)

MODULE Chars EXPORTS Main;

IMPORT IO, Text, ASCII, TextWr, Wr, Thread;

<*FATAL Wr.Failure, Thread.Alerted*>

PROCEDURE Upper (t: TEXT): TEXT =
  VAR wr := TextWr.New ();
  BEGIN
    FOR i := 0 TO Text.Length (t) - 1 DO
      Wr.PutChar (wr, ASCII.Upper[Text.GetChar (t, i)]);
    END;
    RETURN TextWr.ToText (wr);
  END Upper;

(* IsPalindrome tells whether t reads the same backward, ignoring all
   characters but letters and digits, and the case of the letters. *)
PROCEDURE IsPalindrome (t: TEXT): BOOLEAN =
  VAR
    i := 0;
    j := Text.Length (t) - 1;
  BEGIN
    LOOP
      WHILE i < j AND NOT Text.GetChar (t, i) IN ASCII.AlphaNumerics DO
        INC (i);
      END;
      WHILE i < j AND NOT Text.GetChar (t, j) IN ASCII.AlphaNumerics DO
        DEC (j);
      END;
      IF i >= j THEN RETURN TRUE END;
      IF ASCII.Lower[Text.GetChar (t, i)] # ASCII.Lower[Text.GetChar (t, j)]
        THEN
        RETURN FALSE;
      END;
      INC (i);
      DEC (j);
    END;
  END IsPalindrome;

PROCEDURE Check (t: TEXT) =
  BEGIN
    IF IsPalindrome (t) THEN
      IO.Put ("palindrome:     " & t & "\n");
    ELSE
      IO.Put ("not palindrome: " & t & "\n");
    END;
  END Check;

BEGIN
  IO.Put (Upper ("Modula-3, 1989") & "\n");
  Check ("A man, a plan, a canal: Panama!");
  Check ("Was it a car or a cat I saw?");
  Check ("Modula-3");
END Chars.
