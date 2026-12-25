(* Writes a pickle and reads it back. The interfaces of the runtime that
   Pickle imports include RT0, whose module is UNSAFE; the program calls
   none of its procedures, and the compiler does not warn about it. *)

MODULE Main;

IMPORT IO, Fmt, Pickle, TextWr, TextRd;

TYPE Pair = REF RECORD a, b: INTEGER END;

<*FATAL ANY*>
VAR
  wr := TextWr.New();
  p: Pair;

BEGIN
  Pickle.Write(wr, NEW(Pair, a := 3, b := 4));
  p := Pickle.Read(TextRd.New(TextWr.ToText(wr)));
  IO.Put(Fmt.Int(p.a + p.b) & "\n");
END Main.
