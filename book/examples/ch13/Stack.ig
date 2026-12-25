(* Stacks of elements of any type. *)

GENERIC INTERFACE Stack (Elem);

(* Where "Elem.T" is a type that is not an open array type. *)

EXCEPTION Empty;

TYPE
  T <: Public;
  Public = OBJECT
  METHODS
    init (): T;
    push (READONLY x: Elem.T);
    pop (): Elem.T RAISES {Empty};
    size (): CARDINAL;
  END;

END Stack.
