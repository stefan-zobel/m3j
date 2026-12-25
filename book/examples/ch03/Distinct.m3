(* Two record types with different field names are different types. *)

MODULE Distinct EXPORTS Main;

IMPORT IO, Fmt;

TYPE
  Celsius = RECORD degrees: REAL END;
  Fahrenheit = RECORD degreesF: REAL END;

PROCEDURE ToFahrenheit (c: Celsius): Fahrenheit =
  BEGIN
    RETURN Fahrenheit {c.degrees * 9.0 / 5.0 + 32.0};
  END ToFahrenheit;

VAR fever := Fahrenheit {102.0};

BEGIN
  IO.Put (Fmt.Real (ToFahrenheit (fever).degreesF) & "\n");
END Distinct.
