(* Literals of the basic types. *)

MODULE Literals EXPORTS Main;

IMPORT IO, Fmt;

BEGIN
  IO.Put (Fmt.Int (255) & " " & Fmt.Int (16_FF) & " " & Fmt.Int (2_11111111)
            & " " & Fmt.Int (8_377) & "\n");
  IO.Put (Fmt.LongInt (12345678901234567L) & "\n");
  IO.Put (Fmt.Real (2.5) & " " & Fmt.Real (6.022E23) & " "
            & Fmt.LongReal (1.0D-9) & "\n");
  IO.Put (Fmt.Char ('A') & Fmt.Char ('\101') & Fmt.Char ('\x41') & "\n");
  IO.Put ("tab:\t| quote: \" apostrophe: ' backslash: \\\n");
END Literals.
