MODULE Gregorian;

IMPORT Fmt, Scan, Text, Lex, FloatMode;

CONST
  MonthNames = ARRAY Month OF TEXT {
    "January", "February", "March", "April", "May", "June", "July",
    "August", "September", "October", "November", "December"};
  Epoch = 719468;               (* the days from 1 March 0 to 1 January 1970 *)
  DaysPerEra = 146097;          (* the days of 400 years *)

PROCEDURE IsLeap (year: INTEGER): BOOLEAN =
  BEGIN
    RETURN year MOD 4 = 0 AND (year MOD 100 # 0 OR year MOD 400 = 0);
  END IsLeap;

PROCEDURE Length (year: INTEGER; month: Month): Day =
  BEGIN
    CASE month OF
    | 2 => IF IsLeap (year) THEN RETURN 29 ELSE RETURN 28 END;
    | 4, 6, 9, 11 => RETURN 30;
    ELSE RETURN 31;
    END;
  END Length;

PROCEDURE New (year: INTEGER; month: Month; day: Day): T RAISES {Error} =
  BEGIN
    IF day > Length (year, month) THEN
      RAISE Error (MonthNames[month] & " " & Fmt.Int (year)
                     & " has no day " & Fmt.Int (day));
    END;
    RETURN T {year, month, day};
  END New;

PROCEDURE Parse (t: TEXT): T RAISES {Error} =
  VAR dash1, dash2: INTEGER;
  BEGIN
    dash1 := Text.FindChar (t, '-', 1);   (* the year may have a sign *)
    dash2 := Text.FindChar (t, '-', dash1 + 1);
    IF dash1 < 0 OR dash2 < 0 THEN
      RAISE Error ("\"" & t & "\" is not of the form YYYY-MM-DD");
    END;
    TRY
      WITH year = Scan.Int (Text.Sub (t, 0, dash1)),
           month = Scan.Int (Text.Sub (t, dash1 + 1, dash2 - dash1 - 1)),
           day = Scan.Int (Text.Sub (t, dash2 + 1)) DO
        IF month < FIRST (Month) OR month > LAST (Month) THEN
          RAISE Error ("there is no month " & Fmt.Int (month));
        END;
        IF day < FIRST (Day) OR day > LAST (Day) THEN
          RAISE Error ("there is no day " & Fmt.Int (day));
        END;
        RETURN New (year, month, day);
      END;
    EXCEPT
    | Lex.Error, FloatMode.Trap =>
        RAISE Error ("\"" & t & "\" is not of the form YYYY-MM-DD");
    END;
  END Parse;

PROCEDURE Format (READONLY d: T): TEXT =
  BEGIN
    RETURN Fmt.Pad (Fmt.Int (d.year), 4, '0') & "-"
             & Fmt.Pad (Fmt.Int (d.month), 2, '0') & "-"
             & Fmt.Pad (Fmt.Int (d.day), 2, '0');
  END Format;

(* ToDays and FromDays count years from 1 March, so that the leap day is
   the last day of a year, and divide time into eras of 400 years, after
   which the calendar repeats. *)

PROCEDURE ToDays (READONLY d: T): INTEGER =
  VAR year := d.year;
  BEGIN
    IF d.month <= 2 THEN DEC (year) END;
    WITH era = year DIV 400,
         yearOfEra = year - era * 400,
         monthFromMarch = (d.month + 9) MOD 12,
         dayOfYear = (153 * monthFromMarch + 2) DIV 5 + d.day - 1,
         dayOfEra = yearOfEra * 365 + yearOfEra DIV 4 - yearOfEra DIV 100
                      + dayOfYear DO
      RETURN era * DaysPerEra + dayOfEra - Epoch;
    END;
  END ToDays;

PROCEDURE FromDays (n: INTEGER): T =
  BEGIN
    WITH z = n + Epoch,
         era = z DIV DaysPerEra,
         dayOfEra = z - era * DaysPerEra,
         yearOfEra = (dayOfEra - dayOfEra DIV 1460 + dayOfEra DIV 36524
                        - dayOfEra DIV 146096) DIV 365,
         dayOfYear = dayOfEra - (365 * yearOfEra + yearOfEra DIV 4
                                   - yearOfEra DIV 100),
         monthFromMarch = (5 * dayOfYear + 2) DIV 153,
         day = dayOfYear - (153 * monthFromMarch + 2) DIV 5 + 1,
         month = (monthFromMarch + 2) MOD 12 + 1 DO
      IF month <= 2 THEN
        RETURN T {yearOfEra + era * 400 + 1, month, day};
      ELSE
        RETURN T {yearOfEra + era * 400, month, day};
      END;
    END;
  END FromDays;

PROCEDURE DayOfWeek (READONLY d: T): WeekDay =
  BEGIN
    (* 1 January 1970 was a Thursday. *)
    RETURN VAL ((ToDays (d) + 3) MOD 7, WeekDay);
  END DayOfWeek;

BEGIN
END Gregorian.
