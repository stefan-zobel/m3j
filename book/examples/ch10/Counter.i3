(* A counter that the whole program shares. *)

INTERFACE Counter;

PROCEDURE Increment (by: CARDINAL := 1);
(* Increase the counter by "by". *)

PROCEDURE Value (): CARDINAL;
(* Return the value of the counter. *)

PROCEDURE Reset ();
(* Set the counter to 0. *)

END Counter.
