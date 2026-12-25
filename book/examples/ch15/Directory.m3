(* Creating, listing and removing a directory. *)

MODULE Directory EXPORTS Main;

IMPORT IO, Fmt, FS, OSError, Pathname, Wr, FileWr, TextSeq,
       TextArraySort, Thread;

<*FATAL Wr.Failure, Thread.Alerted*>

CONST Dir = "data";

PROCEDURE Create (name, contents: TEXT) RAISES {OSError.E} =
  VAR wr := FileWr.Open (Pathname.Join (Dir, name));
  BEGIN
    Wr.PutText (wr, contents);
    Wr.Close (wr);
  END Create;

PROCEDURE List (): REF ARRAY OF TEXT RAISES {OSError.E} =
  VAR
    names := NEW (TextSeq.T).init ();
    it := FS.Iterate (Dir);
    name: TEXT;
    result: REF ARRAY OF TEXT;
  BEGIN
    TRY
      WHILE it.next (name) DO names.addhi (name) END;
    FINALLY
      it.close ();
    END;
    result := NEW (REF ARRAY OF TEXT, names.size ());
    FOR i := 0 TO names.size () - 1 DO result[i] := names.get (i) END;
    TextArraySort.Sort (result^);
    RETURN result;
  END List;

BEGIN
  TRY
    FS.CreateDirectory (Dir);
    Create ("b.txt", "bee\n");
    Create ("a.txt", "a\n");
    Create ("c.m3", "MODULE C; BEGIN END C.\n");
    WITH names = List () DO
      FOR i := 0 TO LAST (names^) DO
        WITH path = Pathname.Join (Dir, names[i]),
             status = FS.Status (path) DO
          IO.Put (Fmt.Pad (names[i], 8, align := Fmt.Align.Left)
                    & Fmt.Pad (Fmt.LongInt (status.size), 4) & " bytes, "
                    & "extension " & Pathname.LastExt (path) & "\n");
          FS.DeleteFile (path);
        END;
      END;
    END;
    FS.DeleteDirectory (Dir);
    IO.Put ("removed " & Dir & "\n");
  EXCEPT
    OSError.E => IO.Put ("the file system refused\n");
  END;
END Directory.
