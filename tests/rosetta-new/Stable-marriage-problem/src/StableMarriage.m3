(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Stable marriage problem:
   https://rosettacode.org/wiki/Stable_marriage_problem *)

MODULE StableMarriage EXPORTS Main;

IMPORT IO, Fmt;

(* The Gale-Shapley algorithm: every free man proposes to the next woman on
   his list; she takes him if she is free or likes him better than her
   fiance, who is free again. The result is stable: no man and woman would
   both rather be with each other than with their partners. Swapping the
   wives of two men makes it unstable, which the check finds. *)

TYPE
  Man = {abe, bob, col, dan, ed, fred, gav, hal, ian, jon};
  Woman = {abi, bea, cath, dee, eve, fay, gay, hope, ivy, jan};
  MenPrefs = ARRAY Man OF ARRAY [0 .. 9] OF Woman;
  WomenPrefs = ARRAY Woman OF ARRAY [0 .. 9] OF Man;

CONST
  MenNames = ARRAY Man OF TEXT {"abe", "bob", "col", "dan", "ed", "fred", "gav", "hal",
                                "ian", "jon"};
  WomenNames = ARRAY Woman OF TEXT {"abi", "bea", "cath", "dee", "eve", "fay", "gay",
                                    "hope", "ivy", "jan"};

CONST
  MP = MenPrefs {
    ARRAY [0 .. 9] OF Woman {Woman.abi, Woman.eve, Woman.cath, Woman.ivy, Woman.jan,
                             Woman.dee, Woman.fay, Woman.bea, Woman.hope, Woman.gay},
    ARRAY [0 .. 9] OF Woman {Woman.cath, Woman.hope, Woman.abi, Woman.dee, Woman.eve,
                             Woman.fay, Woman.bea, Woman.jan, Woman.ivy, Woman.gay},
    ARRAY [0 .. 9] OF Woman {Woman.hope, Woman.eve, Woman.abi, Woman.dee, Woman.bea,
                             Woman.fay, Woman.ivy, Woman.gay, Woman.cath, Woman.jan},
    ARRAY [0 .. 9] OF Woman {Woman.ivy, Woman.fay, Woman.dee, Woman.gay, Woman.hope,
                             Woman.eve, Woman.jan, Woman.bea, Woman.cath, Woman.abi},
    ARRAY [0 .. 9] OF Woman {Woman.jan, Woman.dee, Woman.bea, Woman.cath, Woman.fay,
                             Woman.eve, Woman.abi, Woman.ivy, Woman.hope, Woman.gay},
    ARRAY [0 .. 9] OF Woman {Woman.bea, Woman.abi, Woman.dee, Woman.gay, Woman.eve,
                             Woman.ivy, Woman.cath, Woman.jan, Woman.hope, Woman.fay},
    ARRAY [0 .. 9] OF Woman {Woman.gay, Woman.eve, Woman.ivy, Woman.bea, Woman.cath,
                             Woman.abi, Woman.dee, Woman.hope, Woman.jan, Woman.fay},
    ARRAY [0 .. 9] OF Woman {Woman.abi, Woman.eve, Woman.hope, Woman.fay, Woman.ivy,
                             Woman.cath, Woman.jan, Woman.bea, Woman.gay, Woman.dee},
    ARRAY [0 .. 9] OF Woman {Woman.hope, Woman.cath, Woman.dee, Woman.gay, Woman.bea,
                             Woman.abi, Woman.fay, Woman.ivy, Woman.jan, Woman.eve},
    ARRAY [0 .. 9] OF Woman {Woman.abi, Woman.fay, Woman.jan, Woman.gay, Woman.eve,
                             Woman.bea, Woman.dee, Woman.cath, Woman.ivy, Woman.hope}};
  WP = WomenPrefs {
    ARRAY [0 .. 9] OF Man {Man.bob, Man.fred, Man.jon, Man.gav, Man.ian, Man.abe,
                           Man.dan, Man.ed, Man.col, Man.hal},
    ARRAY [0 .. 9] OF Man {Man.bob, Man.abe, Man.col, Man.fred, Man.gav, Man.dan,
                           Man.ian, Man.ed, Man.jon, Man.hal},
    ARRAY [0 .. 9] OF Man {Man.fred, Man.bob, Man.ed, Man.gav, Man.hal, Man.col,
                           Man.ian, Man.abe, Man.dan, Man.jon},
    ARRAY [0 .. 9] OF Man {Man.fred, Man.jon, Man.col, Man.abe, Man.ian, Man.hal,
                           Man.gav, Man.dan, Man.bob, Man.ed},
    ARRAY [0 .. 9] OF Man {Man.jon, Man.hal, Man.fred, Man.dan, Man.abe, Man.gav,
                           Man.col, Man.ed, Man.ian, Man.bob},
    ARRAY [0 .. 9] OF Man {Man.bob, Man.abe, Man.ed, Man.ian, Man.jon, Man.dan,
                           Man.fred, Man.gav, Man.col, Man.hal},
    ARRAY [0 .. 9] OF Man {Man.jon, Man.gav, Man.hal, Man.fred, Man.bob, Man.abe,
                           Man.col, Man.ed, Man.dan, Man.ian},
    ARRAY [0 .. 9] OF Man {Man.gav, Man.jon, Man.bob, Man.abe, Man.ian, Man.dan,
                           Man.hal, Man.ed, Man.col, Man.fred},
    ARRAY [0 .. 9] OF Man {Man.ian, Man.col, Man.hal, Man.gav, Man.fred, Man.bob,
                           Man.abe, Man.ed, Man.jon, Man.dan},
    ARRAY [0 .. 9] OF Man {Man.ed, Man.hal, Man.gav, Man.abe, Man.bob, Man.jon,
                           Man.col, Man.ian, Man.fred, Man.dan}};

VAR
  wRank: ARRAY Woman, Man OF [0 .. 9];     (* how a woman ranks a man *)
  mRank: ARRAY Man, Woman OF [0 .. 9];
  husband: ARRAY Woman OF INTEGER;         (* ORD of the man, -1 if free *)
  wife: ARRAY Man OF Woman;

PROCEDURE Match () =
  VAR next: ARRAY Man OF [0 .. 10]; free := TRUE; w: Woman;
  BEGIN
    FOR m := FIRST (Man) TO LAST (Man) DO next[m] := 0 END;
    FOR x := FIRST (Woman) TO LAST (Woman) DO husband[x] := -1 END;
    WHILE free DO
      free := FALSE;
      FOR m := FIRST (Man) TO LAST (Man) DO
        IF NOT Engaged (m) THEN
          free := TRUE;
          w := MP[m][next[m]];
          INC (next[m]);
          IO.Put ("  " & MenNames[m] & " proposes to " & WomenNames[w]);
          IF husband[w] = -1 THEN
            husband[w] := ORD (m);
            IO.Put (": accepted\n")
          ELSIF wRank[w, m] < wRank[w, VAL (husband[w], Man)] THEN
            IO.Put (": accepted, " & MenNames[VAL (husband[w], Man)] & " is free again\n");
            husband[w] := ORD (m)
          ELSE
            IO.Put (": rejected\n")
          END
        END
      END
    END;
    FOR x := FIRST (Woman) TO LAST (Woman) DO wife[VAL (husband[x], Man)] := x END
  END Match;

PROCEDURE Engaged (m: Man): BOOLEAN =
  BEGIN
    FOR w := FIRST (Woman) TO LAST (Woman) DO
      IF husband[w] = ORD (m) THEN RETURN TRUE END
    END;
    RETURN FALSE
  END Engaged;

PROCEDURE Stable (): BOOLEAN =
  VAR stable := TRUE;
  BEGIN
    FOR m := FIRST (Man) TO LAST (Man) DO
      FOR w := FIRST (Woman) TO LAST (Woman) DO
        IF mRank[m, w] < mRank[m, wife[m]]
           AND wRank[w, m] < wRank[w, VAL (husband[w], Man)] THEN
          IO.Put ("  " & MenNames[m] & " and " & WomenNames[w]
                    & " would rather be together\n");
          stable := FALSE
        END
      END
    END;
    RETURN stable
  END Stable;

PROCEDURE Show () =
  BEGIN
    FOR w := FIRST (Woman) TO LAST (Woman) DO
      IO.Put ("  " & WomenNames[w] & " - " & MenNames[VAL (husband[w], Man)] & "\n")
    END
  END Show;

VAR t: INTEGER;

BEGIN
  FOR m := FIRST (Man) TO LAST (Man) DO
    FOR i := 0 TO 9 DO mRank[m, MP[m][i]] := i END
  END;
  FOR w := FIRST (Woman) TO LAST (Woman) DO
    FOR i := 0 TO 9 DO wRank[w, WP[w][i]] := i END
  END;
  IO.Put ("The proposals:\n");
  Match ();
  IO.Put ("The couples:\n");
  Show ();
  IO.Put ("stable: " & Fmt.Bool (Stable ()) & "\n\n");

  (* swap the husbands of abi and bea *)
  t := husband[Woman.abi];
  husband[Woman.abi] := husband[Woman.bea];
  husband[Woman.bea] := t;
  wife[VAL (husband[Woman.abi], Man)] := Woman.abi;
  wife[VAL (husband[Woman.bea], Man)] := Woman.bea;
  IO.Put ("With the husbands of abi and bea swapped:\n");
  Show ();
  IO.Put ("stable: " & Fmt.Bool (Stable ()) & "\n")
END StableMarriage.
