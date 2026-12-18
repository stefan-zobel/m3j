(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Maze solving: https://rosettacode.org/wiki/Maze_solving *)

MODULE MazeSolving EXPORTS Main;

IMPORT IO, Fmt, Word;

(* The maze is made as in the task Maze generation (a depth-first search
   with backtracking and a random generator of our own). A breadth-first
   search from the start cell finds the shortest path to the goal: every
   cell remembers the cell it was reached from, and the path is read back
   from the goal. The path is drawn into the maze with '*'. *)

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

PROCEDURE Solve (m: Maze; sx, sy, gx, gy: INTEGER;
                 VAR onPath: REF ARRAY OF ARRAY OF BOOLEAN): CARDINAL =
  VAR
    h := NUMBER (m^); w := NUMBER (m[0]);
    from := NEW (REF ARRAY OF ARRAY OF INTEGER, h, w);   (* -1: not reached *)
    queue := NEW (REF ARRAY OF INTEGER, w * h);
    head, tail := 0;
    x, y, nx, ny, c: INTEGER;
    length := 1;
  BEGIN
    onPath := NEW (REF ARRAY OF ARRAY OF BOOLEAN, h, w);
    FOR i := 0 TO h - 1 DO
      FOR j := 0 TO w - 1 DO from[i, j] := -1; onPath[i, j] := FALSE END
    END;
    from[sy, sx] := sy * w + sx;
    queue[tail] := sy * w + sx;
    INC (tail);
    WHILE head < tail DO
      c := queue[head];
      INC (head);
      x := c MOD w;
      y := c DIV w;
      IF x = gx AND y = gy THEN EXIT END;
      FOR d := FIRST (Dir) TO LAST (Dir) DO
        IF d IN m[y, x] THEN
          nx := x + DX[d];
          ny := y + DY[d];
          IF from[ny, nx] = -1 THEN
            from[ny, nx] := c;
            queue[tail] := ny * w + nx;
            INC (tail)
          END
        END
      END
    END;
    x := gx;
    y := gy;
    onPath[y, x] := TRUE;
    WHILE x # sx OR y # sy DO
      c := from[y, x];
      x := c MOD w;
      y := c DIV w;
      onPath[y, x] := TRUE;
      INC (length)
    END;
    RETURN length
  END Solve;

PROCEDURE Draw (m: Maze; onPath: REF ARRAY OF ARRAY OF BOOLEAN) =
  VAR h := NUMBER (m^); w := NUMBER (m[0]); mark: TEXT;
  BEGIN
    FOR y := 0 TO h - 1 DO
      FOR x := 0 TO w - 1 DO
        IF Dir.N IN m[y, x] THEN
          IF onPath[y, x] AND onPath[y - 1, x] THEN IO.Put ("+ * ") ELSE IO.Put ("+   ") END
        ELSE
          IO.Put ("+---")
        END
      END;
      IO.Put ("+\n");
      FOR x := 0 TO w - 1 DO
        IF onPath[y, x] THEN mark := " * " ELSE mark := "   " END;
        IF Dir.W IN m[y, x] THEN
          IF onPath[y, x] AND onPath[y, x - 1] THEN IO.Put ("*" & mark) ELSE IO.Put (" " & mark) END
        ELSE
          IO.Put ("|" & mark)
        END
      END;
      IO.Put ("|\n")
    END;
    FOR x := 0 TO w - 1 DO IO.Put ("+---") END;
    IO.Put ("+\n")
  END Draw;

VAR
  m: Maze;
  onPath: REF ARRAY OF ARRAY OF BOOLEAN;
  length: CARDINAL;

BEGIN
  seed := 1;
  m := Generate (16, 8);
  length := Solve (m, 0, 0, 15, 7, onPath);
  IO.Put ("From the top left to the bottom right, " & Fmt.Int (length) & " cells:\n");
  Draw (m, onPath);
  seed := 7;
  m := Generate (12, 6);
  length := Solve (m, 11, 0, 0, 5, onPath);
  IO.Put ("\nFrom the top right to the bottom left, " & Fmt.Int (length) & " cells:\n");
  Draw (m, onPath);
  seed := 3;
  m := Generate (300, 300);
  IO.Put ("\nA maze of 300 x 300 cells: the path from corner to corner has "
            & Fmt.Int (Solve (m, 0, 0, 299, 299, onPath)) & " cells\n")
END MazeSolving.
