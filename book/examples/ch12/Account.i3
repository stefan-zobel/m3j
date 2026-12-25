(* Bank accounts. *)

INTERFACE Account;

TYPE
  T <: Public;
  Public = OBJECT
  METHODS
    init (owner: TEXT): T;
    deposit (cents: CARDINAL);
    withdraw (cents: CARDINAL) RAISES {Insufficient};
    balance (): INTEGER;
    owner (): TEXT;
  END;

EXCEPTION Insufficient;

END Account.
