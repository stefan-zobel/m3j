(* Handling the exceptions of the library: Scan. *)

MODULE Numbers EXPORTS Main;

IMPORT IO, Fmt, Scan, Lex, FloatMode;

PROCEDURE Convert (t: TEXT) =
  BEGIN
    TRY
      IO.Put ("\"" & t & "\" is " & Fmt.Int (Scan.Int (t)) & "\n");
    EXCEPT
    | Lex.Error => IO.Put ("\"" & t & "\" is not a number\n");
    | FloatMode.Trap => IO.Put ("\"" & t & "\" is too large\n");
    END;
  END Convert;

BEGIN
  Convert ("42");
  Convert (" -17 ");
  Convert ("4x2");
  Convert ("99999999999999999999");
END Numbers.
