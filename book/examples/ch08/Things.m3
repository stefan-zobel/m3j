(* REFANY, TYPECASE and NARROW: a list of values of different types. *)

MODULE Things EXPORTS Main;

IMPORT IO, Fmt;

TYPE
  Things = REF ARRAY OF REFANY;
  IntRef = REF INTEGER;
  RealRef = REF LONGREAL;
  Pair = REF RECORD first, second: REFANY END;

PROCEDURE Int (n: INTEGER): IntRef =
  VAR r := NEW (IntRef);
  BEGIN
    r^ := n;
    RETURN r;
  END Int;

PROCEDURE Real (x: LONGREAL): RealRef =
  VAR r := NEW (RealRef);
  BEGIN
    r^ := x;
    RETURN r;
  END Real;

PROCEDURE Show (x: REFANY): TEXT =
  BEGIN
    TYPECASE x OF
    | NULL => RETURN "NIL";
    | IntRef (i) => RETURN Fmt.Int (i^);
    | RealRef (r) => RETURN Fmt.LongReal (r^);
    | TEXT (t) => RETURN "\"" & t & "\"";
    | Pair (p) => RETURN "<" & Show (p.first) & ", " & Show (p.second) & ">";
    ELSE
      RETURN "?";
    END;
  END Show;

VAR
  things := NEW (Things, 6);
  sum := 0;

BEGIN
  things[0] := Int (42);
  things[1] := "Modula-3";
  things[2] := Real (2.5D0);
  things[3] := NEW (Pair, first := Int (1), second := "one");
  things[4] := NIL;
  things[5] := Int (8);
  FOR i := 0 TO LAST (things^) DO
    IO.Put (Show (things[i]) & "\n");
    IF ISTYPE (things[i], IntRef) AND things[i] # NIL THEN
      INC (sum, NARROW (things[i], IntRef)^);
    END;
  END;
  IO.Put ("sum of the integers: " & Fmt.Int (sum) & "\n");
END Things.
