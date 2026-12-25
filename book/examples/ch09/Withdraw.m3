(* Declaring, raising and handling exceptions. *)

MODULE Withdraw EXPORTS Main;

IMPORT IO, Fmt;

EXCEPTION
  Insufficient (CARDINAL);      (* the amount that is missing *)
  Frozen;

VAR
  balance: CARDINAL := 100;
  frozen := FALSE;

PROCEDURE Withdraw (amount: CARDINAL) RAISES {Insufficient, Frozen} =
  BEGIN
    IF frozen THEN RAISE Frozen END;
    IF amount > balance THEN RAISE Insufficient (amount - balance) END;
    DEC (balance, amount);
  END Withdraw;

PROCEDURE Try (amount: CARDINAL) =
  BEGIN
    TRY
      Withdraw (amount);
      IO.Put ("withdrew " & Fmt.Int (amount) & ", balance "
                & Fmt.Int (balance) & "\n");
    EXCEPT
    | Insufficient (missing) =>
        IO.Put ("cannot withdraw " & Fmt.Int (amount) & ": "
                  & Fmt.Int (missing) & " missing\n");
    | Frozen =>
        IO.Put ("the account is frozen\n");
    END;
  END Try;

BEGIN
  Try (30);
  Try (100);
  Try (70);
  frozen := TRUE;
  Try (1);
END Withdraw.
