(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Natural sorting: https://rosettacode.org/wiki/Natural_sorting *)

MODULE NaturalSorting EXPORTS Main;

IMPORT IO, Text, ASCII;

(* Every text is turned into a key, and the keys are compared:
   1. leading and trailing white space is ignored,
   2. runs of white space count as one space,
   3. letters are compared without regard to case,
   4. runs of digits are compared as numbers,
   5. a leading "The " (of a title) is ignored.
   The keys are lists of parts, each a text or a number. *)

TYPE
  Part = RECORD isNumber: BOOLEAN; text: TEXT; number: INTEGER END;
  Key = REF ARRAY OF Part;

PROCEDURE MakeKey (s: TEXT): Key =
  VAR
    parts := NEW (REF ARRAY OF Part, Text.Length (s) + 1);
    n := 0;
    i := 0;
    len: INTEGER;
    buf := NEW (REF ARRAY OF CHAR, Text.Length (s) + 1);
    b := 0;
    c: CHAR;
    key: Key;

  PROCEDURE FlushText () =
    BEGIN
      IF b > 0 THEN
        parts[n] := Part {FALSE, Text.FromChars (SUBARRAY (buf^, 0, b)), 0};
        INC (n);
        b := 0
      END
    END FlushText;

  BEGIN
    (* rules 1 and 2: trim and squeeze the white space *)
    len := Text.Length (s);
    WHILE len > 0 AND Text.GetChar (s, len - 1) IN ASCII.Spaces DO DEC (len) END;
    WHILE i < len AND Text.GetChar (s, i) IN ASCII.Spaces DO INC (i) END;
    (* rule 5 *)
    IF len - i > 4 AND ASCII.Lower[Text.GetChar (s, i)] = 't'
       AND ASCII.Lower[Text.GetChar (s, i + 1)] = 'h'
       AND ASCII.Lower[Text.GetChar (s, i + 2)] = 'e'
       AND Text.GetChar (s, i + 3) IN ASCII.Spaces THEN
      INC (i, 4);
      WHILE i < len AND Text.GetChar (s, i) IN ASCII.Spaces DO INC (i) END
    END;
    WHILE i < len DO
      c := Text.GetChar (s, i);
      IF c IN ASCII.Digits THEN
        FlushText ();
        parts[n] := Part {TRUE, NIL, 0};
        WHILE i < len AND Text.GetChar (s, i) IN ASCII.Digits DO
          parts[n].number := 10 * parts[n].number + ORD (Text.GetChar (s, i)) - ORD ('0');
          INC (i)
        END;
        INC (n)
      ELSIF c IN ASCII.Spaces THEN
        buf[b] := ' ';
        INC (b);
        WHILE i < len AND Text.GetChar (s, i) IN ASCII.Spaces DO INC (i) END
      ELSE
        buf[b] := ASCII.Lower[c];      (* rule 3 *)
        INC (b);
        INC (i)
      END
    END;
    FlushText ();
    key := NEW (Key, n);
    key^ := SUBARRAY (parts^, 0, n);
    RETURN key
  END MakeKey;

(* A number comes before a text; numbers compare as numbers. *)
PROCEDURE Compare (a, b: Key): INTEGER =
  VAR c: INTEGER;
  BEGIN
    FOR i := 0 TO MIN (NUMBER (a^), NUMBER (b^)) - 1 DO
      IF a[i].isNumber AND b[i].isNumber THEN
        IF a[i].number # b[i].number THEN RETURN a[i].number - b[i].number END
      ELSIF a[i].isNumber THEN
        RETURN -1
      ELSIF b[i].isNumber THEN
        RETURN 1
      ELSE
        c := Text.Compare (a[i].text, b[i].text);
        IF c # 0 THEN RETURN c END
      END
    END;
    RETURN NUMBER (a^) - NUMBER (b^)
  END Compare;

PROCEDURE Sort (VAR a: ARRAY OF TEXT) =
  VAR keys := NEW (REF ARRAY OF Key, NUMBER (a)); x: TEXT; k: Key; j: INTEGER;
  BEGIN
    FOR i := 0 TO LAST (a) DO keys[i] := MakeKey (a[i]) END;
    FOR i := 1 TO LAST (a) DO          (* insertion sort, stable *)
      x := a[i];
      k := keys[i];
      j := i;
      WHILE j > 0 AND Compare (keys[j - 1], k) > 0 DO
        a[j] := a[j - 1];
        keys[j] := keys[j - 1];
        DEC (j)
      END;
      a[j] := x;
      keys[j] := k
    END
  END Sort;

PROCEDURE Quote (s: TEXT): TEXT =
  (* show the white space *)
  VAR r := "'"; c: CHAR;
  BEGIN
    FOR i := 0 TO Text.Length (s) - 1 DO
      c := Text.GetChar (s, i);
      CASE c OF
      | '\t' => r := r & "\\t"
      | '\n' => r := r & "\\n"
      | '\r' => r := r & "\\r"
      | '\f' => r := r & "\\f"
      ELSE r := r & Text.FromChar (c)
      END
    END;
    RETURN r & "'"
  END Quote;

PROCEDURE Demo (title: TEXT; READONLY data: ARRAY OF TEXT) =
  VAR a := NEW (REF ARRAY OF TEXT, NUMBER (data)); b := NEW (REF ARRAY OF TEXT, NUMBER (data));
      x: TEXT; j: INTEGER;
  BEGIN
    a^ := data;
    b^ := data;
    FOR i := 1 TO LAST (b^) DO          (* the plain order of the texts *)
      x := b[i];
      j := i;
      WHILE j > 0 AND Text.Compare (b[j - 1], x) > 0 DO b[j] := b[j - 1]; DEC (j) END;
      b[j] := x
    END;
    Sort (a^);
    IO.Put (title & "\n");
    FOR i := 0 TO LAST (a^) DO
      IO.Put ("  " & Text.Sub (Quote (b[i]) & "                                  ", 0, 34)
                & "  " & Quote (a[i]) & "\n")
    END
  END Demo;

BEGIN
  IO.Put ("  (the plain order)                   (the natural order)\n");
  Demo ("Ignoring leading and trailing spaces:",
        ARRAY OF TEXT {"ignore leading spaces: 2-2", " ignore leading spaces: 2-1",
                       "  ignore leading spaces: 2+0", "   ignore leading spaces: 2+1"});
  Demo ("Ignoring multiple adjacent spaces:",
        ARRAY OF TEXT {"ignore m.a.s spaces: 2-2", "ignore m.a.s  spaces: 2-1",
                       "ignore m.a.s   spaces: 2+0", "ignore m.a.s    spaces: 2+1"});
  Demo ("Equivalent white space characters:",
        ARRAY OF TEXT {"Equiv. spaces: 3-3", "Equiv.\rspaces: 3-2", "Equiv.\fspaces: 3-1",
                       "Equiv.\nspaces: 3+0", "Equiv.\tspaces: 3+1"});
  Demo ("Case independent sort:",
        ARRAY OF TEXT {"cASE INDEPENDENT: 3-2", "caSE INDEPENDENT: 3-1",
                       "casE INDEPENDENT: 3+0", "case INDEPENDENT: 3+1"});
  Demo ("Numeric fields as numerics:",
        ARRAY OF TEXT {"foo100bar99baz0.txt", "foo100bar10baz0.txt",
                       "foo1000bar99baz10.txt", "foo1000bar99baz9.txt"});
  Demo ("Title sorts:",
        ARRAY OF TEXT {"The Wind in the Willows", "The 40th step more",
                       "The 39 steps", "Wanda"})
END NaturalSorting.
