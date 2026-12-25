MODULE Formula;

IMPORT Fmt, Text, Scan, Lex, FloatMode;

REVEAL T = Public BRANDED "Formula.T" OBJECT END;

TYPE
  Function = {Sum, Avg, Min, Max};

  Number = T OBJECT
    value: LONGREAL;
  OVERRIDES
    eval := NumberEval;
    text := NumberText;
  END;

  Cell = T OBJECT
    name: TEXT;
  OVERRIDES
    eval := CellEval;
    text := CellText;
  END;

  Negation = T OBJECT
    arg: T;
  OVERRIDES
    eval := NegationEval;
    text := NegationText;
  END;

  Binary = T OBJECT
    op: CHAR;                   (* '+', '-', '*' or '/' *)
    left, right: T;
  OVERRIDES
    eval := BinaryEval;
    text := BinaryText;
  END;

  Aggregate = T OBJECT
    function: Function;
    first, last: TEXT;          (* the corners of the range *)
  OVERRIDES
    eval := AggregateEval;
    text := AggregateText;
  END;

CONST
  FunctionNames = ARRAY Function OF TEXT {"SUM", "AVG", "MIN", "MAX"};
  Letters = SET OF CHAR {'A' .. 'Z'};
  Digits = SET OF CHAR {'0' .. '9'};

(* The scanner: the text of the formula and the position in it. *)

TYPE Scanner = RECORD text: TEXT; pos: CARDINAL END;

PROCEDURE Peek (VAR s: Scanner): CHAR =
  BEGIN
    WHILE s.pos < Text.Length (s.text) AND Text.GetChar (s.text, s.pos) = ' '
      DO
      INC (s.pos);
    END;
    IF s.pos < Text.Length (s.text) THEN
      RETURN Text.GetChar (s.text, s.pos);
    ELSE
      RETURN '\000';
    END;
  END Peek;

(* Take returns the characters from the position on that are in the set. *)
PROCEDURE Take (VAR s: Scanner; set: SET OF CHAR): TEXT =
  VAR start := s.pos;
  BEGIN
    WHILE s.pos < Text.Length (s.text) AND Text.GetChar (s.text, s.pos) IN set
      DO
      INC (s.pos);
    END;
    RETURN Text.Sub (s.text, start, s.pos - start);
  END Take;

PROCEDURE Expect (VAR s: Scanner; c: CHAR) RAISES {SyntaxError} =
  BEGIN
    IF Peek (s) # c THEN
      RAISE SyntaxError ("'" & Text.FromChar (c) & "' expected at "
                           & Fmt.Int (s.pos + 1));
    END;
    INC (s.pos);
  END Expect;

(* The parser, one procedure for each rule of the grammar. *)

(* Expression = Term {("+" | "-") Term}. *)
PROCEDURE Expression (VAR s: Scanner): T RAISES {SyntaxError} =
  VAR e := Term (s);
  BEGIN
    WHILE Peek (s) = '+' OR Peek (s) = '-' DO
      WITH op = Peek (s) DO
        INC (s.pos);
        e := NEW (Binary, op := op, left := e, right := Term (s));
      END;
    END;
    RETURN e;
  END Expression;

(* Term = Factor {("*" | "/") Factor}. *)
PROCEDURE Term (VAR s: Scanner): T RAISES {SyntaxError} =
  VAR e := Factor (s);
  BEGIN
    WHILE Peek (s) = '*' OR Peek (s) = '/' DO
      WITH op = Peek (s) DO
        INC (s.pos);
        e := NEW (Binary, op := op, left := e, right := Factor (s));
      END;
    END;
    RETURN e;
  END Term;

(* Factor = Number | Cell | Function "(" Cell ":" Cell ")"
          | "(" Expression ")" | "-" Factor. *)
PROCEDURE Factor (VAR s: Scanner): T RAISES {SyntaxError} =
  VAR c := Peek (s);
  BEGIN
    IF c IN Digits THEN
      WITH digits = Take (s, Digits + SET OF CHAR {'.'}) DO
        TRY
          RETURN NEW (Number, value := Scan.LongReal (digits));
        EXCEPT
          Lex.Error, FloatMode.Trap =>
            RAISE SyntaxError ("bad number " & digits);
        END;
      END;
    ELSIF c IN Letters THEN
      WITH name = Take (s, Letters + Digits) DO
        IF IsCell (name) THEN RETURN NEW (Cell, name := name) END;
        FOR f := FIRST (Function) TO LAST (Function) DO
          IF Text.Equal (name, FunctionNames[f]) THEN
            RETURN ParseRange (s, f);
          END;
        END;
        RAISE SyntaxError ("unknown name " & name);
      END;
    ELSIF c = '(' THEN
      INC (s.pos);
      WITH e = Expression (s) DO
        Expect (s, ')');
        RETURN e;
      END;
    ELSIF c = '-' THEN
      INC (s.pos);
      RETURN NEW (Negation, arg := Factor (s));
    ELSIF c = '\000' THEN
      RAISE SyntaxError ("operand expected at the end");
    ELSE
      RAISE SyntaxError ("unexpected '" & Text.FromChar (c) & "' at "
                           & Fmt.Int (s.pos + 1));
    END;
  END Factor;

PROCEDURE ParseRange (VAR s: Scanner; f: Function): T RAISES {SyntaxError} =
  VAR first, last: TEXT;
  BEGIN
    Expect (s, '(');
    EVAL Peek (s);
    first := Take (s, Letters + Digits);
    Expect (s, ':');
    EVAL Peek (s);
    last := Take (s, Letters + Digits);
    Expect (s, ')');
    IF NOT IsCell (first) OR NOT IsCell (last) THEN
      RAISE SyntaxError ("bad range in " & FunctionNames[f]);
    END;
    RETURN NEW (Aggregate, function := f, first := first, last := last);
  END ParseRange;

