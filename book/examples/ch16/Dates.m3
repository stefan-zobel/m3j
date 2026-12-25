(* Times and dates: Time, Date and FmtTime. *)

MODULE Dates EXPORTS Main;

IMPORT IO, Fmt, Time, Date, FmtTime;

<*FATAL Date.Error*>

CONST Day = 24.0D0 * 60.0D0 * 60.0D0;  (* seconds *)

PROCEDURE At (year: CARDINAL; month: Date.Month; day: [1 .. 31]): Time.T
  RAISES {Date.Error} =
  BEGIN
    RETURN Date.ToTime (Date.T {year := year, month := month, day := day,
                                hour := 12, minute := 0, second := 0,
                                offset := 0, zone := "UTC",
                                weekDay := Date.WeekDay.Sun});
  END At;

VAR
  start := Time.Now ();
  report := At (1989, Date.Month.Nov, 1);
  today := At (2026, Date.Month.Dec, 25);
  later := Date.FromTime (today + 100.0D0 * Day, Date.UTC);

BEGIN
  IO.Put (FmtTime.Long (report, Date.UTC) & "\n");
  IO.Put (FmtTime.Long (today, Date.UTC) & "\n");
  IO.Put (Fmt.Int (ROUND ((today - report) / Day)) & " days apart\n");
  IO.Put ("100 days later: " & FmtTime.DateLong (later) & ", a "
            & ARRAY Date.WeekDay OF TEXT {
                "Sunday", "Monday", "Tuesday", "Wednesday", "Thursday",
                "Friday", "Saturday"}[later.weekDay] & "\n");
  IO.Put ("the clock advances: " & Fmt.Bool (Time.Now () >= start) & "\n");
END Dates.
