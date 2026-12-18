(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Generator/Exponential:
   https://rosettacode.org/wiki/Generator/Exponential *)

MODULE GeneratorExponential EXPORTS Main;

IMPORT IO, Fmt, Thread;

(* A generator is a thread that produces values one at a time, handing each
   over and waiting until the next is wanted; the consumer stops it when it
   wants no more. Powers (x^2, x^3) are generators; a filter is a
   generator too, made from two others: the squares that are not cubes.
   Of the filtered values the first 20 are dropped and the next 10 shown. *)

EXCEPTION Stopped;

TYPE
  Generator = Thread.Closure OBJECT
    mu: MUTEX;
    changed: Thread.Condition;
    full := FALSE;
    stop := FALSE;
    finished := FALSE;
    value := 0;
    thread: Thread.T;
  METHODS
    produce () RAISES {Stopped};      (* calls yield for every value *)
    start (): Generator := Start;
    yield (v: INTEGER) RAISES {Stopped} := Yield;
    next (): INTEGER := Next;
    close () := Close;
  OVERRIDES
    apply := Run;
  END;

  Power = Generator OBJECT
    exponent: CARDINAL;
  OVERRIDES
    produce := ProducePowers;
  END;

  Filter = Generator OBJECT
    from, without: Generator;      (* the values of from that are not in without *)
  OVERRIDES
    produce := ProduceFiltered;
  END;

PROCEDURE Start (g: Generator): Generator =
  BEGIN
    g.mu := NEW (MUTEX);
    g.changed := NEW (Thread.Condition);
    g.thread := Thread.Fork (g);
    RETURN g
  END Start;

PROCEDURE Run (g: Generator): REFANY =
  BEGIN
    TRY g.produce () EXCEPT Stopped => END;
    LOCK g.mu DO g.finished := TRUE; Thread.Broadcast (g.changed) END;
    RETURN NIL
  END Run;

PROCEDURE Yield (g: Generator; v: INTEGER) RAISES {Stopped} =
  BEGIN
    LOCK g.mu DO
      WHILE g.full AND NOT g.stop DO Thread.Wait (g.mu, g.changed) END;
      IF g.stop THEN RAISE Stopped END;
      g.value := v;
      g.full := TRUE;
      Thread.Broadcast (g.changed)
    END
  END Yield;

PROCEDURE Next (g: Generator): INTEGER =
  BEGIN
    LOCK g.mu DO
      WHILE NOT g.full DO Thread.Wait (g.mu, g.changed) END;
      g.full := FALSE;
      Thread.Broadcast (g.changed);
      RETURN g.value
    END
  END Next;

PROCEDURE Close (g: Generator) =
  BEGIN
    LOCK g.mu DO g.stop := TRUE; Thread.Broadcast (g.changed) END;
    EVAL Thread.Join (g.thread)
  END Close;

PROCEDURE ProducePowers (p: Power) RAISES {Stopped} =
  VAR v: INTEGER;
  BEGIN
    FOR x := 0 TO LAST (INTEGER) DO
      v := 1;
      FOR i := 1 TO p.exponent DO v := v * x END;
      p.yield (v)
    END
  END ProducePowers;

PROCEDURE ProduceFiltered (f: Filter) RAISES {Stopped} =
  VAR v: INTEGER; w := f.without.next ();
  BEGIN
    TRY
      LOOP
        v := f.from.next ();
        WHILE w < v DO w := f.without.next () END;
        IF v # w THEN f.yield (v) END
      END
    FINALLY
      f.from.close ();
      f.without.close ()
    END
  END ProduceFiltered;

VAR
  squares := NEW (Power, exponent := 2).start ();
  cubes := NEW (Power, exponent := 3).start ();
  filtered := NEW (Filter, from := squares, without := cubes).start ();

BEGIN
  FOR i := 1 TO 20 DO EVAL filtered.next () END;
  IO.Put ("the 21st to 30th squares that are not cubes:");
  FOR i := 1 TO 10 DO IO.Put (" " & Fmt.Int (filtered.next ())) END;
  IO.Put ("\n");
  filtered.close ();
  IO.Put ("all generators stopped\n")
END GeneratorExponential.
