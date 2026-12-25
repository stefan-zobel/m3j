(* A report on the sales in a CSV file, written to a file and shown. *)

MODULE Report EXPORTS Main;

IMPORT IO, Fmt, Text, Params, Process, Rd, Wr, FileRd, FileWr, OSError,
       Scan, Lex, FloatMode, TextSeq, SortedTextIntTbl, Thread;

<*FATAL Rd.Failure, Wr.Failure, Thread.Alerted*>

EXCEPTION BadLine (TEXT);

VAR
  byRegion := NEW (SortedTextIntTbl.Default).init ();
  byProduct := NEW (SortedTextIntTbl.Default).init ();
  total := 0;                   (* cents *)

(* Split returns the fields of a line that are separated by commas. *)
PROCEDURE Split (line: TEXT): TextSeq.T =
  VAR
    fields := NEW (TextSeq.T).init ();
    start := 0;
    comma := Text.FindChar (line, ',');
  BEGIN
    WHILE comma >= 0 DO
      fields.addhi (Text.Sub (line, start, comma - start));
      start := comma + 1;
      comma := Text.FindChar (line, ',', start);
    END;
    fields.addhi (Text.Sub (line, start));
    RETURN fields;
  END Split;

(* Cents converts an amount such as "19.90" into cents. *)
PROCEDURE Cents (t: TEXT): INTEGER RAISES {Lex.Error, FloatMode.Trap} =
  VAR dot := Text.FindChar (t, '.');
  BEGIN
    IF dot < 0 THEN RETURN 100 * Scan.Int (t) END;
    IF Text.Length (t) - dot - 1 # 2 THEN RAISE Lex.Error END;
    RETURN 100 * Scan.Int (Text.Sub (t, 0, dot))
             + Scan.Int (Text.Sub (t, dot + 1));
  END Cents;

PROCEDURE Add (table: SortedTextIntTbl.T; key: TEXT; cents: INTEGER) =
  VAR sum := 0;
  BEGIN
    EVAL table.get (key, sum);
    EVAL table.put (key, sum + cents);
  END Add;

PROCEDURE Record (line: TEXT) RAISES {BadLine} =
  VAR fields := Split (line);
  BEGIN
    IF fields.size () # 5 THEN RAISE BadLine ("5 fields expected") END;
    TRY
      WITH units = Scan.Int (fields.get (3)),
           cents = units * Cents (fields.get (4)) DO
        Add (byRegion, fields.get (1), cents);
        Add (byProduct, fields.get (2), cents);
        INC (total, cents);
      END;
    EXCEPT
      Lex.Error, FloatMode.Trap => RAISE BadLine ("not a number");
    END;
  END Record;

PROCEDURE Money (cents: INTEGER): TEXT =
  BEGIN
    RETURN Fmt.Int (cents DIV 100) & "."
             & Fmt.Pad (Fmt.Int (cents MOD 100), 2, '0');
  END Money;

PROCEDURE PutTable (wr: Wr.T; title: TEXT; table: SortedTextIntTbl.T) =
  VAR
    it := table.iterateOrdered ();
    key: TEXT;
    cents: INTEGER;
  BEGIN
    Wr.PutText (wr, title & "\n");
    WHILE it.next (key, cents) DO
      Wr.PutText (wr, "  " & Fmt.Pad (key, 8, align := Fmt.Align.Left)
                        & Fmt.Pad (Money (cents), 10) & "\n");
    END;
  END PutTable;

PROCEDURE Read (name: TEXT) RAISES {OSError.E} =
  VAR
    rd := FileRd.Open (name);
    n := 1;
  BEGIN
    TRY
      EVAL Rd.GetLine (rd);     (* the heading *)
      LOOP
        WITH line = Rd.GetLine (rd) DO
          INC (n);
          TRY
            Record (line);
          EXCEPT
            BadLine (why) =>
              IO.Put (name & ", line " & Fmt.Int (n) & ": " & why
                        & ", skipped\n");
          END;
        END;
      END;
    EXCEPT
      Rd.EndOfFile => Rd.Close (rd);
    END;
  END Read;

PROCEDURE Write (name: TEXT) RAISES {OSError.E} =
  VAR wr := FileWr.Open (name);
  BEGIN
    TRY
      PutTable (wr, "sales by region", byRegion);
      PutTable (wr, "sales by product", byProduct);
      Wr.PutText (wr, "total     " & Fmt.Pad (Money (total), 10) & "\n");
    FINALLY
      Wr.Close (wr);
    END;
  END Write;

PROCEDURE Show (name: TEXT) RAISES {OSError.E} =
  VAR rd := FileRd.Open (name);
  BEGIN
    IO.Put (Rd.GetText (rd, LAST (CARDINAL)));
    Rd.Close (rd);
  END Show;

BEGIN
  IF Params.Count # 3 THEN
    IO.Put ("usage: Report INPUT OUTPUT\n");
    Process.Exit (2);
  END;
  TRY
    Read (Params.Get (1));
    Write (Params.Get (2));
    Show (Params.Get (2));
  EXCEPT
    OSError.E => IO.Put ("cannot open a file\n");
  END;
END Report.
