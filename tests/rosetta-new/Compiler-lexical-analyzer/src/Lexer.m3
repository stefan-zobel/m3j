(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Compiler/lexical analyzer:
   https://rosettacode.org/wiki/Compiler/lexical_analyzer *)

MODULE Lexer EXPORTS Main;

IMPORT IO, Fmt, Text, Rd, Stdio, Thread;

(* The scanner reads the source from standard input a character at a time,
   with one character of look-ahead, and keeps the line and column of
   every token. It writes one token per line: line, column, the name of
   the token and, for identifiers, integers and strings, its value.
   Comments are skipped; errors (an unterminated comment or string, a bad
   character literal, an unknown character) end the scan with a message. *)

<*FATAL Rd.Failure, Thread.Alerted*>

TYPE
  Token = {Op_multiply, Op_divide, Op_mod, Op_add, Op_subtract, Op_less, Op_lessequal,
           Op_greater, Op_greaterequal, Op_equal, Op_notequal, Op_not, Op_assign,
           Op_and, Op_or, Keyword_if, Keyword_else, Keyword_while, Keyword_print,
           Keyword_putc, LeftParen, RightParen, LeftBrace, RightBrace, Semicolon,
           Comma, Identifier, Integer, String, End_of_input};

CONST
  Names = ARRAY Token OF TEXT {
    "Op_multiply", "Op_divide", "Op_mod", "Op_add", "Op_subtract", "Op_less",
    "Op_lessequal", "Op_greater", "Op_greaterequal", "Op_equal", "Op_notequal",
    "Op_not", "Op_assign", "Op_and", "Op_or", "Keyword_if", "Keyword_else",
    "Keyword_while", "Keyword_print", "Keyword_putc", "LeftParen", "RightParen",
    "LeftBrace", "RightBrace", "Semicolon", "Comma", "Identifier", "Integer",
    "String", "End_of_input"};

EXCEPTION Error (TEXT);

CONST EOF = '\000';

VAR
  in := Stdio.stdin;
  ch: CHAR;                    (* the current character, EOF at the end *)
  line := 1;
  col := 0;

PROCEDURE Next () =
  BEGIN
    IF ch = '\n' THEN INC (line); col := 0 END;
    TRY
      ch := Rd.GetChar (in);
      INC (col)
    EXCEPT
      Rd.EndOfFile => ch := EOF; INC (col)
    END
  END Next;

PROCEDURE Emit (l, c: INTEGER; t: Token; value: TEXT := NIL) =
  VAR s := Fmt.Pad (Fmt.Int (l), 5) & Fmt.Pad (Fmt.Int (c), 7) & " ";
  BEGIN
    IF value = NIL THEN
      IO.Put (s & Names[t] & "\n")
    ELSE
      IO.Put (s & Fmt.Pad (Names[t], 15, ' ', Fmt.Align.Left) & value & "\n")
    END
  END Emit;

(* The second character of a two-character operator, or the one-character one. *)
PROCEDURE Follow (l, c: INTEGER; second: CHAR; yes, no: Token) =
  BEGIN
    Next ();
    IF ch = second THEN Next (); Emit (l, c, yes) ELSE Emit (l, c, no) END
  END Follow;

PROCEDURE Scan () RAISES {Error} =
  VAR l, c: INTEGER; buf: ARRAY [0 .. 255] OF CHAR; n: CARDINAL; word: TEXT; v: INTEGER;
  BEGIN
    Next ();
    LOOP
      WHILE ch IN SET OF CHAR {' ', '\t', '\n', '\r'} DO Next () END;
      l := line;
      c := col;
      CASE ch OF
      | EOF => Emit (l, c, Token.End_of_input); RETURN
      | '*' => Next (); Emit (l, c, Token.Op_multiply)
      | '%' => Next (); Emit (l, c, Token.Op_mod)
      | '+' => Next (); Emit (l, c, Token.Op_add)
      | '-' => Next (); Emit (l, c, Token.Op_subtract)
      | '(' => Next (); Emit (l, c, Token.LeftParen)
      | ')' => Next (); Emit (l, c, Token.RightParen)
      | '{' => Next (); Emit (l, c, Token.LeftBrace)
      | '}' => Next (); Emit (l, c, Token.RightBrace)
      | ';' => Next (); Emit (l, c, Token.Semicolon)
      | ',' => Next (); Emit (l, c, Token.Comma)
      | '<' => Follow (l, c, '=', Token.Op_lessequal, Token.Op_less)
      | '>' => Follow (l, c, '=', Token.Op_greaterequal, Token.Op_greater)
      | '=' => Follow (l, c, '=', Token.Op_equal, Token.Op_assign)
      | '!' => Follow (l, c, '=', Token.Op_notequal, Token.Op_not)
      | '&' =>
          Next ();
          IF ch # '&' THEN RAISE Error ("& expected after & at " & Fmt.Int (l) & ":" & Fmt.Int (c)) END;
          Next ();
          Emit (l, c, Token.Op_and)
      | '|' =>
          Next ();
          IF ch # '|' THEN RAISE Error ("| expected after | at " & Fmt.Int (l) & ":" & Fmt.Int (c)) END;
          Next ();
          Emit (l, c, Token.Op_or)
      | '/' =>
          Next ();
          IF ch = '*' THEN
            Next ();
            LOOP
              IF ch = EOF THEN RAISE Error ("end of input in a comment") END;
              IF ch = '*' THEN
                Next ();
                IF ch = '/' THEN Next (); EXIT END
              ELSE
                Next ()
              END
            END
          ELSE
            Emit (l, c, Token.Op_divide)
          END
      | '"' =>
          n := 0;
          buf[n] := '"';
          INC (n);
          Next ();
          WHILE ch # '"' DO
            IF ch = EOF OR ch = '\n' THEN RAISE Error ("unterminated string at " & Fmt.Int (l)) END;
            buf[n] := ch;
            INC (n);
            Next ()
          END;
          buf[n] := '"';
          INC (n);
          Next ();
          Emit (l, c, Token.String, Text.FromChars (SUBARRAY (buf, 0, n)))
      | '\'' =>
          Next ();
          IF ch = '\\' THEN
            Next ();
            CASE ch OF
            | 'n' => v := ORD ('\n')
            | '\\' => v := ORD ('\\')
            ELSE RAISE Error ("unknown escape \\" & Text.FromChar (ch))
            END
          ELSIF ch = '\'' OR ch = EOF THEN
            RAISE Error ("empty character literal at " & Fmt.Int (l))
          ELSE
            v := ORD (ch)
          END;
          Next ();
          IF ch # '\'' THEN RAISE Error ("multi-character literal at " & Fmt.Int (l)) END;
          Next ();
          Emit (l, c, Token.Integer, Fmt.Int (v))
      | '0' .. '9' =>
          v := 0;
          WHILE ch IN SET OF CHAR {'0' .. '9'} DO
            v := 10 * v + ORD (ch) - ORD ('0');
            Next ()
          END;
          IF ch IN SET OF CHAR {'a' .. 'z', 'A' .. 'Z', '_'} THEN
            RAISE Error ("invalid number at " & Fmt.Int (l))
          END;
          Emit (l, c, Token.Integer, Fmt.Int (v))
      | 'a' .. 'z', 'A' .. 'Z', '_' =>
          n := 0;
          WHILE ch IN SET OF CHAR {'a' .. 'z', 'A' .. 'Z', '_', '0' .. '9'} DO
            buf[n] := ch;
            INC (n);
            Next ()
          END;
          word := Text.FromChars (SUBARRAY (buf, 0, n));
          IF Text.Equal (word, "if") THEN Emit (l, c, Token.Keyword_if)
          ELSIF Text.Equal (word, "else") THEN Emit (l, c, Token.Keyword_else)
          ELSIF Text.Equal (word, "while") THEN Emit (l, c, Token.Keyword_while)
          ELSIF Text.Equal (word, "print") THEN Emit (l, c, Token.Keyword_print)
          ELSIF Text.Equal (word, "putc") THEN Emit (l, c, Token.Keyword_putc)
          ELSE Emit (l, c, Token.Identifier, word)
          END
      ELSE
        RAISE Error ("unknown character '" & Text.FromChar (ch) & "' at " & Fmt.Int (l)
                       & ":" & Fmt.Int (c))
      END
    END
  END Scan;

BEGIN
  TRY
    Scan ()
  EXCEPT
    Error (why) => IO.Put ("error: " & why & "\n")
  END
END Lexer.
