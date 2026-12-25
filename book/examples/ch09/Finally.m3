(* TRY FINALLY runs its cleanup on every way out. *)

MODULE Finally EXPORTS Main;

IMPORT IO, Fmt;

EXCEPTION Stop;

TYPE Way = {End, Return, Exit, Raise};

CONST WayNames = ARRAY Way OF TEXT {"the end", "RETURN", "EXIT", "RAISE"};

VAR depth := 0;

PROCEDURE Enter (way: Way) RAISES {Stop} =
  BEGIN
    INC (depth);
    TRY
      IO.Put ("in, depth " & Fmt.Int (depth) & ", leaving by "
                & WayNames[way] & "\n");
      CASE way OF
      | Way.End =>
      | Way.Return => RETURN;
      | Way.Exit =>
          LOOP
            TRY EXIT FINALLY IO.Put ("  inner cleanup\n") END;
          END;
      | Way.Raise => RAISE Stop;
      END;
    FINALLY
      DEC (depth);
      IO.Put ("  cleanup, depth " & Fmt.Int (depth) & "\n");
    END;
  END Enter;

BEGIN
  TRY
    FOR w := FIRST (Way) TO LAST (Way) DO Enter (w) END;
  EXCEPT
    Stop => IO.Put ("Stop handled\n");
  END;
END Finally.
