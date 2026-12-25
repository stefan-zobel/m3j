(* The arguments and the environment of a program. *)

MODULE Args EXPORTS Main;

IMPORT IO, Fmt, Params, Env, Process;

BEGIN
  IO.Put (Fmt.Int (Params.Count - 1) & " arguments\n");
  FOR i := 1 TO Params.Count - 1 DO
    IO.Put (Fmt.Int (i) & ": " & Params.Get (i) & "\n");
  END;
  IF Env.Get ("NO_SUCH_VARIABLE") = NIL THEN
    IO.Put ("NO_SUCH_VARIABLE is not set\n");
  END;
  IF Params.Count < 4 THEN
    IO.Put ("usage: Args A B C\n");
    Process.Exit (2);
  END;
  IO.Put ("not reached\n");
END Args.
