(* Calls a procedure of the interface Raw of the source package pkg, whose
   only module is UNSAFE: the compiler skips the module and warns; the call
   is a checked runtime error. *)

MODULE Main;

IMPORT IO, Fmt, Raw;

BEGIN
  IO.Put("before\n");
  IO.Put(Fmt.Int(Raw.Peek(0)) & "\n");
END Main.
