(* An exception that leaves two loops at once. *)

MODULE Search EXPORTS Main;

IMPORT IO, Fmt;

CONST N = 20;

EXCEPTION Found;

VAR a, b, c := 0;

BEGIN
  (* the smallest Pythagorean triple with a + b + c = 24 *)
  TRY
    FOR i := 1 TO N DO
      FOR j := i TO N DO
        WITH k = 24 - i - j DO
          IF k > j AND i * i + j * j = k * k THEN
            a := i;
            b := j;
            c := k;
            RAISE Found;
          END;
        END;
      END;
    END;
    IO.Put ("none\n");
  EXCEPT
    Found => IO.Put (Fmt.Int (a) & " " & Fmt.Int (b) & " " & Fmt.Int (c)
                       & "\n");
  END;
END Search.
