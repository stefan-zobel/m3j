(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Tokenize a string with escaping:
   https://rosettacode.org/wiki/Tokenize_a_string_with_escaping *)

MODULE TokenizeEscaping EXPORTS Main;

IMPORT IO, Fmt, Text, TextSeq;

(* The text is split at every separator that is not escaped; the escape
   character takes the next character as it is, whatever it is. An escape
   at the very end escapes nothing and is kept. Empty fields are kept,
   before, between and after separators. A second function joins the
   fields again, escaping what needs it, so that tokenizing the result
   gives the fields back. *)

PROCEDURE Tokenize (s: TEXT; sep, esc: CHAR): TextSeq.T =
  VAR
    fields := NEW (TextSeq.T).init ();
    buf := NEW (REF ARRAY OF CHAR, Text.Length (s));
    n := 0;
    i := 0;
    c: CHAR;
  BEGIN
    WHILE i < Text.Length (s) DO
      c := Text.GetChar (s, i);
      IF c = esc AND i + 1 < Text.Length (s) THEN
        INC (i);
        buf[n] := Text.GetChar (s, i);
        INC (n)
      ELSIF c = sep THEN
        fields.addhi (Text.FromChars (SUBARRAY (buf^, 0, n)));
        n := 0
      ELSE
        buf[n] := c;
        INC (n)
      END;
      INC (i)
    END;
    fields.addhi (Text.FromChars (SUBARRAY (buf^, 0, n)));
    RETURN fields
  END Tokenize;

PROCEDURE Join (fields: TextSeq.T; sep, esc: CHAR): TEXT =
  VAR r := ""; c: CHAR;
  BEGIN
    FOR f := 0 TO fields.size () - 1 DO
      IF f > 0 THEN r := r & Text.FromChar (sep) END;
      WITH t = fields.get (f) DO
        FOR i := 0 TO Text.Length (t) - 1 DO
          c := Text.GetChar (t, i);
          IF c = sep OR c = esc THEN r := r & Text.FromChar (esc) END;
          r := r & Text.FromChar (c)
        END
      END
    END;
    RETURN r
  END Join;

PROCEDURE Same (a, b: TextSeq.T): BOOLEAN =
  BEGIN
    IF a.size () # b.size () THEN RETURN FALSE END;
    FOR i := 0 TO a.size () - 1 DO
      IF NOT Text.Equal (a.get (i), b.get (i)) THEN RETURN FALSE END
    END;
    RETURN TRUE
  END Same;

PROCEDURE Show (s: TEXT; sep, esc: CHAR) =
  VAR fields := Tokenize (s, sep, esc); joined := Join (fields, sep, esc);
  BEGIN
    IO.Put ("\"" & s & "\" with separator '" & Text.FromChar (sep) & "' and escape '"
              & Text.FromChar (esc) & "': " & Fmt.Int (fields.size ()) & " fields\n");
    FOR i := 0 TO fields.size () - 1 DO
      IO.Put ("  " & Fmt.Int (i + 1) & ": \"" & fields.get (i) & "\"\n")
    END;
    IO.Put ("  joined again: \"" & joined & "\", the same fields: "
              & Fmt.Bool (Same (fields, Tokenize (joined, sep, esc))) & "\n")
  END Show;

BEGIN
  Show ("one^|uno||three^^^^|four^^^|^cuatro|", '|', '^');
  Show ("a,b\\,c,,d\\\\,e\\", ',', '\\');
  Show ("", '|', '^')
END TokenizeEscaping.
