(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Polymorphic copy: https://rosettacode.org/wiki/Polymorphic_copy *)

MODULE PolymorphicCopy EXPORTS Main;

IMPORT IO, Fmt;

(* Every type of the hierarchy overrides the method copy, which makes an
   object of its own type; the copy through a variable of the base type
   gets the type of the object, not that of the variable. The name of a
   type comes from its method too; the type code shows that the copy and
   the original are of the same type. *)

TYPE
  Shape = OBJECT
    name: TEXT;
  METHODS
    copy (): Shape := CopyShape;
    describe (): TEXT := DescribeShape;
    kind (): TEXT := KindShape;
  END;

  Circle = Shape OBJECT
    radius: INTEGER;
  OVERRIDES
    copy := CopyCircle;
    describe := DescribeCircle;
    kind := KindCircle;
  END;

  Square = Shape OBJECT
    side: INTEGER;
  OVERRIDES
    copy := CopySquare;
    describe := DescribeSquare;
    kind := KindSquare;
  END;

  (* a subtype of a subtype that adds a field and inherits describe *)
  ColoredSquare = Square OBJECT
    color: TEXT;
  OVERRIDES
    copy := CopyColoredSquare;
    kind := KindColoredSquare;
  END;

PROCEDURE CopyShape (s: Shape): Shape =
  BEGIN
    RETURN NEW (Shape, name := s.name)
  END CopyShape;

PROCEDURE CopyCircle (c: Circle): Shape =
  BEGIN
    RETURN NEW (Circle, name := c.name, radius := c.radius)
  END CopyCircle;

PROCEDURE CopySquare (s: Square): Shape =
  BEGIN
    RETURN NEW (Square, name := s.name, side := s.side)
  END CopySquare;

PROCEDURE CopyColoredSquare (s: ColoredSquare): Shape =
  BEGIN
    RETURN NEW (ColoredSquare, name := s.name, side := s.side, color := s.color)
  END CopyColoredSquare;

PROCEDURE DescribeShape (s: Shape): TEXT =
  BEGIN
    RETURN s.name
  END DescribeShape;

PROCEDURE DescribeCircle (c: Circle): TEXT =
  BEGIN
    RETURN c.name & ", radius " & Fmt.Int (c.radius)
  END DescribeCircle;

PROCEDURE DescribeSquare (s: Square): TEXT =
  BEGIN
    RETURN s.name & ", side " & Fmt.Int (s.side)
  END DescribeSquare;

PROCEDURE KindShape (<*UNUSED*> s: Shape): TEXT =
  BEGIN
    RETURN "Shape"
  END KindShape;

PROCEDURE KindCircle (<*UNUSED*> s: Circle): TEXT =
  BEGIN
    RETURN "Circle"
  END KindCircle;

PROCEDURE KindSquare (<*UNUSED*> s: Square): TEXT =
  BEGIN
    RETURN "Square"
  END KindSquare;

PROCEDURE KindColoredSquare (<*UNUSED*> s: ColoredSquare): TEXT =
  BEGIN
    RETURN "ColoredSquare"
  END KindColoredSquare;

PROCEDURE Show (original: Shape) =
  VAR copy := original.copy ();
  BEGIN
    IO.Put ("original: " & Fmt.Pad (original.kind (), 13, ' ', Fmt.Align.Left)
              & " " & original.describe () & "\n");
    IO.Put ("copy:     " & Fmt.Pad (copy.kind (), 13, ' ', Fmt.Align.Left)
              & " " & copy.describe () & "\n");
    IO.Put ("  same object: " & Fmt.Bool (copy = original)
              & ", same type: " & Fmt.Bool (TYPECODE (copy) = TYPECODE (original))
              & ", a Square: " & Fmt.Bool (ISTYPE (copy, Square)) & "\n")
  END Show;

VAR
  shapes := ARRAY [0 .. 3] OF Shape {
    NEW (Shape, name := "a shape"),
    NEW (Circle, name := "a circle", radius := 3),
    NEW (Square, name := "a square", side := 4),
    NEW (ColoredSquare, name := "a colored square", side := 5, color := "red")};
  c: Shape;

BEGIN
  FOR i := FIRST (shapes) TO LAST (shapes) DO Show (shapes[i]) END;

  (* the copy is a copy: changing it leaves the original as it was *)
  c := shapes[3].copy ();
  NARROW (c, ColoredSquare).color := "blue";
  NARROW (c, ColoredSquare).side := 50;
  IO.Put ("\nchanged copy: " & c.describe () & ", "
            & NARROW (c, ColoredSquare).color & "\n");
  IO.Put ("original:     " & shapes[3].describe () & ", "
            & NARROW (shapes[3], ColoredSquare).color & "\n")
END PolymorphicCopy.
