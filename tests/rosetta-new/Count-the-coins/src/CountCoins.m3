(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Count the coins: https://rosettacode.org/wiki/Count_the_coins *)

MODULE CountCoins EXPORTS Main;

IMPORT IO, Fmt, Word;

(* ways[a] is the number of ways to make the amount a of the coins taken
   so far; taking the coins one kind at a time counts every combination
   once, whatever the order of the coins. The ways for 10000 dollars of
   six kinds of coins do not fit in 64 bits; they are counted in two words,
   as an unsigned number of 128 bits, and printed in decimal. *)

PROCEDURE Ways (amount: CARDINAL; READONLY coins: ARRAY OF CARDINAL): INTEGER =
  VAR ways := NEW (REF ARRAY OF INTEGER, amount + 1);
  BEGIN
    ways[0] := 1;
    FOR a := 1 TO amount DO ways[a] := 0 END;
    FOR c := 0 TO LAST (coins) DO
      FOR a := coins[c] TO amount DO INC (ways[a], ways[a - coins[c]]) END
    END;
    RETURN ways[amount]
  END Ways;

TYPE Big = RECORD hi, lo: Word.T END;     (* hi * 2^64 + lo *)

PROCEDURE Add (VAR x: Big; READONLY y: Big) =
  VAR lo := Word.Plus (x.lo, y.lo);
  BEGIN
    x.hi := Word.Plus (x.hi, y.hi);
    IF Word.LT (lo, x.lo) THEN x.hi := Word.Plus (x.hi, 1) END;   (* carry *)
    x.lo := lo
  END Add;

(* Divide x by a small d, returning the remainder. *)
PROCEDURE DivMod (VAR x: Big; d: [1 .. 255]): CARDINAL =
  VAR r: Word.T := 0; q: Word.T; parts: ARRAY [0 .. 7] OF Word.T;
  BEGIN
    (* by 32-bit halves, so that r * 2^32 + part fits in a word *)
    parts[0] := Word.RightShift (x.hi, 32);
    parts[1] := Word.And (x.hi, 16_FFFFFFFF);
    parts[2] := Word.RightShift (x.lo, 32);
    parts[3] := Word.And (x.lo, 16_FFFFFFFF);
    FOR i := 0 TO 3 DO
      WITH cur = Word.Or (Word.LeftShift (r, 32), parts[i]) DO
        q := Word.Divide (cur, d);
        r := Word.Mod (cur, d);
        parts[i] := q
      END
    END;
    x.hi := Word.Or (Word.LeftShift (parts[0], 32), parts[1]);
    x.lo := Word.Or (Word.LeftShift (parts[2], 32), parts[3]);
    RETURN r
  END DivMod;

PROCEDURE Format (x: Big): TEXT =
  VAR s := "";
  BEGIN
    REPEAT
      s := Fmt.Int (DivMod (x, 10)) & s
    UNTIL x.hi = 0 AND x.lo = 0;
    RETURN s
  END Format;

PROCEDURE BigWays (amount: CARDINAL; READONLY coins: ARRAY OF CARDINAL): TEXT =
  VAR ways := NEW (REF ARRAY OF Big, amount + 1);
  BEGIN
    ways[0] := Big {0, 1};
    FOR a := 1 TO amount DO ways[a] := Big {0, 0} END;
    FOR c := 0 TO LAST (coins) DO
      FOR a := coins[c] TO amount DO Add (ways[a], ways[a - coins[c]]) END
    END;
    RETURN Format (ways[amount])
  END BigWays;

CONST
  US = ARRAY OF CARDINAL {1, 5, 10, 25};
  More = ARRAY OF CARDINAL {1, 5, 10, 25, 50, 100};

BEGIN
  IO.Put ("ways to change a dollar into pennies, nickels, dimes and quarters: "
            & Fmt.Int (Ways (100, US)) & "\n");
  IO.Put ("ways to change 1000 dollars into these and half dollars and dollars:\n  "
            & BigWays (100000, More) & "\n");
  IO.Put ("ways to change 10000 dollars into them:\n  "
            & BigWays (1000000, More) & "\n");
  IO.Put ("ways to change 1000 dollars of the four coins: "
            & BigWays (100000, US) & " (in 64 bits: " & Fmt.Int (Ways (100000, US)) & ")\n")
END CountCoins.
