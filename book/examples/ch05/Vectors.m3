(* READONLY parameters. *)

MODULE Vectors EXPORTS Main;

IMPORT IO, Fmt, Math;

TYPE Vector = ARRAY [1 .. 3] OF LONGREAL;

PROCEDURE Length (READONLY v: Vector): LONGREAL =
  BEGIN
    RETURN Math.sqrt (v[1] * v[1] + v[2] * v[2] + v[3] * v[3]);
  END Length;

PROCEDURE Scale (VAR v: Vector; factor: LONGREAL) =
  BEGIN
    FOR i := FIRST (v) TO LAST (v) DO v[i] := v[i] * factor END;
  END Scale;

VAR v := Vector {2.0D0, 3.0D0, 6.0D0};

BEGIN
  IO.Put (Fmt.LongReal (Length (v)) & "\n");
  Scale (v, 1.0D0 / Length (v));
  IO.Put (Fmt.LongReal (v[1], Fmt.Style.Fix, 4) & " "
            & Fmt.LongReal (v[2], Fmt.Style.Fix, 4) & " "
            & Fmt.LongReal (v[3], Fmt.Style.Fix, 4) & "\n");
END Vectors.
