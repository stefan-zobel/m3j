(* One of two interfaces whose opaque types the modules One and Two reveal
   as each other's supertype: each unit is legal by itself, the program is
   not. *)

INTERFACE One;

TYPE T1 <: ROOT;

PROCEDURE New (): T1;

END One.
