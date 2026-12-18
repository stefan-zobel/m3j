(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Knapsack problem/Bounded:
   https://rosettacode.org/wiki/Knapsack_problem/Bounded *)

MODULE KnapsackBounded EXPORTS Main;

IMPORT IO, Fmt;

(* Every item may be taken up to its count. The counts are split in powers
   of two (1, 2, 4, ..., and the rest), so that every number up to the
   count is a sum of some of the parts; each part is then an item of a 0-1
   knapsack. *)

TYPE
  Item = RECORD name: TEXT; weight, value, count: CARDINAL END;
  Part = RECORD item, times: CARDINAL END;

CONST
  Capacity = 400;
  Items = ARRAY OF Item {
    Item {"map", 9, 150, 1}, Item {"compass", 13, 35, 1}, Item {"water", 153, 200, 2},
    Item {"sandwich", 50, 60, 2}, Item {"glucose", 15, 60, 2}, Item {"tin", 68, 45, 3},
    Item {"banana", 27, 60, 3}, Item {"apple", 39, 40, 3}, Item {"cheese", 23, 30, 1},
    Item {"beer", 52, 10, 3}, Item {"suntan cream", 11, 70, 1}, Item {"camera", 32, 30, 1},
    Item {"T-shirt", 24, 15, 2}, Item {"trousers", 48, 10, 2}, Item {"umbrella", 73, 40, 1},
    Item {"waterproof trousers", 42, 70, 1}, Item {"waterproof overclothes", 43, 75, 1},
    Item {"note-case", 22, 80, 1}, Item {"sunglasses", 7, 20, 1}, Item {"towel", 18, 12, 2},
    Item {"socks", 4, 50, 1}, Item {"book", 30, 10, 2}};

VAR
  parts: ARRAY [0 .. 63] OF Part;
  n := 0;
  rest, p: CARDINAL;
  best: REF ARRAY OF ARRAY OF CARDINAL;
  w := Capacity;
  count: ARRAY [0 .. NUMBER (Items) - 1] OF CARDINAL;
  totalWeight, totalValue, totalCount := 0;

BEGIN
  FOR i := 0 TO LAST (Items) DO
    rest := Items[i].count;
    p := 1;
    WHILE rest > 0 DO
      parts[n] := Part {i, MIN (p, rest)};
      DEC (rest, parts[n].times);
      INC (n);
      p := 2 * p
    END
  END;
  best := NEW (REF ARRAY OF ARRAY OF CARDINAL, n + 1, Capacity + 1);
  FOR c := 0 TO Capacity DO best[0, c] := 0 END;
  FOR k := 1 TO n DO
    WITH it = Items[parts[k - 1].item], t = parts[k - 1].times,
         pw = it.weight * t, pv = it.value * t DO
      FOR c := 0 TO Capacity DO
        best[k, c] := best[k - 1, c];
        IF pw <= c AND best[k - 1, c - pw] + pv > best[k, c] THEN
          best[k, c] := best[k - 1, c - pw] + pv
        END
      END
    END
  END;
  FOR i := 0 TO LAST (count) DO count[i] := 0 END;
  FOR k := n TO 1 BY -1 DO
    IF best[k, w] # best[k - 1, w] THEN
      WITH part = parts[k - 1] DO
        INC (count[part.item], part.times);
        DEC (w, Items[part.item].weight * part.times)
      END
    END
  END;
  IO.Put ("Taken into the knapsack (at most " & Fmt.Int (Capacity) & " dag):\n");
  FOR i := 0 TO LAST (Items) DO
    IF count[i] > 0 THEN
      IO.Put ("  " & Fmt.Pad (Items[i].name, 24, ' ', Fmt.Align.Left)
                & Fmt.Pad (Fmt.Int (count[i]), 2)
                & Fmt.Pad (Fmt.Int (Items[i].weight * count[i]), 5)
                & Fmt.Pad (Fmt.Int (Items[i].value * count[i]), 5) & "\n");
      INC (totalCount, count[i]);
      INC (totalWeight, Items[i].weight * count[i]);
      INC (totalValue, Items[i].value * count[i])
    END
  END;
  IO.Put ("  " & Fmt.Pad ("total", 24, ' ', Fmt.Align.Left)
            & Fmt.Pad (Fmt.Int (totalCount), 2) & Fmt.Pad (Fmt.Int (totalWeight), 5)
            & Fmt.Pad (Fmt.Int (totalValue), 5) & "\n")
END KnapsackBounded.
