(* Assigning a nested procedure is a checked runtime error (2.3.1), also
   where the language assigns without ":=": RETURN and the argument of
   RAISE. A formal parameter of a procedure type may hold a nested
   procedure; assigning the formal is checked when the program runs.
   Passing a nested procedure as an argument is allowed, and so is binding
   it with WITH, which cannot outlive the procedure around it.

   Without arguments, the program runs every case in a handler for
   RuntimeError.E and prints what it caught; with the name of a case as
   its argument, it runs that case without a handler, so the error ends
   the program. The case "with" is left out of the run without arguments:
   the call of the procedure that WITH binds fails in cm3 with an illegal
   memory access (it is called without the frame of the procedure around
   it), which ends the program. *)

MODULE Main;

IMPORT IO, Fmt, Params, RuntimeError, Text;

TYPE Proc = PROCEDURE (): INTEGER;

EXCEPTION Carry (Proc);

VAR global: Proc;

PROCEDURE Top (): INTEGER =
  BEGIN
    RETURN 7;
  END Top;

PROCEDURE Call (p: Proc): INTEGER =
  BEGIN
    RETURN p ();
  END Call;

PROCEDURE Keep (p: Proc) =
  BEGIN
    global := p;
  END Keep;

PROCEDURE Pass (p: Proc): Proc =
  BEGIN
    RETURN p;
  END Pass;

<*NOWARN*> PROCEDURE Assign () =
  VAR n := 1;
  PROCEDURE Inner (): INTEGER = BEGIN RETURN n END Inner;
  BEGIN
    global := Inner;
  END Assign;

<*NOWARN*> PROCEDURE Return (): Proc =
  VAR n := 2;
  PROCEDURE Inner (): INTEGER = BEGIN RETURN n END Inner;
  BEGIN
    RETURN Inner;
  END Return;

PROCEDURE Raise () RAISES {Carry} =
  VAR n := 3;
  PROCEDURE Inner (): INTEGER = BEGIN RETURN n END Inner;
  BEGIN
    RAISE Carry (Inner);
  END Raise;

PROCEDURE With (): INTEGER =
  VAR n := 4;
  PROCEDURE Inner (): INTEGER = BEGIN RETURN n END Inner;
  BEGIN
    WITH w = Inner DO
      RETURN w ();
    END;
  END With;

PROCEDURE Formal () =
  VAR n := 5;
  PROCEDURE Inner (): INTEGER = BEGIN RETURN n END Inner;
  BEGIN
    Keep (Inner);
  END Formal;

PROCEDURE FormalReturn (): INTEGER =
  VAR n := 6;
  PROCEDURE Inner (): INTEGER = BEGIN RETURN n END Inner;
  BEGIN
    RETURN Pass (Inner) ();
  END FormalReturn;

PROCEDURE Param (): INTEGER =
  VAR n := 8;
  PROCEDURE Inner (): INTEGER = BEGIN RETURN n END Inner;
  BEGIN
    RETURN Call (Inner);
  END Param;

PROCEDURE TopLevel (): INTEGER =
  BEGIN
    Keep (Top);
    RETURN global () + Pass (Top) ();
  END TopLevel;

PROCEDURE Run (case: TEXT) =
  <*FATAL Carry*>
  BEGIN
    IF Text.Equal (case, "assign") THEN
      Assign ();
    ELSIF Text.Equal (case, "return") THEN
      EVAL Return ();
    ELSIF Text.Equal (case, "raise") THEN
      Raise ();
    ELSIF Text.Equal (case, "with") THEN
      IO.Put ("with " & Fmt.Int (With ()) & "\n");
    ELSIF Text.Equal (case, "formal") THEN
      Formal ();
    ELSIF Text.Equal (case, "formal-return") THEN
      EVAL FormalReturn ();
    ELSIF Text.Equal (case, "param") THEN
      IO.Put ("param " & Fmt.Int (Param ()) & "\n");
    ELSIF Text.Equal (case, "top") THEN
      IO.Put ("top " & Fmt.Int (TopLevel ()) & "\n");
    END;
  END Run;

PROCEDURE Handled (case: TEXT) =
  BEGIN
    TRY
      Run (case);
    EXCEPT
    | RuntimeError.E (e) => IO.Put (case & ": " & RuntimeError.Tag (e) & "\n");
    END;
  END Handled;

CONST Cases = ARRAY OF TEXT {"assign", "return", "raise", "formal",
                             "formal-return", "param", "top"};

BEGIN
  IF Params.Count > 1 THEN
    Run (Params.Get (1));
  ELSE
    FOR i := FIRST (Cases) TO LAST (Cases) DO
      Handled (Cases[i]);
    END;
  END;
END Main.
