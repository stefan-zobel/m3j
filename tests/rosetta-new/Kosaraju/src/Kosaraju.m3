(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Kosaraju: https://rosettacode.org/wiki/Kosaraju *)

MODULE Kosaraju EXPORTS Main;

IMPORT IO, Fmt;

(* Kosaraju's algorithm for the strongly connected components: a first
   depth-first search puts the vertices in the order in which they are
   finished; a second, on the transposed graph and in the reverse of that
   order, assigns every vertex it reaches to the root it started from. *)

TYPE
  Adj = REF ARRAY OF REF ARRAY OF INTEGER;

PROCEDURE Transpose (g: Adj): Adj =
  VAR
    n := NUMBER (g^);
    count := NEW (REF ARRAY OF INTEGER, n);
    t := NEW (Adj, n);
  BEGIN
    FOR u := 0 TO n - 1 DO count[u] := 0 END;
    FOR u := 0 TO n - 1 DO
      FOR k := 0 TO LAST (g[u]^) DO INC (count[g[u][k]]) END
    END;
    FOR u := 0 TO n - 1 DO
      t[u] := NEW (REF ARRAY OF INTEGER, count[u]);
      count[u] := 0
    END;
    FOR u := 0 TO n - 1 DO
      FOR k := 0 TO LAST (g[u]^) DO
        WITH v = g[u][k] DO
          t[v][count[v]] := u;
          INC (count[v])
        END
      END
    END;
    RETURN t
  END Transpose;

PROCEDURE Components (g: Adj): REF ARRAY OF INTEGER =
  VAR
    n := NUMBER (g^);
    visited := NEW (REF ARRAY OF BOOLEAN, n);
    order := NEW (REF ARRAY OF INTEGER, n);   (* finished, last first *)
    top := n;
    component := NEW (REF ARRAY OF INTEGER, n);
    t := Transpose (g);

  PROCEDURE Visit (u: INTEGER) =
    BEGIN
      IF visited[u] THEN RETURN END;
      visited[u] := TRUE;
      FOR k := 0 TO LAST (g[u]^) DO Visit (g[u][k]) END;
      DEC (top);
      order[top] := u
    END Visit;

  PROCEDURE Assign (u, root: INTEGER) =
    BEGIN
      IF component[u] # -1 THEN RETURN END;
      component[u] := root;
      FOR k := 0 TO LAST (t[u]^) DO Assign (t[u][k], root) END
    END Assign;

  BEGIN
    FOR u := 0 TO n - 1 DO visited[u] := FALSE; component[u] := -1 END;
    FOR u := 0 TO n - 1 DO Visit (u) END;
    FOR i := 0 TO n - 1 DO Assign (order[i], order[i]) END;
    RETURN component
  END Components;

PROCEDURE L (READONLY a: ARRAY OF INTEGER): REF ARRAY OF INTEGER =
  VAR r := NEW (REF ARRAY OF INTEGER, NUMBER (a));
  BEGIN
    r^ := a;
    RETURN r
  END L;

PROCEDURE Show (g: Adj) =
  VAR c := Components (g); first: BOOLEAN;
  BEGIN
    IO.Put ("component of every vertex:");
    FOR u := 0 TO LAST (c^) DO IO.Put (" " & Fmt.Int (c[u])) END;
    IO.Put ("\ncomponents:");
    FOR root := 0 TO LAST (c^) DO
      first := TRUE;
      FOR u := 0 TO LAST (c^) DO
        IF c[u] = root THEN
          IF first THEN IO.Put (" {") ELSE IO.Put (", ") END;
          IO.Put (Fmt.Int (u));
          first := FALSE
        END
      END;
      IF NOT first THEN IO.Put ("}") END
    END;
    IO.Put ("\n")
  END Show;

VAR g := NEW (Adj, 8);

BEGIN
  g[0] := L (ARRAY OF INTEGER {1});
  g[1] := L (ARRAY OF INTEGER {2});
  g[2] := L (ARRAY OF INTEGER {0});
  g[3] := L (ARRAY OF INTEGER {1, 2, 4});
  g[4] := L (ARRAY OF INTEGER {3, 5});
  g[5] := L (ARRAY OF INTEGER {2, 6});
  g[6] := L (ARRAY OF INTEGER {5});
  g[7] := L (ARRAY OF INTEGER {4, 6, 7});
  Show (g);

  (* a chain and a ring of 5 *)
  g := NEW (Adj, 8);
  g[0] := L (ARRAY OF INTEGER {1});
  g[1] := L (ARRAY OF INTEGER {2});
  g[2] := L (ARRAY OF INTEGER {3});
  g[3] := L (ARRAY OF INTEGER {4});
  g[4] := L (ARRAY OF INTEGER {5});
  g[5] := L (ARRAY OF INTEGER {6});
  g[6] := L (ARRAY OF INTEGER {7});
  g[7] := L (ARRAY OF INTEGER {3});
  Show (g)
END Kosaraju.
