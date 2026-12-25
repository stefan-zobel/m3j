(* Spreadsheets: cells named "A1" to "Z99" that hold numbers, labels or
   formulas. *)

INTERFACE Sheet;

IMPORT Formula;

TYPE
  T <: Public;
  Public = OBJECT
  METHODS
    init (): T;
    (* Make the sheet empty and return it. *)

    set (cell, input: TEXT) RAISES {Formula.SyntaxError};
    (* Set the cell to "input": a label if it begins with "'", the empty
       cell if it is empty, and a formula otherwise; a formula may begin
       with "=".  The cell keeps its old contents if "input" is not a
       valid formula. *)

    value (cell: TEXT): LONGREAL RAISES {Formula.Error};
    (* The value of the cell: 0 for an empty cell, "#VALUE" for a label,
       "#CYCLE" for a formula that depends on itself, and the error of the
       formula, or of a cell that it uses, if there is one. *)

    show (cell: TEXT): TEXT;
    (* What the cell shows: its label, its value with two decimals, or its
       error code; "" for an empty cell. *)

    isLabel (cell: TEXT): BOOLEAN;
    (* Whether the cell holds a label. *)

    formula (cell: TEXT): Formula.T;
    (* The formula of the cell, or NIL. *)
  END;

END Sheet.
