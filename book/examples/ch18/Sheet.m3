MODULE Sheet;

IMPORT Fmt, Text, Formula, TextRefTbl;

TYPE
  State = {Stale, Evaluating, Done, Failed};

  (* A cell holds a label or a formula, and the value of the formula as
     far as it has been computed in the current generation. *)
  Cell = REF RECORD
    label: TEXT := NIL;
    formula: Formula.T := NIL;
    generation := 0;
    state := State.Stale;
    value := 0.0D0;
    error: TEXT := NIL;
  END;

  (* The environment in which the formulas of a sheet are evaluated. *)
  Env = Formula.Env OBJECT
    sheet: T;
  OVERRIDES
    value := EnvValue;
  END;

REVEAL
  T = Public BRANDED "Sheet.T" OBJECT
    cells: TextRefTbl.T;
    generation := 1;            (* incremented by every change *)
    env: Env;
  OVERRIDES
    init := Init;
    set := Set;
    value := Value;
    show := Show;
    isLabel := IsLabel;
    formula := GetFormula;
  END;

PROCEDURE Init (self: T): T =
  BEGIN
    self.cells := NEW (TextRefTbl.Default).init ();
    self.env := NEW (Env, sheet := self);
    RETURN self;
  END Init;

PROCEDURE Get (self: T; name: TEXT): Cell =
  VAR r: REFANY;
  BEGIN
    IF self.cells.get (name, r) THEN RETURN r ELSE RETURN NIL END;
  END Get;

PROCEDURE Set (self: T; name, input: TEXT) RAISES {Formula.SyntaxError} =
  VAR
    cell := NEW (Cell);
    old: REFANY;
  BEGIN
    IF Text.Empty (input) THEN
      EVAL self.cells.delete (name, old);
    ELSIF Text.GetChar (input, 0) = '\'' THEN
      cell.label := Text.Sub (input, 1);
      EVAL self.cells.put (name, cell);
    ELSE
      IF Text.GetChar (input, 0) = '=' THEN input := Text.Sub (input, 1) END;
      cell.formula := Formula.Parse (input);
      EVAL self.cells.put (name, cell);
    END;
    (* All values may depend on this cell; they become stale. *)
    INC (self.generation);
  END Set;

PROCEDURE Value (self: T; name: TEXT): LONGREAL RAISES {Formula.Error} =
  VAR cell := Get (self, name);
  BEGIN
    IF cell = NIL THEN RETURN 0.0D0 END;
    IF cell.label # NIL THEN RAISE Formula.Error ("#VALUE") END;
    IF cell.generation # self.generation THEN
      cell.generation := self.generation;
      cell.state := State.Stale;
    END;
    CASE cell.state OF
    | State.Done => RETURN cell.value;
    | State.Failed => RAISE Formula.Error (cell.error);
    | State.Evaluating => RAISE Formula.Error ("#CYCLE");
    | State.Stale =>
        cell.state := State.Evaluating;
        TRY
          cell.value := cell.formula.eval (self.env);
          cell.state := State.Done;
          RETURN cell.value;
        EXCEPT
          Formula.Error (code) =>
            cell.state := State.Failed;
            cell.error := code;
            RAISE Formula.Error (code);
        END;
    END;
  END Value;

PROCEDURE EnvValue (self: Env; name: TEXT): LONGREAL
  RAISES {Formula.Error} =
  BEGIN
    RETURN self.sheet.value (name);
  END EnvValue;

PROCEDURE Show (self: T; name: TEXT): TEXT =
  VAR cell := Get (self, name);
  BEGIN
    IF cell = NIL THEN RETURN "" END;
    IF cell.label # NIL THEN RETURN cell.label END;
    TRY
      RETURN Fmt.LongReal (self.value (name), Fmt.Style.Fix, 2);
    EXCEPT
      Formula.Error (code) => RETURN code;
    END;
  END Show;

PROCEDURE IsLabel (self: T; name: TEXT): BOOLEAN =
  VAR cell := Get (self, name);
  BEGIN
    RETURN cell # NIL AND cell.label # NIL;
  END IsLabel;

PROCEDURE GetFormula (self: T; name: TEXT): Formula.T =
  VAR cell := Get (self, name);
  BEGIN
    IF cell = NIL THEN RETURN NIL ELSE RETURN cell.formula END;
  END GetFormula;

BEGIN
END Sheet.
