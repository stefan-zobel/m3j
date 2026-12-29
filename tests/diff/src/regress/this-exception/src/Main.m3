(* Compiler.ThisException in handlers, in FINALLY code and in the ELSE
   clause of a TRY-EXCEPT: the activation of the exception that entered
   the code, or NIL if none did (normal completion, EXIT, RETURN). The
   nearest enclosing handler or FINALLY code decides. Each value that is
   not NIL is shown by its number among the values of one part, so that
   one exception seen in two places shows the same number. *)

MODULE Main;
IMPORT IO, Fmt, Compiler;

EXCEPTION E (INTEGER);  F (INTEGER);

VAR
  seen: ARRAY [1 .. 10] OF ADDRESS;
  nSeen := 0;
  leave := FALSE;  (* never set: the FINALLY code can leave, but doesn't *)

PROCEDURE Part (name: TEXT) =
  BEGIN
    IO.Put ("-- " & name & "\n");
    nSeen := 0;
  END Part;

PROCEDURE Show (tag: TEXT;  a: ADDRESS) =
  VAR k := 0;
  BEGIN
    IF a = NIL THEN
      IO.Put (tag & ": NIL\n");
      RETURN;
    END;
    FOR i := 1 TO nSeen DO
      IF seen[i] = a THEN k := i END;
    END;
    IF k = 0 THEN
      INC (nSeen);
      seen[nSeen] := a;
      k := nSeen;
    END;
    IO.Put (tag & ": exception " & Fmt.Int (k) & "\n");
  END Show;

(* ---------------------------------------------------------- FINALLY *)

PROCEDURE Ret (): INTEGER =
  BEGIN
    TRY RETURN 1 FINALLY Show ("FINALLY after RETURN", Compiler.ThisException ()) END;
  END Ret;

PROCEDURE Raises (k: INTEGER) RAISES {E} =
  BEGIN
    TRY
      RAISE E (k);
    FINALLY
      Show ("FINALLY after RAISE", Compiler.ThisException ());
      TRY RAISE F (-k) EXCEPT F (j) => Show ("handler in FINALLY", Compiler.ThisException ()); EVAL j END;
      TRY Show ("TRY in FINALLY", NIL) FINALLY Show ("FINALLY in FINALLY", Compiler.ThisException ()) END;
      Show ("FINALLY after RAISE, again", Compiler.ThisException ());
    END;
  END Raises;

PROCEDURE Finally () =
  BEGIN
    Part ("FINALLY");
    TRY Show ("TRY", NIL) FINALLY Show ("FINALLY after completion", Compiler.ThisException ()) END;
    LOOP TRY EXIT FINALLY Show ("FINALLY after EXIT", Compiler.ThisException ()) END END;
    EVAL Ret ();
    TRY Raises (7) EXCEPT E (n) => Show ("handler", Compiler.ThisException ()); EVAL n END;
    Part ("FINALLY in a handler");
    TRY
      RAISE E (8);
    EXCEPT
    | E =>
        TRY
          Show ("TRY-FINALLY body in handler", Compiler.ThisException ());
        FINALLY
          Show ("FINALLY in handler", Compiler.ThisException ());
        END;
        Show ("handler, after", Compiler.ThisException ());
    END;
  END Finally;

(* ------------------------------------------ FINALLY that can leave *)

PROCEDURE Completes () =
  BEGIN
    TRY
      IO.Put ("TRY\n");
    FINALLY
      Show ("FINALLY after completion", Compiler.ThisException ());
      IF leave THEN RETURN END;
    END;
  END Completes;

PROCEDURE Exits () =
  BEGIN
    LOOP
      TRY
        EXIT;
      FINALLY
        Show ("FINALLY after EXIT", Compiler.ThisException ());
        IF leave THEN EXIT END;
      END;
    END;
  END Exits;

PROCEDURE Returns () =
  BEGIN
    TRY
      RETURN;
    FINALLY
      Show ("FINALLY after RETURN", Compiler.ThisException ());
      IF leave THEN RETURN END;
    END;
  END Returns;

PROCEDURE RaisesLeaving (k: INTEGER) RAISES {E} =
  BEGIN
    TRY
      RAISE E (k);
    FINALLY
      Show ("FINALLY after RAISE", Compiler.ThisException ());
      IF leave THEN RETURN END;
    END;
  END RaisesLeaving;

PROCEDURE RaisesThenExits (k: INTEGER) RAISES {E} =
  BEGIN
    LOOP
      TRY
        RAISE E (k);
      FINALLY
        Show ("FINALLY after RAISE, leaving by EXIT", Compiler.ThisException ());
        EXIT;
      END;
    END;
    IO.Put ("after the loop: the exception is gone\n");
  END RaisesThenExits;

PROCEDURE Leaving () =
  BEGIN
    Part ("FINALLY that can leave");
    Completes ();
    Exits ();
    Returns ();
    TRY RaisesLeaving (7) EXCEPT E (n) => Show ("handler", Compiler.ThisException ()); EVAL n END;
    Part ("FINALLY that leaves after RAISE");
    TRY RaisesThenExits (9) EXCEPT E => IO.Put ("not reached\n") END;
  END Leaving;

(* ------------------------------------------------------------- ELSE *)

PROCEDURE Raise (k: INTEGER) RAISES {E} =
  BEGIN
    RAISE E (k);
  END Raise;

PROCEDURE ElseReturns () =
  BEGIN
    TRY
      RETURN;
    EXCEPT ELSE
      Show ("ELSE after RETURN", Compiler.ThisException ());
    END;
  END ElseReturns;

PROCEDURE ReturnsValue (): INTEGER =
  BEGIN
    TRY
      RETURN 1;
    EXCEPT
    | F (j) => EVAL j;
    ELSE
      Show ("ELSE after RETURN, with handlers", Compiler.ThisException ());
    END;
    RETURN 2;
  END ReturnsValue;

PROCEDURE Either (raise: BOOLEAN) =
  (* the same ELSE clause, entered by an exception or by RETURN *)
  BEGIN
    TRY
      IF raise THEN Raise (5) END;
      RETURN;
    EXCEPT ELSE
      Show ("ELSE after RAISE or RETURN", Compiler.ThisException ());
    END;
  END Either;

PROCEDURE Else () =
  BEGIN
    Part ("ELSE");
    TRY
      Raise (1);
    EXCEPT ELSE
      Show ("ELSE after RAISE", Compiler.ThisException ());
      TRY RAISE F (6) EXCEPT F (j) => Show ("handler in ELSE", Compiler.ThisException ()); EVAL j END;
      Show ("ELSE after RAISE, again", Compiler.ThisException ());
    END;
    Part ("ELSE with handlers");
    TRY
      Raise (2);
    EXCEPT
    | F (j) => EVAL j;
    ELSE
      Show ("ELSE after RAISE, with handlers", Compiler.ThisException ());
    END;
    Part ("ELSE after EXIT");
    LOOP
      TRY
        EXIT;
      EXCEPT ELSE
        Show ("ELSE after EXIT", Compiler.ThisException ());
        TRY RAISE F (3) EXCEPT F (j) => Show ("handler in ELSE", Compiler.ThisException ()); EVAL j END;
        Show ("ELSE after EXIT, again", Compiler.ThisException ());
        EXIT;
      END;
    END;
    LOOP
      TRY
        EXIT;
      EXCEPT
      | F (j) => EVAL j;
      ELSE
        Show ("ELSE after EXIT, with handlers", Compiler.ThisException ());
        EXIT;
      END;
    END;
    Part ("ELSE after RETURN");
    ElseReturns ();
    IO.Put ("ReturnsValue: " & Fmt.Int (ReturnsValue ()) & "\n");
    Either (TRUE);
    Either (FALSE);
    Part ("handler");
    TRY Raise (4) EXCEPT E (n) => Show ("handler", Compiler.ThisException ()); EVAL n END;
  END Else;

(* ------------------------------------------------- one exception, kept *)

PROCEDURE Kept () =
  VAR inFinally, inHandler: ADDRESS;
  BEGIN
    Part ("one exception in FINALLY and in the handler");
    TRY
      TRY
        RAISE E (10);
      FINALLY
        inFinally := Compiler.ThisException ();
      END;
    EXCEPT E (n) =>
      inHandler := Compiler.ThisException ();
      EVAL n;
    END;
    Show ("in FINALLY", inFinally);
    Show ("in the handler", inHandler);
    IO.Put ("equal: " & Fmt.Bool (inFinally = inHandler) & "\n");
  END Kept;

BEGIN
  Finally ();
  Leaving ();
  Else ();
  Kept ();
END Main.
