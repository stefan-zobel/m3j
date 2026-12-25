(* Statistics of a web server log: regular expressions, JSON and a digest,
   from the libraries of m3j. *)

MODULE LogStats EXPORTS Main;

IMPORT IO, Fmt, Text, Rd, Wr, TextWr, Thread, Scan, Lex, FloatMode, Regexp,
       JsonWriter, JsonReader, Digest, Crypto, Hex, SortedIntIntTbl,
       SortedTextIntTbl;

<*FATAL Rd.Failure, Wr.Failure, Thread.Alerted, Regexp.TooComplex*>
<*FATAL Lex.Error, FloatMode.Trap, Crypto.Error, Regexp.Error*>

VAR
  line := Regexp.Compile (
            "^(\\S+) \\S+ \\S+ \\[([^\\]]+)\\] \"(\\w+) (\\S+) [^\"]*\" "
              & "(\\d{3}) (\\d+|-)$");
  byStatus := NEW (SortedIntIntTbl.Default).init ();
  bytesByPath := NEW (SortedTextIntTbl.Default).init ();
  requests, malformed := 0;

PROCEDURE Add (table: SortedTextIntTbl.T; key: TEXT; n: INTEGER) =
  VAR sum := 0;
  BEGIN
    EVAL table.get (key, sum);
    EVAL table.put (key, sum + n);
  END Add;

PROCEDURE Count (status: INTEGER) =
  VAR n := 0;
  BEGIN
    EVAL byStatus.get (status, n);
    EVAL byStatus.put (status, n + 1);
  END Count;

PROCEDURE Record (t: TEXT) =
  VAR m := Regexp.FullMatch (line, t);
  BEGIN
    IF m = NIL THEN
      INC (malformed);
      RETURN;
    END;
    INC (requests);
    Count (Scan.Int (m.group (5)));
    IF NOT Text.Equal (m.group (6), "-") THEN
      Add (bytesByPath, m.group (4), Scan.Int (m.group (6)));
    END;
  END Record;

(* ToJson returns the statistics as a JSON document. *)
PROCEDURE ToJson (): TEXT RAISES {JsonWriter.Error} =
  VAR
    wr := TextWr.New ();
    w := JsonWriter.ToWr (wr, JsonWriter.Options {indent := "  "});
    status, n: INTEGER;
    path: TEXT;
  BEGIN
    w.object ();
    w.int (requests, "requests");
    w.int (malformed, "malformed");
    w.object ("status");
    WITH it = byStatus.iterateOrdered () DO
      WHILE it.next (status, n) DO w.int (n, Fmt.Int (status)) END;
    END;
    w.end ();
    w.object ("bytes");
    WITH it = bytesByPath.iterateOrdered () DO
      WHILE it.next (path, n) DO w.int (n, path) END;
    END;
    w.end ();
    w.end ();
    w.finish ();
    RETURN TextWr.ToText (wr);
  END ToJson;

(* SumOfStatus reads the document back and adds up the counts of the
   object "status". *)
PROCEDURE SumOfStatus (json: TEXT): INTEGER RAISES {JsonReader.Error} =
  VAR
    r := JsonReader.FromText (json);
    sum := 0;
  BEGIN
    r.object ();
    WHILE r.member () DO
      IF r.is ("status") THEN
        r.object ();
        WHILE r.member () DO INC (sum, r.int ()) END;
      ELSE
        r.skip ();
      END;
    END;
    r.finish ();
    RETURN sum;
  END SumOfStatus;

BEGIN
  TRY
    WHILE NOT IO.EOF () DO Record (IO.GetLine ()) END;
    WITH json = ToJson () DO
      IO.Put (json);
      IO.Put ("requests by status, read back: "
                & Fmt.Int (SumOfStatus (json)) & "\n");
      IO.Put ("SHA-256: "
                & Text.Sub (Hex.Encode (Digest.Of (Digest.Algorithm.SHA256,
                                                   json)), 0, 16)
                & "...\n");
    END;
  EXCEPT
  | IO.Error => IO.Put ("cannot read the input\n");
  | JsonWriter.Error (f) => IO.Put (JsonWriter.Format (f) & "\n");
  | JsonReader.Error (f) => IO.Put (JsonReader.Format (f) & "\n");
  END;
END LogStats.
