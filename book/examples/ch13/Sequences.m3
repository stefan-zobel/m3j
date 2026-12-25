(* The generic sequences of the library: TextSeq and IntSeq. *)

MODULE Sequences EXPORTS Main;

IMPORT IO, Fmt, TextSeq, IntSeq;

PROCEDURE Put (s: TextSeq.T) =
  BEGIN
    FOR i := 0 TO s.size () - 1 DO
      IF i > 0 THEN IO.Put (", ") END;
      IO.Put (s.get (i));
    END;
    IO.Put ("\n");
  END Put;

VAR
  queue := NEW (TextSeq.T).init ();
  squares := NEW (IntSeq.T).fromArray (ARRAY OF INTEGER {1, 4, 9, 16});
  sum := 0;

BEGIN
  queue.addhi ("second");
  queue.addhi ("third");
  queue.addlo ("first");
  Put (queue);
  IO.Put ("removed " & queue.remlo () & " and " & queue.remhi () & "\n");
  queue.put (0, "only");
  Put (queue);
  squares.addhi (25);
  FOR i := 0 TO squares.size () - 1 DO INC (sum, squares.get (i)) END;
  IO.Put (Fmt.Int (squares.size ()) & " squares, sum " & Fmt.Int (sum)
            & ", last " & Fmt.Int (squares.gethi ()) & "\n");
END Sequences.
