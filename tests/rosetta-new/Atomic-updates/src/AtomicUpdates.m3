(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Atomic updates: https://rosettacode.org/wiki/Atomic_updates *)

MODULE AtomicUpdates EXPORTS Main;

IMPORT IO, Fmt, Thread, Word;

(* Buckets of values, shared by three threads: one makes two buckets more
   equal, one moves a random amount from one bucket to another (never more
   than there is), and one takes snapshots of all buckets. Every operation
   holds the lock of the buckets, so the total never changes and no value
   goes below zero. The values themselves depend on how the threads run;
   what is printed does not. *)

CONST
  N = 10;
  Snapshots = 25;
  Moves = 20000;

TYPE
  Buckets = MUTEX OBJECT
    v: ARRAY [0 .. N - 1] OF INTEGER;
  METHODS
    transfer (from, to: [0 .. N - 1]; amount: CARDINAL) := Transfer;
    get (i: [0 .. N - 1]): INTEGER := Get;
  END;

PROCEDURE Transfer (b: Buckets; from, to: [0 .. N - 1]; amount: CARDINAL) =
  BEGIN
    LOCK b DO
      amount := MIN (amount, b.v[from]);
      DEC (b.v[from], amount);
      INC (b.v[to], amount)
    END
  END Transfer;

PROCEDURE Get (b: Buckets; i: [0 .. N - 1]): INTEGER =
  BEGIN
    LOCK b DO RETURN b.v[i] END
  END Get;

VAR buckets := NEW (Buckets);

TYPE
  Mover = Thread.Closure OBJECT
    seed: Word.T;
    equalize: BOOLEAN;
  OVERRIDES
    apply := Move;
  END;

PROCEDURE Rand (m: Mover; n: CARDINAL): CARDINAL =
  BEGIN
    m.seed := Word.Plus (Word.Times (m.seed, 6364136223846793005), 1442695040888963407);
    RETURN Word.Mod (Word.RightShift (m.seed, 33), n)
  END Rand;

PROCEDURE Move (m: Mover): REFANY =
  VAR a, b: [0 .. N - 1]; d: INTEGER;
  BEGIN
    FOR i := 1 TO Moves DO
      a := Rand (m, N);
      b := Rand (m, N);
      IF m.equalize THEN
        (* half the difference goes from the fuller bucket to the other *)
        LOCK buckets DO
          d := (buckets.v[a] - buckets.v[b]) DIV 2;
          IF d > 0 THEN
            DEC (buckets.v[a], d); INC (buckets.v[b], d)
          ELSIF d < 0 THEN
            INC (buckets.v[a], -d); DEC (buckets.v[b], -d)
          END
        END
      ELSE
        buckets.transfer (a, b, Rand (m, 50))
      END
    END;
    RETURN NIL
  END Move;

VAR
  t1, t2: Thread.T;
  total, bad := 0;
  negative := FALSE;
  snapshot: ARRAY [0 .. N - 1] OF INTEGER;

BEGIN
  FOR i := 0 TO N - 1 DO buckets.v[i] := 10 * i END;       (* a total of 450 *)
  t1 := Thread.Fork (NEW (Mover, seed := 1, equalize := TRUE));
  t2 := Thread.Fork (NEW (Mover, seed := 2, equalize := FALSE));
  FOR s := 1 TO Snapshots DO
    LOCK buckets DO snapshot := buckets.v END;
    total := 0;
    FOR i := 0 TO N - 1 DO
      INC (total, snapshot[i]);
      IF snapshot[i] < 0 THEN negative := TRUE END
    END;
    IF total # 450 THEN INC (bad) END;
    Thread.Pause (0.001D0)
  END;
  EVAL Thread.Join (t1);
  EVAL Thread.Join (t2);
  total := 0;
  FOR i := 0 TO N - 1 DO INC (total, buckets.get (i)) END;
  IO.Put (Fmt.Int (Snapshots) & " snapshots while the buckets changed, "
            & Fmt.Int (bad) & " with a total other than 450\n");
  IO.Put ("a bucket below zero: " & Fmt.Bool (negative) & "\n");
  IO.Put ("total at the end: " & Fmt.Int (total) & "\n")
END AtomicUpdates.
