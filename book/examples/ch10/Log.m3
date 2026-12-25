MODULE Log;

IMPORT IO, Fmt;

VAR count := 0;

PROCEDURE Put (message: TEXT) =
  BEGIN
    INC (count);
    IO.Put (Fmt.Int (count) & ": " & message & "\n");
  END Put;

BEGIN
  Put ("Log initialized");
END Log.
