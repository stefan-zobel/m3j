(* Several threads increment a shared counter under a mutex. *)

MODULE Locked EXPORTS Main;

IMPORT IO, Fmt, Thread;

TYPE Incrementer = Thread.Closure OBJECT OVERRIDES apply := Increment END;

CONST
  Threads = 4;
  Steps = 100000;

VAR
  mutex := NEW (MUTEX);
  count := 0;                   (* protected by mutex *)
  threads: ARRAY [1 .. Threads] OF Thread.T;

PROCEDURE Increment (<*UNUSED*> self: Incrementer): REFANY =
  BEGIN
    FOR i := 1 TO Steps DO
      LOCK mutex DO INC (count) END;
    END;
    RETURN NIL;
  END Increment;

BEGIN
  FOR i := 1 TO Threads DO
    threads[i] := Thread.Fork (NEW (Incrementer));
  END;
  FOR i := 1 TO Threads DO EVAL Thread.Join (threads[i]) END;
  IO.Put (Fmt.Int (count) & "\n");
END Locked.
