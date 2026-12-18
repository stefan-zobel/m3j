(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Truth table: https://rosettacode.org/wiki/Truth_table *)

MODULE TruthTable EXPORTS Main;

IMPORT IO, Text;

(* A boolean expression of variables (single capital letters) and the
   operators ! (not), & (and), ^ (exclusive or), | (or) and -> (implies),
   in this order of binding, with parentheses, is compiled into reverse
   Polish notation, which is evaluated for every assignment of the
   variables. The variables are taken in alphabetical order. *)

TYPE
  Var = ['A' .. 'Z'];
  Vars = SET OF Var;
  Values = ARRAY Var OF BOOLEAN;

EXCEPTION Syntax (TEXT);

VAR
  src: TEXT;
  pos: CARDINAL;
  code: ARRAY [0 .. 255] OF CHAR;     (* the program in reverse Polish notation *)
  len: CARDINAL;
  vars: Vars;

PROCEDURE Peek (): CHAR =
  BEGIN
    WHILE pos < Text.Length (src) AND Text.GetChar (src, pos) = ' ' DO INC (pos) END;
    IF pos < Text.Length (src) THEN RETURN Text.GetChar (src, pos) END;
    RETURN '\000'
  END Peek;

PROCEDURE Emit (c: CHAR) =
  BEGIN
    code[len] := c;
    INC (len)
  END Emit;

PROCEDURE Implication () RAISES {Syntax} =
  BEGIN
    Disjunction ();
    IF Peek () = '-' THEN
      INC (pos);
      IF Peek () # '>' THEN RAISE Syntax ("'>' expected") END;
      INC (pos);
      Implication ();             (* right associative *)
      Emit ('>')
    END
  END Implication;

PROCEDURE Disjunction () RAISES {Syntax} =
  BEGIN
    Exclusive ();
    WHILE Peek () = '|' DO INC (pos); Exclusive (); Emit ('|') END
  END Disjunction;

PROCEDURE Exclusive () RAISES {Syntax} =
  BEGIN
    Conjunction ();
    WHILE Peek () = '^' DO INC (pos); Conjunction (); Emit ('^') END
  END Exclusive;

PROCEDURE Conjunction () RAISES {Syntax} =
  BEGIN
    Negation ();
    WHILE Peek () = '&' DO INC (pos); Negation (); Emit ('&') END
  END Conjunction;

PROCEDURE Negation () RAISES {Syntax} =
  VAR c := Peek ();
  BEGIN
    IF c = '!' THEN
      INC (pos);
      Negation ();
      Emit ('!')
    ELSIF c = '(' THEN
      INC (pos);
      Implication ();
      IF Peek () # ')' THEN RAISE Syntax ("')' expected") END;
      INC (pos)
    ELSIF c IN SET OF CHAR {'A' .. 'Z'} THEN
      INC (pos);
      vars := vars + Vars {c};
      Emit (c)
    ELSIF c = '0' OR c = '1' THEN
      INC (pos);
      Emit (c)
    ELSE
      RAISE Syntax ("unexpected character")
    END
  END Negation;

PROCEDURE Eval (READONLY v: Values): BOOLEAN =
  VAR stack: ARRAY [0 .. 255] OF BOOLEAN; sp := 0; a, b: BOOLEAN;
  BEGIN
    FOR i := 0 TO len - 1 DO
      CASE code[i] OF
      | 'A' .. 'Z' => stack[sp] := v[code[i]]; INC (sp)
      | '0' => stack[sp] := FALSE; INC (sp)
      | '1' => stack[sp] := TRUE; INC (sp)
      | '!' => stack[sp - 1] := NOT stack[sp - 1]
      ELSE
        DEC (sp);
        b := stack[sp];
        a := stack[sp - 1];
        CASE code[i] OF
        | '&' => stack[sp - 1] := a AND b
        | '|' => stack[sp - 1] := a OR b
        | '^' => stack[sp - 1] := a # b
        | '>' => stack[sp - 1] := NOT a OR b
        ELSE
        END
      END
    END;
    RETURN stack[0]
  END Eval;

PROCEDURE B (x: BOOLEAN): TEXT =
  BEGIN
    IF x THEN RETURN "T" ELSE RETURN "F" END
  END B;

PROCEDURE Table (e: TEXT) =
  VAR
    list: ARRAY [0 .. 25] OF Var;
    n := 0;
    v: Values;
    trues := 0;
  BEGIN
    src := e;
    pos := 0;
    len := 0;
    vars := Vars {};
    TRY
      Implication ();
      IF Peek () # '\000' THEN RAISE Syntax ("unexpected character") END
    EXCEPT
      Syntax (why) => IO.Put (e & ": " & why & " at " & Where () & "\n\n"); RETURN
    END;
    FOR c := FIRST (Var) TO LAST (Var) DO
      IF c IN vars THEN list[n] := c; INC (n) END
    END;
    FOR i := 0 TO n - 1 DO IO.Put (Text.FromChar (list[i]) & " ") END;
    IO.Put ("| " & e & "\n");
    FOR i := 0 TO n - 1 DO IO.Put ("--") END;
    IO.Put ("+-" & Dashes (Text.Length (e)) & "\n");
    FOR row := 0 TO TwoTo (n) - 1 DO
      FOR i := 0 TO n - 1 DO
        (* the first variable changes slowest *)
        v[list[i]] := (row DIV TwoTo (n - 1 - i)) MOD 2 = 1;
        IO.Put (B (v[list[i]]) & " ")
      END;
      WITH r = Eval (v) DO
        IO.Put ("| " & B (r) & "\n");
        IF r THEN INC (trues) END
      END
    END;
    IF trues = TwoTo (n) THEN IO.Put ("(a tautology)\n")
    ELSIF trues = 0 THEN IO.Put ("(a contradiction)\n")
    END;
    IO.Put ("\n")
  END Table;

PROCEDURE TwoTo (k: CARDINAL): CARDINAL =
  VAR r := 1;
  BEGIN
    FOR i := 1 TO k DO r := 2 * r END;
    RETURN r
  END TwoTo;

PROCEDURE Dashes (n: CARDINAL): TEXT =
  VAR s := "";
  BEGIN
    FOR i := 1 TO n DO s := s & "-" END;
    RETURN s
  END Dashes;

PROCEDURE Where (): TEXT =
  BEGIN
    IF Peek () = '\000' THEN RETURN "the end" END;
    RETURN "'" & Text.FromChar (Peek ()) & "'"
  END Where;

BEGIN
  Table ("A ^ B");
  Table ("S | T & U");
  Table ("(A -> B) & (B -> C) -> (A -> C)");
  Table ("!(P & Q) ^ (!P | !Q)");
  Table ("A & !A");
  Table ("A & (B |")
END TruthTable.
