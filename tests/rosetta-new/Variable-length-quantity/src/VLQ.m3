(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Variable-length quantity:
   https://rosettacode.org/wiki/Variable-length_quantity *)

MODULE VLQ EXPORTS Main;

IMPORT IO, Fmt, Word;

(* A variable-length quantity holds 7 bits of a number in every octet, the
   most significant group first; every octet but the last has its high bit
   set. A Word.T of 64 bits takes at most 10 octets. *)

TYPE Octets = ARRAY [0 .. 9] OF [0 .. 255];

PROCEDURE Encode (x: Word.T; VAR o: Octets): CARDINAL =
  VAR groups: Octets; n := 0;
  BEGIN
    REPEAT
      groups[n] := Word.And (x, 16_7F);
      x := Word.RightShift (x, 7);
      INC (n)
    UNTIL x = 0;
    FOR i := 0 TO n - 1 DO
      o[i] := groups[n - 1 - i];
      IF i < n - 1 THEN o[i] := Word.Or (o[i], 16_80) END
    END;
    RETURN n
  END Encode;

EXCEPTION Malformed;

PROCEDURE Decode (READONLY o: ARRAY OF [0 .. 255]): Word.T RAISES {Malformed} =
  VAR x: Word.T := 0;
  BEGIN
    FOR i := 0 TO LAST (o) DO
      IF i > 0 AND Word.RightShift (x, 57) # 0 THEN RAISE Malformed END;
      x := Word.Or (Word.LeftShift (x, 7), Word.And (o[i], 16_7F));
      IF Word.And (o[i], 16_80) = 0 THEN
        IF i # LAST (o) THEN RAISE Malformed END;
        RETURN x
      END
    END;
    RAISE Malformed                 (* the last octet has its high bit set *)
  END Decode;

PROCEDURE Show (x: Word.T) =
  VAR o: Octets; n := Encode (x, o); s := ""; back: Word.T;
  BEGIN
    FOR i := 0 TO n - 1 DO
      IF i > 0 THEN s := s & ":" END;
      s := s & Fmt.Pad (Fmt.Int (o[i], 16), 2, '0')
    END;
    IO.Put (Fmt.Pad (Fmt.Unsigned (x, 16), 16) & " -> "
              & Fmt.Pad (s, 29, ' ', Fmt.Align.Left));
    TRY
      back := Decode (SUBARRAY (o, 0, n));
      IO.Put (" -> " & Fmt.Unsigned (back, 16));
      IF back # x THEN IO.Put (" (wrong!)") END
    EXCEPT
      Malformed => IO.Put (" malformed!")
    END;
    IO.Put ("\n")
  END Show;

PROCEDURE TryDecode (READONLY o: ARRAY OF [0 .. 255]) =
  VAR s := "";
  BEGIN
    FOR i := 0 TO LAST (o) DO
      IF i > 0 THEN s := s & ":" END;
      s := s & Fmt.Pad (Fmt.Int (o[i], 16), 2, '0')
    END;
    TRY
      IO.Put (s & " decodes to " & Fmt.Unsigned (Decode (o), 16) & "\n")
    EXCEPT
      Malformed => IO.Put (s & " is malformed\n")
    END
  END TryDecode;

BEGIN
  Show (16_200000);
  Show (16_1FFFFF);
  Show (0);
  Show (16_7F);
  Show (16_80);
  Show (16_2000);
  Show (16_3FFF);
  Show (16_4000);
  Show (16_8000000);
  Show (16_FFFFFFF);
  Show (LAST (INTEGER));
  Show (Word.Not (0));
  IO.Put ("\n");
  TryDecode (ARRAY OF [0 .. 255] {16_81, 16_80, 16_00});
  TryDecode (ARRAY OF [0 .. 255] {16_81, 16_80});
  TryDecode (ARRAY OF [0 .. 255] {16_7F, 16_01});
  TryDecode (ARRAY OF [0 .. 255] {16_FF, 16_FF, 16_FF, 16_FF, 16_FF, 16_FF,
                                  16_FF, 16_FF, 16_FF, 16_FF, 16_7F})
END VLQ.
