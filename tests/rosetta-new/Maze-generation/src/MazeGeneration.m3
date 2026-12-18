(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Maze generation: https://rosettacode.org/wiki/Maze_generation *)

MODULE MazeGeneration EXPORTS Main;

IMPORT IO, Fmt, Word;

(* A depth-first search with backtracking (the recursive backtracker, with
   an explicit stack): from the current cell the walk goes to a random
   neighbour not yet visited and knocks down the wall between them, or goes
   back when there is none. The result is a perfect maze: exactly one path
   between any two cells. The random numbers come from a generator of our
   own, so that the maze for a seed is always the same. *)

TYPE
  Dir = {N, E, S, W};
  Dirs = SET OF Dir;

CONST
  DX = ARRAY Dir OF INTEGER {0, 1, 0, -1};
  DY = ARRAY Dir OF INTEGER {-1, 0, 1, 0};
  Back = ARRAY Dir OF Dir {Dir.S, Dir.W, Dir.N, Dir.E};

TYPE Maze = REF ARRAY OF ARRAY OF Dirs;   (* [y, x]: the open sides of a cell *)

VAR seed: Word.T;

PROCEDURE Random (n: CARDINAL): CARDINAL =
  BEGIN
    seed := Word.Plus (Word.Times (seed, 6364136223846793005), 1442695040888963407);
    RETURN Word.Mod (Word.RightShift (seed, 33), n)
  END Random;

PROCEDURE Generate (w, h: CARDINAL): Maze =
  VAR
    m := NEW (Maze, h, w);
    visited := NEW (REF ARRAY OF ARRAY OF BOOLEAN, h, w);
    stackX := NEW (REF ARRAY OF INTEGER, w * h);
    stackY := NEW (REF ARRAY OF INTEGER, w * h);
    sp := 0;
    x, y, nx, ny: INTEGER;
    options: ARRAY [0 .. 3] OF Dir;
    n: CARDINAL;
    d: Dir;
  BEGIN
    FOR i := 0 TO h - 1 DO
      FOR j := 0 TO w - 1 DO m[i, j] := Dirs {}; visited[i, j] := FALSE END
    END;
    x := Random (w);
    y := Random (h);
    visited[y, x] := TRUE;
    stackX[0] := x;
    stackY[0] := y;
    sp := 1;
    WHILE sp > 0 DO
      x := stackX[sp - 1];
      y := stackY[sp - 1];
      n := 0;
      FOR dir := FIRST (Dir) TO LAST (Dir) DO
        nx := x + DX[dir];
        ny := y + DY[dir];
        IF 0 <= nx AND nx < w AND 0 <= ny AND ny < h AND NOT visited[ny, nx] THEN
          options[n] := dir;
          INC (n)
        END
      END;
      IF n = 0 THEN
        DEC (sp)
      ELSE
        d := options[Random (n)];
        nx := x + DX[d];
        ny := y + DY[d];
        m[y, x] := m[y, x] + Dirs {d};
        m[ny, nx] := m[ny, nx] + Dirs {Back[d]};
        visited[ny, nx] := TRUE;
        stackX[sp] := nx;
        stackY[sp] := ny;
        INC (sp)
      END
    END;
    RETURN m
  END Generate;

PROCEDURE Draw (m: Maze) =
  VAR h := NUMBER (m^); w := NUMBER (m[0]);
  BEGIN
    FOR y := 0 TO h - 1 DO
      FOR x := 0 TO w - 1 DO
        IF Dir.N IN m[y, x] THEN IO.Put ("+   ") ELSE IO.Put ("+---") END
      END;
      IO.Put ("+\n");
      FOR x := 0 TO w - 1 DO
        IF Dir.W IN m[y, x] THEN IO.Put ("    ") ELSE IO.Put ("|   ") END
      END;
      IO.Put ("|\n")
    END;
    FOR x := 0 TO w - 1 DO IO.Put ("+---") END;
    IO.Put ("+\n")
  END Draw;

(* A perfect maze has w * h - 1 passages and reaches every cell. *)
PROCEDURE Perfect (m: Maze): BOOLEAN =
  VAR
    h := NUMBER (m^); w := NUMBER (m[0]);
    seen := NEW (REF ARRAY OF ARRAY OF BOOLEAN, h, w);
    passages := 0;
    reached := 0;

  PROCEDURE Visit (x, y: INTEGER) =
    BEGIN
      IF seen[y, x] THEN RETURN END;
      seen[y, x] := TRUE;
      INC (reached);
      FOR d := FIRST (Dir) TO LAST (Dir) DO
        IF d IN m[y, x] THEN Visit (x + DX[d], y + DY[d]) END
      END
    END Visit;

  BEGIN
    FOR y := 0 TO h - 1 DO
      FOR x := 0 TO w - 1 DO
        seen[y, x] := FALSE;
        IF Dir.E IN m[y, x] THEN INC (passages) END;
        IF Dir.S IN m[y, x] THEN INC (passages) END
      END
    END;
    Visit (0, 0);
    RETURN passages = w * h - 1 AND reached = w * h
  END Perfect;

VAR m: Maze;

BEGIN
  seed := 1;
  m := Generate (16, 8);
  Draw (m);
  IO.Put ("perfect: " & Fmt.Bool (Perfect (m)) & "\n\n");
  seed := 42;
  m := Generate (6, 4);
  Draw (m);
  IO.Put ("perfect: " & Fmt.Bool (Perfect (m)) & "\n");
  m := Generate (100, 100);
  IO.Put ("a maze of 100 x 100 cells, perfect: " & Fmt.Bool (Perfect (m)) & "\n")
END MazeGeneration.
