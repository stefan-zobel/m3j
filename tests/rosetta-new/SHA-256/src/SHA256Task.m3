(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task SHA-256: https://rosettacode.org/wiki/SHA-256 *)

MODULE SHA256Task EXPORTS Main;

IMPORT IO, Fmt, Text, Word, SHA256;

(* SHA-256 after FIPS 180-4, written out: the message is padded to a
   multiple of 64 bytes with its length in bits at the end (big endian);
   every block is expanded to 64 words and goes through 64 rounds. The
   words are 32 bits, kept in the low half of a Word.T and masked after
   every addition. libm3 has a SHA256 of its own; every digest is compared
   with it. *)

CONST Mask = 16_FFFFFFFF;

CONST
  K = ARRAY [0 .. 63] OF Word.T {
    16_428a2f98, 16_71374491, 16_b5c0fbcf, 16_e9b5dba5, 16_3956c25b, 16_59f111f1,
    16_923f82a4, 16_ab1c5ed5, 16_d807aa98, 16_12835b01, 16_243185be, 16_550c7dc3,
    16_72be5d74, 16_80deb1fe, 16_9bdc06a7, 16_c19bf174, 16_e49b69c1, 16_efbe4786,
    16_0fc19dc6, 16_240ca1cc, 16_2de92c6f, 16_4a7484aa, 16_5cb0a9dc, 16_76f988da,
    16_983e5152, 16_a831c66d, 16_b00327c8, 16_bf597fc7, 16_c6e00bf3, 16_d5a79147,
    16_06ca6351, 16_14292967, 16_27b70a85, 16_2e1b2138, 16_4d2c6dfc, 16_53380d13,
    16_650a7354, 16_766a0abb, 16_81c2c92e, 16_92722c85, 16_a2bfe8a1, 16_a81a664b,
    16_c24b8b70, 16_c76c51a3, 16_d192e819, 16_d6990624, 16_f40e3585, 16_106aa070,
    16_19a4c116, 16_1e376c08, 16_2748774c, 16_34b0bcb5, 16_391c0cb3, 16_4ed8aa4a,
    16_5b9cca4f, 16_682e6ff3, 16_748f82ee, 16_78a5636f, 16_84c87814, 16_8cc70208,
    16_90befffa, 16_a4506ceb, 16_bef9a3f7, 16_c67178f2};

PROCEDURE Add (a, b: Word.T): Word.T =
  BEGIN
    RETURN Word.And (Word.Plus (a, b), Mask)
  END Add;

PROCEDURE Rotr (x: Word.T; n: [0 .. 31]): Word.T =
  BEGIN
    RETURN Word.And (Word.Or (Word.RightShift (x, n), Word.LeftShift (x, 32 - n)), Mask)
  END Rotr;

PROCEDURE Digest (msg: TEXT): TEXT =
  VAR
    len := Text.Length (msg);
    total := (len + 8) DIV 64 * 64 + 64;
    data := NEW (REF ARRAY OF [0 .. 255], total);
    h := ARRAY [0 .. 7] OF Word.T {16_6a09e667, 16_bb67ae85, 16_3c6ef372, 16_a54ff53a,
                                   16_510e527f, 16_9b05688c, 16_1f83d9ab, 16_5be0cd19};
    w: ARRAY [0 .. 63] OF Word.T;
    v: ARRAY [0 .. 7] OF Word.T;
    s0, s1, ch, maj, t1, t2: Word.T;
    bits: Word.T;
    result := "";
  BEGIN
    FOR i := 0 TO len - 1 DO data[i] := ORD (Text.GetChar (msg, i)) END;
    data[len] := 16_80;
    FOR i := len + 1 TO total - 1 DO data[i] := 0 END;
    bits := Word.LeftShift (len, 3);
    FOR i := 0 TO 7 DO data[total - 1 - i] := Word.Extract (bits, 8 * i, 8) END;

    FOR block := 0 TO total - 1 BY 64 DO
      FOR i := 0 TO 15 DO
        w[i] := 0;
        FOR k := 0 TO 3 DO
          w[i] := Word.Or (Word.LeftShift (w[i], 8), data[block + 4 * i + k])
        END
      END;
      FOR i := 16 TO 63 DO
        s0 := Word.Xor (Word.Xor (Rotr (w[i - 15], 7), Rotr (w[i - 15], 18)),
                        Word.RightShift (w[i - 15], 3));
        s1 := Word.Xor (Word.Xor (Rotr (w[i - 2], 17), Rotr (w[i - 2], 19)),
                        Word.RightShift (w[i - 2], 10));
        w[i] := Add (Add (w[i - 16], s0), Add (w[i - 7], s1))
      END;
      v := h;
      FOR i := 0 TO 63 DO
        s1 := Word.Xor (Word.Xor (Rotr (v[4], 6), Rotr (v[4], 11)), Rotr (v[4], 25));
        ch := Word.Xor (Word.And (v[4], v[5]), Word.And (Word.Xor (v[4], Mask), v[6]));
        t1 := Add (Add (Add (v[7], s1), Add (ch, K[i])), w[i]);
        s0 := Word.Xor (Word.Xor (Rotr (v[0], 2), Rotr (v[0], 13)), Rotr (v[0], 22));
        maj := Word.Xor (Word.Xor (Word.And (v[0], v[1]), Word.And (v[0], v[2])),
                         Word.And (v[1], v[2]));
        t2 := Add (s0, maj);
        v[7] := v[6]; v[6] := v[5]; v[5] := v[4];
        v[4] := Add (v[3], t1);
        v[3] := v[2]; v[2] := v[1]; v[1] := v[0];
        v[0] := Add (t1, t2)
      END;
      FOR i := 0 TO 7 DO h[i] := Add (h[i], v[i]) END
    END;

    FOR i := 0 TO 7 DO result := result & Fmt.Pad (Fmt.Unsigned (h[i], 16), 8, '0') END;
    RETURN result
  END Digest;

PROCEDURE Show (s: TEXT; name: TEXT := NIL) =
  VAR d := Digest (s);
  BEGIN
    IF name = NIL THEN name := "\"" & s & "\"" END;
    IO.Put (d & "  " & name);
    IF NOT Text.Equal (d, SHA256.FromText (s)) THEN
      IO.Put ("\n  (libm3: " & SHA256.FromText (s) & ")")
    END;
    IO.Put ("\n")
  END Show;

VAR long := "";

BEGIN
  Show ("Rosetta code");
  Show ("");
  Show ("abc");
  Show ("abcdbcdecdefdefgefghfghighijhijkijkljklmklmnlmnomnopnopq");
  Show ("The quick brown fox jumps over the lazy dog");
  FOR i := 1 TO 10000 DO long := long & "abcdefghij" END;
  Show (long, "10000 times \"abcdefghij\"")
END SHA256Task.
