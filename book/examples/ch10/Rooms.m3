(* A client of Mismatch. *)

MODULE Rooms EXPORTS Main;

IMPORT IO, Fmt, Mismatch;

BEGIN
  IO.Put (Fmt.Int (Mismatch.Area (4, 5)) & "\n");
END Rooms.
