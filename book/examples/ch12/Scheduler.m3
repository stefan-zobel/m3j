(* Tasks in the order of their priorities, with a priority queue and a
   subtype of it that counts. *)

MODULE Scheduler EXPORTS Main;

IMPORT IO, Fmt, Text, PQueue;

TYPE
  Task = REF RECORD name: TEXT; minutes: CARDINAL END;

  CountingQueue = PQueue.T OBJECT
    largest := 0;               (* the largest size the queue had *)
  OVERRIDES
    insert := CountingInsert;
  END;

PROCEDURE CountingInsert (self: CountingQueue; priority: INTEGER;
                          item: REFANY) =
  BEGIN
    PQueue.T.insert (self, priority, item);
    self.largest := MAX (self.largest, self.size ());
  END CountingInsert;

PROCEDURE Add (q: PQueue.T; priority: INTEGER; name: TEXT;
               minutes: CARDINAL) =
  BEGIN
    q.insert (priority, NEW (Task, name := name, minutes := minutes));
  END Add;

<*FATAL PQueue.Empty*>

VAR
  queue := NEW (CountingQueue);
  clock := 0;                   (* minutes since the start *)
  priority: INTEGER;

BEGIN
  EVAL queue.init ();
  Add (queue, 2, "write report", 45);
  Add (queue, 1, "fix the build", 20);
  Add (queue, 3, "read mail", 15);
  Add (queue, 1, "answer the customer", 10);
  WHILE queue.size () > 0 DO
    WITH task = NARROW (queue.deleteMin (priority), Task) DO
      IO.Put (Fmt.Pad (Fmt.Int (clock), 4) & "  " & Fmt.Int (priority)
                & "  " & task.name & "\n");
      INC (clock, task.minutes);
      IF Text.Equal (task.name, "fix the build") THEN
        Add (queue, 0, "rerun the tests", 5);
      END;
    END;
  END;
  IO.Put ("done after " & Fmt.Int (clock) & " minutes; at most "
            & Fmt.Int (queue.largest) & " tasks were waiting\n");
END Scheduler.
