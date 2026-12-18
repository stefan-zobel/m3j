(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Abelian sandpile model:
   https://rosettacode.org/wiki/Abelian_sandpile_model *)

MODULE Sandpile EXPORTS Main;

IMPORT IO, Fmt;

(* A cell with four grains or more topples: it gives one grain to each of
   its four neighbours (grains that fall off the edge are lost). All cells
   that can topple do so in one sweep, which is repeated until the pile is
   stable; since the model is abelian, the order does not change the
   result. A cell may give away many fours at once. *)

TYPE Pile = REF ARRAY OF ARRAY OF INTEGER;

PROCEDURE Stabilize (p: Pile): CARDINAL =
  VAR h := NUMBER (p^); w := NUMBER (p[0]); unstable := TRUE; topples := 0; q: INTEGER;
  BEGIN
    WHILE unstable DO
      unstable := FALSE;
      FOR r := 0 TO h - 1 DO
        FOR c := 0 TO w - 1 DO
          IF p[r, c] >= 4 THEN
            q := p[r, c] DIV 4;
            DEC (p[r, c], 4 * q);
            INC (topples, q);
            IF r > 0 THEN INC (p[r - 1, c], q) END;
            IF r < h - 1 THEN INC (p[r + 1, c], q) END;
            IF c > 0 THEN INC (p[r, c - 1], q) END;
            IF c < w - 1 THEN INC (p[r, c + 1], q) END;
            unstable := TRUE
          END
        END
      END
    END;
    RETURN topples
  END Stabilize;

PROCEDURE New (n: CARDINAL; grains: INTEGER): Pile =
  VAR p := NEW (Pile, n, n);
  BEGIN
    FOR r := 0 TO n - 1 DO FOR c := 0 TO n - 1 DO p[r, c] := 0 END END;
    p[n DIV 2, n DIV 2] := grains;
    RETURN p
  END New;

PROCEDURE Show (p: Pile) =
  BEGIN
    FOR r := 0 TO LAST (p^) DO
      IO.Put (" ");
      FOR c := 0 TO LAST (p[0]) DO IO.Put (" " & Fmt.Int (p[r, c])) END;
      IO.Put ("\n")
    END
  END Show;

PROCEDURE Picture (p: Pile) =
  (* the rows with grains, without the empty ends of the rows *)
  CONST Shades = ARRAY [0 .. 3] OF TEXT {" ", ".", "o", "#"};
  VAR last: INTEGER;
  BEGIN
    FOR r := 0 TO LAST (p^) DO
      last := LAST (p[0]);
      WHILE last >= 0 AND p[r, last] = 0 DO DEC (last) END;
      IF last >= 0 THEN
        IO.Put ("  ");
        FOR c := 0 TO last DO IO.Put (Shades[p[r, c]]) END;
        IO.Put ("\n")
      END
    END
  END Picture;

VAR p: Pile; t: CARDINAL; count: ARRAY [0 .. 3] OF INTEGER;

BEGIN
  p := New (5, 16);
  IO.Put ("16 grains in the middle of 5 x 5:\n");
  Show (p);
  t := Stabilize (p);
  IO.Put ("after " & Fmt.Int (t) & " topplings:\n");
  Show (p);

  p := New (31, 1024);
  t := Stabilize (p);
  IO.Put ("\n1024 grains in the middle of 31 x 31, after " & Fmt.Int (t)
            & " topplings (0 to 3 grains: ' ', '.', 'o', '#'):\n");
  Picture (p);

  p := New (201, 50000);
  t := Stabilize (p);
  FOR k := 0 TO 3 DO count[k] := 0 END;
  FOR r := 0 TO 200 DO FOR c := 0 TO 200 DO INC (count[p[r, c]]) END END;
  IO.Put ("\n50000 grains in the middle of 201 x 201: " & Fmt.Int (t) & " topplings, cells of"
            & " 0 to 3 grains: " & Fmt.Int (count[0]) & " " & Fmt.Int (count[1]) & " "
            & Fmt.Int (count[2]) & " " & Fmt.Int (count[3]) & ", grains left "
            & Fmt.Int (count[1] + 2 * count[2] + 3 * count[3]) & "\n")
END Sandpile.
