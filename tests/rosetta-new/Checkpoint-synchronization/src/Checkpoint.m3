(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Checkpoint synchronization:
   https://rosettacode.org/wiki/Checkpoint_synchronization *)

MODULE Checkpoint EXPORTS Main;

IMPORT IO, Fmt, Thread;

(* Five workers assemble a part each for every product; a product is done
   when all its parts are, and no worker starts on the next product before
   then. The checkpoint is a barrier that can be used again: a mutex, a
   condition and a generation number that the last worker to arrive
   advances. Each worker takes a different time for a part. Every worker
   checks that all parts of the previous product were done when it starts
   a new one; the main thread reports the products. The output does not
   depend on the order the threads run in. *)

CONST
  Workers = 5;
  Products = 8;

TYPE
  Barrier = MUTEX OBJECT
    parties, waiting := 0;
    generation := 0;
    released: Thread.Condition;
  METHODS
    init (n: CARDINAL): Barrier := BarrierInit;
    await () := Await;
  END;

PROCEDURE BarrierInit (b: Barrier; n: CARDINAL): Barrier =
  BEGIN
    b.parties := n;
    b.released := NEW (Thread.Condition);
    RETURN b
  END BarrierInit;

PROCEDURE Await (b: Barrier) =
  VAR gen: INTEGER;
  BEGIN
    LOCK b DO
      gen := b.generation;
      INC (b.waiting);
      IF b.waiting = b.parties THEN
        b.waiting := 0;
        INC (b.generation);
        Thread.Broadcast (b.released)
      ELSE
        WHILE gen = b.generation DO Thread.Wait (b, b.released) END
      END
    END
  END Await;

VAR
  checkpoint := NEW (Barrier).init (Workers + 1);     (* the workers and main *)
  mu := NEW (MUTEX);
  partsDone: ARRAY [1 .. Products] OF CARDINAL;        (* parts of every product *)
  violations := 0;

TYPE
  Worker = Thread.Closure OBJECT id: CARDINAL OVERRIDES apply := Work END;

PROCEDURE Work (w: Worker): REFANY =
  BEGIN
    FOR p := 1 TO Products DO
      LOCK mu DO
        IF p > 1 AND partsDone[p - 1] # Workers THEN INC (violations) END
      END;
      (* assembling takes a while, longer for some workers *)
      Thread.Pause (FLOAT ((w.id * 7 + p * 3) MOD 5, LONGREAL) * 0.002D0);
      LOCK mu DO INC (partsDone[p]) END;
      checkpoint.await ()
    END;
    RETURN NIL
  END Work;

VAR
  threads: ARRAY [1 .. Workers] OF Thread.T;

BEGIN
  FOR p := 1 TO Products DO partsDone[p] := 0 END;
  FOR i := 1 TO Workers DO threads[i] := Thread.Fork (NEW (Worker, id := i)) END;
  FOR p := 1 TO Products DO
    checkpoint.await ();                  (* all parts of product p are done *)
    LOCK mu DO
      IO.Put ("product " & Fmt.Int (p) & ": " & Fmt.Int (partsDone[p]) & " parts\n")
    END
  END;
  FOR i := 1 TO Workers DO EVAL Thread.Join (threads[i]) END;
  IO.Put ("workers that started a product too early: " & Fmt.Int (violations) & "\n")
END Checkpoint.
