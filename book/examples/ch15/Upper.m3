(* Copying the standard input to the standard output in capitals, one
   character at a time. *)

MODULE Upper EXPORTS Main;

IMPORT Rd, Wr, Stdio, ASCII, Fmt, Thread;

<*FATAL Rd.Failure, Wr.Failure, Thread.Alerted*>

VAR count := 0;

BEGIN
  TRY
    LOOP
      Wr.PutChar (Stdio.stdout, ASCII.Upper[Rd.GetChar (Stdio.stdin)]);
      INC (count);
    END;
  EXCEPT
    Rd.EndOfFile =>
  END;
  Wr.PutText (Stdio.stdout, Fmt.Int (count) & " characters\n");
  Wr.Flush (Stdio.stdout);
END Upper.
