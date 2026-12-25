(* A client of Account and Savings. *)

MODULE Bank EXPORTS Main;

IMPORT IO, Fmt, Account, Savings;

PROCEDURE Money (cents: INTEGER): TEXT =
  BEGIN
    RETURN Fmt.Int (cents DIV 100) & "."
             & Fmt.Pad (Fmt.Int (cents MOD 100), 2, '0');
  END Money;

PROCEDURE Report (a: Account.T) =
  BEGIN
    IO.Put (Fmt.Pad (a.owner (), 6, align := Fmt.Align.Left)
              & Fmt.Pad (Money (a.balance ()), 9) & "\n");
  END Report;

PROCEDURE TryWithdraw (a: Account.T; cents: CARDINAL) =
  BEGIN
    TRY
      a.withdraw (cents);
    EXCEPT
      Account.Insufficient =>
        IO.Put (a.owner () & " cannot withdraw " & Money (cents) & "\n");
    END;
  END TryWithdraw;

VAR
  checking := NEW (Account.T).init ("Ada");
  savings := NARROW (NEW (Savings.T).init ("Bob"), Savings.T);
  accounts := ARRAY [1 .. 2] OF Account.T {checking, savings};

BEGIN
  checking.deposit (50000);
  savings.deposit (50000);
  savings.addInterest (3);
  FOR i := FIRST (accounts) TO LAST (accounts) DO
    TryWithdraw (accounts[i], 20000);
  END;
  TryWithdraw (checking, 40000);
  FOR i := FIRST (accounts) TO LAST (accounts) DO Report (accounts[i]) END;
END Bank.
