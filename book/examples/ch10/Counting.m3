(* A client of the interface Counter. *)

MODULE Counting EXPORTS Main;

IMPORT IO, Fmt, Counter;

BEGIN
  Counter.Increment ();
  Counter.Increment (by := 10);
  IO.Put (Fmt.Int (Counter.Value ()) & "\n");
  Counter.Reset ();
  IO.Put (Fmt.Int (Counter.Value ()) & "\n");
END Counting.
