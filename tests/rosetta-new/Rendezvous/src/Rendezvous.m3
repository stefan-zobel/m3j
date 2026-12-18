(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Rendezvous: https://rosettacode.org/wiki/Rendezvous *)

MODULE Rendezvous EXPORTS Main;

IMPORT IO, Fmt, Thread, TextSeq;

(* A printer server is a thread that accepts one request at a time: the
   caller hands over its line and waits until the server has done it (or
   failed), which is a rendezvous. The main printer has ink for 5 lines, the
   reserve printer for 6; when both are out of ink the request fails with
   OutOfInk in the caller. Two writers print their verses concurrently.
   Every line printed goes into the log of its writer, and the printers
   count their lines, so that the output does not depend on how the
   writers take turns (which printer prints which line does); the eleven
   lines use up all the ink, and one more line fails. *)

EXCEPTION OutOfInk;

TYPE
  Request = REF RECORD
    line: TEXT;
    log: TextSeq.T;
    done := FALSE;
    failed := FALSE;
  END;

  Server = MUTEX OBJECT
    pending: Request := NIL;
    changed: Thread.Condition;
    stop := FALSE;
    ink := ARRAY [0 .. 1] OF CARDINAL {5, 6};
    printed := ARRAY [0 .. 1] OF CARDINAL {0, 0};
  END;

VAR server := NEW (Server, changed := NEW (Thread.Condition));

(* The caller's side of the rendezvous. *)
PROCEDURE Print (line: TEXT; log: TextSeq.T) RAISES {OutOfInk} =
  VAR r := NEW (Request, line := line, log := log);
  BEGIN
    LOCK server DO
      WHILE server.pending # NIL DO Thread.Wait (server, server.changed) END;
      server.pending := r;
      Thread.Broadcast (server.changed);
      WHILE NOT r.done DO Thread.Wait (server, server.changed) END
    END;
    IF r.failed THEN RAISE OutOfInk END
  END Print;

TYPE ServerLoop = Thread.Closure OBJECT OVERRIDES apply := Serve END;

PROCEDURE Serve (<*UNUSED*> self: ServerLoop): REFANY =
  VAR r: Request; p: INTEGER;
  BEGIN
    LOCK server DO
      LOOP
        WHILE server.pending = NIL AND NOT server.stop DO
          Thread.Wait (server, server.changed)
        END;
        IF server.pending = NIL THEN EXIT END;    (* stopped *)
        r := server.pending;
        p := 0;
        IF server.ink[0] = 0 THEN p := 1 END;
        IF server.ink[p] = 0 THEN
          r.failed := TRUE
        ELSE
          DEC (server.ink[p]);
          INC (server.printed[p]);
          r.log.addhi (r.line)
        END;
        r.done := TRUE;
        server.pending := NIL;
        Thread.Broadcast (server.changed)
      END
    END;
    RETURN NIL
  END Serve;

TYPE
  Writer = Thread.Closure OBJECT
    verses: REF ARRAY OF TEXT;
    log: TextSeq.T;
    failures := 0;
  OVERRIDES
    apply := Write;
  END;

PROCEDURE Write (w: Writer): REFANY =
  BEGIN
    FOR i := 0 TO LAST (w.verses^) DO
      TRY
        Print (w.verses[i], w.log)
      EXCEPT
        OutOfInk => INC (w.failures)
      END
    END;
    RETURN NIL
  END Write;

PROCEDURE V (READONLY t: ARRAY OF TEXT): REF ARRAY OF TEXT =
  VAR r := NEW (REF ARRAY OF TEXT, NUMBER (t));
  BEGIN
    r^ := t;
    RETURN r
  END V;

PROCEDURE Show (name: TEXT; w: Writer) =
  BEGIN
    IO.Put (name & ":\n");
    FOR i := 0 TO w.log.size () - 1 DO IO.Put ("  " & w.log.get (i) & "\n") END;
    IO.Put ("  (" & Fmt.Int (w.failures) & " lines failed)\n")
  END Show;

VAR
  humpty := NEW (Writer, log := NEW (TextSeq.T).init (), verses := V (ARRAY OF TEXT {
    "Humpty Dumpty sat on a wall.",
    "Humpty Dumpty had a great fall.",
    "All the king's horses and all the king's men",
    "Couldn't put Humpty together again."}));
  goose := NEW (Writer, log := NEW (TextSeq.T).init (), verses := V (ARRAY OF TEXT {
    "Old Mother Goose,",
    "When she wanted to wander,",
    "Would ride through the air,",
    "On a very fine gander.",
    "Jack's mother came in,",
    "And caught the goose soon,",
    "And mounting its back,",
    "Flew up to the moon."}));
  serverThread, t1, t2: Thread.T;
  extra := NEW (TextSeq.T).init ();

BEGIN
  (* drop the last verse of Mother Goose, to have eleven lines for eleven
     inks; it is tried at the end, when the ink is gone *)
  goose.verses := V (SUBARRAY (goose.verses^, 0, 7));
  serverThread := Thread.Fork (NEW (ServerLoop));
  t1 := Thread.Fork (humpty);
  t2 := Thread.Fork (goose);
  EVAL Thread.Join (t1);
  EVAL Thread.Join (t2);
  Show ("Humpty Dumpty", humpty);
  Show ("Mother Goose", goose);
  TRY
    Print ("Flew up to the moon.", extra);
    IO.Put ("the last line was printed\n")
  EXCEPT
    OutOfInk => IO.Put ("the last line: out of ink\n")
  END;
  LOCK server DO
    server.stop := TRUE;
    Thread.Broadcast (server.changed);
    IO.Put ("lines printed: " & Fmt.Int (server.printed[0]) & " by the main printer, "
              & Fmt.Int (server.printed[1]) & " by the reserve printer\n")
  END;
  EVAL Thread.Join (serverThread)
END Rendezvous.
