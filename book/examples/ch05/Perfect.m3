(* A nested procedure as an argument: perfect numbers. *)

MODULE Perfect EXPORTS Main;

IMPORT IO, Fmt;

TYPE Visitor = PROCEDURE (d: CARDINAL);

(* ForEachDivisor calls visit for each divisor of n that is less than n. *)
PROCEDURE ForEachDivisor (n: CARDINAL; visit: Visitor) =
  BEGIN
    FOR d := 1 TO n DIV 2 DO
      IF n MOD d = 0 THEN visit (d) END;
    END;
  END ForEachDivisor;

PROCEDURE SumOfDivisors (n: CARDINAL): CARDINAL =
  VAR sum := 0;

  PROCEDURE Add (d: CARDINAL) =
    BEGIN
      INC (sum, d);             (* the variable of SumOfDivisors *)
    END Add;

  BEGIN
    ForEachDivisor (n, Add);
    RETURN sum;
  END SumOfDivisors;

BEGIN
  FOR n := 2 TO 10000 DO
    IF SumOfDivisors (n) = n THEN IO.Put (Fmt.Int (n) & " ") END;
  END;
  IO.Put ("\n");
END Perfect.
