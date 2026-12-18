(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Huffman coding: https://rosettacode.org/wiki/Huffman_coding *)

MODULE Huffman EXPORTS Main;

IMPORT IO, Fmt, Text;

(* The tree is built with a priority queue of the trees so far, the two of
   least weight joined first. Of equal weights the older tree comes first
   (every tree gets a serial number), so that the code is always the same.
   The text is encoded into bits and decoded again by walking the tree. *)

TYPE
  Tree = REF RECORD
    weight, serial: INTEGER;
    c: CHAR;
    left, right: Tree := NIL;
  END;

VAR serial := 0;

PROCEDURE Less (a, b: Tree): BOOLEAN =
  BEGIN
    RETURN a.weight < b.weight OR a.weight = b.weight AND a.serial < b.serial
  END Less;

(* A binary min-heap of trees. *)
TYPE Heap = RECORD a: ARRAY [0 .. 511] OF Tree; n := 0 END;

PROCEDURE Push (VAR h: Heap; t: Tree) =
  VAR i := h.n; p: INTEGER;
  BEGIN
    INC (h.n);
    WHILE i > 0 DO
      p := (i - 1) DIV 2;
      IF NOT Less (t, h.a[p]) THEN EXIT END;
      h.a[i] := h.a[p];
      i := p
    END;
    h.a[i] := t
  END Push;

PROCEDURE Pop (VAR h: Heap): Tree =
  VAR top := h.a[0]; last: Tree; i := 0; c: INTEGER;
  BEGIN
    DEC (h.n);
    last := h.a[h.n];
    LOOP
      c := 2 * i + 1;
      IF c >= h.n THEN EXIT END;
      IF c + 1 < h.n AND Less (h.a[c + 1], h.a[c]) THEN INC (c) END;
      IF NOT Less (h.a[c], last) THEN EXIT END;
      h.a[i] := h.a[c];
      i := c
    END;
    h.a[i] := last;
    RETURN top
  END Pop;

PROCEDURE Build (s: TEXT): Tree =
  VAR freq: ARRAY CHAR OF INTEGER; h: Heap; a, b: Tree;
  BEGIN
    FOR c := FIRST (CHAR) TO LAST (CHAR) DO freq[c] := 0 END;
    FOR i := 0 TO Text.Length (s) - 1 DO INC (freq[Text.GetChar (s, i)]) END;
    FOR c := FIRST (CHAR) TO LAST (CHAR) DO
      IF freq[c] > 0 THEN
        Push (h, NEW (Tree, weight := freq[c], serial := serial, c := c));
        INC (serial)
      END
    END;
    WHILE h.n > 1 DO
      a := Pop (h);
      b := Pop (h);
      Push (h, NEW (Tree, weight := a.weight + b.weight, serial := serial,
                    left := a, right := b));
      INC (serial)
    END;
    RETURN Pop (h)
  END Build;

PROCEDURE Codes (t: Tree; prefix: TEXT; VAR codes: ARRAY CHAR OF TEXT) =
  BEGIN
    IF t.left = NIL THEN
      IF Text.Length (prefix) = 0 THEN prefix := "0" END;   (* one symbol only *)
      codes[t.c] := prefix
    ELSE
      Codes (t.left, prefix & "0", codes);
      Codes (t.right, prefix & "1", codes)
    END
  END Codes;

PROCEDURE Decode (t: Tree; bits: TEXT): TEXT =
  VAR r := ""; n := t;
  BEGIN
    FOR i := 0 TO Text.Length (bits) - 1 DO
      IF n.left # NIL THEN
        IF Text.GetChar (bits, i) = '0' THEN n := n.left ELSE n := n.right END
      END;
      IF n.left = NIL THEN r := r & Text.FromChar (n.c); n := t END
    END;
    RETURN r
  END Decode;

PROCEDURE Show (s: TEXT) =
  VAR
    t := Build (s);
    codes: ARRAY CHAR OF TEXT;
    freq: ARRAY CHAR OF INTEGER;
    bits := "";
  BEGIN
    FOR c := FIRST (CHAR) TO LAST (CHAR) DO codes[c] := NIL; freq[c] := 0 END;
    FOR i := 0 TO Text.Length (s) - 1 DO INC (freq[Text.GetChar (s, i)]) END;
    Codes (t, "", codes);
    IO.Put ("\"" & s & "\"\n");
    FOR c := FIRST (CHAR) TO LAST (CHAR) DO
      IF codes[c] # NIL THEN
        IO.Put ("  '" & Text.FromChar (c) & "' " & Fmt.Pad (Fmt.Int (freq[c]), 3) & "  "
                  & codes[c] & "\n")
      END
    END;
    FOR i := 0 TO Text.Length (s) - 1 DO bits := bits & codes[Text.GetChar (s, i)] END;
    IO.Put ("  " & Fmt.Int (Text.Length (bits)) & " bits instead of "
              & Fmt.Int (8 * Text.Length (s)) & ", decoded equal: "
              & Fmt.Bool (Text.Equal (Decode (t, bits), s)) & "\n")
  END Show;

BEGIN
  Show ("this is an example for huffman encoding");
  Show ("aaaaaaaaaa");
  Show ("abracadabra")
END Huffman.
