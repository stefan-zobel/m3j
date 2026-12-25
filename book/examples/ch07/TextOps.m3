(* The procedures of the interface Text. *)

MODULE TextOps EXPORTS Main;

IMPORT IO, Fmt, Text;

VAR
  t := "Programming in Modula-3";
  chars: ARRAY [0 .. 10] OF CHAR;

BEGIN
  IO.Put (Fmt.Int (Text.Length (t)) & " characters, the first is "
            & Fmt.Char (Text.GetChar (t, 0)) & "\n");
  IO.Put ("[" & Text.Sub (t, 15) & "] [" & Text.Sub (t, 0, 11) & "] ["
            & Text.Sub (t, 20, 100) & "]\n");
  IO.Put (Fmt.Int (Text.FindChar (t, 'm')) & " "
            & Fmt.Int (Text.FindChar (t, 'm', 7)) & " "
            & Fmt.Int (Text.FindCharR (t, 'm')) & " "
            & Fmt.Int (Text.FindChar (t, 'z')) & "\n");
  IO.Put (Fmt.Int (Text.Compare ("apple", "banana")) & " "
            & Fmt.Int (Text.Compare ("pear", "pear")) & " "
            & Fmt.Int (Text.Compare ("a", "B")) & "\n");
  IO.Put (Fmt.Bool (Text.Empty ("")) & " "
            & Fmt.Bool (Text.Equal (t, "Programming in " & "Modula-3"))
            & "\n");
  Text.SetChars (chars, t);
  chars[0] := 'p';
  IO.Put (Text.FromChars (chars) & Text.FromChar ('!') & "\n");
  IO.Put (Text.FromChars (SUBARRAY (chars, 3, 4)) & "\n");
END TextOps.
