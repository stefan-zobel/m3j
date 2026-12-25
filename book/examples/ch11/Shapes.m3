(* Object types, subtypes, methods and overriding. *)

MODULE Shapes EXPORTS Main;

IMPORT IO, Fmt, Math;

TYPE
  Shape = OBJECT
    name: TEXT;
  METHODS
    area (): LONGREAL;
    describe (): TEXT := Describe;
  END;

  Circle = Shape OBJECT
    radius: LONGREAL;
  OVERRIDES
    area := CircleArea;
  END;

  Rectangle = Shape OBJECT
    width, height: LONGREAL;
  OVERRIDES
    area := RectangleArea;
  END;

  Square = Rectangle OBJECT
  OVERRIDES
    describe := SquareDescribe;
  END;

PROCEDURE Describe (self: Shape): TEXT =
  BEGIN
    RETURN self.name & " with area "
             & Fmt.LongReal (self.area (), Fmt.Style.Fix, 2);
  END Describe;

PROCEDURE CircleArea (self: Circle): LONGREAL =
  BEGIN
    RETURN Math.Pi * self.radius * self.radius;
  END CircleArea;

PROCEDURE RectangleArea (self: Rectangle): LONGREAL =
  BEGIN
    RETURN self.width * self.height;
  END RectangleArea;

PROCEDURE SquareDescribe (self: Square): TEXT =
  BEGIN
    RETURN Rectangle.describe (self) & " (a square)";
  END SquareDescribe;

VAR
  shapes := ARRAY [1 .. 3] OF Shape {
    NEW (Circle, name := "circle", radius := 1.0D0),
    NEW (Rectangle, name := "rectangle", width := 3.0D0, height := 2.0D0),
    NEW (Square, name := "square", width := 2.0D0, height := 2.0D0)};
  total := 0.0D0;

BEGIN
  FOR i := FIRST (shapes) TO LAST (shapes) DO
    IO.Put (shapes[i].describe () & "\n");
    total := total + shapes[i].area ();
  END;
  IO.Put ("total area " & Fmt.LongReal (total, Fmt.Style.Fix, 2) & "\n");
END Shapes.
