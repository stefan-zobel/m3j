(* A procedure that raises an exception that its RAISES clause does not
   list. *)

MODULE NotListed EXPORTS Main;

IMPORT IO, Text;

EXCEPTION Empty;

PROCEDURE First (t: TEXT): CHAR RAISES {Empty} =
  BEGIN
    IF t = NIL OR Text.Length (t) = 0 THEN RAISE Empty END;
    RETURN Text.GetChar (t, 0);
  END First;

PROCEDURE Initial (name: TEXT): CHAR =
  BEGIN
    RETURN First (name);
  END Initial;

BEGIN
  IO.PutChar (Initial ("Ada"));
  IO.PutChar (Initial (""));
  IO.Put ("\n");
END NotListed.
