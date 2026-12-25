(* Writing, appending to and reading a file. *)

MODULE Files EXPORTS Main;

IMPORT IO, Fmt, Rd, Wr, FileRd, FileWr, FS, OSError, Thread;

<*FATAL Rd.Failure, Wr.Failure, Thread.Alerted*>

CONST Name = "notes.txt";

PROCEDURE Write () RAISES {OSError.E} =
  VAR wr := FileWr.Open (Name);
  BEGIN
    TRY
      FOR i := 1 TO 3 DO
        Wr.PutText (wr, "line " & Fmt.Int (i) & "\n");
      END;
    FINALLY
      Wr.Close (wr);
    END;
  END Write;

PROCEDURE Append (line: TEXT) RAISES {OSError.E} =
  VAR wr := FileWr.OpenAppend (Name);
  BEGIN
    TRY
      Wr.PutText (wr, line & "\n");
    FINALLY
      Wr.Close (wr);
    END;
  END Append;

PROCEDURE Read (name: TEXT) RAISES {OSError.E} =
  VAR
    rd := FileRd.Open (name);
    n := 0;
  BEGIN
    TRY
      IO.Put (name & " has " & Fmt.Int (Rd.Length (rd)) & " characters:\n");
      LOOP
        WITH line = Rd.GetLine (rd) DO
          INC (n);
          IO.Put (Fmt.Pad (Fmt.Int (n), 3) & "  " & line & "\n");
        END;
      END;
    EXCEPT
      Rd.EndOfFile => Rd.Close (rd);
    END;
  END Read;

BEGIN
  TRY
    Write ();
    Append ("an appended line");
    Read (Name);
    FS.DeleteFile (Name);
    Read (Name);
  EXCEPT
    OSError.E => IO.Put ("cannot open " & Name & "\n");
  END;
END Files.
