(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Arithmetic evaluation:
   https://rosettacode.org/wiki/Arithmetic_evaluation *)

MODULE ArithmeticEvaluation EXPORTS Main;

IMPORT IO, Fmt, Text;

(* A recursive descent parser builds an abstract syntax tree of objects,
   one subtype per kind of node; evaluating the tree is a method. The
   grammar, with the usual precedence and left associativity:
     expr   = term {("+" | "-") term}
     term   = factor {("*" | "/") factor}
     factor = number | "(" expr ")" | "-" factor
   Numbers are integers; the division is exact if it can be, else an
   error is reported, as is a division by zero. *)

TYPE
  Node = OBJECT METHODS
    eval (): INTEGER RAISES {Error};
    show (): TEXT;
  END;
  Num = Node OBJECT
    value: INTEGER
  OVERRIDES
    eval := EvalNum;
    show := ShowNum;
  END;
  Neg = Node OBJECT
    arg: Node
  OVERRIDES
    eval := EvalNeg;
    show := ShowNeg;
  END;
  Bin = Node OBJECT
    op: CHAR;
    left, right: Node;
  OVERRIDES
    eval := EvalBin;
    show := ShowBin;
  END;

EXCEPTION Error (TEXT);

PROCEDURE EvalNum (n: Num): INTEGER = BEGIN RETURN n.value END EvalNum;
PROCEDURE ShowNum (n: Num): TEXT = BEGIN RETURN Fmt.Int (n.value) END ShowNum;
PROCEDURE EvalNeg (n: Neg): INTEGER RAISES {Error} = BEGIN RETURN -n.arg.eval () END EvalNeg;
PROCEDURE ShowNeg (n: Neg): TEXT = BEGIN RETURN "(neg " & n.arg.show () & ")" END ShowNeg;

PROCEDURE EvalBin (b: Bin): INTEGER RAISES {Error} =
  VAR x := b.left.eval (); y := b.right.eval ();
  BEGIN
    CASE b.op OF
    | '+' => RETURN x + y
    | '-' => RETURN x - y
    | '*' => RETURN x * y
    | '/' =>
        IF y = 0 THEN RAISE Error ("division by zero") END;
        IF x MOD y # 0 THEN RAISE Error (Fmt.Int (x) & " / " & Fmt.Int (y) & " is no integer") END;
        RETURN x DIV y
    ELSE RAISE Error ("unknown operator")
    END
  END EvalBin;

PROCEDURE ShowBin (b: Bin): TEXT =
  BEGIN
    RETURN "(" & Text.FromChar (b.op) & " " & b.left.show () & " " & b.right.show () & ")"
  END ShowBin;

(* the parser *)

VAR src: TEXT; pos: CARDINAL;

PROCEDURE Peek (): CHAR =
  BEGIN
    WHILE pos < Text.Length (src) AND Text.GetChar (src, pos) = ' ' DO INC (pos) END;
    IF pos < Text.Length (src) THEN RETURN Text.GetChar (src, pos) END;
    RETURN '\000'
  END Peek;

PROCEDURE Expr (): Node RAISES {Error} =
  VAR n := Term (); op: CHAR;
  BEGIN
    WHILE Peek () = '+' OR Peek () = '-' DO
      op := Peek ();
      INC (pos);
      n := NEW (Bin, op := op, left := n, right := Term ())
    END;
    RETURN n
  END Expr;

PROCEDURE Term (): Node RAISES {Error} =
  VAR n := Factor (); op: CHAR;
  BEGIN
    WHILE Peek () = '*' OR Peek () = '/' DO
      op := Peek ();
      INC (pos);
      n := NEW (Bin, op := op, left := n, right := Factor ())
    END;
    RETURN n
  END Term;

PROCEDURE Factor (): Node RAISES {Error} =
  VAR n: Node; v: INTEGER;
  BEGIN
    CASE Peek () OF
    | '(' =>
        INC (pos);
        n := Expr ();
        IF Peek () # ')' THEN RAISE Error ("')' expected at " & Fmt.Int (pos)) END;
        INC (pos);
        RETURN n
    | '-' =>
        INC (pos);
        RETURN NEW (Neg, arg := Factor ())
    | '0' .. '9' =>
        v := 0;
        WHILE pos < Text.Length (src) AND Text.GetChar (src, pos) IN SET OF CHAR {'0' .. '9'} DO
          v := 10 * v + ORD (Text.GetChar (src, pos)) - ORD ('0');
          INC (pos)
        END;
        RETURN NEW (Num, value := v)
    ELSE
      RAISE Error ("unexpected " & Describe () & " at " & Fmt.Int (pos))
    END
  END Factor;

PROCEDURE Describe (): TEXT =
  BEGIN
    IF Peek () = '\000' THEN RETURN "end" END;
    RETURN "'" & Text.FromChar (Peek ()) & "'"
  END Describe;

PROCEDURE Evaluate (t: TEXT) =
  VAR tree: Node;
  BEGIN
    src := t;
    pos := 0;
    IO.Put (t & "\n");
    TRY
      tree := Expr ();
      IF Peek () # '\000' THEN RAISE Error ("unexpected " & Describe () & " at " & Fmt.Int (pos)) END;
      IO.Put ("  tree:  " & tree.show () & "\n");
      IO.Put ("  value: " & Fmt.Int (tree.eval ()) & "\n")
    EXCEPT
      Error (why) => IO.Put ("  error: " & why & "\n")
    END
  END Evaluate;

BEGIN
  Evaluate ("(1+3)*7");
  Evaluate ("2 * (3 + 4) * 5 / 7 - -6");
  Evaluate ("1 - 2 - 3");
  Evaluate ("8 / 4 / 2");
  Evaluate ("((((((42))))))");
  Evaluate ("10 / (5 - 5)");
  Evaluate ("7 / 2");
  Evaluate ("3 + * 4");
  Evaluate ("(1 + 2");
  Evaluate ("1 + 2)")
END ArithmeticEvaluation.
