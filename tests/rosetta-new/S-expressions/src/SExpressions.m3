(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task S-expressions: https://rosettacode.org/wiki/S-expressions *)

MODULE SExpressions EXPORTS Main;

IMPORT IO, Fmt, Text, Scan, Lex, FloatMode, RefList;

(* The reader turns the text into lists (RefList.T), numbers (REF INTEGER
   and REF LONGREAL, read by Scan), quoted strings (a TEXT in a Str) and
   symbols (a TEXT). The writer turns them back into text, quoting a string
   again; a second form shows the type of every atom, one per line,
   indented by the depth of the list. Reading the written text again must
   give the same text. *)

TYPE
  Int = REF INTEGER;
  Real = REF LONGREAL;
  Str = REF RECORD s: TEXT END;

EXCEPTION Syntax (TEXT);

VAR src: TEXT; pos: CARDINAL;

PROCEDURE Skip () =
  BEGIN
    WHILE pos < Text.Length (src) AND Text.GetChar (src, pos) IN SET OF CHAR {' ', '\n', '\t', '\r'} DO
      INC (pos)
    END
  END Skip;

PROCEDURE Read (): REFANY RAISES {Syntax} =
  VAR c: CHAR; start: CARDINAL; items: RefList.T := NIL; word: TEXT;
  BEGIN
    Skip ();
    IF pos >= Text.Length (src) THEN RAISE Syntax ("unexpected end") END;
    c := Text.GetChar (src, pos);
    IF c = '(' THEN
      INC (pos);
      LOOP
        Skip ();
        IF pos >= Text.Length (src) THEN RAISE Syntax ("missing )") END;
        IF Text.GetChar (src, pos) = ')' THEN INC (pos); EXIT END;
        items := RefList.Cons (Read (), items)
      END;
      RETURN RefList.ReverseD (items)
    ELSIF c = ')' THEN
      RAISE Syntax ("unexpected ) at " & Fmt.Int (pos))
    ELSIF c = '"' THEN
      INC (pos);
      start := pos;
      WHILE pos < Text.Length (src) AND Text.GetChar (src, pos) # '"' DO INC (pos) END;
      IF pos >= Text.Length (src) THEN RAISE Syntax ("unterminated string") END;
      INC (pos);
      RETURN NEW (Str, s := Text.Sub (src, start, pos - start - 1))
    ELSE
      start := pos;
      WHILE pos < Text.Length (src)
            AND NOT Text.GetChar (src, pos) IN SET OF CHAR {' ', '\n', '\t', '\r', '(', ')', '"'} DO
        INC (pos)
      END;
      word := Text.Sub (src, start, pos - start);
      RETURN Atom (word)
    END
  END Read;

PROCEDURE Atom (word: TEXT): REFANY =
  VAR i: Int; r: Real;
  BEGIN
    TRY
      i := NEW (Int);
      i^ := Scan.Int (word);
      RETURN i
    EXCEPT
      Lex.Error, FloatMode.Trap =>
    END;
    TRY
      r := NEW (Real);
      r^ := Scan.LongReal (word);
      RETURN r
    EXCEPT
      Lex.Error, FloatMode.Trap =>
    END;
    RETURN word
  END Atom;

PROCEDURE Write (x: REFANY): TEXT =
  VAR s := "("; l: RefList.T;
  BEGIN
    TYPECASE x OF
    | NULL => RETURN "()"
    | Int (i) => RETURN Fmt.Int (i^)
    | Real (r) => RETURN Fmt.LongReal (r^)
    | Str (t) => RETURN "\"" & t.s & "\""
    | TEXT (t) => RETURN t
    | RefList.T (list) =>
        l := list;
        WHILE l # NIL DO
          s := s & Write (l.head);
          l := l.tail;
          IF l # NIL THEN s := s & " " END
        END;
        RETURN s & ")"
    ELSE RETURN "?"
    END
  END Write;

PROCEDURE Dump (x: REFANY; depth: CARDINAL) =
  VAR indent := Fmt.Pad ("", 2 * depth + 2); l: RefList.T;
  BEGIN
    TYPECASE x OF
    | NULL => IO.Put (indent & "list of 0\n")
    | Int (i) => IO.Put (indent & "integer " & Fmt.Int (i^) & "\n")
    | Real (r) => IO.Put (indent & "real " & Fmt.LongReal (r^) & "\n")
    | Str (t) => IO.Put (indent & "string \"" & t.s & "\"\n")
    | TEXT (t) => IO.Put (indent & "symbol " & t & "\n")
    | RefList.T (list) =>
        IO.Put (indent & "list of " & Fmt.Int (RefList.Length (list)) & "\n");
        l := list;
        WHILE l # NIL DO Dump (l.head, depth + 1); l := l.tail END
    ELSE IO.Put (indent & "?\n")
    END
  END Dump;

PROCEDURE Parse (t: TEXT): REFANY RAISES {Syntax} =
  VAR x: REFANY;
  BEGIN
    src := t;
    pos := 0;
    x := Read ();
    Skip ();
    IF pos < Text.Length (src) THEN RAISE Syntax ("text after the expression") END;
    RETURN x
  END Parse;

PROCEDURE Demo (t: TEXT) =
  VAR x: REFANY; w: TEXT;
  BEGIN
    IO.Put ("read:\n" & t & "\n");
    TRY
      x := Parse (t);
      w := Write (x);
      IO.Put ("written: " & w & "\n");
      Dump (x, 0);
      IO.Put ("read again, written the same: " & Fmt.Bool (Text.Equal (Write (Parse (w)), w))
                & "\n\n")
    EXCEPT
      Syntax (why) => IO.Put ("syntax error: " & why & "\n\n")
    END
  END Demo;

BEGIN
  Demo ("((data \"quoted data\" 123 4.5)\n (data (!@# (4.5) \"(more\" \"data)\")))");
  Demo ("(define (square x) (* x x) () -7 2.5e3 0.001 1e-3)");
  Demo ("(unbalanced (list)")
END SExpressions.
