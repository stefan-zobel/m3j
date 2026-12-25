(* Writing a text with characters that are not in CHAR. *)

MODULE Wide EXPORTS Main;

IMPORT IO, Fmt, Text;

VAR price := W"\x20AC 12";        (* the euro sign, a blank, and 12 *)

BEGIN
  IO.Put (Fmt.Int (Text.Length (price)) & " characters, wide: "
            & Fmt.Bool (Text.HasWideChars (price)) & "\n");
  IO.Put (price & "\n");
END Wide.
