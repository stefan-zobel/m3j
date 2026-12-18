(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task MD5: https://rosettacode.org/wiki/MD5 *)

MODULE MD5Task EXPORTS Main;

IMPORT IO, Fmt, Text, Word, MD5;

(* MD5 after RFC 1321, written out: the message is padded to a multiple of
   64 bytes with its length in bits at the end (little endian), and every
   block goes through four rounds of 16 steps. The words are 32 bits, kept
   in the low half of a Word.T and masked after every addition. libm3 has
   an MD5 of its own; every digest is compared with it. *)

CONST Mask = 16_FFFFFFFF;

CONST
  S = ARRAY [0 .. 63] OF [0 .. 31] {
    7, 12, 17, 22, 7, 12, 17, 22, 7, 12, 17, 22, 7, 12, 17, 22,
    5, 9, 14, 20, 5, 9, 14, 20, 5, 9, 14, 20, 5, 9, 14, 20,
    4, 11, 16, 23, 4, 11, 16, 23, 4, 11, 16, 23, 4, 11, 16, 23,
    6, 10, 15, 21, 6, 10, 15, 21, 6, 10, 15, 21, 6, 10, 15, 21};

  K = ARRAY [0 .. 63] OF Word.T {
    16_d76aa478, 16_e8c7b756, 16_242070db, 16_c1bdceee, 16_f57c0faf, 16_4787c62a,
    16_a8304613, 16_fd469501, 16_698098d8, 16_8b44f7af, 16_ffff5bb1, 16_895cd7be,
    16_6b901122, 16_fd987193, 16_a679438e, 16_49b40821, 16_f61e2562, 16_c040b340,
    16_265e5a51, 16_e9b6c7aa, 16_d62f105d, 16_02441453, 16_d8a1e681, 16_e7d3fbc8,
    16_21e1cde6, 16_c33707d6, 16_f4d50d87, 16_455a14ed, 16_a9e3e905, 16_fcefa3f8,
    16_676f02d9, 16_8d2a4c8a, 16_fffa3942, 16_8771f681, 16_6d9d6122, 16_fde5380c,
    16_a4beea44, 16_4bdecfa9, 16_f6bb4b60, 16_bebfbc70, 16_289b7ec6, 16_eaa127fa,
    16_d4ef3085, 16_04881d05, 16_d9d4d039, 16_e6db99e5, 16_1fa27cf8, 16_c4ac5665,
    16_f4292244, 16_432aff97, 16_ab9423a7, 16_fc93a039, 16_655b59c3, 16_8f0ccc92,
    16_ffeff47d, 16_85845dd1, 16_6fa87e4f, 16_fe2ce6e0, 16_a3014314, 16_4e0811a1,
    16_f7537e82, 16_bd3af235, 16_2ad7d2bb, 16_eb86d391};

PROCEDURE Add (a, b: Word.T): Word.T =
  BEGIN
    RETURN Word.And (Word.Plus (a, b), Mask)
  END Add;

PROCEDURE Rotl (x: Word.T; n: [0 .. 31]): Word.T =
  BEGIN
    RETURN Word.And (Word.Or (Word.LeftShift (x, n), Word.RightShift (x, 32 - n)), Mask)
  END Rotl;

PROCEDURE Digest (msg: TEXT): TEXT =
  VAR
    len := Text.Length (msg);
    total := (len + 8) DIV 64 * 64 + 64;
    data := NEW (REF ARRAY OF [0 .. 255], total);
    h := ARRAY [0 .. 3] OF Word.T {16_67452301, 16_efcdab89, 16_98badcfe, 16_10325476};
    m: ARRAY [0 .. 15] OF Word.T;
    a, b, c, d, f, t: Word.T;
    g: INTEGER;
    bits: Word.T;
    result := "";
  BEGIN
    FOR i := 0 TO len - 1 DO data[i] := ORD (Text.GetChar (msg, i)) END;
    data[len] := 16_80;
    FOR i := len + 1 TO total - 1 DO data[i] := 0 END;
    bits := Word.LeftShift (len, 3);
    FOR i := 0 TO 7 DO data[total - 8 + i] := Word.Extract (bits, 8 * i, 8) END;

    FOR block := 0 TO total - 1 BY 64 DO
      FOR i := 0 TO 15 DO
        m[i] := 0;
        FOR k := 3 TO 0 BY -1 DO
          m[i] := Word.Or (Word.LeftShift (m[i], 8), data[block + 4 * i + k])
        END
      END;
      a := h[0]; b := h[1]; c := h[2]; d := h[3];
      FOR i := 0 TO 63 DO
        CASE i DIV 16 OF
        | 0 => f := Word.Or (Word.And (b, c), Word.And (Word.Xor (b, Mask), d)); g := i
        | 1 => f := Word.Or (Word.And (d, b), Word.And (Word.Xor (d, Mask), c));
               g := (5 * i + 1) MOD 16
        | 2 => f := Word.Xor (b, Word.Xor (c, d)); g := (3 * i + 5) MOD 16
        ELSE  f := Word.Xor (c, Word.Or (b, Word.Xor (d, Mask))); g := 7 * i MOD 16
        END;
        t := d;
        d := c;
        c := b;
        b := Add (b, Rotl (Add (Add (a, f), Add (K[i], m[g])), S[i]));
        a := t
      END;
      h[0] := Add (h[0], a); h[1] := Add (h[1], b);
      h[2] := Add (h[2], c); h[3] := Add (h[3], d)
    END;

    (* the digest is the bytes of the four words, little endian *)
    FOR i := 0 TO 3 DO
      FOR k := 0 TO 3 DO
        result := result & Fmt.Pad (Fmt.Unsigned (Word.Extract (h[i], 8 * k, 8), 16), 2, '0')
      END
    END;
    RETURN result
  END Digest;

PROCEDURE Show (s: TEXT; name: TEXT := NIL) =
  VAR d := Digest (s);
  BEGIN
    IF name = NIL THEN name := "\"" & s & "\"" END;
    IO.Put (d & "  " & name);
    IF NOT Text.Equal (d, MD5.FromText (s)) THEN
      IO.Put ("  (libm3: " & MD5.FromText (s) & ")")
    END;
    IO.Put ("\n")
  END Show;

VAR long := "";

BEGIN
  Show ("");
  Show ("a");
  Show ("abc");
  Show ("message digest");
  Show ("abcdefghijklmnopqrstuvwxyz");
  Show ("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789");
  Show ("12345678901234567890123456789012345678901234567890123456789012345678901234567890");
  Show ("The quick brown fox jumps over the lazy dog");
  FOR i := 1 TO 10000 DO long := long & "abcdefghij" END;
  Show (long, "10000 times \"abcdefghij\"")
END MD5Task.
