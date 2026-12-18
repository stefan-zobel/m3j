(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Tarjan: https://rosettacode.org/wiki/Tarjan *)

MODULE Tarjan EXPORTS Main;

IMPORT IO, Fmt;

(* Tarjan's algorithm finds the strongly connected components in one
   depth-first search: every vertex gets an index in the order it is
   reached and a low link, the least index reachable from it through the
   vertices on the stack; a vertex whose low link is its own index is the
   root of a component, which is the vertices above it on the stack. *)

TYPE
  Adj = REF ARRAY OF REF ARRAY OF INTEGER;

PROCEDURE Components (g: Adj; verbose: BOOLEAN) =
  VAR
    n := NUMBER (g^);
    index := NEW (REF ARRAY OF INTEGER, n);
    low := NEW (REF ARRAY OF INTEGER, n);
    onStack := NEW (REF ARRAY OF BOOLEAN, n);
    stack := NEW (REF ARRAY OF INTEGER, n);
    sp := 0;
    next := 0;
    count := 0;
    largest := 0;

  PROCEDURE Connect (v: INTEGER) =
    VAR w, size: INTEGER;
    BEGIN
      index[v] := next;
      low[v] := next;
      INC (next);
      stack[sp] := v;
      INC (sp);
      onStack[v] := TRUE;
      FOR k := 0 TO LAST (g[v]^) DO
        w := g[v][k];
        IF index[w] = -1 THEN
          Connect (w);
          low[v] := MIN (low[v], low[w])
        ELSIF onStack[w] THEN
          low[v] := MIN (low[v], index[w])
        END
      END;
      IF low[v] = index[v] THEN
        IF verbose THEN IO.Put ("  [") END;
        size := 0;
        REPEAT
          DEC (sp);
          w := stack[sp];
          onStack[w] := FALSE;
          INC (size);
          IF verbose THEN IO.Put (" " & Fmt.Int (w)) END
        UNTIL w = v;
        IF verbose THEN IO.Put (" ]\n") END;
        largest := MAX (largest, size);
        INC (count)
      END
    END Connect;

  BEGIN
    FOR v := 0 TO n - 1 DO index[v] := -1; onStack[v] := FALSE END;
    FOR v := 0 TO n - 1 DO
      IF index[v] = -1 THEN Connect (v) END
    END;
    IO.Put ("  " & Fmt.Int (count) & " components, the largest of "
              & Fmt.Int (largest) & " vertices\n")
  END Components;

PROCEDURE L (READONLY a: ARRAY OF INTEGER): REF ARRAY OF INTEGER =
  VAR r := NEW (REF ARRAY OF INTEGER, NUMBER (a));
  BEGIN
    r^ := a;
    RETURN r
  END L;

VAR g := NEW (Adj, 8);

BEGIN
  g[0] := L (ARRAY OF INTEGER {1});
  g[1] := L (ARRAY OF INTEGER {2});
  g[2] := L (ARRAY OF INTEGER {0});
  g[3] := L (ARRAY OF INTEGER {1, 2, 4});
  g[4] := L (ARRAY OF INTEGER {5, 3});
  g[5] := L (ARRAY OF INTEGER {2, 6});
  g[6] := L (ARRAY OF INTEGER {5});
  g[7] := L (ARRAY OF INTEGER {4, 6, 7});
  IO.Put ("The graph of the task:\n");
  Components (g, TRUE);

  (* a ring of 1000 vertices with a chord, and 10 vertices that lead into it *)
  g := NEW (Adj, 1010);
  FOR v := 0 TO 999 DO g[v] := L (ARRAY OF INTEGER {(v + 1) MOD 1000}) END;
  g[500] := L (ARRAY OF INTEGER {501, 0});
  FOR v := 1000 TO 1009 DO g[v] := L (ARRAY OF INTEGER {v - 1000}) END;
  IO.Put ("A ring of 1000 vertices with 10 vertices that lead into it:\n");
  Components (g, FALSE)
END Tarjan.
