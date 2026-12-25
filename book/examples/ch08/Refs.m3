(* References, NEW and dereferencing. *)

MODULE Refs EXPORTS Main;

IMPORT IO, Fmt;

TYPE
  Point = RECORD x, y: INTEGER := 0 END;
  PointRef = REF Point;

VAR
  n := NEW (REF INTEGER);
  m := n;                       (* a second reference to the same integer *)
  p := NEW (PointRef, x := 3, y := 4);
  q := NEW (PointRef);
  copy: Point;

BEGIN
  n^ := 42;
  INC (m^);
  IO.Put (Fmt.Int (n^) & " " & Fmt.Bool (m = n) & "\n");

  q^ := p^;                     (* copies the record *)
  p.x := 30;                    (* the same as p^.x := 30 *)
  copy := p^;
  IO.Put (Fmt.Int (p.x) & " " & Fmt.Int (q.x) & " " & Fmt.Int (copy.y)
            & " " & Fmt.Bool (p = q) & " " & Fmt.Bool (p^ = copy) & "\n");

  q := p;                       (* now both refer to the same record *)
  q.y := 40;
  IO.Put (Fmt.Int (p.y) & " " & Fmt.Bool (p = q) & "\n");
  p := NIL;
  IO.Put (Fmt.Bool (p = NIL) & " " & Fmt.Int (q.y) & "\n");
END Refs.
