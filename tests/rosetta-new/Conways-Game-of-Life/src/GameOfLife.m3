(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Conway's Game of Life:
   https://rosettacode.org/wiki/Conway%27s_Game_of_Life *)

MODULE GameOfLife EXPORTS Main;

IMPORT IO, Fmt, Text;

(* The world is a grid that wraps around at its edges (a torus). Every
   generation is computed into a second grid from the counts of the eight
   neighbours: a live cell with two or three live neighbours stays alive, a
   dead cell with exactly three comes to life. *)

TYPE World = REF ARRAY OF ARRAY OF BOOLEAN;

PROCEDURE New (h, w: CARDINAL): World =
  VAR g := NEW (World, h, w);
  BEGIN
    FOR r := 0 TO h - 1 DO FOR c := 0 TO w - 1 DO g[r, c] := FALSE END END;
    RETURN g
  END New;

PROCEDURE Place (g: World; r0, c0: INTEGER; READONLY rows: ARRAY OF TEXT) =
  BEGIN
    FOR r := 0 TO LAST (rows) DO
      FOR c := 0 TO Text.Length (rows[r]) - 1 DO
        IF Text.GetChar (rows[r], c) = '#' THEN g[r0 + r, c0 + c] := TRUE END
      END
    END
  END Place;

PROCEDURE Step (g: World): World =
  VAR h := NUMBER (g^); w := NUMBER (g[0]); next := New (h, w); n: INTEGER;
  BEGIN
    FOR r := 0 TO h - 1 DO
      FOR c := 0 TO w - 1 DO
        n := 0;
        FOR dr := -1 TO 1 DO
          FOR dc := -1 TO 1 DO
            IF (dr # 0 OR dc # 0) AND g[(r + dr + h) MOD h, (c + dc + w) MOD w] THEN INC (n) END
          END
        END;
        next[r, c] := n = 3 OR n = 2 AND g[r, c]
      END
    END;
    RETURN next
  END Step;

PROCEDURE Population (g: World): CARDINAL =
  VAR n := 0;
  BEGIN
    FOR r := 0 TO LAST (g^) DO
      FOR c := 0 TO LAST (g[0]) DO IF g[r, c] THEN INC (n) END END
    END;
    RETURN n
  END Population;

PROCEDURE Show (g: World; gen: CARDINAL) =
  BEGIN
    IO.Put ("generation " & Fmt.Int (gen) & ":\n");
    FOR r := 0 TO LAST (g^) DO
      IO.Put ("  ");
      FOR c := 0 TO LAST (g[0]) DO
        IF g[r, c] THEN IO.Put ("#") ELSE IO.Put (".") END
      END;
      IO.Put ("\n")
    END
  END Show;

VAR g: World;

BEGIN
  IO.Put ("A blinker:\n");
  g := New (5, 5);
  Place (g, 2, 1, ARRAY OF TEXT {"###"});
  FOR gen := 0 TO 2 DO Show (g, gen); g := Step (g) END;

  IO.Put ("\nA glider on a torus of 6 x 6, every eighth generation (back home after 24):\n");
  g := New (6, 6);
  Place (g, 0, 0, ARRAY OF TEXT {".#.", "..#", "###"});
  FOR gen := 0 TO 24 DO
    IF gen MOD 8 = 0 THEN Show (g, gen) END;
    g := Step (g)
  END;

  IO.Put ("\nThe R-pentomino on a torus of 120 x 120:\n");
  g := New (120, 120);
  Place (g, 60, 60, ARRAY OF TEXT {".##", "##.", ".#."});
  FOR gen := 0 TO 500 DO
    IF gen MOD 50 = 0 THEN
      IO.Put ("  generation " & Fmt.Pad (Fmt.Int (gen), 3) & ": " & Fmt.Int (Population (g))
                & " cells\n")
    END;
    g := Step (g)
  END
END GameOfLife.
