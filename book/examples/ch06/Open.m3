(* Open array parameters and SUBARRAY. *)

MODULE Open EXPORTS Main;

IMPORT IO, Fmt;

PROCEDURE Sum (READONLY a: ARRAY OF INTEGER): INTEGER =
  VAR sum := 0;
  BEGIN
    FOR i := FIRST (a) TO LAST (a) DO INC (sum, a[i]) END;
    RETURN sum;
  END Sum;

PROCEDURE Reverse (VAR a: ARRAY OF INTEGER) =
  VAR j := LAST (a);
  BEGIN
    FOR i := 0 TO NUMBER (a) DIV 2 - 1 DO
      WITH t = a[i] DO
        VAR copy := t;
        BEGIN
          t := a[j];
          a[j] := copy;
        END;
      END;
      DEC (j);
    END;
  END Reverse;

PROCEDURE Put (READONLY a: ARRAY OF INTEGER) =
  BEGIN
    FOR i := 0 TO LAST (a) DO
      IF i > 0 THEN IO.Put (" ") END;
      IO.Put (Fmt.Int (a[i]));
    END;
    IO.Put ("\n");
  END Put;

VAR
  small := ARRAY [1 .. 3] OF INTEGER {10, 20, 30};
  digits := ARRAY [0 .. 9] OF INTEGER {0, 1, 2, 3, 4, 5, 6, 7, 8, 9};

BEGIN
  IO.Put (Fmt.Int (Sum (small)) & " " & Fmt.Int (Sum (digits)) & "\n");
  Reverse (digits);
  Put (digits);
  Reverse (SUBARRAY (digits, 2, 6));
  Put (digits);
  IO.Put (Fmt.Int (Sum (SUBARRAY (digits, 0, 3))) & "\n");
  Put (ARRAY OF INTEGER {1, 1, 2, 3, 5, 8});
END Open.
