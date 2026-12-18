(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Solve a Hidato puzzle:
   https://rosettacode.org/wiki/Solve_a_Hidato_puzzle *)

MODULE Hidato EXPORTS Main;

IMPORT IO, Fmt, Text, Scan, Lex, FloatMode;

(* The numbers 1 .. n must form a path of neighbouring cells (in all eight
   directions). The search places the numbers in order from the cell of 1;
   a number that is given must be next to the cell of the number before it,
   any other goes into a free neighbouring cell. A number that cannot be
   reached in time from the cell of the last one (by the king's distance to
   the next given number) cuts the search short. *)

CONST
  Max = 12;
  Wall = -1;                          (* no cell *)

VAR
  h, w: CARDINAL;
  board: ARRAY [0 .. Max - 1], [0 .. Max - 1] OF INTEGER;  (* 0: empty cell *)
  givenAt: REF ARRAY OF INTEGER;       (* the cell of a given number, or -1 *)
  nextGiven: REF ARRAY OF INTEGER;     (* the next given number from n on *)
  last: CARDINAL;
  steps: CARDINAL;

PROCEDURE Read (READONLY rows: ARRAY OF TEXT) =
  VAR word: TEXT; r := 0; c: CARDINAL; i, j: INTEGER; cells := 0;
  BEGIN
    h := NUMBER (rows);
    w := 0;
    last := 0;
    FOR r := 0 TO Max - 1 DO FOR c := 0 TO Max - 1 DO board[r, c] := Wall END END;
    FOR k := 0 TO LAST (rows) DO
      c := 0;
      i := 0;
      WHILE i < Text.Length (rows[k]) DO
        WHILE i < Text.Length (rows[k]) AND Text.GetChar (rows[k], i) = ' ' DO INC (i) END;
        j := i;
        WHILE j < Text.Length (rows[k]) AND Text.GetChar (rows[k], j) # ' ' DO INC (j) END;
        IF j > i THEN
          word := Text.Sub (rows[k], i, j - i);
          IF Text.Equal (word, "_") THEN
            board[r, c] := 0;
            INC (cells)
          ELSIF NOT Text.Equal (word, ".") THEN
            TRY board[r, c] := Scan.Int (word) EXCEPT Lex.Error, FloatMode.Trap => END;
            INC (cells)
          END;
          INC (c)
        END;
        i := j
      END;
      w := MAX (w, c);
      INC (r)
    END;
    last := cells;
    givenAt := NEW (REF ARRAY OF INTEGER, last + 2);
    nextGiven := NEW (REF ARRAY OF INTEGER, last + 2);
    FOR n := 0 TO last + 1 DO givenAt[n] := -1 END;
    FOR r := 0 TO h - 1 DO
      FOR c := 0 TO w - 1 DO
        IF board[r, c] > 0 THEN givenAt[board[r, c]] := r * Max + c END
      END
    END;
    nextGiven[last + 1] := last + 1;
    FOR n := last TO 1 BY -1 DO
      IF givenAt[n] # -1 THEN nextGiven[n] := n ELSE nextGiven[n] := nextGiven[n + 1] END
    END
  END Read;

PROCEDURE Reachable (r, c: INTEGER; n: CARDINAL): BOOLEAN =
  (* whether the next given number after n can still be reached *)
  VAR g := nextGiven[n + 1];
  BEGIN
    IF g > last THEN RETURN TRUE END;
    WITH gr = givenAt[g] DIV Max, gc = givenAt[g] MOD Max DO
      RETURN MAX (ABS (gr - r), ABS (gc - c)) <= g - n
    END
  END Reachable;

PROCEDURE Place (r, c: INTEGER; n: CARDINAL): BOOLEAN =
  VAR nr, nc: INTEGER;
  BEGIN
    INC (steps);
    IF n = last THEN RETURN TRUE END;
    IF givenAt[n + 1] # -1 THEN
      nr := givenAt[n + 1] DIV Max;
      nc := givenAt[n + 1] MOD Max;
      RETURN MAX (ABS (nr - r), ABS (nc - c)) = 1 AND Place (nr, nc, n + 1)
    END;
    FOR dr := -1 TO 1 DO
      FOR dc := -1 TO 1 DO
        nr := r + dr;
        nc := c + dc;
        IF 0 <= nr AND nr < h AND 0 <= nc AND nc < w AND board[nr, nc] = 0
           AND Reachable (nr, nc, n + 1) THEN
          board[nr, nc] := n + 1;
          IF Place (nr, nc, n + 1) THEN RETURN TRUE END;
          board[nr, nc] := 0
        END
      END
    END;
    RETURN FALSE
  END Place;

PROCEDURE Show () =
  VAR line: TEXT; n: INTEGER;
  BEGIN
    FOR r := 0 TO h - 1 DO
      line := "";
      FOR c := 0 TO w - 1 DO
        CASE board[r, c] OF
        | Wall => line := line & "   "
        | 0 => line := line & "  _"
        ELSE line := line & Fmt.Pad (Fmt.Int (board[r, c]), 3)
        END
      END;
      n := Text.Length (line);
      WHILE n > 0 AND Text.GetChar (line, n - 1) = ' ' DO DEC (n) END;
      IO.Put (Text.Sub (line, 0, n) & "\n")
    END
  END Show;

PROCEDURE Solve (READONLY rows: ARRAY OF TEXT) =
  BEGIN
    Read (rows);
    IO.Put ("The puzzle (" & Fmt.Int (last) & " cells):\n");
    Show ();
    steps := 0;
    IF givenAt[1] # -1 AND Place (givenAt[1] DIV Max, givenAt[1] MOD Max, 1) THEN
      IO.Put ("solved in " & Fmt.Int (steps) & " steps:\n");
      Show ()
    ELSE
      IO.Put ("no solution\n")
    END;
    IO.Put ("\n")
  END Solve;

BEGIN
  Solve (ARRAY OF TEXT {
    "_ 33 35  _  _  .  .  .",
    "_  _ 24 22  _  .  .  .",
    "_  _  _ 21  _  _  .  .",
    "_ 26  _ 13 40 11  .  .",
    "27 _  _  _  9  _  1  .",
    ".  .  _  _ 18  _  _  .",
    ".  .  .  .  _  7  _  _",
    ".  .  .  .  .  .  5  _"});
  Solve (ARRAY OF TEXT {
    "1 _ 3",
    "_ _ _",
    "9 _ 7"})
END Hidato.
