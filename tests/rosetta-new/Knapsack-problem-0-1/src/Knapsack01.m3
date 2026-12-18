(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Knapsack problem/0-1:
   https://rosettacode.org/wiki/Knapsack_problem/0-1 *)

MODULE Knapsack01 EXPORTS Main;

IMPORT IO, Fmt;

(* best[i, w] is the greatest value of the first i items within the weight
   w; the items taken are read back from the table. *)

TYPE Item = RECORD name: TEXT; weight, value: CARDINAL END;

CONST
  Capacity = 400;
  Items = ARRAY OF Item {
    Item {"map", 9, 150}, Item {"compass", 13, 35}, Item {"water", 153, 200},
    Item {"sandwich", 50, 160}, Item {"glucose", 15, 60}, Item {"tin", 68, 45},
    Item {"banana", 27, 60}, Item {"apple", 39, 40}, Item {"cheese", 23, 30},
    Item {"beer", 52, 10}, Item {"suntan cream", 11, 70}, Item {"camera", 32, 30},
    Item {"T-shirt", 24, 15}, Item {"trousers", 48, 10}, Item {"umbrella", 73, 40},
    Item {"waterproof trousers", 42, 70}, Item {"waterproof overclothes", 43, 75},
    Item {"note-case", 22, 80}, Item {"sunglasses", 7, 20}, Item {"towel", 18, 12},
    Item {"socks", 4, 50}, Item {"book", 30, 10}};

VAR
  best: ARRAY [0 .. NUMBER (Items)] OF ARRAY [0 .. Capacity] OF CARDINAL;
  w := Capacity;
  totalWeight, totalValue := 0;
  taken: ARRAY [0 .. NUMBER (Items) - 1] OF BOOLEAN;

BEGIN
  FOR c := 0 TO Capacity DO best[0, c] := 0 END;
  FOR i := 1 TO NUMBER (Items) DO
    WITH it = Items[i - 1] DO
      FOR c := 0 TO Capacity DO
        best[i, c] := best[i - 1, c];
        IF it.weight <= c AND best[i - 1, c - it.weight] + it.value > best[i, c] THEN
          best[i, c] := best[i - 1, c - it.weight] + it.value
        END
      END
    END
  END;
  FOR i := NUMBER (Items) TO 1 BY -1 DO
    taken[i - 1] := best[i, w] # best[i - 1, w];
    IF taken[i - 1] THEN DEC (w, Items[i - 1].weight) END
  END;
  IO.Put ("Taken into the knapsack (at most " & Fmt.Int (Capacity) & " dag):\n");
  FOR i := 0 TO LAST (Items) DO
    IF taken[i] THEN
      IO.Put ("  " & Fmt.Pad (Items[i].name, 24, ' ', Fmt.Align.Left)
                & Fmt.Pad (Fmt.Int (Items[i].weight), 4)
                & Fmt.Pad (Fmt.Int (Items[i].value), 5) & "\n");
      INC (totalWeight, Items[i].weight);
      INC (totalValue, Items[i].value)
    END
  END;
  IO.Put ("  " & Fmt.Pad ("total", 24, ' ', Fmt.Align.Left)
            & Fmt.Pad (Fmt.Int (totalWeight), 4) & Fmt.Pad (Fmt.Int (totalValue), 5) & "\n")
END Knapsack01.
