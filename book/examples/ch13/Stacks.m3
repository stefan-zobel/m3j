(* Two instances of the generic Stack. *)

MODULE Stacks EXPORTS Main;

IMPORT IO, Fmt, IntegerStack, TextStack;

<*FATAL IntegerStack.Empty, TextStack.Empty*>

VAR
  numbers := NEW (IntegerStack.T).init ();
  words := NEW (TextStack.T).init ();

BEGIN
  FOR i := 1 TO 20 DO numbers.push (i * i) END;
  words.push ("generic");
  words.push ("are");
  words.push ("stacks");
  IO.Put (Fmt.Int (numbers.size ()) & " numbers, the top is "
            & Fmt.Int (numbers.pop ()) & "\n");
  WHILE words.size () > 0 DO
    IO.Put (words.pop ());
    IF words.size () > 0 THEN IO.Put (" ") END;
  END;
  IO.Put ("\n");
END Stacks.
