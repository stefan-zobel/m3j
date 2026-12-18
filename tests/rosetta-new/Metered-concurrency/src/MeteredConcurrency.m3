(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Metered concurrency:
   https://rosettacode.org/wiki/Metered_concurrency *)

MODULE MeteredConcurrency EXPORTS Main;

IMPORT IO, Fmt, Thread;

(* A counting semaphore, made of a mutex and a condition: acquire waits
   while no permit is left, release gives one back and wakes a waiting
   thread. Ten workers share a semaphore of three permits; every worker
   takes a permit four times, does some work holding it, and gives it back.
   The workers count how many hold a permit at once; it must never exceed
   three. What is printed does not depend on the order the threads run in. *)

CONST
  Permits = 3;
  Workers = 10;
  Rounds = 4;

TYPE
  Semaphore = MUTEX OBJECT
    count: CARDINAL;
    available: Thread.Condition;
  METHODS
    init (n: CARDINAL): Semaphore := Init;
    acquire () := Acquire;
    release () := Release;
  END;

PROCEDURE Init (s: Semaphore; n: CARDINAL): Semaphore =
  BEGIN
    s.count := n;
    s.available := NEW (Thread.Condition);
    RETURN s
  END Init;

PROCEDURE Acquire (s: Semaphore) =
  BEGIN
    LOCK s DO
      WHILE s.count = 0 DO Thread.Wait (s, s.available) END;
      DEC (s.count)
    END
  END Acquire;

PROCEDURE Release (s: Semaphore) =
  BEGIN
    LOCK s DO
      INC (s.count);
      Thread.Signal (s.available)
    END
  END Release;

VAR
  sem := NEW (Semaphore).init (Permits);
  mu := NEW (MUTEX);
  holding := 0;          (* how many hold a permit now *)
  most := 0;             (* the most at any time *)
  uses := 0;

TYPE
  Worker = Thread.Closure OBJECT id: CARDINAL OVERRIDES apply := Work END;

PROCEDURE Work (w: Worker): REFANY =
  BEGIN
    FOR r := 1 TO Rounds DO
      sem.acquire ();
      LOCK mu DO
        INC (holding);
        most := MAX (most, holding);
        INC (uses)
      END;
      Thread.Pause (FLOAT ((w.id + r) MOD 3 + 1, LONGREAL) * 0.002D0);
      LOCK mu DO DEC (holding) END;
      sem.release ()
    END;
    RETURN NIL
  END Work;

VAR threads: ARRAY [1 .. Workers] OF Thread.T;

BEGIN
  FOR i := 1 TO Workers DO threads[i] := Thread.Fork (NEW (Worker, id := i)) END;
  FOR i := 1 TO Workers DO EVAL Thread.Join (threads[i]) END;
  IO.Put (Fmt.Int (Workers) & " workers took a permit " & Fmt.Int (uses) & " times\n");
  IO.Put ("never more than " & Fmt.Int (Permits) & " at once: " & Fmt.Bool (most <= Permits)
            & "\n");
  IO.Put ("all permits back: " & Fmt.Bool (sem.count = Permits AND holding = 0) & "\n")
END MeteredConcurrency.
