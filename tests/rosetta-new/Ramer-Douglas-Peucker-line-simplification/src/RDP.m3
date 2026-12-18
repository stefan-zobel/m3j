(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Ramer-Douglas-Peucker line simplification:
   https://rosettacode.org/wiki/Ramer-Douglas-Peucker_line_simplification *)

MODULE RDP EXPORTS Main;

IMPORT IO, Fmt, Math;

(* The line from the first to the last point replaces the points between
   them if none is farther from it than epsilon; else the farthest point is
   kept and both halves are simplified the same way. The kept points are
   marked in an array of flags. *)

TYPE
  Point = RECORD x, y: LONGREAL END;

PROCEDURE Distance (READONLY p, a, b: Point): LONGREAL =
  (* the distance of p from the line through a and b *)
  VAR dx := b.x - a.x; dy := b.y - a.y; len := Math.sqrt (dx * dx + dy * dy);
  BEGIN
    IF len = 0.0D0 THEN
      RETURN Math.sqrt ((p.x - a.x) * (p.x - a.x) + (p.y - a.y) * (p.y - a.y))
    END;
    RETURN ABS (dy * p.x - dx * p.y + b.x * a.y - b.y * a.x) / len
  END Distance;

PROCEDURE Simplify (READONLY p: ARRAY OF Point; epsilon: LONGREAL;
                    VAR keep: ARRAY OF BOOLEAN) =

  PROCEDURE Rec (first, last: INTEGER) =
    VAR far := -1; dmax := 0.0D0; d: LONGREAL;
    BEGIN
      FOR i := first + 1 TO last - 1 DO
        d := Distance (p[i], p[first], p[last]);
        IF d > dmax THEN dmax := d; far := i END
      END;
      IF far # -1 AND dmax > epsilon THEN
        keep[far] := TRUE;
        Rec (first, far);
        Rec (far, last)
      END
    END Rec;

  BEGIN
    FOR i := 0 TO LAST (p) DO keep[i] := FALSE END;
    keep[0] := TRUE;
    keep[LAST (p)] := TRUE;
    Rec (0, LAST (p))
  END Simplify;

PROCEDURE F (x: LONGREAL): TEXT =
  BEGIN
    RETURN Fmt.LongReal (x)
  END F;

PROCEDURE Show (READONLY p: ARRAY OF Point; epsilon: LONGREAL) =
  VAR keep := NEW (REF ARRAY OF BOOLEAN, NUMBER (p)); n := 0;
  BEGIN
    Simplify (p, epsilon, keep^);
    IO.Put ("epsilon " & F (epsilon) & ":");
    FOR i := 0 TO LAST (p) DO
      IF keep[i] THEN IO.Put (" (" & F (p[i].x) & ", " & F (p[i].y) & ")"); INC (n) END
    END;
    IO.Put ("  (" & Fmt.Int (n) & " of " & Fmt.Int (NUMBER (p)) & ")\n")
  END Show;

CONST
  Task = ARRAY OF Point {
    Point {0.0D0, 0.0D0}, Point {1.0D0, 0.1D0}, Point {2.0D0, -0.1D0}, Point {3.0D0, 5.0D0},
    Point {4.0D0, 6.0D0}, Point {5.0D0, 7.0D0}, Point {6.0D0, 8.1D0}, Point {7.0D0, 9.0D0},
    Point {8.0D0, 9.0D0}, Point {9.0D0, 9.0D0}};

VAR wave: ARRAY [0 .. 40] OF Point;

BEGIN
  Show (Task, 1.0D0);
  Show (Task, 0.1D0);
  Show (Task, 10.0D0);
  (* a sine wave, sampled finely *)
  FOR i := 0 TO 40 DO
    wave[i] := Point {FLOAT (i, LONGREAL) / 4.0D0, Math.sin (FLOAT (i, LONGREAL) / 4.0D0)}
  END;
  VAR keep: ARRAY [0 .. 40] OF BOOLEAN; n := 0; BEGIN
    FOR e := 1 TO 3 DO
      Simplify (wave, FLOAT (e, LONGREAL) * 0.05D0, keep);
      n := 0;
      FOR i := 0 TO 40 DO IF keep[i] THEN INC (n) END END;
      IO.Put ("a sine wave of 41 points, epsilon " & Fmt.LongReal (FLOAT (e, LONGREAL) * 0.05D0, Fmt.Style.Fix, 2)
                & ": " & Fmt.Int (n) & " points kept, at x =");
      FOR i := 0 TO 40 DO IF keep[i] THEN IO.Put (" " & F (wave[i].x)) END END;
      IO.Put ("\n")
    END
  END
END RDP.
