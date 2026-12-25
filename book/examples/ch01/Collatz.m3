(* Which start below 1000 has the longest Collatz sequence? *)

MODULE Collatz EXPORTS Main;

IMPORT IO, Fmt;

(* Steps returns the number of steps that the Collatz sequence of n takes
   to reach 1. *)
PROCEDURE Steps (n: INTEGER): INTEGER =
  VAR count := 0;
  BEGIN
    WHILE n # 1 DO
      IF n MOD 2 = 0 THEN
        n := n DIV 2;
      ELSE
        n := 3 * n + 1;
      END;
      INC (count);
    END;
    RETURN count;
  END Steps;

VAR bestStart, bestSteps := 0;

BEGIN
  FOR n := 1 TO 999 DO
    WITH s = Steps (n) DO
      IF s > bestSteps THEN
        bestStart := n;
        bestSteps := s;
      END;
    END;
  END;
  IO.Put ("Below 1000, " & Fmt.Int (bestStart) & " takes the most steps: "
            & Fmt.Int (bestSteps) & "\n");
END Collatz.
