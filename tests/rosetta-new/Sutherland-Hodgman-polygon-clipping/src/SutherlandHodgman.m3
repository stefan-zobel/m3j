(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Sutherland-Hodgman polygon clipping:
   https://rosettacode.org/wiki/Sutherland-Hodgman_polygon_clipping *)

MODULE SutherlandHodgman EXPORTS Main;

IMPORT IO, Fmt;

(* The subject polygon is clipped by every edge of the convex clip polygon
   in turn: walking round the polygon, a vertex inside the edge is kept,
   and where an edge of the polygon crosses the clip edge the crossing
   point is added. The clip polygon goes counterclockwise; "inside" is
   strictly to the left of its edges, so that a vertex on an edge comes
   in as a crossing point. Points that repeat the one before are dropped.
   The areas are computed by the shoelace formula. *)

TYPE
  Point = RECORD x, y: LONGREAL END;
  Polygon = REF ARRAY OF Point;

PROCEDURE Inside (READONLY p, a, b: Point): BOOLEAN =
  BEGIN
    RETURN (b.x - a.x) * (p.y - a.y) - (b.y - a.y) * (p.x - a.x) > 0.0D0
  END Inside;

PROCEDURE Intersection (READONLY s, e, a, b: Point): Point =
  VAR
    dcx := a.x - b.x; dcy := a.y - b.y;
    dpx := s.x - e.x; dpy := s.y - e.y;
    n1 := a.x * b.y - a.y * b.x;
    n2 := s.x * e.y - s.y * e.x;
    d := 1.0D0 / (dcx * dpy - dcy * dpx);
  BEGIN
    RETURN Point {(n1 * dpx - n2 * dcx) * d, (n1 * dpy - n2 * dcy) * d}
  END Intersection;

PROCEDURE Clip (subject, clip: Polygon): Polygon =
  VAR
    out := NEW (Polygon, NUMBER (subject^));
    n := NUMBER (subject^);
    in: Polygon;
    m: INTEGER;
    s, e, a, b: Point;
    bigger: Polygon;

  PROCEDURE Add (READONLY p: Point) =
    BEGIN
      IF m > 0 AND out[m - 1] = p THEN RETURN END;
      IF m = NUMBER (out^) THEN
        bigger := NEW (Polygon, 2 * m + 2);
        SUBARRAY (bigger^, 0, m) := out^;
        out := bigger
      END;
      out[m] := p;
      INC (m)
    END Add;

  BEGIN
    out^ := subject^;
    FOR c := 0 TO LAST (clip^) DO
      a := clip[c];
      b := clip[(c + 1) MOD NUMBER (clip^)];
      in := out;
      out := NEW (Polygon, 2 * n + 2);
      m := 0;
      IF n > 0 THEN s := in[n - 1] END;
      FOR i := 0 TO n - 1 DO
        e := in[i];
        IF Inside (e, a, b) THEN
          IF NOT Inside (s, a, b) THEN Add (Intersection (s, e, a, b)) END;
          Add (e)
        ELSIF Inside (s, a, b) THEN
          Add (Intersection (s, e, a, b))
        END;
        s := e
      END;
      IF m > 1 AND out[m - 1] = out[0] THEN DEC (m) END;
      n := m
    END;
    in := NEW (Polygon, n);
    in^ := SUBARRAY (out^, 0, n);
    RETURN in
  END Clip;

PROCEDURE Area (p: Polygon): LONGREAL =
  VAR s := 0.0D0; j: INTEGER;
  BEGIN
    FOR i := 0 TO LAST (p^) DO
      j := (i + 1) MOD NUMBER (p^);
      s := s + p[i].x * p[j].y - p[j].x * p[i].y
    END;
    RETURN ABS (s) / 2.0D0
  END Area;

PROCEDURE Show (title: TEXT; p: Polygon) =
  BEGIN
    IO.Put (title & " (" & Fmt.Int (NUMBER (p^)) & " vertices, area "
              & Fmt.LongReal (Area (p), Fmt.Style.Fix, 4) & "):\n");
    FOR i := 0 TO LAST (p^) DO
      IO.Put ("  (" & Fmt.LongReal (p[i].x, Fmt.Style.Fix, 6) & ", "
                & Fmt.LongReal (p[i].y, Fmt.Style.Fix, 6) & ")\n")
    END
  END Show;

PROCEDURE P (x, y: LONGREAL): Point =
  BEGIN
    RETURN Point {x, y}
  END P;

VAR
  subject := NEW (Polygon, 9);
  square := NEW (Polygon, 4);
  triangle := NEW (Polygon, 3);

BEGIN
  subject^ := ARRAY OF Point {P (50.0D0, 150.0D0), P (200.0D0, 50.0D0), P (350.0D0, 150.0D0),
                              P (350.0D0, 300.0D0), P (250.0D0, 300.0D0), P (200.0D0, 250.0D0),
                              P (150.0D0, 350.0D0), P (100.0D0, 250.0D0), P (100.0D0, 200.0D0)};
  square^ := ARRAY OF Point {P (100.0D0, 100.0D0), P (300.0D0, 100.0D0),
                             P (300.0D0, 300.0D0), P (100.0D0, 300.0D0)};
  triangle^ := ARRAY OF Point {P (0.0D0, 0.0D0), P (400.0D0, 0.0D0), P (200.0D0, 400.0D0)};
  Show ("The subject polygon", subject);
  Show ("clipped by the square of the task", Clip (subject, square));
  Show ("clipped by a triangle", Clip (subject, triangle));
  Show ("the square clipped by the triangle", Clip (square, triangle))
END SutherlandHodgman.
