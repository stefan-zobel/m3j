(* Formulas of a spreadsheet: arithmetic on numbers and the values of
   cells, with the functions SUM, AVG, MIN and MAX of ranges of cells. *)

INTERFACE Formula;

EXCEPTION
  SyntaxError (TEXT);           (* the text is not a formula; why *)
  Error (TEXT);                 (* evaluation failed; a short code *)

TYPE
  Env = OBJECT
  METHODS
    value (cell: TEXT): LONGREAL RAISES {Error};
    (* The value of the cell named "cell", such as "B7". *)
  END;

  T <: Public;
  Public = OBJECT
  METHODS
    eval (env: Env): LONGREAL RAISES {Error};
    (* The value of the formula, with the values of cells from "env". *)
    text (): TEXT;
    (* The formula, written with the usual precedences. *)
  END;

PROCEDURE Parse (t: TEXT): T RAISES {SyntaxError};
(* The formula in "t", written as in "A1 * 2 + SUM(B1:B4)". Names of
   cells are a capital letter and a number from 1 to 99. *)

PROCEDURE IsNumber (f: T): BOOLEAN;
(* Whether the formula "f" is just a number. *)

PROCEDURE IsCell (name: TEXT): BOOLEAN;
(* Whether "name" is the name of a cell. *)

END Formula.
