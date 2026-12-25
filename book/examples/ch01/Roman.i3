(* Roman numerals. *)

INTERFACE Roman;

PROCEDURE Numeral (n: [1 .. 3999]): TEXT;
(* The Roman numeral for n, such as "XIV" for 14. *)

END Roman.
