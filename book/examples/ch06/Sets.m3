(* Sets of characters and of an enumeration. *)

MODULE Sets EXPORTS Main;

IMPORT IO, Fmt, Text;

TYPE
  Chars = SET OF CHAR;
  Day = {Mon, Tue, Wed, Thu, Fri, Sat, Sun};
  Days = SET OF Day;

CONST
  Letters = Chars {'a' .. 'z', 'A' .. 'Z'};
  Vowels = Chars {'a', 'e', 'i', 'o', 'u', 'A', 'E', 'I', 'O', 'U'};
  Consonants = Letters - Vowels;
  DayNames = ARRAY Day OF TEXT {"Mon", "Tue", "Wed", "Thu", "Fri", "Sat",
                                "Sun"};

PROCEDURE DaysText (s: Days): TEXT =
  VAR t := "{";
  BEGIN
    FOR d := FIRST (Day) TO LAST (Day) DO
      IF d IN s THEN
        IF Text.Length (t) > 1 THEN t := t & " " END;
        t := t & DayNames[d];
      END;
    END;
    RETURN t & "}";
  END DaysText;

VAR
  vowels, consonants := 0;
  text := "Programming in Modula-3";
  alice := Days {Day.Mon, Day.Wed, Day.Fri};
  bob := Days {Day.Wed .. Day.Sat};

BEGIN
  FOR i := 0 TO Text.Length (text) - 1 DO
    WITH c = Text.GetChar (text, i) DO
      IF c IN Vowels THEN
        INC (vowels);
      ELSIF c IN Consonants THEN
        INC (consonants);
      END;
    END;
  END;
  IO.Put (Fmt.Int (vowels) & " vowels, " & Fmt.Int (consonants)
            & " consonants\n");
  IO.Put ("both:   " & DaysText (alice * bob) & "\n");
  IO.Put ("either: " & DaysText (alice + bob) & "\n");
  IO.Put ("only Alice: " & DaysText (alice - bob) & "\n");
  IO.Put ("one of them: " & DaysText (alice / bob) & "\n");
  IO.Put ("free: " & DaysText (Days {FIRST (Day) .. LAST (Day)} - (alice + bob))
            & "\n");
  IO.Put (Fmt.Bool (Days {Day.Wed} <= alice) & " " & Fmt.Bool (alice = bob)
            & "\n");
END Sets.
