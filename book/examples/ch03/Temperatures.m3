(* Two names for one type. *)

MODULE Temperatures EXPORTS Main;

IMPORT IO, Fmt;

TYPE
  Celsius = REAL;
  Fahrenheit = REAL;

PROCEDURE ToFahrenheit (c: Celsius): Fahrenheit =
  BEGIN
    RETURN c * 9.0 / 5.0 + 32.0;
  END ToFahrenheit;

VAR
  room: Celsius := 20.0;
  fever: Fahrenheit := 102.0;

BEGIN
  IO.Put (Fmt.Real (ToFahrenheit (room)) & "\n");
  IO.Put (Fmt.Real (ToFahrenheit (fever)) & "\n");   (* wrong, but legal *)
END Temperatures.
