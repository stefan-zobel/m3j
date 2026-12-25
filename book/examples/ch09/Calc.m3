(* A calculator for integer expressions, which reports errors with an
   exception. *)

MODULE Calc EXPORTS Main;

IMPORT IO, Fmt, Text;

TYPE Error = RECORD position: CARDINAL; message: TEXT END;

EXCEPTION Failed (Error);

VAR
  line: TEXT;                   (* the expression *)
  pos: CARDINAL;                (* the position of the next character *)

PROCEDURE Fail (message: TEXT; position: CARDINAL) RAISES {Failed} =
  BEGIN
    RAISE Failed (Error {position, message});
  END Fail;

(* Peek skips blanks and returns the next character, or '\000' at the end
   of the line. *)
PROCEDURE Peek (): CHAR =
  BEGIN
    WHILE pos < Text.Length (line) AND Text.GetChar (line, pos) = ' ' DO
      INC (pos);
    END;
    IF pos < Text.Length (line) THEN
      RETURN Text.GetChar (line, pos);
    ELSE
      RETURN '\000';
    END;
  END Peek;

(* Expression = Term {("+" | "-") Term}. *)
PROCEDURE Expression (): INTEGER RAISES {Failed} =
  VAR value := Term ();
  BEGIN
    LOOP
      CASE Peek () OF
      | '+' => INC (pos); value := value + Term ();
      | '-' => INC (pos); value := value - Term ();
      ELSE EXIT;
      END;
    END;
    RETURN value;
  END Expression;

(* Term = Factor {("*" | "/") Factor}. *)
PROCEDURE Term (): INTEGER RAISES {Failed} =
  VAR value := Factor ();
  BEGIN
    LOOP
      CASE Peek () OF
      | '*' => INC (pos); value := value * Factor ();
      | '/' =>
          VAR
            operator := pos;
            divisor: INTEGER;
          BEGIN
            INC (pos);
            divisor := Factor ();
            IF divisor = 0 THEN Fail ("division by zero", operator) END;
            value := value DIV divisor;
          END;
      ELSE EXIT;
      END;
    END;
    RETURN value;
  END Term;

(* Factor = Number | "(" Expression ")" | "-" Factor. *)
PROCEDURE Factor (): INTEGER RAISES {Failed} =
  VAR value := 0;
  BEGIN
    CASE Peek () OF
    | '0' .. '9' =>
        VAR start := pos;
        BEGIN
          WHILE pos < Text.Length (line)
                  AND Text.GetChar (line, pos) IN Digits DO
            WITH digit = ORD (Text.GetChar (line, pos)) - ORD ('0') DO
              IF value > (LAST (INTEGER) - digit) DIV 10 THEN
                Fail ("number too large", start);
              END;
              value := 10 * value + digit;
            END;
            INC (pos);
          END;
        END;
    | '(' =>
        INC (pos);
        value := Expression ();
        IF Peek () # ')' THEN Fail ("')' expected", pos) END;
        INC (pos);
    | '-' =>
        INC (pos);
        value := -Factor ();
    | '\000' => Fail ("operand expected", pos);
    ELSE Fail ("unexpected character", pos);
    END;
    RETURN value;
  END Factor;

TYPE Chars = SET OF CHAR;

CONST Digits = Chars {'0' .. '9'};

PROCEDURE Evaluate (t: TEXT) =
  BEGIN
    line := t;
    pos := 0;
    TRY
      WITH value = Expression () DO
        IF Peek () # '\000' THEN Fail ("operator expected", pos) END;
        IO.Put (t & " = " & Fmt.Int (value) & "\n");
      END;
    EXCEPT
      Failed (e) =>
        IO.Put (t & "\n" & Fmt.Pad ("^", e.position + 1) & " " & e.message
                  & "\n");
    END;
  END Evaluate;

BEGIN
  TRY
    WHILE NOT IO.EOF () DO Evaluate (IO.GetLine ()) END;
  EXCEPT
    IO.Error => IO.Put ("cannot read the input\n");
  END;
END Calc.
