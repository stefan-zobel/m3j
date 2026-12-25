MODULE Roman;

CONST
  Values = ARRAY OF INTEGER {1000, 900, 500, 400, 100, 90, 50, 40, 10, 9, 5, 4, 1};
  Symbols = ARRAY OF TEXT {"M", "CM", "D", "CD", "C", "XC", "L", "XL", "X", "IX",
                           "V", "IV", "I"};

PROCEDURE Numeral (n: [1 .. 3999]): TEXT =
  VAR
    result := "";
    rest: INTEGER := n;
  BEGIN
    FOR i := FIRST (Values) TO LAST (Values) DO
      WHILE rest >= Values[i] DO
        result := result & Symbols[i];
        DEC (rest, Values[i]);
      END;
    END;
    RETURN result;
  END Numeral;

BEGIN
END Roman.
