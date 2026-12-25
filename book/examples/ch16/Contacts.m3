(* Saving a graph of objects to a file with Pickle, and reading it back. *)

MODULE Contacts EXPORTS Main;

IMPORT IO, Rd, Wr, FileRd, FileWr, Pickle, OSError, TextRefTbl, Thread;

<*FATAL Rd.Failure, Wr.Failure, Thread.Alerted*>

TYPE
  Contact = BRANDED "Contacts.Contact" REF RECORD
    name, phone: TEXT;
    friend: Contact := NIL;
  END;

CONST FileName = "contacts.pickle";

PROCEDURE Save () RAISES {OSError.E, Pickle.Error} =
  VAR
    book := NEW (TextRefTbl.Default).init ();
    ada := NEW (Contact, name := "Ada", phone := "555-0100");
    bob := NEW (Contact, name := "Bob", phone := "555-0199", friend := ada);
    wr := FileWr.Open (FileName);
  BEGIN
    ada.friend := bob;          (* a cycle *)
    EVAL book.put (ada.name, ada);
    EVAL book.put (bob.name, bob);
    TRY
      Pickle.Write (wr, book);
    FINALLY
      Wr.Close (wr);
    END;
  END Save;

PROCEDURE Load (): TextRefTbl.T
  RAISES {OSError.E, Pickle.Error, Rd.EndOfFile} =
  VAR rd := FileRd.Open (FileName);
  BEGIN
    TRY
      RETURN NARROW (Pickle.Read (rd), TextRefTbl.T);
    FINALLY
      Rd.Close (rd);
    END;
  END Load;

PROCEDURE Show (book: TextRefTbl.T; name: TEXT) =
  VAR r: REFANY;
  BEGIN
    IF book.get (name, r) THEN
      WITH c = NARROW (r, Contact) DO
        IO.Put (c.name & ": " & c.phone & ", friend of " & c.friend.name
                  & "\n");
        IF c.friend.friend = c THEN
          IO.Put ("  and " & c.friend.name & " is a friend of " & c.name
                    & ": the cycle survived\n");
        END;
      END;
    ELSE
      IO.Put (name & ": not in the book\n");
    END;
  END Show;

BEGIN
  TRY
    Save ();
    WITH book = Load () DO
      Show (book, "Ada");
      Show (book, "Bob");
      Show (book, "Eve");
    END;
  EXCEPT
  | OSError.E => IO.Put ("cannot open " & FileName & "\n");
  | Pickle.Error (why) => IO.Put ("pickle error: " & why & "\n");
  | Rd.EndOfFile => IO.Put ("the file is incomplete\n");
  END;
END Contacts.
