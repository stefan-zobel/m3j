(* Procedure types, procedure variables and a table of procedures. *)

MODULE Operators EXPORTS Main;

IMPORT IO, Fmt;

TYPE
  Op = PROCEDURE (a, b: INTEGER): INTEGER;
  Kind = {Plus, Minus, Times, Power};

PROCEDURE Plus (a, b: INTEGER): INTEGER = BEGIN RETURN a + b END Plus;
PROCEDURE Minus (a, b: INTEGER): INTEGER = BEGIN RETURN a - b END Minus;
PROCEDURE Times (a, b: INTEGER): INTEGER = BEGIN RETURN a * b END Times;

PROCEDURE Power (a, b: INTEGER): INTEGER =
  VAR result := 1;
  BEGIN
    FOR i := 1 TO b DO result := result * a END;
    RETURN result;
  END Power;

CONST
  Ops = ARRAY Kind OF Op {Plus, Minus, Times, Power};
  Symbols = ARRAY Kind OF TEXT {"+", "-", "*", "^"};

VAR op: Op := NIL;

BEGIN
  FOR k := FIRST (Kind) TO LAST (Kind) DO
    IO.Put ("2 " & Symbols[k] & " 5 = " & Fmt.Int (Ops[k] (2, 5)) & "\n");
  END;
  IF op = NIL THEN op := Times END;
  IO.Put (Fmt.Int (op (6, 7)) & " " & Fmt.Bool (op = Times) & "\n");
END Operators.
