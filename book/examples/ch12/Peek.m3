(* A client cannot see the representation of an opaque type. *)

MODULE Peek EXPORTS Main;

IMPORT IO, Fmt, IntStack;

VAR s := IntStack.New ();

BEGIN
  IntStack.Push (s, 42);
  IO.Put (Fmt.Int (s.size) & "\n");
END Peek.
