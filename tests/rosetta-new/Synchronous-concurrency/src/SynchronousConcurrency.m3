(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Synchronous concurrency:
   https://rosettacode.org/wiki/Synchronous_concurrency *)

MODULE SynchronousConcurrency EXPORTS Main;

IMPORT IO, Fmt, Rd, FileRd, Thread, OSError;

(* Two threads that talk only through channels: the reader sends every line
   of the file input.txt to the printer, then a request for the count of
   lines printed; the printer prints the lines and answers the request. A
   channel holds one message; sending waits until the channel is empty,
   receiving until it is full (a mutex and a condition variable). *)

<*FATAL Rd.Failure, Thread.Alerted, OSError.E*>

TYPE
  Kind = {Line, Done, Count};
  Message = RECORD kind: Kind; line: TEXT := NIL; count := 0 END;

  Channel = MUTEX OBJECT
    full := FALSE;
    msg: Message;
    changed: Thread.Condition;
  METHODS
    init (): Channel := Init;
    send (READONLY m: Message) := Send;
    receive (): Message := Receive;
  END;

PROCEDURE Init (c: Channel): Channel =
  BEGIN
    c.changed := NEW (Thread.Condition);
    RETURN c
  END Init;

PROCEDURE Send (c: Channel; READONLY m: Message) =
  BEGIN
    LOCK c DO
      WHILE c.full DO Thread.Wait (c, c.changed) END;
      c.msg := m;
      c.full := TRUE;
      Thread.Broadcast (c.changed)
    END
  END Send;

PROCEDURE Receive (c: Channel): Message =
  VAR m: Message;
  BEGIN
    LOCK c DO
      WHILE NOT c.full DO Thread.Wait (c, c.changed) END;
      m := c.msg;
      c.full := FALSE;
      Thread.Broadcast (c.changed)
    END;
    RETURN m
  END Receive;

VAR
  toPrinter := NEW (Channel).init ();
  toReader := NEW (Channel).init ();

TYPE
  Printer = Thread.Closure OBJECT OVERRIDES apply := PrinterApply END;

PROCEDURE PrinterApply (<*UNUSED*> self: Printer): REFANY =
  VAR m: Message; count := 0;
  BEGIN
    LOOP
      m := toPrinter.receive ();
      CASE m.kind OF
      | Kind.Line => IO.Put (m.line & "\n"); INC (count)
      | Kind.Done => toReader.send (Message {Kind.Count, count := count}); EXIT
      ELSE
      END
    END;
    RETURN NIL
  END PrinterApply;

VAR
  printer := Thread.Fork (NEW (Printer));
  rd := FileRd.Open ("input.txt");
  m: Message;

BEGIN
  TRY
    LOOP toPrinter.send (Message {Kind.Line, line := Rd.GetLine (rd)}) END
  EXCEPT
    Rd.EndOfFile =>
  END;
  Rd.Close (rd);
  toPrinter.send (Message {Kind.Done});
  m := toReader.receive ();
  EVAL Thread.Join (printer);
  IO.Put ("The printer printed " & Fmt.Int (m.count) & " lines.\n")
END SynchronousConcurrency.
