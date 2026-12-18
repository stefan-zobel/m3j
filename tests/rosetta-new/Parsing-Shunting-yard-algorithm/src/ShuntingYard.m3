(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Parsing/Shunting-yard algorithm:
   https://rosettacode.org/wiki/Parsing/Shunting-yard_algorithm *)

MODULE ShuntingYard EXPORTS Main;

IMPORT IO, Fmt, Text, TextSeq;

(* Dijkstra's shunting-yard algorithm turns an infix expression into
   reverse Polish notation: numbers go to the output, operators wait on a
   stack until an operator of lower precedence (or of the same, if it is
   left associative) or a closing parenthesis comes. ^ is right
   associative. Every step is shown: the token, what is done with it, the
   output and the stack so far. *)

PROCEDURE Prec (op: TEXT): INTEGER =
  BEGIN
    CASE Text.GetChar (op, 0) OF
    | '^' => RETURN 4
    | '*', '/' => RETURN 3
    | '+', '-' => RETURN 2
    ELSE RETURN 0
    END
  END Prec;

PROCEDURE IsOp (t: TEXT): BOOLEAN =
  BEGIN
    RETURN Text.Length (t) = 1 AND Text.GetChar (t, 0) IN SET OF CHAR {'^', '*', '/', '+', '-'}
  END IsOp;

PROCEDURE Join (s: TextSeq.T): TEXT =
  VAR r := "";
  BEGIN
    FOR i := 0 TO s.size () - 1 DO
      IF i > 0 THEN r := r & " " END;
      r := r & s.get (i)
    END;
    RETURN r
  END Join;

PROCEDURE Tokens (t: TEXT): TextSeq.T =
  VAR s := NEW (TextSeq.T).init (); i := 0; j: INTEGER;
  BEGIN
    WHILE i < Text.Length (t) DO
      WHILE i < Text.Length (t) AND Text.GetChar (t, i) = ' ' DO INC (i) END;
      j := i;
      WHILE j < Text.Length (t) AND Text.GetChar (t, j) # ' ' DO INC (j) END;
      IF j > i THEN s.addhi (Text.Sub (t, i, j - i)) END;
      i := j
    END;
    RETURN s
  END Tokens;

PROCEDURE Step (token, action: TEXT; out, stack: TextSeq.T) =
  VAR line := Fmt.Pad (token, 6, ' ', Fmt.Align.Left) & Fmt.Pad (action, 26, ' ', Fmt.Align.Left)
                & Fmt.Pad (Join (out), 26, ' ', Fmt.Align.Left) & Join (stack);
      n := Text.Length (line);
  BEGIN
    WHILE n > 0 AND Text.GetChar (line, n - 1) = ' ' DO DEC (n) END;
    IO.Put (Text.Sub (line, 0, n) & "\n")
  END Step;

PROCEDURE Convert (infix: TEXT): TEXT =
  VAR
    tokens := Tokens (infix);
    out := NEW (TextSeq.T).init ();
    stack := NEW (TextSeq.T).init ();
    t, top: TEXT;
  BEGIN
    IO.Put ("infix: " & infix & "\n");
    IO.Put ("token action                    output                    stack\n");
    FOR i := 0 TO tokens.size () - 1 DO
      t := tokens.get (i);
      IF IsOp (t) THEN
        WHILE stack.size () > 0 DO
          top := stack.gethi ();
          IF NOT IsOp (top) THEN EXIT END;
          IF Prec (top) > Prec (t)
             OR Prec (top) = Prec (t) AND NOT Text.Equal (t, "^") THEN
            out.addhi (stack.remhi ());
            Step (t, "pop " & top & " to the output", out, stack)
          ELSE
            EXIT
          END
        END;
        stack.addhi (t);
        Step (t, "push " & t, out, stack)
      ELSIF Text.Equal (t, "(") THEN
        stack.addhi (t);
        Step (t, "push (", out, stack)
      ELSIF Text.Equal (t, ")") THEN
        WHILE stack.size () > 0 AND NOT Text.Equal (stack.gethi (), "(") DO
          top := stack.remhi ();
          out.addhi (top);
          Step (t, "pop " & top & " to the output", out, stack)
        END;
        IF stack.size () = 0 THEN RETURN "error: unbalanced )" END;
        EVAL stack.remhi ();
        Step (t, "pop (", out, stack)
      ELSE
        out.addhi (t);
        Step (t, "add " & t & " to the output", out, stack)
      END
    END;
    WHILE stack.size () > 0 DO
      top := stack.remhi ();
      IF Text.Equal (top, "(") THEN RETURN "error: unbalanced (" END;
      out.addhi (top);
      Step ("", "pop " & top & " to the output", out, stack)
    END;
    RETURN Join (out)
  END Convert;

BEGIN
  IO.Put ("RPN: " & Convert ("3 + 4 * 2 / ( 1 - 5 ) ^ 2 ^ 3") & "\n\n");
  IO.Put ("RPN: " & Convert ("( ( 1 + 2 ) ^ ( 3 + 4 ) ) ^ ( 5 + 6 )") & "\n\n");
  IO.Put ("RPN: " & Convert ("( 1 + 2") & "\n")
END ShuntingYard.
