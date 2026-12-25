(* Savings accounts: accounts that earn interest and charge a fee for
   each withdrawal. *)

INTERFACE Savings;

IMPORT Account;

CONST Fee = 100;                (* cents per withdrawal *)

TYPE
  T <: Public;
  Public = Account.T OBJECT
  METHODS
    addInterest (percent: CARDINAL);
  END;

END Savings.
