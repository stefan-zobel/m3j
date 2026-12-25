(* Calls a procedure of Shape, whose module does not implement Perimeter:
   the compiler refuses to link the program, as cm3 does. *)

MODULE Main;

IMPORT IO, Fmt, Shape;

BEGIN
  IO.Put(Fmt.Int(Shape.Area(3, 4)) & "\n");
END Main.
