(* Arrays of fixed size. *)

MODULE Arrays EXPORTS Main;

IMPORT IO, Fmt;

TYPE
  Day = {Mon, Tue, Wed, Thu, Fri, Sat, Sun};
  Hours = ARRAY Day OF [0 .. 24];
  Counts = ARRAY ['a' .. 'z'] OF CARDINAL;

VAR
  work := Hours {8, 8, 8, 8, 6, 0, 0};
  copy: Hours;
  counts := Counts {0, ..};
  primes := ARRAY [1 .. 6] OF INTEGER {2, 3, 5, 7, 11, 13};
  total := 0;

BEGIN
  FOR d := FIRST (Day) TO LAST (Day) DO INC (total, work[d]) END;
  IO.Put ("hours: " & Fmt.Int (total) & "\n");

  copy := work;                 (* copies all seven elements *)
  work[Day.Sat] := 4;
  IO.Put ("Saturday: " & Fmt.Int (work[Day.Sat]) & " and "
            & Fmt.Int (copy[Day.Sat]) & ", equal: "
            & Fmt.Bool (work = copy) & "\n");

  FOR i := 0 TO 25 BY 7 DO
    INC (counts[VAL (ORD ('a') + i, CHAR)]);
  END;
  IO.Put ("a: " & Fmt.Int (counts['a']) & ", b: " & Fmt.Int (counts['b'])
            & ", h: " & Fmt.Int (counts['h']) & "\n");

  IO.Put (Fmt.Int (NUMBER (primes)) & " primes, from index "
            & Fmt.Int (FIRST (primes)) & " to " & Fmt.Int (LAST (primes))
            & ", the last is " & Fmt.Int (primes[LAST (primes)]) & "\n");
END Arrays.
