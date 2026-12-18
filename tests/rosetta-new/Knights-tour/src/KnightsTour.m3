(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Knight's tour: https://rosettacode.org/wiki/Knight%27s_tour *)

MODULE KnightsTour EXPORTS Main;

IMPORT IO, Fmt, Text;

(* Warnsdorff's rule: the knight always goes to the square from which it has
   the fewest onward moves; of equal squares the first in the order of the
   moves is taken. If the rule leads into a dead end, backtracking goes on
   with the next best square, so that a tour is always found. The tour is
   checked and shown as the board of the move numbers and as the list of
   squares in algebraic notation. *)

CONST
  DR = ARRAY [0 .. 7] OF INTEGER {2, 1, -1, -2, -2, -1, 1, 2};
  DC = ARRAY [0 .. 7] OF INTEGER {1, 2, 2, 1, -1, -2, -2, -1};

VAR
  n: CARDINAL;
  board: ARRAY [0 .. 11], [0 .. 11] OF CARDINAL;   (* 0: not yet visited *)
  backtracks: CARDINAL;

PROCEDURE Free (r, c: INTEGER): BOOLEAN =
  BEGIN
    RETURN 0 <= r AND r < n AND 0 <= c AND c < n AND board[r, c] = 0
  END Free;

PROCEDURE Degree (r, c: INTEGER): CARDINAL =
  VAR d := 0;
  BEGIN
    FOR k := 0 TO 7 DO
      IF Free (r + DR[k], c + DC[k]) THEN INC (d) END
    END;
    RETURN d
  END Degree;

PROCEDURE Tour (r, c: INTEGER; step: CARDINAL): BOOLEAN =
  VAR
    order: ARRAY [0 .. 7] OF INTEGER;
    deg: ARRAY [0 .. 7] OF CARDINAL;
    m := 0;
    j, x: INTEGER;
  BEGIN
    board[r, c] := step;
    IF step = n * n THEN RETURN TRUE END;
    FOR k := 0 TO 7 DO
      IF Free (r + DR[k], c + DC[k]) THEN
        order[m] := k;
        deg[k] := Degree (r + DR[k], c + DC[k]);
        INC (m)
      END
    END;
    FOR i := 1 TO m - 1 DO                     (* stable sort by degree *)
      x := order[i];
      j := i;
      WHILE j > 0 AND deg[order[j - 1]] > deg[x] DO order[j] := order[j - 1]; DEC (j) END;
      order[j] := x
    END;
    FOR i := 0 TO m - 1 DO
      IF Tour (r + DR[order[i]], c + DC[order[i]], step + 1) THEN RETURN TRUE END;
      INC (backtracks)
    END;
    board[r, c] := 0;
    RETURN FALSE
  END Tour;

PROCEDURE Square (r, c: INTEGER): TEXT =
  BEGIN
    RETURN Text.FromChar (VAL (ORD ('a') + c, CHAR)) & Fmt.Int (r + 1)
  END Square;

(* Every step is a knight's move to the square of the next number. *)
PROCEDURE Valid (): BOOLEAN =
  VAR pr, pc: ARRAY [1 .. 144] OF INTEGER;
  BEGIN
    FOR r := 0 TO n - 1 DO
      FOR c := 0 TO n - 1 DO
        IF board[r, c] = 0 THEN RETURN FALSE END;
        pr[board[r, c]] := r;
        pc[board[r, c]] := c
      END
    END;
    FOR s := 2 TO n * n DO
      WITH dr = ABS (pr[s] - pr[s - 1]), dc = ABS (pc[s] - pc[s - 1]) DO
        IF NOT (dr = 1 AND dc = 2 OR dr = 2 AND dc = 1) THEN RETURN FALSE END
      END
    END;
    RETURN TRUE
  END Valid;

PROCEDURE Solve (size: CARDINAL; r, c: INTEGER; list: BOOLEAN) =
  VAR line := "";
  BEGIN
    n := size;
    FOR i := 0 TO n - 1 DO FOR j := 0 TO n - 1 DO board[i, j] := 0 END END;
    backtracks := 0;
    IO.Put (Fmt.Int (n) & "x" & Fmt.Int (n) & " board from " & Square (r, c) & ": ");
    IF NOT Tour (r, c, 1) THEN IO.Put ("no tour\n"); RETURN END;
    IO.Put ("a tour, valid: " & Fmt.Bool (Valid ()) & ", " & Fmt.Int (backtracks)
              & " steps back\n");
    FOR i := n - 1 TO 0 BY -1 DO
      IO.Put ("  ");
      FOR j := 0 TO n - 1 DO IO.Put (Fmt.Pad (Fmt.Int (board[i, j]), 4)) END;
      IO.Put ("\n")
    END;
    IF list THEN
      FOR s := 1 TO n * n DO
        FOR i := 0 TO n - 1 DO
          FOR j := 0 TO n - 1 DO
            IF board[i, j] = s THEN
              IF Text.Length (line) > 0 THEN line := line & " " END;
              line := line & Square (i, j)
            END
          END
        END;
        IF s MOD 16 = 0 OR s = n * n THEN IO.Put ("  " & line & "\n"); line := "" END
      END
    END
  END Solve;

BEGIN
  Solve (8, 0, 0, TRUE);
  Solve (5, 0, 0, FALSE);
  Solve (12, 5, 7, FALSE);
  Solve (4, 0, 0, FALSE)
END KnightsTour.
