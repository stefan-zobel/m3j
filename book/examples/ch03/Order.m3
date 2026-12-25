(* Declarations can be used before they appear. *)

MODULE Order EXPORTS Main;

IMPORT IO, Fmt;

CONST
  Area = Width * Height;        (* Width and Height come below *)
  Width = 8;
  Height = 5;

PROCEDURE IsEven (n: CARDINAL): BOOLEAN =
  BEGIN
    IF n = 0 THEN RETURN TRUE ELSE RETURN IsOdd (n - 1) END;
  END IsEven;

PROCEDURE IsOdd (n: CARDINAL): BOOLEAN =
  BEGIN
    IF n = 0 THEN RETURN FALSE ELSE RETURN IsEven (n - 1) END;
  END IsOdd;

BEGIN
  IO.Put ("Area: " & Fmt.Int (Area) & "\n");
  IO.Put ("Is 7 even? " & Fmt.Bool (IsEven (7)) & "\n");
END Order.
