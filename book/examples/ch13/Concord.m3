(* A concordance: the lines on which each word of the input occurs. *)

MODULE Concord EXPORTS Main;

IMPORT IO, Fmt, Text, ASCII, IntSeq, TextIntSeqTbl, TextArraySort;

CONST MinLength = 4;            (* shorter words are left out *)

VAR
  index := NEW (TextIntSeqTbl.Default).init ();
  lineNumber := 0;

(* Note records that word occurs on the current line. *)
PROCEDURE Note (word: TEXT) =
  VAR lines: IntSeq.T;
  BEGIN
    IF NOT index.get (word, lines) THEN
      lines := NEW (IntSeq.T).init ();
      EVAL index.put (word, lines);
    END;
    IF lines.size () = 0 OR lines.gethi () # lineNumber THEN
      lines.addhi (lineNumber);
    END;
  END Note;

PROCEDURE Scan (line: TEXT) =
  VAR
    i := 0;
    end := Text.Length (line);
    chars := NEW (REF ARRAY OF CHAR, end);
  BEGIN
    Text.SetChars (chars^, line);
    WHILE i < end DO
      IF chars[i] IN ASCII.Letters THEN
        VAR start := i;
        BEGIN
          WHILE i < end AND chars[i] IN ASCII.Letters DO
            chars[i] := ASCII.Lower[chars[i]];
            INC (i);
          END;
          IF i - start >= MinLength THEN
            Note (Text.FromChars (SUBARRAY (chars^, start, i - start)));
          END;
        END;
      ELSE
        INC (i);
      END;
    END;
  END Scan;

PROCEDURE Report () =
  VAR
    words := NEW (REF ARRAY OF TEXT, index.size ());
    it := index.iterate ();
    word: TEXT;
    lines: IntSeq.T;
    n := 0;
  BEGIN
    WHILE it.next (word, lines) DO
      words[n] := word;
      INC (n);
    END;
    TextArraySort.Sort (words^);
    FOR i := 0 TO LAST (words^) DO
      EVAL index.get (words[i], lines);
      IO.Put (Fmt.Pad (words[i], 12, align := Fmt.Align.Left));
      FOR j := 0 TO lines.size () - 1 DO
        IF j > 0 THEN IO.Put (",") END;
        IO.Put (" " & Fmt.Int (lines.get (j)));
      END;
      IO.Put ("\n");
    END;
  END Report;

BEGIN
  TRY
    WHILE NOT IO.EOF () DO
      INC (lineNumber);
      Scan (IO.GetLine ());
    END;
  EXCEPT
    IO.Error => IO.Put ("cannot read the input\n");
  END;
  Report ();
END Concord.
