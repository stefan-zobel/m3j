(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Parsing/RPN to infix conversion:
   https://rosettacode.org/wiki/Parsing/RPN_to_infix_conversion *)

MODULE RPNToInfix EXPORTS Main;

IMPORT IO, Fmt, Text, RefSeq;

(* A stack of partial expressions, each with the precedence of its top
   operator (numbers have the highest). An operand is put in parentheses
   when its precedence is lower than that of the new operator, or equal on
   the side that associativity does not allow: the right side of a left
   associative operator, the left side of ^, which is right associative.
   The stack is shown after every token. *)

TYPE
  Part = REF RECORD text: TEXT; prec: INTEGER END;

CONST Atom = 9;

PROCEDURE Prec (op: CHAR): INTEGER =
  BEGIN
    CASE op OF
    | '^' => RETURN 4
    | '*', '/' => RETURN 3
    ELSE RETURN 2
    END
  END Prec;

PROCEDURE Show (stack: RefSeq.T) =
  BEGIN
    FOR i := 0 TO stack.size () - 1 DO
      IF i > 0 THEN IO.Put (" ") END;
      IO.Put ("[" & NARROW (stack.get (i), Part).text & "]")
    END;
    IO.Put ("\n")
  END Show;

PROCEDURE Convert (rpn: TEXT) =
  VAR
    stack := NEW (RefSeq.T).init ();
    i := 0;
    j: INTEGER;
    tok: TEXT;
    a, b: Part;
    p: INTEGER;
    op: CHAR;
    left, right: TEXT;
  BEGIN
    IO.Put ("postfix: " & rpn & "\n");
    WHILE i < Text.Length (rpn) DO
      WHILE i < Text.Length (rpn) AND Text.GetChar (rpn, i) = ' ' DO INC (i) END;
      j := i;
      WHILE j < Text.Length (rpn) AND Text.GetChar (rpn, j) # ' ' DO INC (j) END;
      IF j > i THEN
        tok := Text.Sub (rpn, i, j - i);
        op := Text.GetChar (tok, 0);
        IF Text.Length (tok) = 1 AND op IN SET OF CHAR {'^', '*', '/', '+', '-'} THEN
          IF stack.size () < 2 THEN IO.Put ("  error: too few operands\n"); RETURN END;
          b := stack.remhi ();
          a := stack.remhi ();
          p := Prec (op);
          left := a.text;
          right := b.text;
          IF a.prec < p OR a.prec = p AND op = '^' THEN left := "( " & left & " )" END;
          IF b.prec < p OR b.prec = p AND op # '^' THEN right := "( " & right & " )" END;
          stack.addhi (NEW (Part, text := left & " " & tok & " " & right, prec := p))
        ELSE
          stack.addhi (NEW (Part, text := tok, prec := Atom))
        END;
        IO.Put ("  " & Fmt.Pad (tok, 2, ' ', Fmt.Align.Left) & "  ");
        Show (stack)
      END;
      i := j
    END;
    IF stack.size () = 1 THEN
      IO.Put ("infix:   " & NARROW (stack.get (0), Part).text & "\n\n")
    ELSE
      IO.Put ("  error: " & Fmt.Int (stack.size ()) & " expressions left\n\n")
    END
  END Convert;

BEGIN
  Convert ("3 4 2 * 1 5 - 2 3 ^ ^ / +");
  Convert ("1 2 + 3 4 + ^ 5 6 + ^");
  Convert ("1 2 - 3 - 4 5 - -");
  Convert ("2 3 ^ 4 ^");
  Convert ("1 2 3")
END RPNToInfix.
