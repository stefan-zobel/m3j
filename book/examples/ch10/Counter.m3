MODULE Counter;

VAR count: CARDINAL := 0;       (* private to the module *)

PROCEDURE Increment (by: CARDINAL := 1) =
  BEGIN
    INC (count, by);
  END Increment;

PROCEDURE Value (): CARDINAL =
  BEGIN
    RETURN count;
  END Value;

PROCEDURE Reset () =
  BEGIN
    count := 0;
  END Reset;

BEGIN
END Counter.
