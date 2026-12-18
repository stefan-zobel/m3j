(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Bitwise IO: https://rosettacode.org/wiki/Bitwise_IO *)

MODULE BitwiseIO EXPORTS Main;

IMPORT IO, Fmt, Text, Word, Wr, Rd, FileWr, FileRd, FS, OSError, Thread;

(* A bit writer collects bits, the most significant first, into a byte and
   writes the byte when it is full; flushing pads the last byte with zero
   bits. A bit reader takes the bits out of the bytes in the same order.
   The demonstration writes the 7 low bits of every character of a text to
   a file and reads them back. *)

<*FATAL Wr.Failure, Rd.Failure, Thread.Alerted, OSError.E*>

TYPE
  BitWriter = OBJECT
    wr: Wr.T;
    acc: Word.T := 0;
    count: [0 .. 8] := 0;
  METHODS
    write (bits: Word.T; n: [0 .. 64]) := WriteBits;
    flush () := Flush;
  END;

  BitReader = OBJECT
    rd: Rd.T;
    acc: Word.T := 0;
    count: [0 .. 8] := 0;
  METHODS
    read (n: [0 .. 64]): Word.T RAISES {Rd.EndOfFile} := ReadBits;
  END;

PROCEDURE WriteBits (w: BitWriter; bits: Word.T; n: [0 .. 64]) =
  BEGIN
    FOR i := n - 1 TO 0 BY -1 DO
      w.acc := Word.Or (Word.LeftShift (w.acc, 1),
                        Word.And (Word.RightShift (bits, i), 1));
      INC (w.count);
      IF w.count = 8 THEN
        Wr.PutChar (w.wr, VAL (w.acc, CHAR));
        w.acc := 0;
        w.count := 0
      END
    END
  END WriteBits;

PROCEDURE Flush (w: BitWriter) =
  BEGIN
    IF w.count > 0 THEN w.write (0, 8 - w.count) END
  END Flush;

PROCEDURE ReadBits (r: BitReader; n: [0 .. 64]): Word.T RAISES {Rd.EndOfFile} =
  VAR result: Word.T := 0;
  BEGIN
    FOR i := 1 TO n DO
      IF r.count = 0 THEN
        r.acc := ORD (Rd.GetChar (r.rd));
        r.count := 8
      END;
      DEC (r.count);
      result := Word.Or (Word.LeftShift (result, 1),
                         Word.And (Word.RightShift (r.acc, r.count), 1))
    END;
    RETURN result
  END ReadBits;

CONST File = "bits.dat";

PROCEDURE Hex (t: TEXT): TEXT =
  VAR s := "";
  BEGIN
    FOR i := 0 TO Text.Length (t) - 1 DO
      IF i > 0 THEN s := s & " " END;
      s := s & Fmt.Pad (Fmt.Int (ORD (Text.GetChar (t, i)), 16), 2, '0')
    END;
    RETURN s
  END Hex;

PROCEDURE Demo (message: TEXT; width: [1 .. 8]) =
  VAR
    w: BitWriter;
    r: BitReader;
    rd: Rd.T;
    back := "";
    packed: TEXT;
  BEGIN
    w := NEW (BitWriter, wr := FileWr.Open (File));
    FOR i := 0 TO Text.Length (message) - 1 DO
      w.write (ORD (Text.GetChar (message, i)), width)
    END;
    w.flush ();
    Wr.Close (w.wr);

    rd := FileRd.Open (File);
    packed := Rd.GetText (rd, LAST (CARDINAL));
    Rd.Close (rd);

    r := NEW (BitReader, rd := FileRd.Open (File));
    TRY
      FOR i := 1 TO Text.Length (message) DO
        back := back & Text.FromChar (VAL (r.read (width), CHAR))
      END
    EXCEPT
      Rd.EndOfFile => back := back & " (end of file)"
    END;
    Rd.Close (r.rd);
    FS.DeleteFile (File);

    IO.Put ("\"" & message & "\" in " & Fmt.Int (width) & " bits a character:\n");
    IO.Put ("  " & Fmt.Int (Text.Length (message)) & " characters in "
              & Fmt.Int (Text.Length (packed)) & " bytes: " & Hex (packed) & "\n");
    IO.Put ("  read back: \"" & back & "\"\n")
  END Demo;

BEGIN
  Demo ("STRING", 7);
  Demo ("This is a test of the bit writer and the bit reader.", 7);
  Demo ("ACGTTGCA", 8)
END BitwiseIO.
