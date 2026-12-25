(* Reading numbers and words from a reader with Lex. *)

MODULE Scanning EXPORTS Main;

IMPORT IO, Fmt, Lex, Rd, TextRd, FloatMode, Thread;

<*FATAL Rd.Failure, Thread.Alerted*>

VAR
  rd := TextRd.New ("width 12 height 7  density 2.5\nend");
  width, height: INTEGER;
  density: LONGREAL;

BEGIN
  TRY
    Lex.Match (rd, "width");
    Lex.Skip (rd);
    width := Lex.Int (rd);
    Lex.Skip (rd);
    Lex.Match (rd, "height");
    Lex.Skip (rd);
    height := Lex.Int (rd);
    Lex.Skip (rd);
    IO.Put ("next word: " & Lex.Scan (rd) & "\n");
    Lex.Skip (rd);
    density := Lex.LongReal (rd);
    IO.Put (Fmt.Int (width) & " x " & Fmt.Int (height) & " x "
              & Fmt.LongReal (density) & " = "
              & Fmt.LongReal (FLOAT (width * height, LONGREAL) * density)
              & "\n");
    Lex.Skip (rd);
    EVAL Lex.Int (rd);
  EXCEPT
  | Lex.Error => IO.Put ("not a number at position " & Fmt.Int (Rd.Index (rd))
                          & "\n");
  | FloatMode.Trap => IO.Put ("number too large\n");
  END;
END Scanning.
