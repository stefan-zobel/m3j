(* Numbers in words, as they are written on checks. *)

MODULE Words EXPORTS Main;

IMPORT IO, Fmt, Text;

TYPE
  Small = [0 .. 19];
  Decade = [2 .. 9];
  Number = [-LAST (INTEGER) .. LAST (INTEGER)];

CONST
  SmallNames = ARRAY Small OF TEXT {
    "zero", "one", "two", "three", "four", "five", "six", "seven", "eight",
    "nine", "ten", "eleven", "twelve", "thirteen", "fourteen", "fifteen",
    "sixteen", "seventeen", "eighteen", "nineteen"};
  DecadeNames = ARRAY Decade OF TEXT {
    "twenty", "thirty", "forty", "fifty", "sixty", "seventy", "eighty",
    "ninety"};
  ScaleNames = ARRAY [1 .. 6] OF TEXT {
    "thousand", "million", "billion", "trillion", "quadrillion",
    "quintillion"};
  Examples = ARRAY OF INTEGER {
    0, 7, 13, 42, 100, 115, 999, 1001, 2026, 3000017, 1234567, -45};

(* Below1000 returns the words for a number from 1 to 999. *)
PROCEDURE Below1000 (n: [1 .. 999]): TEXT =
  VAR
    hundreds := n DIV 100;
    rest := n MOD 100;
    result := "";
  BEGIN
    IF hundreds > 0 THEN
      result := SmallNames[hundreds] & " hundred";
      IF rest > 0 THEN result := result & " " END;
    END;
    IF rest >= 20 THEN
      result := result & DecadeNames[rest DIV 10];
      IF rest MOD 10 > 0 THEN
        result := result & "-" & SmallNames[rest MOD 10];
      END;
    ELSIF rest > 0 THEN
      result := result & SmallNames[rest];
    END;
    RETURN result;
  END Below1000;

(* InWords returns the words for any number.  It takes the number apart
   into groups of three digits, from the right. *)
PROCEDURE InWords (n: Number): TEXT =
  VAR
    result := "";
    scale := 0;                 (* 0 for the units, 1 for the thousands... *)
  BEGIN
    IF n = 0 THEN RETURN SmallNames[0] END;
    IF n < 0 THEN RETURN "minus " & InWords (-n) END;
    WHILE n > 0 DO
      WITH group = n MOD 1000 DO
        IF group > 0 THEN
          VAR words := Below1000 (group);
          BEGIN
            IF scale > 0 THEN words := words & " " & ScaleNames[scale] END;
            IF Text.Length (result) > 0 THEN words := words & " " END;
            result := words & result;
          END;
        END;
      END;
      n := n DIV 1000;
      INC (scale);
    END;
    RETURN result;
  END InWords;

BEGIN
  FOR i := FIRST (Examples) TO LAST (Examples) DO
    IO.Put (Fmt.Pad (Fmt.Int (Examples[i]), 8) & "  "
              & InWords (Examples[i]) & "\n");
  END;
END Words.
