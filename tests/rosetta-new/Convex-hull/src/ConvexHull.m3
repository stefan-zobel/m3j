(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Convex hull: https://rosettacode.org/wiki/Convex_hull *)

MODULE ConvexHull EXPORTS Main;

IMPORT IO, Fmt, Word;

(* Andrew's monotone chain: the points sorted by x (then y) are walked
   once to build the lower hull and once backwards for the upper hull; a
   point is dropped while it does not make a left (counterclockwise) turn
   with the last two of the hull. Points on an edge of the hull are left
   out. Integer coordinates make the turns exact. The hull of random points
   is checked: no point may lie to the right of an edge. *)

TYPE
  Point = RECORD x, y: INTEGER END;
  Points = REF ARRAY OF Point;

PROCEDURE Cross (READONLY o, a, b: Point): INTEGER =
  BEGIN
    RETURN (a.x - o.x) * (b.y - o.y) - (a.y - o.y) * (b.x - o.x)
  END Cross;

PROCEDURE Sort (VAR p: ARRAY OF Point) =
  VAR x: Point; j: INTEGER;
  BEGIN
    FOR i := 1 TO LAST (p) DO
      x := p[i];
      j := i;
      WHILE j > 0 AND (p[j - 1].x > x.x OR p[j - 1].x = x.x AND p[j - 1].y > x.y) DO
        p[j] := p[j - 1];
        DEC (j)
      END;
      p[j] := x
    END
  END Sort;

PROCEDURE Hull (READONLY input: ARRAY OF Point): Points =
  VAR
    p := NEW (Points, NUMBER (input));
    h := NEW (Points, 2 * NUMBER (input));
    k := 0;
    lower: INTEGER;
    result: Points;
  BEGIN
    p^ := input;
    Sort (p^);
    IF NUMBER (p^) < 3 THEN RETURN p END;
    FOR i := 0 TO LAST (p^) DO
      WHILE k >= 2 AND Cross (h[k - 2], h[k - 1], p[i]) <= 0 DO DEC (k) END;
      h[k] := p[i];
      INC (k)
    END;
    lower := k + 1;
    FOR i := LAST (p^) - 1 TO 0 BY -1 DO
      WHILE k >= lower AND Cross (h[k - 2], h[k - 1], p[i]) <= 0 DO DEC (k) END;
      h[k] := p[i];
      INC (k)
    END;
    result := NEW (Points, k - 1);         (* the last point is the first *)
    result^ := SUBARRAY (h^, 0, k - 1);
    RETURN result
  END Hull;

PROCEDURE Show (READONLY h: ARRAY OF Point) =
  BEGIN
    FOR i := 0 TO LAST (h) DO
      IF i > 0 THEN IO.Put (", ") END;
      IO.Put ("(" & Fmt.Int (h[i].x) & ", " & Fmt.Int (h[i].y) & ")")
    END;
    IO.Put ("\n")
  END Show;

PROCEDURE Check (READONLY pts, h: ARRAY OF Point): BOOLEAN =
  BEGIN
    FOR e := 0 TO LAST (h) DO
      WITH a = h[e], b = h[(e + 1) MOD NUMBER (h)] DO
        FOR i := 0 TO LAST (pts) DO
          IF Cross (a, b, pts[i]) < 0 THEN RETURN FALSE END
        END
      END
    END;
    RETURN TRUE
  END Check;

CONST
  Task = ARRAY OF Point {
    Point {16, 3}, Point {12, 17}, Point {0, 6}, Point {-4, -6}, Point {16, 6},
    Point {16, -7}, Point {16, -3}, Point {17, -4}, Point {5, 19}, Point {19, -8},
    Point {3, 16}, Point {12, 13}, Point {3, -4}, Point {17, 5}, Point {-3, 15},
    Point {-3, -9}, Point {0, 11}, Point {-9, -3}, Point {-4, -2}, Point {12, 10}};

VAR
  h: Points;
  big := NEW (Points, 3000);
  seed: Word.T := 5;

BEGIN
  h := Hull (Task);
  IO.Put ("The hull of the points of the task, counterclockwise:\n  ");
  Show (h^);
  IO.Put ("  every point inside or on it: " & Fmt.Bool (Check (Task, h^)) & "\n");
  h := Hull (ARRAY OF Point {Point {0, 0}, Point {1, 1}, Point {2, 2}, Point {3, 3}});
  IO.Put ("Points on a line: ");
  Show (h^);
  h := Hull (ARRAY OF Point {Point {0, 0}, Point {4, 0}, Point {4, 4}, Point {0, 4},
                             Point {2, 0}, Point {2, 2}, Point {0, 2}});
  IO.Put ("A square with points on its edges and inside: ");
  Show (h^);
  FOR i := 0 TO LAST (big^) DO
    seed := Word.Plus (Word.Times (seed, 6364136223846793005), 1442695040888963407);
    big[i].x := Word.RightShift (seed, 40) MOD 2001 - 1000;
    seed := Word.Plus (Word.Times (seed, 6364136223846793005), 1442695040888963407);
    big[i].y := Word.RightShift (seed, 40) MOD 2001 - 1000
  END;
  h := Hull (big^);
  IO.Put ("3000 random points: a hull of " & Fmt.Int (NUMBER (h^))
            & " points, every point inside or on it: " & Fmt.Bool (Check (big^, h^)) & "\n")
END ConvexHull.
