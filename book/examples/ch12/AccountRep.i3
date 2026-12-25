(* The fields of an account, for the implementations of subtypes. *)

INTERFACE AccountRep;

IMPORT Account;

TYPE
  Private = Account.Public OBJECT
    name: TEXT;
    cents: INTEGER := 0;        (* the balance *)
  END;

REVEAL Account.T <: Private;

END AccountRep.
