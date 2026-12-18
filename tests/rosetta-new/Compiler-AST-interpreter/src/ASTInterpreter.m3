(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Compiler/AST interpreter:
   https://rosettacode.org/wiki/Compiler/AST_interpreter *)

MODULE ASTInterpreter EXPORTS Main;

IMPORT IO, Fmt, Text, Rd, Stdio, Thread, Scan, Lex, FloatMode, TextIntTbl;

(* The abstract syntax tree comes from standard input in the flattened form
   of the task: a node per line, its children after it, ";" for an empty
   child; Identifier, Integer and String nodes have their value on the
   line. The tree is rebuilt and walked. Integers are those of C: division
   and remainder are truncated toward zero, which Modula-3's DIV and MOD
   (rounding down) are not. The variables are kept in a hash table.

   The test input is the tree of this program:

     count = 1;
     while (count < 4) {
         print("count is: ", count, "\n");
         count = count + 1;
     }
     a = 1071;
     b = 1029;
     while (b != 0) {
         t = b;
         b = a % b;
         a = t;
     }
     print("gcd: ", a, "\n");
     if (a == 21 && !(b > 0)) print("yes\n"); else print("no\n");
     putc(65); putc(10);
     print(-7 / 2, " ", -7 % 2, "\n");                                     *)

<*FATAL Rd.Failure, Thread.Alerted*>

TYPE
  Kind = {Identifier, String, Integer, Sequence, If, Prtc, Prts, Prti, While,
          Assign, Negate, Not, Multiply, Divide, Mod, Add, Subtract, Less,
          LessEqual, Greater, GreaterEqual, Equal, NotEqual, And, Or};

  Node = REF RECORD
    kind: Kind;
    left, right: Node := NIL;
    value: INTEGER := 0;
    text: TEXT := NIL;
  END;

CONST
  Names = ARRAY Kind OF TEXT {
    "Identifier", "String", "Integer", "Sequence", "If", "Prtc", "Prts", "Prti",
    "While", "Assign", "Negate", "Not", "Multiply", "Divide", "Mod", "Add",
    "Subtract", "Less", "LessEqual", "Greater", "GreaterEqual", "Equal",
    "NotEqual", "And", "Or"};

EXCEPTION Error (TEXT);

PROCEDURE Unescape (s: TEXT): TEXT =
  (* the string between its quotes, with \n and \\ *)
  VAR r := ""; i := 1; c: CHAR;
  BEGIN
    WHILE i < Text.Length (s) - 1 DO
      c := Text.GetChar (s, i);
      IF c = '\\' AND i + 1 < Text.Length (s) - 1 THEN
        INC (i);
        CASE Text.GetChar (s, i) OF
        | 'n' => r := r & "\n"
        | '\\' => r := r & "\\"
        ELSE r := r & "\\" & Text.FromChar (Text.GetChar (s, i))
        END
      ELSE
        r := r & Text.FromChar (c)
      END;
      INC (i)
    END;
    RETURN r
  END Unescape;

PROCEDURE Load (): Node RAISES {Error} =
  VAR line, name, rest: TEXT; n: Node; i: INTEGER; kind: Kind; found := FALSE;
  BEGIN
    TRY
      line := Rd.GetLine (Stdio.stdin)
    EXCEPT
      Rd.EndOfFile => RAISE Error ("unexpected end of the tree")
    END;
    i := 0;
    WHILE i < Text.Length (line) AND Text.GetChar (line, i) # ' ' DO INC (i) END;
    name := Text.Sub (line, 0, i);
    WHILE i < Text.Length (line) AND Text.GetChar (line, i) = ' ' DO INC (i) END;
    rest := Text.Sub (line, i);
    IF Text.Equal (name, ";") THEN RETURN NIL END;
    FOR k := FIRST (Kind) TO LAST (Kind) DO
      IF Text.Equal (Names[k], name) THEN kind := k; found := TRUE END
    END;
    IF NOT found THEN RAISE Error ("unknown node " & name) END;
    n := NEW (Node, kind := kind);
    CASE kind OF
    | Kind.Identifier => n.text := rest
    | Kind.String => n.text := Unescape (rest)
    | Kind.Integer =>
        TRY n.value := Scan.Int (rest)
        EXCEPT Lex.Error, FloatMode.Trap => RAISE Error ("bad integer " & rest)
        END
    ELSE
      n.left := Load ();
      n.right := Load ()
    END;
    RETURN n
  END Load;

VAR vars := NEW (TextIntTbl.Default).init ();

PROCEDURE B (x: BOOLEAN): INTEGER =
  BEGIN
    IF x THEN RETURN 1 ELSE RETURN 0 END
  END B;

(* C's division: the quotient is truncated toward zero. *)
PROCEDURE Quot (a, b: INTEGER): INTEGER =
  VAR q := ABS (a) DIV ABS (b);
  BEGIN
    IF (a < 0) # (b < 0) THEN RETURN -q ELSE RETURN q END
  END Quot;

PROCEDURE Interp (n: Node): INTEGER RAISES {Error} =
  VAR x: INTEGER;
  BEGIN
    IF n = NIL THEN RETURN 0 END;
    CASE n.kind OF
    | Kind.Integer => RETURN n.value
    | Kind.Identifier =>
        IF NOT vars.get (n.text, x) THEN RAISE Error ("undefined variable " & n.text) END;
        RETURN x
    | Kind.String => RETURN 0
    | Kind.Assign => EVAL vars.put (n.left.text, Interp (n.right)); RETURN 0
    | Kind.Sequence => EVAL Interp (n.left); EVAL Interp (n.right); RETURN 0
    | Kind.If =>
        IF Interp (n.left) # 0 THEN EVAL Interp (n.right.left) ELSE EVAL Interp (n.right.right) END;
        RETURN 0
    | Kind.While =>
        WHILE Interp (n.left) # 0 DO EVAL Interp (n.right) END;
        RETURN 0
    | Kind.Prtc => IO.PutChar (VAL (Interp (n.left), CHAR)); RETURN 0
    | Kind.Prti => IO.Put (Fmt.Int (Interp (n.left))); RETURN 0
    | Kind.Prts => IO.Put (n.left.text); RETURN 0
    | Kind.Negate => RETURN -Interp (n.left)
    | Kind.Not => RETURN B (Interp (n.left) = 0)
    | Kind.Multiply => RETURN Interp (n.left) * Interp (n.right)
    | Kind.Divide, Kind.Mod =>
        x := Interp (n.right);
        IF x = 0 THEN RAISE Error ("division by zero") END;
        WITH a = Interp (n.left) DO
          IF n.kind = Kind.Divide THEN RETURN Quot (a, x) END;
          RETURN a - x * Quot (a, x)
        END
    | Kind.Add => RETURN Interp (n.left) + Interp (n.right)
    | Kind.Subtract => RETURN Interp (n.left) - Interp (n.right)
    | Kind.Less => RETURN B (Interp (n.left) < Interp (n.right))
    | Kind.LessEqual => RETURN B (Interp (n.left) <= Interp (n.right))
    | Kind.Greater => RETURN B (Interp (n.left) > Interp (n.right))
    | Kind.GreaterEqual => RETURN B (Interp (n.left) >= Interp (n.right))
    | Kind.Equal => RETURN B (Interp (n.left) = Interp (n.right))
    | Kind.NotEqual => RETURN B (Interp (n.left) # Interp (n.right))
    | Kind.And => RETURN B (Interp (n.left) # 0 AND Interp (n.right) # 0)
    | Kind.Or => RETURN B (Interp (n.left) # 0 OR Interp (n.right) # 0)
    END
  END Interp;

BEGIN
  TRY
    EVAL Interp (Load ())
  EXCEPT
    Error (why) => IO.Put ("error: " & why & "\n")
  END
END ASTInterpreter.
