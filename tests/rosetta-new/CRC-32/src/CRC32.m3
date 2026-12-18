(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task CRC-32: https://rosettacode.org/wiki/CRC-32 *)

MODULE CRC32 EXPORTS Main;

IMPORT IO, Fmt, Text, Word;

(* The CRC-32 of ISO 3309 / ITU-T V.42 (as in zip and PNG): the reflected
   polynomial EDB88320, a table of the 256 bytes, an initial value of all
   ones and a final complement. A Word.T has 64 bits here; the CRC is kept
   in its low 32. The CRC can be taken in pieces: the value of the first
   piece goes on into the next. *)

CONST Mask = 16_FFFFFFFF;

VAR table: ARRAY [0 .. 255] OF Word.T;

PROCEDURE InitTable () =
  VAR c: Word.T;
  BEGIN
    FOR n := 0 TO 255 DO
      c := n;
      FOR k := 1 TO 8 DO
        IF Word.And (c, 1) # 0 THEN
          c := Word.Xor (16_EDB88320, Word.RightShift (c, 1))
        ELSE
          c := Word.RightShift (c, 1)
        END
      END;
      table[n] := c
    END
  END InitTable;

PROCEDURE Update (crc: Word.T; s: TEXT): Word.T =
  VAR c := Word.Xor (crc, Mask);
  BEGIN
    FOR i := 0 TO Text.Length (s) - 1 DO
      c := Word.Xor (table[Word.And (Word.Xor (c, ORD (Text.GetChar (s, i))), 16_FF)],
                     Word.RightShift (c, 8))
    END;
    RETURN Word.Xor (c, Mask)
  END Update;

PROCEDURE Hex (x: Word.T): TEXT =
  BEGIN
    RETURN Fmt.Pad (Fmt.Unsigned (x, 16), 8, '0')
  END Hex;

PROCEDURE Show (s: TEXT) =
  BEGIN
    IO.Put (Hex (Update (0, s)) & "  \"" & s & "\"\n")
  END Show;

VAR all: ARRAY [0 .. 255] OF CHAR; million: TEXT; crc: Word.T;

BEGIN
  InitTable ();
  Show ("The quick brown fox jumps over the lazy dog");
  Show ("");
  Show ("a");
  Show ("123456789");
  FOR i := 0 TO 255 DO all[i] := VAL (i, CHAR) END;
  IO.Put (Hex (Update (0, Text.FromChars (all))) & "  the bytes 0 to 255\n");
  crc := Update (0, "The quick brown fox ");
  crc := Update (crc, "jumps over the lazy dog");
  IO.Put (Hex (crc) & "  the sentence in two pieces\n");
  million := "";
  FOR i := 1 TO 1000 DO million := million & "a" END;
  crc := 0;
  FOR i := 1 TO 1000 DO crc := Update (crc, million) END;
  IO.Put (Hex (crc) & "  a million times \"a\"\n")
END CRC32.