PROCEDURE Parse (t: TEXT): T RAISES {SyntaxError} =
  VAR s := Scanner {t, 0};
  BEGIN
    WITH e = Expression (s) DO
      IF Peek (s) # '\000' THEN
        RAISE SyntaxError ("unexpected '" & Text.FromChar (Peek (s))
                             & "' at " & Fmt.Int (s.pos + 1));
      END;
      RETURN e;
    END;
  END Parse;

PROCEDURE IsNumber (f: T): BOOLEAN =
  BEGIN
    RETURN ISTYPE (f, Number);
  END IsNumber;

PROCEDURE IsCell (name: TEXT): BOOLEAN =
  VAR n := Text.Length (name);
  BEGIN
    IF n < 2 OR n > 3 OR NOT Text.GetChar (name, 0) IN Letters
         OR Text.GetChar (name, 1) = '0' THEN
      RETURN FALSE;
    END;
    FOR i := 1 TO n - 1 DO
      IF NOT Text.GetChar (name, i) IN Digits THEN RETURN FALSE END;
    END;
    RETURN TRUE;
  END IsCell;

(* The methods. *)

PROCEDURE NumberEval (self: Number; <*UNUSED*> env: Env): LONGREAL =
  BEGIN
    RETURN self.value;
  END NumberEval;

PROCEDURE NumberText (self: Number): TEXT =
  BEGIN
    RETURN Fmt.LongReal (self.value);
  END NumberText;

PROCEDURE CellEval (self: Cell; env: Env): LONGREAL RAISES {Error} =
  BEGIN
    RETURN env.value (self.name);
  END CellEval;

PROCEDURE CellText (self: Cell): TEXT =
  BEGIN
    RETURN self.name;
  END CellText;

PROCEDURE NegationEval (self: Negation; env: Env): LONGREAL
  RAISES {Error} =
  BEGIN
    RETURN -self.arg.eval (env);
  END NegationEval;

PROCEDURE NegationText (self: Negation): TEXT =
  BEGIN
    RETURN "-" & Operand (self.arg, 3);
  END NegationText;

PROCEDURE BinaryEval (self: Binary; env: Env): LONGREAL RAISES {Error} =
  VAR
    a := self.left.eval (env);
    b := self.right.eval (env);
  BEGIN
    CASE self.op OF
    | '+' => RETURN a + b;
    | '-' => RETURN a - b;
    | '*' => RETURN a * b;
    | '/' =>
        IF b = 0.0D0 THEN RAISE Error ("#DIV/0") END;
        RETURN a / b;
    ELSE <* ASSERT FALSE *>
    END;
  END BinaryEval;

(* Precedence returns how strongly e binds: 1 for a sum or difference, 2
   for a product or quotient, 3 for anything else. *)
PROCEDURE Precedence (e: T): [1 .. 3] =
  BEGIN
    TYPECASE e OF
    | Binary (b) => IF b.op = '+' OR b.op = '-' THEN RETURN 1 ELSE RETURN 2 END;
    ELSE RETURN 3;
    END;
  END Precedence;

(* Operand returns the text of e, in parentheses if it binds less strongly
   than level. *)
PROCEDURE Operand (e: T; level: [1 .. 3]): TEXT =
  BEGIN
    IF Precedence (e) < level THEN
      RETURN "(" & e.text () & ")";
    ELSE
      RETURN e.text ();
    END;
  END Operand;

PROCEDURE BinaryText (self: Binary): TEXT =
  VAR p := Precedence (self);
  BEGIN
    (* The right operand of a binary operator needs parentheses also at
       the same level: a - (b - c). *)
    RETURN Operand (self.left, p) & " " & Text.FromChar (self.op) & " "
             & Operand (self.right, p + 1);
  END BinaryText;

PROCEDURE AggregateEval (self: Aggregate; env: Env): LONGREAL
  RAISES {Error} =
  VAR
    c1 := Text.GetChar (self.first, 0);
    c2 := Text.GetChar (self.last, 0);
    r1 := Row (self.first);
    r2 := Row (self.last);
    n := 0;
    sum := 0.0D0;
    min := LAST (LONGREAL);
    max := FIRST (LONGREAL);
  BEGIN
    FOR c := MIN (c1, c2) TO MAX (c1, c2) DO
      FOR r := MIN (r1, r2) TO MAX (r1, r2) DO
        WITH v = env.value (Text.FromChar (c) & Fmt.Int (r)) DO
          INC (n);
          sum := sum + v;
          min := MIN (min, v);
          max := MAX (max, v);
        END;
      END;
    END;
    CASE self.function OF
    | Function.Sum => RETURN sum;
    | Function.Avg => RETURN sum / FLOAT (n, LONGREAL);
    | Function.Min => RETURN min;
    | Function.Max => RETURN max;
    END;
  END AggregateEval;

PROCEDURE Row (cell: TEXT): CARDINAL =
  <*FATAL Lex.Error, FloatMode.Trap*>
  BEGIN
    RETURN Scan.Int (Text.Sub (cell, 1));
  END Row;

PROCEDURE AggregateText (self: Aggregate): TEXT =
  BEGIN
    RETURN FunctionNames[self.function] & "(" & self.first & ":" & self.last
             & ")";
  END AggregateText;

BEGIN
END Formula.
