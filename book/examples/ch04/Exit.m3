(* LOOP and EXIT: the first number above 100 that is the sum of two
   squares in two ways. *)

MODULE Exit EXPORTS Main;

IMPORT IO, Fmt;

(* Ways returns in how many ways n is a sum a*a + b*b with 1 <= a <= b. *)
PROCEDURE Ways (n: CARDINAL): CARDINAL =
  VAR ways := 0; a := 1;
  BEGIN
    LOOP
      WITH rest = n - a * a DO
        IF rest < a * a THEN EXIT END;
        VAR b := a;
        BEGIN
          WHILE b * b < rest DO INC (b) END;
          IF b * b = rest THEN INC (ways) END;
        END;
      END;
      INC (a);
    END;
    RETURN ways;
  END Ways;

VAR n := 101;

BEGIN
  LOOP
    IF Ways (n) >= 2 THEN EXIT END;
    INC (n);
  END;
  IO.Put (Fmt.Int (n) & "\n");
END Exit.
