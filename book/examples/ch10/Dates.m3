(* A client of the interface Gregorian. *)

MODULE Dates EXPORTS Main;

IMPORT IO, Fmt, Gregorian;

PROCEDURE Show (t: TEXT) =
  BEGIN
    TRY
      WITH d = Gregorian.Parse (t),
           days = Gregorian.ToDays (d) DO
        IO.Put (Gregorian.Format (d) & " is a "
                  & Gregorian.WeekDayNames[Gregorian.DayOfWeek (d)]
                  & ", day " & Fmt.Int (days) & "; 1000 days later is "
                  & Gregorian.Format (Gregorian.FromDays (days + 1000))
                  & "\n");
      END;
    EXCEPT
      Gregorian.Error (why) => IO.Put ("error: " & why & "\n");
    END;
  END Show;

<*FATAL Gregorian.Error*>

VAR
  report := Gregorian.New (1989, 11, 1);
  today := Gregorian.New (2026, 12, 25);

BEGIN
  Show ("1970-01-01");
  Show ("2000-02-29");
  Show ("1969-07-20");
  Show ("1582-10-15");
  Show ("2026-02-29");
  Show ("2026-13-01");
  Show ("Christmas");
  IO.Put (Fmt.Int (Gregorian.ToDays (today) - Gregorian.ToDays (report))
            & " days from " & Gregorian.Format (report) & " to "
            & Gregorian.Format (today) & "\n");
END Dates.
