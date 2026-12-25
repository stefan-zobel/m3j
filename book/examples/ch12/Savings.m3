MODULE Savings;

IMPORT Account, AccountRep;

REVEAL
  T = Public BRANDED "Savings.T" OBJECT
  OVERRIDES
    addInterest := AddInterest;
    withdraw := Withdraw;
  END;

PROCEDURE AddInterest (self: T; percent: CARDINAL) =
  BEGIN
    INC (self.cents, self.cents * percent DIV 100);
  END AddInterest;

PROCEDURE Withdraw (self: T; cents: CARDINAL)
  RAISES {Account.Insufficient} =
  BEGIN
    Account.T.withdraw (self, cents + Fee);
  END Withdraw;

BEGIN
END Savings.
