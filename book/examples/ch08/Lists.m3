(* Linked lists. *)

MODULE Lists EXPORTS Main;

IMPORT IO, Fmt;

TYPE List = REF RECORD head: INTEGER; tail: List END;

PROCEDURE Cons (head: INTEGER; tail: List): List =
  BEGIN
    RETURN NEW (List, head := head, tail := tail);
  END Cons;

PROCEDURE Length (l: List): CARDINAL =
  BEGIN
    IF l = NIL THEN RETURN 0 ELSE RETURN 1 + Length (l.tail) END;
  END Length;

(* Reverse returns the list in reverse order; it reuses the nodes of l. *)
PROCEDURE Reverse (l: List): List =
  VAR result: List := NIL;
  BEGIN
    WHILE l # NIL DO
      VAR next := l.tail;
      BEGIN
        l.tail := result;
        result := l;
        l := next;
      END;
    END;
    RETURN result;
  END Reverse;

PROCEDURE Put (l: List) =
  BEGIN
    IO.Put ("(");
    WHILE l # NIL DO
      IO.Put (Fmt.Int (l.head));
      l := l.tail;
      IF l # NIL THEN IO.Put (" ") END;
    END;
    IO.Put (")\n");
  END Put;

VAR l: List := NIL;

BEGIN
  FOR i := 5 TO 1 BY -1 DO l := Cons (i * i, l) END;
  Put (l);
  IO.Put (Fmt.Int (Length (l)) & " elements\n");
  l := Reverse (l);
  Put (l);
END Lists.
