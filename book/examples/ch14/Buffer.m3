(* A bounded buffer between a producer and a consumer, with a mutex and
   two condition variables. *)

MODULE Buffer EXPORTS Main;

IMPORT IO, Fmt, Thread;

CONST Size = 3;                 (* the capacity of the buffer *)

VAR
  mutex := NEW (MUTEX);
  nonEmpty := NEW (Thread.Condition);   (* signaled when an item comes *)
  nonFull := NEW (Thread.Condition);    (* signaled when an item goes *)
  items: ARRAY [0 .. Size - 1] OF INTEGER;      (* a ring buffer *)
  first := 0;                   (* the index of the oldest item *)
  count := 0;                   (* the number of items *)

PROCEDURE Put (x: INTEGER) =
  BEGIN
    LOCK mutex DO
      WHILE count = Size DO Thread.Wait (mutex, nonFull) END;
      items[(first + count) MOD Size] := x;
      INC (count);
      Thread.Signal (nonEmpty);
    END;
  END Put;

PROCEDURE Get (): INTEGER =
  VAR x: INTEGER;
  BEGIN
    LOCK mutex DO
      WHILE count = 0 DO Thread.Wait (mutex, nonEmpty) END;
      x := items[first];
      first := (first + 1) MOD Size;
      DEC (count);
      Thread.Signal (nonFull);
    END;
    RETURN x;
  END Get;

TYPE Producer = Thread.Closure OBJECT n: CARDINAL OVERRIDES apply := Produce END;

PROCEDURE Produce (self: Producer): REFANY =
  BEGIN
    FOR i := 1 TO self.n DO Put (i * i) END;
    Put (-1);                   (* the end *)
    RETURN NIL;
  END Produce;

VAR
  producer := Thread.Fork (NEW (Producer, n := 10));
  sum := 0;

BEGIN
  LOOP
    WITH x = Get () DO
      IF x < 0 THEN EXIT END;
      IF sum > 0 THEN IO.Put (" ") END;
      IO.Put (Fmt.Int (x));
      INC (sum, x);
    END;
  END;
  EVAL Thread.Join (producer);
  IO.Put ("\nsum " & Fmt.Int (sum) & "\n");
END Buffer.
