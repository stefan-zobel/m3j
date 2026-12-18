(* Two opaque types revealed as each other's supertype: the compiler
   reports the cycle instead of compiling a program that fails when it
   loads the types. *)

MODULE Reveal EXPORTS Main;

TYPE
  V <: ROOT;
  W <: ROOT;

REVEAL
  V = W BRANDED "V" OBJECT a: INTEGER END;
  W = V BRANDED "W" OBJECT b: INTEGER END;

VAR v := NEW(V);

BEGIN
  EVAL v.a;
END Reveal.
