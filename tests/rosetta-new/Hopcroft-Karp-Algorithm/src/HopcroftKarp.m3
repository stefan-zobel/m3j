(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Hopcroft-Karp Algorithm:
   https://rosettacode.org/wiki/Hopcroft-Karp_Algorithm *)

MODULE HopcroftKarp EXPORTS Main;

IMPORT IO, Fmt;

(* A maximum matching of a bipartite graph: in every phase a breadth-first
   search from the free vertices on the left gives the layers of the
   shortest augmenting paths, and depth-first searches along these layers
   augment the matching by a set of such paths that share no vertex. The
   size is checked against the simple augmenting path algorithm of Kuhn. *)

CONST Nil = -1;

TYPE
  Ints = REF ARRAY OF INTEGER;
  Graph = RECORD
    left, right: CARDINAL;
    adj: REF ARRAY OF Ints;         (* the right neighbours of a left vertex *)
  END;

PROCEDURE MaxMatching (READONLY g: Graph; VAR pairL, pairR: Ints): CARDINAL =
  CONST Infinity = LAST (INTEGER);
  VAR
    dist := NEW (Ints, g.left);
    queue := NEW (Ints, g.left);
    matching := 0;
    found: INTEGER;

  PROCEDURE BFS (): BOOLEAN =
    VAR head := 0; tail := 0; u, w: INTEGER;
    BEGIN
      found := Infinity;
      FOR v := 0 TO g.left - 1 DO
        IF pairL[v] = Nil THEN
          dist[v] := 0;
          queue[tail] := v;
          INC (tail)
        ELSE
          dist[v] := Infinity
        END
      END;
      WHILE head < tail DO
        u := queue[head];
        INC (head);
        IF dist[u] < found THEN
          FOR k := 0 TO LAST (g.adj[u]^) DO
            w := pairR[g.adj[u][k]];
            IF w = Nil THEN
              IF found = Infinity THEN found := dist[u] + 1 END
            ELSIF dist[w] = Infinity THEN
              dist[w] := dist[u] + 1;
              queue[tail] := w;
              INC (tail)
            END
          END
        END
      END;
      RETURN found # Infinity
    END BFS;

  PROCEDURE DFS (u: INTEGER): BOOLEAN =
    VAR r, w: INTEGER;
    BEGIN
      FOR k := 0 TO LAST (g.adj[u]^) DO
        r := g.adj[u][k];
        w := pairR[r];
        IF w = Nil AND dist[u] + 1 = found
           OR w # Nil AND dist[w] = dist[u] + 1 AND DFS (w) THEN
          pairL[u] := r;
          pairR[r] := u;
          RETURN TRUE
        END
      END;
      dist[u] := Infinity;          (* no augmenting path from u in this phase *)
      RETURN FALSE
    END DFS;

  BEGIN
    pairL := NEW (Ints, g.left);
    pairR := NEW (Ints, g.right);
    FOR v := 0 TO g.left - 1 DO pairL[v] := Nil END;
    FOR v := 0 TO g.right - 1 DO pairR[v] := Nil END;
    WHILE BFS () DO
      FOR v := 0 TO g.left - 1 DO
        IF pairL[v] = Nil AND DFS (v) THEN INC (matching) END
      END
    END;
    RETURN matching
  END MaxMatching;

(* Kuhn's algorithm: one augmenting path at a time. *)
PROCEDURE Kuhn (READONLY g: Graph): CARDINAL =
  VAR
    pairR := NEW (Ints, g.right);
    seen := NEW (REF ARRAY OF BOOLEAN, g.right);
    count := 0;

  PROCEDURE Try (u: INTEGER): BOOLEAN =
    BEGIN
      FOR k := 0 TO LAST (g.adj[u]^) DO
        WITH r = g.adj[u][k] DO
          IF NOT seen[r] THEN
            seen[r] := TRUE;
            IF pairR[r] = Nil OR Try (pairR[r]) THEN
              pairR[r] := u;
              RETURN TRUE
            END
          END
        END
      END;
      RETURN FALSE
    END Try;

  BEGIN
    FOR r := 0 TO g.right - 1 DO pairR[r] := Nil END;
    FOR u := 0 TO g.left - 1 DO
      FOR r := 0 TO g.right - 1 DO seen[r] := FALSE END;
      IF Try (u) THEN INC (count) END
    END;
    RETURN count
  END Kuhn;

PROCEDURE L (READONLY a: ARRAY OF INTEGER): Ints =
  VAR r := NEW (Ints, NUMBER (a));
  BEGIN
    r^ := a;
    RETURN r
  END L;

CONST
  Workers = ARRAY OF TEXT {"Alice", "Bob", "Carol", "Dave", "Eve"};
  Jobs = ARRAY OF TEXT {"cook", "drive", "garden", "paint", "type"};

VAR
  g: Graph;
  pairL, pairR: Ints;
  n: CARDINAL;
  seed := 5;

PROCEDURE Rand (k: INTEGER): INTEGER =
  BEGIN
    seed := (seed * 1103515245 + 12345) MOD 2147483648;
    RETURN seed DIV 65536 MOD k
  END Rand;

BEGIN
  g.left := 5;
  g.right := 5;
  g.adj := NEW (REF ARRAY OF Ints, 5);
  g.adj[0] := L (ARRAY OF INTEGER {0, 1});      (* Alice: cook, drive *)
  g.adj[1] := L (ARRAY OF INTEGER {0});         (* Bob: cook *)
  g.adj[2] := L (ARRAY OF INTEGER {1, 2, 3});   (* Carol: drive, garden, paint *)
  g.adj[3] := L (ARRAY OF INTEGER {0, 4});      (* Dave: cook, type *)
  g.adj[4] := L (ARRAY OF INTEGER {3});         (* Eve: paint *)
  n := MaxMatching (g, pairL, pairR);
  IO.Put ("Workers and the jobs they can do: a matching of " & Fmt.Int (n)
            & " (Kuhn: " & Fmt.Int (Kuhn (g)) & ")\n");
  FOR v := 0 TO g.left - 1 DO
    IO.Put ("  " & Fmt.Pad (Workers[v], 6, ' ', Fmt.Align.Left));
    IF pairL[v] = Nil THEN IO.Put ("-\n") ELSE IO.Put (Jobs[pairL[v]] & "\n") END
  END;

  (* a random bipartite graph *)
  g.left := 2000;
  g.right := 2000;
  g.adj := NEW (REF ARRAY OF Ints, 2000);
  FOR v := 0 TO 1999 DO
    g.adj[v] := NEW (Ints, 1 + Rand (3));
    FOR k := 0 TO LAST (g.adj[v]^) DO g.adj[v][k] := Rand (2000) END
  END;
  n := MaxMatching (g, pairL, pairR);
  IO.Put ("A random graph of 2000 + 2000 vertices: a matching of "
            & Fmt.Int (n) & " (Kuhn: " & Fmt.Int (Kuhn (g)) & ")\n")
END HopcroftKarp.
