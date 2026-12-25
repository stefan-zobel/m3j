(* Evaluating expressions in postfix notation with an IntStack. *)

MODULE Postfix EXPORTS Main;

IMPORT IO, Fmt, Text, IntStack;

EXCEPTION Bad;

PROCEDURE Evaluate (t: TEXT): INTEGER RAISES {Bad} =
  VAR stack := IntStack.New ();
  BEGIN
    TRY
      FOR i := 0 TO Text.Length (t) - 1 DO
        WITH c = Text.GetChar (t, i) DO
          CASE c OF
          | '0' .. '9' => IntStack.Push (stack, ORD (c) - ORD ('0'));
          | '+', '-', '*' =>
              VAR b := IntStack.Pop (stack); a := IntStack.Pop (stack);
              BEGIN
                CASE c OF
                | '+' => IntStack.Push (stack, a + b);
                | '-' => IntStack.Push (stack, a - b);
                | '*' => IntStack.Push (stack, a * b);
                ELSE <* ASSERT FALSE *>
                END;
              END;
          | ' ' =>
          ELSE RAISE Bad;
          END;
        END;
      END;
      IF IntStack.Size (stack) # 1 THEN RAISE Bad END;
      RETURN IntStack.Pop (stack);
    EXCEPT
      IntStack.Empty => RAISE Bad;
    END;
  END Evaluate;

PROCEDURE Show (t: TEXT) =
  BEGIN
    TRY
      IO.Put (t & " = " & Fmt.Int (Evaluate (t)) & "\n");
    EXCEPT
      Bad => IO.Put (t & ": not a valid expression\n");
    END;
  END Show;

BEGIN
  Show ("3 4 + 2 *");
  Show ("1 2 3 4 5 * * * *");
  Show ("9 5 - 3 -");
  Show ("3 +");
END Postfix.
