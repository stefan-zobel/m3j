(* A spreadsheet: reads the contents of cells, then shows the sheet and its
   formulas, and recomputes it after a change. *)

MODULE Spread EXPORTS Main;

IMPORT IO, Fmt, Text, Formula, Sheet;

CONST
  Columns = SET OF CHAR {'A' .. 'D'};
  LastRow = 10;
  Width = 10;                   (* the width of a column *)

VAR sheet := NEW (Sheet.T).init ();

(* Read sets the cells from the lines of the input, each a name, a blank
   and the contents. *)
PROCEDURE Read () RAISES {IO.Error} =
  BEGIN
    WHILE NOT IO.EOF () DO
      WITH line = IO.GetLine (),
           blank = Text.FindChar (line, ' ') DO
        IF blank > 0 THEN
          WITH name = Text.Sub (line, 0, blank),
               input = Text.Sub (line, blank + 1) DO
            TRY
              sheet.set (name, input);
            EXCEPT
              Formula.SyntaxError (why) =>
                IO.Put (name & ": " & why & "\n");
            END;
          END;
        END;
      END;
    END;
  END Read;

PROCEDURE Name (column: CHAR; row: CARDINAL): TEXT =
  BEGIN
    RETURN Text.FromChar (column) & Fmt.Int (row);
  END Name;

(* TrimRight returns t without the blanks at its end. *)
PROCEDURE TrimRight (t: TEXT): TEXT =
  VAR n := Text.Length (t);
  BEGIN
    WHILE n > 0 AND Text.GetChar (t, n - 1) = ' ' DO DEC (n) END;
    RETURN Text.Sub (t, 0, n);
  END TrimRight;

PROCEDURE PutSheet () =
  VAR line: TEXT;
  BEGIN
    line := "   ";
    FOR c := FIRST (CHAR) TO LAST (CHAR) DO
      IF c IN Columns THEN
        line := line & Fmt.Pad (Text.FromChar (c), Width);
      END;
    END;
    IO.Put (line & "\n");
    FOR r := 1 TO LastRow DO
      line := Fmt.Pad (Fmt.Int (r), 2) & " ";
      FOR c := FIRST (CHAR) TO LAST (CHAR) DO
        IF c IN Columns THEN
          WITH name = Name (c, r) DO
            IF sheet.isLabel (name) THEN
              line := line & " " & Fmt.Pad (sheet.show (name), Width - 1,
                                            align := Fmt.Align.Left);
            ELSE
              line := line & Fmt.Pad (sheet.show (name), Width);
            END;
          END;
        END;
      END;
      IO.Put (TrimRight (line) & "\n");
    END;
  END PutSheet;

PROCEDURE PutFormulas () =
  BEGIN
    FOR r := 1 TO LastRow DO
      FOR c := FIRST (CHAR) TO LAST (CHAR) DO
        IF c IN Columns THEN
          WITH name = Name (c, r),
               f = sheet.formula (name) DO
            IF f # NIL AND NOT Formula.IsNumber (f) THEN
              IO.Put (name & " = " & f.text () & "\n");
            END;
          END;
        END;
      END;
    END;
  END PutFormulas;

<*FATAL Formula.SyntaxError*>

BEGIN
  TRY
    Read ();
  EXCEPT
    IO.Error => IO.Put ("cannot read the input\n");
  END;
  PutSheet ();
  IO.Put ("\n");
  PutFormulas ();
  IO.Put ("\nwith 40 pens:\n");
  sheet.set ("C3", "40");
  IO.Put ("D3 = " & sheet.show ("D3") & ", D6 = " & sheet.show ("D6")
            & ", D9 = " & sheet.show ("D9") & "\n");
END Spread.
