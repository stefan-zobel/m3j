(* Dereferencing NIL. *)

MODULE NilRef EXPORTS Main;

IMPORT IO, Fmt;

TYPE Node = REF RECORD value: INTEGER; next: Node END;

VAR list := NEW (Node, value := 1, next := NEW (Node, value := 2));

BEGIN
  IO.Put (Fmt.Int (list.value) & " " & Fmt.Int (list.next.value) & "\n");
  IO.Put (Fmt.Int (list.next.next.value) & "\n");
END NilRef.
