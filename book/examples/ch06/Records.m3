(* Records, record constructors and WITH. *)

MODULE Records EXPORTS Main;

IMPORT IO, Fmt;

TYPE
  Point = RECORD x, y: INTEGER := 0 END;
  Rect = RECORD
    topLeft, bottomRight: Point;
    name := "unnamed";
  END;

PROCEDURE PointText (READONLY p: Point): TEXT =
  BEGIN
    RETURN "(" & Fmt.Int (p.x) & ", " & Fmt.Int (p.y) & ")";
  END PointText;

PROCEDURE Area (READONLY r: Rect): INTEGER =
  BEGIN
    RETURN (r.bottomRight.x - r.topLeft.x) * (r.bottomRight.y - r.topLeft.y);
  END Area;

PROCEDURE Moved (r: Rect; dx, dy: INTEGER): Rect =
  BEGIN
    WITH a = r.topLeft, b = r.bottomRight DO
      INC (a.x, dx);
      INC (a.y, dy);
      INC (b.x, dx);
      INC (b.y, dy);
    END;
    RETURN r;
  END Moved;

VAR
  origin := Point {};
  p := Point {3, 4};
  q := Point {y := 5};
  r := Rect {Point {1, 1}, Point {11, 6}, "window"};
  s := Rect {topLeft := origin, bottomRight := p};

BEGIN
  IO.Put (PointText (origin) & " " & PointText (p) & " " & PointText (q)
            & "\n");
  IO.Put (r.name & ": " & PointText (r.topLeft) & " to "
            & PointText (r.bottomRight) & ", area " & Fmt.Int (Area (r))
            & "\n");
  IO.Put (s.name & ": area " & Fmt.Int (Area (s)) & "\n");
  WITH m = Moved (r, 10, 0) DO
    IO.Put ("moved: " & PointText (m.topLeft) & ", original: "
              & PointText (r.topLeft) & "\n");
    IO.Put ("same size: " & Fmt.Bool (Area (m) = Area (r)) & ", equal: "
              & Fmt.Bool (m = r) & "\n");
  END;
END Records.
