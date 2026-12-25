(* An enumeration of the days of the week. *)

MODULE Days EXPORTS Main;

IMPORT IO, Fmt;

TYPE Day = {Mon, Tue, Wed, Thu, Fri, Sat, Sun};

CONST Names = ARRAY Day OF TEXT {"Monday", "Tuesday", "Wednesday",
                                 "Thursday", "Friday", "Saturday", "Sunday"};

PROCEDURE Next (d: Day): Day =
  BEGIN
    RETURN VAL ((ORD (d) + 1) MOD NUMBER (Day), Day);
  END Next;

VAR today := Day.Fri;

BEGIN
  FOR d := FIRST (Day) TO LAST (Day) DO
    IO.Put (Fmt.Int (ORD (d)) & " " & Names[d]);
    IF d >= Day.Sat THEN IO.Put (" (weekend)") END;
    IO.Put ("\n");
  END;
  FOR i := 1 TO 3 DO
    today := Next (today);
  END;
  IO.Put ("Three days after Friday comes " & Names[today] & ".\n");
END Days.
