(* The calendar of a month, in the layout of the Unix program cal. *)

MODULE Calendar EXPORTS Main;

IMPORT IO, Fmt, Text;

TYPE
  Month = {Jan, Feb, Mar, Apr, May, Jun, Jul, Aug, Sep, Oct, Nov, Dec};
  Day = {Sun, Mon, Tue, Wed, Thu, Fri, Sat};
  Year = [1583 .. 9999];        (* the years of the Gregorian calendar *)
  DayOfMonth = [1 .. 31];

CONST
  MonthNames = ARRAY Month OF TEXT {
    "January", "February", "March", "April", "May", "June", "July",
    "August", "September", "October", "November", "December"};
  DayNames = ARRAY Day OF TEXT {"Su", "Mo", "Tu", "We", "Th", "Fr", "Sa"};
  Width = 20;                   (* the width of a calendar *)

PROCEDURE IsLeap (y: Year): BOOLEAN =
  BEGIN
    RETURN y MOD 4 = 0 AND (y MOD 100 # 0 OR y MOD 400 = 0);
  END IsLeap;

PROCEDURE Length (m: Month; y: Year): DayOfMonth =
  BEGIN
    IF m = Month.Feb THEN
      IF IsLeap (y) THEN RETURN 29 ELSE RETURN 28 END;
    ELSIF m = Month.Apr OR m = Month.Jun OR m = Month.Sep
            OR m = Month.Nov THEN
      RETURN 30;
    ELSE
      RETURN 31;
    END;
  END Length;

(* WeekDay returns the day of the week of a date, by Zeller's congruence,
   which counts January and February as the months 13 and 14 of the year
   before. *)
PROCEDURE WeekDay (d: DayOfMonth; m: Month; y: Year): Day =
  VAR
    month := ORD (m) + 1;
    year: INTEGER := y;
  BEGIN
    IF month < 3 THEN
      INC (month, 12);
      DEC (year);
    END;
    WITH k = year MOD 100,
         j = year DIV 100,
         h = (d + 13 * (month + 1) DIV 5 + k + k DIV 4 + j DIV 4 + 5 * j)
               MOD 7 DO
      (* h is 0 for a Saturday, 1 for a Sunday, and so on. *)
      RETURN VAL ((h + 6) MOD 7, Day);
    END;
  END WeekDay;

PROCEDURE PutMonth (m: Month; y: Year) =
  VAR
    title := MonthNames[m] & " " & Fmt.Int (y);
    first := WeekDay (1, m, y);
    column := ORD (first);
  BEGIN
    IO.Put (Fmt.Pad (title, (Width + Text.Length (title)) DIV 2) & "\n");
    FOR d := FIRST (Day) TO LAST (Day) DO
      IF d # FIRST (Day) THEN IO.Put (" ") END;
      IO.Put (DayNames[d]);
    END;
    IO.Put ("\n");
    FOR c := 0 TO column - 1 DO
      IF c > 0 THEN IO.Put (" ") END;
      IO.Put ("  ");
    END;
    FOR d := 1 TO Length (m, y) DO
      IF column > 0 THEN IO.Put (" ") END;
      IO.Put (Fmt.Pad (Fmt.Int (d), 2));
      IF column = 6 THEN
        IO.Put ("\n");
        column := 0;
      ELSE
        INC (column);
      END;
    END;
    IF column # 0 THEN IO.Put ("\n") END;
  END PutMonth;

BEGIN
  PutMonth (Month.Dec, 2026);
  IO.Put ("\n");
  PutMonth (Month.Feb, 2024);
END Calendar.
