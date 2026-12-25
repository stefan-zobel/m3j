(* The first program: it writes one line to the standard output. *)

MODULE Hello EXPORTS Main;

IMPORT IO;

BEGIN
  IO.Put ("Hello, world!\n");
END Hello.
