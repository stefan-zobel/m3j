(* Dates of the Gregorian calendar. *)

INTERFACE Gregorian;

TYPE
  Month = [1 .. 12];
  Day = [1 .. 31];
  T = RECORD year: INTEGER; month: Month; day: Day END;
  WeekDay = {Monday, Tuesday, Wednesday, Thursday, Friday, Saturday,
             Sunday};

CONST
  WeekDayNames = ARRAY WeekDay OF TEXT {
    "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday",
    "Sunday"};

EXCEPTION Error (TEXT);
(* An invalid date; the argument says why. *)

PROCEDURE New (year: INTEGER; month: Month; day: Day): T RAISES {Error};
(* Return the date, or raise "Error" if the month has no such day. *)

PROCEDURE Parse (t: TEXT): T RAISES {Error};
(* Return the date that "t" gives in the form "YYYY-MM-DD". *)

PROCEDURE Format (READONLY d: T): TEXT;
(* Return "d" in the form "YYYY-MM-DD". *)

PROCEDURE ToDays (READONLY d: T): INTEGER;
(* Return the number of days from 1 January 1970 to "d", negative for an
   earlier date. *)

PROCEDURE FromDays (n: INTEGER): T;
(* Return the date "n" days after 1 January 1970: the inverse of
   "ToDays". *)

PROCEDURE DayOfWeek (READONLY d: T): WeekDay;
(* Return the day of the week of "d". *)

END Gregorian.
