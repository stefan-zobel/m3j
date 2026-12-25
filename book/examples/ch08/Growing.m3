(* An array that grows: the primes below a limit, collected without
   knowing their number in advance. *)

MODULE Growing EXPORTS Main;

IMPORT IO, Fmt;

TYPE Numbers = REF ARRAY OF INTEGER;

VAR
  primes := NEW (Numbers, 4);   (* room for 4 primes at first *)
  count := 0;                   (* the primes found so far *)

PROCEDURE Add (p: INTEGER) =
  BEGIN
    IF count = NUMBER (primes^) THEN
      VAR bigger := NEW (Numbers, 2 * NUMBER (primes^));
      BEGIN
        SUBARRAY (bigger^, 0, count) := primes^;
        primes := bigger;
        IO.Put ("grown to " & Fmt.Int (NUMBER (primes^)) & "\n");
      END;
    END;
    primes[count] := p;
    INC (count);
  END Add;

PROCEDURE IsPrime (n: INTEGER): BOOLEAN =
  BEGIN
    FOR i := 0 TO count - 1 DO
      WITH p = primes[i] DO
        IF p * p > n THEN RETURN TRUE END;
        IF n MOD p = 0 THEN RETURN FALSE END;
      END;
    END;
    RETURN TRUE;
  END IsPrime;

BEGIN
  FOR n := 2 TO 100 DO
    IF IsPrime (n) THEN Add (n) END;
  END;
  IO.Put (Fmt.Int (count) & " primes:");
  FOR i := 0 TO count - 1 DO IO.Put (" " & Fmt.Int (primes[i])) END;
  IO.Put ("\n");
END Growing.
