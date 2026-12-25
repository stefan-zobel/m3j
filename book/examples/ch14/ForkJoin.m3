(* Fork and Join: summing parts of a range in parallel. *)

MODULE ForkJoin EXPORTS Main;

IMPORT IO, Fmt, Thread;

TYPE
  Summer = Thread.Closure OBJECT
    from, to: INTEGER;
  OVERRIDES
    apply := Sum;
  END;
  IntRef = REF INTEGER;

PROCEDURE Sum (self: Summer): REFANY =
  VAR result := NEW (IntRef);
  BEGIN
    result^ := 0;
    FOR i := self.from TO self.to DO INC (result^, i) END;
    RETURN result;
  END Sum;

CONST
  N = 1000000;
  Parts = 4;

VAR
  threads: ARRAY [1 .. Parts] OF Thread.T;
  total := 0;

BEGIN
  FOR p := 1 TO Parts DO
    threads[p] := Thread.Fork (NEW (Summer, from := (p - 1) * N DIV Parts + 1,
                                    to := p * N DIV Parts));
  END;
  FOR p := 1 TO Parts DO
    WITH part = NARROW (Thread.Join (threads[p]), IntRef)^ DO
      IO.Put ("part " & Fmt.Int (p) & ": " & Fmt.Int (part) & "\n");
      INC (total, part);
    END;
  END;
  IO.Put ("total " & Fmt.Int (total) & ", expected "
            & Fmt.Int (N * (N + 1) DIV 2) & "\n");
END ForkJoin.
