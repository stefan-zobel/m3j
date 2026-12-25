(* Objects with state: counters, created by an initialization method. *)

MODULE Counters EXPORTS Main;

IMPORT IO, Fmt;

TYPE
  Counter = OBJECT
    count := 0;
    step: INTEGER;
  METHODS
    init (start, step: INTEGER := 1): Counter := Init;
    next (): INTEGER := Next;
  END;

PROCEDURE Init (self: Counter; start, step: INTEGER := 1): Counter =
  BEGIN
    self.count := start;
    self.step := step;
    RETURN self;
  END Init;

PROCEDURE Next (self: Counter): INTEGER =
  VAR value := self.count;
  BEGIN
    INC (self.count, self.step);
    RETURN value;
  END Next;

VAR
  a := NEW (Counter).init ();
  b := NEW (Counter).init (start := 100, step := -10);
  c := a;                       (* the same counter as a *)

BEGIN
  FOR i := 1 TO 3 DO
    IO.Put (Fmt.Int (a.next ()) & " " & Fmt.Int (b.next ()) & "\n");
  END;
  IO.Put (Fmt.Int (c.next ()) & " " & Fmt.Bool (a = c) & "\n");
END Counters.
