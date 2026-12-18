(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Move-to-front algorithm:
   https://rosettacode.org/wiki/Move-to-front_algorithm *)

MODULE MoveToFront EXPORTS Main;

IMPORT IO, Fmt, Text, IntSeq;

(* The symbol table is the lower case letters; every symbol is encoded as
   its place in the table, and then moved to the front of it. Decoding
   does the same with the places. *)

TYPE Table = ARRAY [0 .. 25] OF CHAR;

PROCEDURE Init (VAR t: Table) =
  BEGIN
    FOR i := 0 TO 25 DO t[i] := VAL (ORD ('a') + i, CHAR) END
  END Init;

PROCEDURE ToFront (VAR t: Table; i: CARDINAL) =
  VAR c := t[i];
  BEGIN
    FOR k := i TO 1 BY -1 DO t[k] := t[k - 1] END;
    t[0] := c
  END ToFront;

PROCEDURE Encode (s: TEXT): IntSeq.T =
  VAR t: Table; r := NEW (IntSeq.T).init (); i: CARDINAL;
  BEGIN
    Init (t);
    FOR k := 0 TO Text.Length (s) - 1 DO
      i := 0;
      WHILE t[i] # Text.GetChar (s, k) DO INC (i) END;
      r.addhi (i);
      ToFront (t, i)
    END;
    RETURN r
  END Encode;

PROCEDURE Decode (codes: IntSeq.T): TEXT =
  VAR t: Table; r := NEW (REF ARRAY OF CHAR, codes.size ());
  BEGIN
    Init (t);
    FOR k := 0 TO codes.size () - 1 DO
      r[k] := t[codes.get (k)];
      ToFront (t, codes.get (k))
    END;
    RETURN Text.FromChars (r^)
  END Decode;

PROCEDURE Show (s: TEXT) =
  VAR codes := Encode (s); back := Decode (codes);
  BEGIN
    IO.Put (Fmt.Pad (s, 14, ' ', Fmt.Align.Left) & "->");
    FOR i := 0 TO codes.size () - 1 DO IO.Put (" " & Fmt.Int (codes.get (i))) END;
    IO.Put ("\n" & Fmt.Pad ("", 14) & "-> " & back);
    IF NOT Text.Equal (s, back) THEN IO.Put ("  (wrong!)") END;
    IO.Put ("\n")
  END Show;

BEGIN
  Show ("broood");
  Show ("bananaaa");
  Show ("hiphophiphop");
  Show ("zzzzzzzzzz")
END MoveToFront.
