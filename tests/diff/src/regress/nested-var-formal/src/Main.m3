(* A value formal of a procedure type may hold a nested procedure. It is a
   writable designator, so it can be passed on by VAR, and the VAR formal
   then holds the nested procedure too. Calling it through the VAR formal
   is allowed; assigning it is a checked runtime error (2.3.1), as for the
   value formal. A VAR formal that holds a top-level procedure may be
   assigned.

   Each case runs in a handler for RuntimeError.E, and the program prints
   what it caught. *)

MODULE Main;

IMPORT IO, Fmt, RuntimeError;

TYPE Proc = PROCEDURE (i: INTEGER): INTEGER;

VAR global: Proc;

PROCEDURE Top (i: INTEGER): INTEGER =
  BEGIN
    RETURN i + 100;
  END Top;

PROCEDURE CallVar (VAR q: Proc): INTEGER =
  BEGIN
    RETURN q (1);
  END CallVar;

PROCEDURE KeepVar (VAR q: Proc) =
  BEGIN
    global := q;
  END KeepVar;

PROCEDURE KeepVarAgain (VAR q: Proc) =
  BEGIN
    KeepVar (q);
  END KeepVarAgain;

PROCEDURE ViaCall (p: Proc): INTEGER =
  BEGIN
    RETURN CallVar (p);
  END ViaCall;

PROCEDURE ViaKeep (p: Proc) =
  BEGIN
    KeepVar (p);
  END ViaKeep;

PROCEDURE ViaKeepAgain (p: Proc) =
  BEGIN
    KeepVarAgain (p);
  END ViaKeepAgain;

PROCEDURE Call (): INTEGER =
  VAR n := 10;
  PROCEDURE Inner (i: INTEGER): INTEGER = BEGIN RETURN i + n END Inner;
  BEGIN
    RETURN ViaCall (Inner);
  END Call;

PROCEDURE Assign () =
  VAR n := 20;
  PROCEDURE Inner (i: INTEGER): INTEGER = BEGIN RETURN i + n END Inner;
  BEGIN
    ViaKeep (Inner);
  END Assign;

PROCEDURE AssignAgain () =
  VAR n := 30;
  PROCEDURE Inner (i: INTEGER): INTEGER = BEGIN RETURN i + n END Inner;
  BEGIN
    ViaKeepAgain (Inner);
  END AssignAgain;

PROCEDURE TopLevel (): INTEGER =
  BEGIN
    ViaKeep (Top);
    RETURN global (2);
  END TopLevel;

PROCEDURE Run (n: INTEGER) =
  BEGIN
    CASE n OF
    | 0 => IO.Put ("call " & Fmt.Int (Call ()) & "\n");
    | 1 => Assign ();  IO.Put ("assign stored\n");
    | 2 => AssignAgain ();  IO.Put ("assign-again stored\n");
    | 3 => IO.Put ("top " & Fmt.Int (TopLevel ()) & "\n");
    ELSE
    END;
  END Run;

CONST Cases = ARRAY OF TEXT {"call", "assign", "assign-again", "top"};

BEGIN
  FOR i := FIRST (Cases) TO LAST (Cases) DO
    TRY
      Run (i);
    EXCEPT
    | RuntimeError.E (e) => IO.Put (Cases[i] & ": " & RuntimeError.Tag (e) & "\n");
    END;
  END;
END Main.
