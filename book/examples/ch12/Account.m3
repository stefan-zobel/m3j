MODULE Account;

IMPORT AccountRep;

REVEAL
  T = AccountRep.Private BRANDED "Account.T" OBJECT
  OVERRIDES
    init := Init;
    deposit := Deposit;
    withdraw := Withdraw;
    balance := Balance;
    owner := Owner;
  END;

PROCEDURE Init (self: T; owner: TEXT): T =
  BEGIN
    self.name := owner;
    RETURN self;
  END Init;

PROCEDURE Deposit (self: T; cents: CARDINAL) =
  BEGIN
    INC (self.cents, cents);
  END Deposit;

PROCEDURE Withdraw (self: T; cents: CARDINAL) RAISES {Insufficient} =
  BEGIN
    IF cents > self.cents THEN RAISE Insufficient END;
    DEC (self.cents, cents);
  END Withdraw;

PROCEDURE Balance (self: T): INTEGER =
  BEGIN
    RETURN self.cents;
  END Balance;

PROCEDURE Owner (self: T): TEXT =
  BEGIN
    RETURN self.name;
  END Owner;

BEGIN
END Account.
