(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Inverted index: https://rosettacode.org/wiki/Inverted_index *)

MODULE InvertedIndex EXPORTS Main;

IMPORT IO, Fmt, Text, ASCII, FileWr, FileRd, Wr, Rd, FS, OSError, Thread,
       SortedTextRefTbl;

(* The program writes three small text files, indexes every word of them
   (in lower case) with the set of files it occurs in, as a bit set, and
   answers queries of several words: the files that hold all of them. *)

<*FATAL OSError.E, Wr.Failure, Rd.Failure, Thread.Alerted*>

CONST
  Files = ARRAY OF TEXT {"inv-index-T0.txt", "inv-index-T1.txt",
                         "inv-index-T2.txt"};
  Contents = ARRAY OF TEXT {
    "it is what it is",
    "what is it",
    "it is a banana"};

TYPE
  FileSet = SET OF [0 .. 31];
  Entry = REF RECORD files: FileSet; count: CARDINAL END;

VAR index := NEW (SortedTextRefTbl.Default).init ();

PROCEDURE AddWord (word: TEXT; file: CARDINAL) =
  VAR r: REFANY; e: Entry;
  BEGIN
    IF index.get (word, r) THEN
      e := r
    ELSE
      e := NEW (Entry, files := FileSet {}, count := 0);
      EVAL index.put (word, e)
    END;
    e.files := e.files + FileSet {file};
    INC (e.count)
  END AddWord;

PROCEDURE IndexFile (name: TEXT; file: CARDINAL) =
  VAR rd := FileRd.Open (name); word: TEXT; c: CHAR;
      buf: ARRAY [0 .. 99] OF CHAR; len := 0;
  BEGIN
    TRY
      LOOP
        c := Rd.GetChar (rd);
        IF c IN ASCII.Letters OR c IN ASCII.Digits THEN
          buf[len] := ASCII.Lower[c];
          INC (len)
        ELSIF len > 0 THEN
          word := Text.FromChars (SUBARRAY (buf, 0, len));
          AddWord (word, file);
          len := 0
        END
      END
    EXCEPT
      Rd.EndOfFile =>
        IF len > 0 THEN AddWord (Text.FromChars (SUBARRAY (buf, 0, len)), file) END
    END;
    Rd.Close (rd)
  END IndexFile;

PROCEDURE FormatFiles (s: FileSet): TEXT =
  VAR r := "{"; first := TRUE;
  BEGIN
    FOR i := 0 TO LAST (Files) DO
      IF i IN s THEN
        IF NOT first THEN r := r & ", " END;
        r := r & Files[i];
        first := FALSE
      END
    END;
    RETURN r & "}"
  END FormatFiles;

PROCEDURE Query (READONLY words: ARRAY OF TEXT) =
  VAR s := FileSet {0 .. LAST (Files)}; r: REFANY; q := "";
  BEGIN
    FOR i := 0 TO LAST (words) DO
      IF i > 0 THEN q := q & " " END;
      q := q & words[i];
      IF index.get (words[i], r) THEN
        s := s * NARROW (r, Entry).files
      ELSE
        s := FileSet {}
      END
    END;
    IO.Put (Fmt.Pad ("\"" & q & "\"", 18, ' ', Fmt.Align.Left) & " -> "
              & FormatFiles (s) & "\n")
  END Query;

VAR
  wr: Wr.T;
  it: SortedTextRefTbl.Iterator;
  k: TEXT;
  r: REFANY;

BEGIN
  FOR i := 0 TO LAST (Files) DO
    wr := FileWr.Open (Files[i]);
    Wr.PutText (wr, Contents[i]);
    Wr.PutText (wr, "\n");
    Wr.Close (wr)
  END;
  FOR i := 0 TO LAST (Files) DO IndexFile (Files[i], i) END;

  IO.Put ("The index:\n");
  it := index.iterateOrdered ();
  WHILE it.next (k, r) DO
    WITH e = NARROW (r, Entry) DO
      IO.Put ("  " & Fmt.Pad (k, 8, ' ', Fmt.Align.Left) & " "
                & Fmt.Int (e.count) & "x in " & FormatFiles (e.files) & "\n")
    END
  END;

  IO.Put ("\nQueries:\n");
  Query (ARRAY OF TEXT {"what"});
  Query (ARRAY OF TEXT {"is", "it"});
  Query (ARRAY OF TEXT {"a", "banana"});
  Query (ARRAY OF TEXT {"what", "banana"});
  Query (ARRAY OF TEXT {"cherry"});

  FOR i := 0 TO LAST (Files) DO FS.DeleteFile (Files[i]) END
END InvertedIndex.
