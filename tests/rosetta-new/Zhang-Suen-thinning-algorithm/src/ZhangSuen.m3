(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Zhang-Suen thinning algorithm:
   https://rosettacode.org/wiki/Zhang-Suen_thinning_algorithm *)

MODULE ZhangSuen EXPORTS Main;

IMPORT IO, Fmt, Text;

(* The neighbours of a pixel are P2 .. P9, clockwise from the one above.
   B is the number of black neighbours, A the number of white-to-black
   changes going round them once. In two alternating steps the black pixels
   with 2 <= B <= 6 and A = 1 are removed, where in the first step one of
   P2, P4, P6 and one of P4, P6, P8 is white, and in the second one of P2,
   P4, P8 and one of P2, P6, P8. The marked pixels of a step are removed
   together, and the steps go on until neither removes a pixel. *)

TYPE Image = REF ARRAY OF ARRAY OF BOOLEAN;

PROCEDURE Read (READONLY rows: ARRAY OF TEXT): Image =
  VAR img := NEW (Image, NUMBER (rows), Text.Length (rows[0]));
  BEGIN
    FOR r := 0 TO LAST (rows) DO
      FOR c := 0 TO Text.Length (rows[r]) - 1 DO
        img[r, c] := Text.GetChar (rows[r], c) IN SET OF CHAR {'1', '#'}
      END
    END;
    RETURN img
  END Read;

PROCEDURE Thin (img: Image): CARDINAL =
  VAR
    h := NUMBER (img^);
    w := NUMBER (img[0]);
    marked := NEW (Image, h, w);
    p: ARRAY [2 .. 9] OF BOOLEAN;
    changed := TRUE;
    a, b: INTEGER;
    rounds := 0;
  BEGIN
    WHILE changed DO
      changed := FALSE;
      INC (rounds);
      FOR step := 1 TO 2 DO
        FOR r := 0 TO h - 1 DO FOR c := 0 TO w - 1 DO marked[r, c] := FALSE END END;
        FOR r := 1 TO h - 2 DO
          FOR c := 1 TO w - 2 DO
            IF img[r, c] THEN
              p[2] := img[r - 1, c];     p[3] := img[r - 1, c + 1];
              p[4] := img[r, c + 1];     p[5] := img[r + 1, c + 1];
              p[6] := img[r + 1, c];     p[7] := img[r + 1, c - 1];
              p[8] := img[r, c - 1];     p[9] := img[r - 1, c - 1];
              b := 0;
              a := 0;
              FOR k := 2 TO 9 DO
                IF p[k] THEN INC (b) END;
                (* the next neighbour round: P3 after P2, ..., P2 after P9 *)
                IF NOT p[k] AND p[(k - 1) MOD 8 + 2] THEN INC (a) END
              END;
              IF 2 <= b AND b <= 6 AND a = 1 THEN
                IF step = 1 THEN
                  IF NOT (p[2] AND p[4] AND p[6]) AND NOT (p[4] AND p[6] AND p[8]) THEN
                    marked[r, c] := TRUE
                  END
                ELSE
                  IF NOT (p[2] AND p[4] AND p[8]) AND NOT (p[2] AND p[6] AND p[8]) THEN
                    marked[r, c] := TRUE
                  END
                END
              END
            END
          END
        END;
        FOR r := 0 TO h - 1 DO
          FOR c := 0 TO w - 1 DO
            IF marked[r, c] THEN img[r, c] := FALSE; changed := TRUE END
          END
        END
      END
    END;
    RETURN rounds
  END Thin;

PROCEDURE Show (img: Image) =
  BEGIN
    FOR r := 0 TO LAST (img^) DO
      IO.Put ("  ");
      FOR c := 0 TO LAST (img[0]) DO
        IF img[r, c] THEN IO.Put ("#") ELSE IO.Put (".") END
      END;
      IO.Put ("\n")
    END
  END Show;

PROCEDURE Demo (READONLY rows: ARRAY OF TEXT) =
  VAR img := Read (rows); rounds: CARDINAL;
  BEGIN
    IO.Put ("before:\n");
    Show (img);
    rounds := Thin (img);
    IO.Put ("after " & Fmt.Int (rounds) & " rounds:\n");
    Show (img);
    IO.Put ("\n")
  END Demo;

BEGIN
  Demo (ARRAY OF TEXT {
    "00000000000000000000000000000000",
    "01111111110000000111111110000000",
    "01110001111000001111001111000000",
    "01110000111000001110000111000000",
    "01110001111000001110000000000000",
    "01111111110000001110000000000000",
    "01110111100000001110000111000000",
    "01110011110011101111001111011100",
    "01110001111011100111111110011100",
    "00000000000000000000000000000000"});
  Demo (ARRAY OF TEXT {
    "..........................",
    ".#######.......#######....",
    ".#######.......#######....",
    ".#######.......#######....",
    "....###...........###.....",
    "....##################....",
    "....##################....",
    "....###...........###.....",
    ".#######.......#######....",
    ".#######.......#######....",
    ".#######.......#######....",
    ".........................."})
END ZhangSuen.
