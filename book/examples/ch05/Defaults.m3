(* Default values and keyword arguments. *)

MODULE Defaults EXPORTS Main;

IMPORT IO, Fmt;

PROCEDURE Rule (width: CARDINAL; ch := '-'; title := "") =
  BEGIN
    IO.Put (Fmt.Pad (title, width, ch, Fmt.Align.Left) & "\n");
  END Rule;

BEGIN
  Rule (20);
  Rule (20, '=');
  Rule (20, title := "Results ");
  Rule (title := "Total ", ch := '.', width := 20);
  IO.Put (Fmt.Pad ("left", 10, align := Fmt.Align.Left) & "|\n");
END Defaults.
