(* Stacks of integers. *)

INTERFACE IntStack;

TYPE T <: REFANY;
(* A stack of integers.  Its representation is hidden. *)

EXCEPTION Empty;

PROCEDURE New (): T;
(* Return a new, empty stack. *)

PROCEDURE Push (s: T; n: INTEGER);
(* Put "n" on top of "s". *)

PROCEDURE Pop (s: T): INTEGER RAISES {Empty};
(* Remove the top of "s" and return it; raise "Empty" if "s" is empty. *)

PROCEDURE Size (s: T): CARDINAL;
(* Return the number of integers on "s". *)

END IntStack.
