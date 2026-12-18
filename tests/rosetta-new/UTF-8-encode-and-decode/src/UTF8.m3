(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task UTF-8 encode and decode:
   https://rosettacode.org/wiki/UTF-8_encode_and_decode *)

MODULE UTF8 EXPORTS Main;

IMPORT IO, Fmt, Text, Word;

(* A code point is encoded in 1 to 4 bytes: the first byte tells the
   length by its leading ones, the others carry 6 bits each after 10. The
   decoder checks every byte and refuses overlong forms, surrogates and
   code points beyond 10FFFF. A Modula-3 WIDECHAR holds the code points up
   to LAST (WIDECHAR), and a TEXT can hold WIDECHARs; those code points go
   through a TEXT too. *)

TYPE Bytes = RECORD n: [1 .. 4]; b: ARRAY [0 .. 3] OF [0 .. 255] END;

EXCEPTION Malformed (TEXT);

PROCEDURE Encode (cp: INTEGER): Bytes RAISES {Malformed} =
  VAR r: Bytes;
  BEGIN
    IF cp < 0 OR cp > 16_10FFFF OR cp >= 16_D800 AND cp <= 16_DFFF THEN
      RAISE Malformed ("no code point")
    END;
    IF cp < 16_80 THEN
      r.n := 1;
      r.b[0] := cp
    ELSIF cp < 16_800 THEN
      r.n := 2;
      r.b[0] := Word.Or (16_C0, Word.RightShift (cp, 6))
    ELSIF cp < 16_10000 THEN
      r.n := 3;
      r.b[0] := Word.Or (16_E0, Word.RightShift (cp, 12))
    ELSE
      r.n := 4;
      r.b[0] := Word.Or (16_F0, Word.RightShift (cp, 18))
    END;
    FOR i := 1 TO r.n - 1 DO
      r.b[i] := Word.Or (16_80, Word.Extract (cp, 6 * (r.n - 1 - i), 6))
    END;
    RETURN r
  END Encode;

PROCEDURE Decode (READONLY bytes: Bytes): INTEGER RAISES {Malformed} =
  CONST Least = ARRAY [1 .. 4] OF INTEGER {0, 16_80, 16_800, 16_10000};
  VAR n: [1 .. 4]; cp: INTEGER; b0 := bytes.b[0];
  BEGIN
    IF b0 < 16_80 THEN n := 1; cp := b0
    ELSIF Word.And (b0, 16_E0) = 16_C0 THEN n := 2; cp := Word.And (b0, 16_1F)
    ELSIF Word.And (b0, 16_F0) = 16_E0 THEN n := 3; cp := Word.And (b0, 16_0F)
    ELSIF Word.And (b0, 16_F8) = 16_F0 THEN n := 4; cp := Word.And (b0, 16_07)
    ELSE RAISE Malformed ("bad first byte")
    END;
    IF n # bytes.n THEN RAISE Malformed ("wrong length") END;
    FOR i := 1 TO n - 1 DO
      IF Word.And (bytes.b[i], 16_C0) # 16_80 THEN RAISE Malformed ("bad continuation") END;
      cp := Word.Or (Word.LeftShift (cp, 6), Word.And (bytes.b[i], 16_3F))
    END;
    IF cp < Least[n] THEN RAISE Malformed ("overlong") END;
    IF cp > 16_10FFFF OR cp >= 16_D800 AND cp <= 16_DFFF THEN
      RAISE Malformed ("no code point")
    END;
    RETURN cp
  END Decode;

PROCEDURE Hex (x, width: INTEGER): TEXT =
  BEGIN
    RETURN Fmt.Pad (Fmt.Unsigned (x, 16), width, '0')
  END Hex;

PROCEDURE FormatBytes (READONLY b: Bytes): TEXT =
  VAR s := "";
  BEGIN
    FOR i := 0 TO b.n - 1 DO s := s & Hex (b.b[i], 2) & " " END;
    RETURN Fmt.Pad (s, 13, ' ', Fmt.Align.Left)
  END FormatBytes;

PROCEDURE Raw (READONLY b: Bytes): TEXT =
  VAR s := "";
  BEGIN
    FOR i := 0 TO b.n - 1 DO s := s & Text.FromChar (VAL (b.b[i], CHAR)) END;
    RETURN s
  END Raw;

CONST
  Points = ARRAY OF INTEGER {16_41, 16_F6, 16_416, 16_20AC, 16_1D11E};
  Names = ARRAY OF TEXT {"LATIN CAPITAL LETTER A", "LATIN SMALL LETTER O WITH DIAERESIS",
                         "CYRILLIC CAPITAL LETTER ZHE", "EURO SIGN",
                         "MUSICAL SYMBOL G CLEF"};

PROCEDURE TryDecode (READONLY b: Bytes) =
  BEGIN
    TRY
      IO.Put ("  " & FormatBytes (b) & "-> U+" & Hex (Decode (b), 4) & "\n")
    EXCEPT
      Malformed (why) => IO.Put ("  " & FormatBytes (b) & "-> malformed: " & why & "\n")
    END
  END TryDecode;

VAR
  b: Bytes;
  wide: ARRAY [0 .. 4] OF WIDECHAR;
  nWide := 0;
  t: TEXT;
  ok := TRUE;
  count := 0;

BEGIN
  IO.Put ("char  code point  UTF-8        decoded  name\n");
  TRY
    FOR i := 0 TO LAST (Points) DO
      b := Encode (Points[i]);
      IO.Put (Fmt.Pad (Raw (b), 5 + b.n, ' ', Fmt.Align.Left) & "U+"
                & Fmt.Pad (Hex (Points[i], 4), 8, ' ', Fmt.Align.Left) & "  "
                & FormatBytes (b) & "U+" & Fmt.Pad (Hex (Decode (b), 4), 7, ' ', Fmt.Align.Left)
                & Names[i] & "\n")
    END
  EXCEPT
    Malformed (why) => IO.Put ("unexpected: " & why & "\n")
  END;

  (* every code point there is goes through the encoder and the decoder *)
  FOR cp := 0 TO 16_10FFFF DO
    IF cp < 16_D800 OR cp > 16_DFFF THEN
      TRY
        IF Decode (Encode (cp)) # cp THEN ok := FALSE END;
        INC (count)
      EXCEPT
        Malformed => ok := FALSE
      END
    END
  END;
  IO.Put ("\n" & Fmt.Int (count) & " code points encoded and decoded: " & Fmt.Bool (ok) & "\n");

  IO.Put ("\nbytes that are no UTF-8:\n");
  TryDecode (Bytes {2, ARRAY [0 .. 3] OF [0 .. 255] {16_C0, 16_80, 0, 0}});
  TryDecode (Bytes {3, ARRAY [0 .. 3] OF [0 .. 255] {16_ED, 16_A0, 16_80, 0}});
  TryDecode (Bytes {4, ARRAY [0 .. 3] OF [0 .. 255] {16_F4, 16_90, 16_80, 16_80}});
  TryDecode (Bytes {2, ARRAY [0 .. 3] OF [0 .. 255] {16_C3, 16_28, 0, 0}});
  TryDecode (Bytes {1, ARRAY [0 .. 3] OF [0 .. 255] {16_FF, 0, 0, 0}});

  (* the code points as WIDECHARs in a TEXT *)
  FOR i := 0 TO LAST (Points) DO
    IF Points[i] <= ORD (LAST (WIDECHAR)) THEN
      wide[nWide] := VAL (Points[i], WIDECHAR);
      INC (nWide)
    END
  END;
  t := Text.FromWideChars (SUBARRAY (wide, 0, nWide));
  IO.Put ("\nLAST (WIDECHAR) = U+" & Hex (ORD (LAST (WIDECHAR)), 4) & "\n");
  IO.Put ("a TEXT of the WIDECHARs up to it: length " & Fmt.Int (Text.Length (t))
            & ", code points");
  FOR i := 0 TO Text.Length (t) - 1 DO IO.Put (" " & Hex (ORD (Text.GetWideChar (t, i)), 4)) END;
  IO.Put ("\n")
END UTF8.
