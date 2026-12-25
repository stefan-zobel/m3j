(* Random numbers: throwing two dice, and estimating pi. *)

MODULE Dice EXPORTS Main;

IMPORT IO, Fmt, Random;

CONST Throws = 36000;

VAR
  random := NEW (Random.Default).init (fixed := TRUE);
  counts := ARRAY [2 .. 12] OF CARDINAL {0, ..};
  inside := 0;

BEGIN
  FOR i := 1 TO Throws DO
    INC (counts[random.integer (1, 6) + random.integer (1, 6)]);
  END;
  FOR sum := FIRST (counts) TO LAST (counts) DO
    IO.Put (Fmt.Pad (Fmt.Int (sum), 2) & Fmt.Pad (Fmt.Int (counts[sum]), 6)
              & "  " & Fmt.Pad ("", counts[sum] DIV 200, '*') & "\n");
  END;
  FOR i := 1 TO Throws DO
    WITH x = random.longreal (), y = random.longreal () DO
      IF x * x + y * y <= 1.0D0 THEN INC (inside) END;
    END;
  END;
  IO.Put ("pi is about "
            & Fmt.LongReal (4.0D0 * FLOAT (inside, LONGREAL)
                              / FLOAT (Throws, LONGREAL), Fmt.Style.Fix, 3)
            & "\n");
END Dice.
