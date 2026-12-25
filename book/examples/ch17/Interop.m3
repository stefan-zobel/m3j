(* Calling Java from Modula-3. *)

MODULE Interop EXPORTS Main;

IMPORT IO, Fmt, Java, JArrayList, JMath;

VAR list := JArrayList.New ();

BEGIN
  EVAL JArrayList.add (list, "Modula-3");
  EVAL JArrayList.add (list, "Java");
  IO.Put (JArrayList.toString (list) & ", size "
            & Fmt.Int (JArrayList.size (list)) & "\n");
  IO.Put (NARROW (JArrayList.get (list, 0), TEXT) & "\n");
  IO.Put (Fmt.LongReal (JMath.Hypot (3.0D0, 4.0D0)) & " "
            & JMath.Binary (42) & "\n");
  TRY
    IO.Put (Fmt.Int (JMath.ParseInt ("12x")) & "\n");
  EXCEPT
    Java.Exception (e) => IO.Put ("Java exception: " & Java.ClassName (e) & "\n");
  END;
END Interop.
