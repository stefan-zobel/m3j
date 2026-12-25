(* Filling and justifying a paragraph. *)

MODULE Justify EXPORTS Main;

IMPORT IO, Fmt, Text, ASCII;

CONST
  MaxWords = 30;                (* the most words in a line *)
  Paragraph =
    "A Modula-3 program consists of modules and interfaces.  An "
      & "interface declares what a module offers to the rest of the "
      & "program, and the module implements it.  Everything that the "
      & "interface does not declare is private to the module, and the "
      & "compiler checks every use of an interface against its "
      & "declarations.";

VAR
  width: CARDINAL;              (* the width of the lines *)
  words: ARRAY [0 .. MaxWords - 1] OF TEXT;     (* the words of the line *)
  count := 0;                   (* the number of words in the line *)
  length := 0;                  (* the length of the line, with one blank
                                   between two words *)

(* PutLine writes the words of the line and empties it.  If justify is
   TRUE, it widens the gaps between the words so that the line is width
   characters long; the gaps on the left get the extra blanks first. *)
PROCEDURE PutLine (justify: BOOLEAN) =
  VAR
    gaps := count - 1;
    extra := width - length;
  BEGIN
    FOR i := 0 TO count - 1 DO
      IO.Put (words[i]);
      IF i < gaps THEN
        VAR blanks := 1;
        BEGIN
          IF justify THEN
            INC (blanks, extra DIV gaps);
            IF i < extra MOD gaps THEN INC (blanks) END;
          END;
          IO.Put (Fmt.Pad ("", blanks));
        END;
      END;
    END;
    IO.Put ("\n");
    count := 0;
    length := 0;
  END PutLine;

PROCEDURE AddWord (word: TEXT) =
  VAR n := Text.Length (word);
  BEGIN
    IF count > 0 AND (length + 1 + n > width OR count = MaxWords) THEN
      PutLine (justify := TRUE);
    END;
    IF count > 0 THEN INC (length) END;
    words[count] := word;
    INC (count);
    INC (length, n);
  END AddWord;

PROCEDURE Fill (t: TEXT; w: CARDINAL) =
  VAR
    i := 0;
    end := Text.Length (t);
  BEGIN
    width := w;
    IO.Put (Fmt.Pad ("", width, '-') & "\n");
    LOOP
      WHILE i < end AND Text.GetChar (t, i) IN ASCII.Spaces DO INC (i) END;
      IF i = end THEN EXIT END;
      VAR start := i;
      BEGIN
        WHILE i < end AND NOT Text.GetChar (t, i) IN ASCII.Spaces DO
          INC (i);
        END;
        AddWord (Text.Sub (t, start, i - start));
      END;
    END;
    IF count > 0 THEN PutLine (justify := FALSE) END;
  END Fill;

BEGIN
  Fill (Paragraph, 48);
  IO.Put ("\n");
  Fill (Paragraph, 30);
END Justify.
