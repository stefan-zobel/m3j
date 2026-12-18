(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Johnson's algorithm:
   https://rosettacode.org/wiki/Johnson%27s_algorithm *)

MODULE Johnson EXPORTS Main;

IMPORT IO, Fmt;

(* Johnson's algorithm finds the shortest paths between all pairs of
   vertices of a sparse graph with negative edge weights (but no negative
   cycle): Bellman-Ford from a new vertex joined to every other by an edge
   of weight 0 gives a potential h; with the weights w(u,v) + h(u) - h(v),
   which are never negative, Dijkstra's algorithm runs from every vertex,
   and the distances are taken back by - h(u) + h(v). The results are
   compared with those of Floyd-Warshall. *)

CONST Infinity = LAST (INTEGER) DIV 4;

TYPE
  Edge = RECORD from, to, weight: INTEGER END;
  Edges = REF ARRAY OF Edge;
  Matrix = REF ARRAY OF ARRAY OF INTEGER;

EXCEPTION NegativeCycle;

PROCEDURE BellmanFord (n: CARDINAL; READONLY edges: ARRAY OF Edge;
                       VAR h: ARRAY OF INTEGER) RAISES {NegativeCycle} =
  VAR changed: BOOLEAN;
  BEGIN
    (* the new vertex n reaches every vertex by an edge of weight 0 *)
    FOR v := 0 TO n - 1 DO h[v] := 0 END;
    FOR round := 1 TO n DO
      changed := FALSE;
      FOR e := 0 TO LAST (edges) DO
        WITH x = edges[e] DO
          IF h[x.from] + x.weight < h[x.to] THEN
            h[x.to] := h[x.from] + x.weight;
            changed := TRUE
          END
        END
      END;
      IF NOT changed THEN RETURN END
    END;
    RAISE NegativeCycle
  END BellmanFord;

PROCEDURE Dijkstra (n: CARDINAL; READONLY edges: ARRAY OF Edge;
                    READONLY h: ARRAY OF INTEGER; s: INTEGER;
                    VAR dist: ARRAY OF INTEGER) =
  VAR done := NEW (REF ARRAY OF BOOLEAN, n); u, w: INTEGER;
  BEGIN
    FOR v := 0 TO n - 1 DO dist[v] := Infinity; done[v] := FALSE END;
    dist[s] := 0;
    LOOP
      u := -1;
      FOR v := 0 TO n - 1 DO
        IF NOT done[v] AND dist[v] # Infinity AND (u = -1 OR dist[v] < dist[u]) THEN
          u := v
        END
      END;
      IF u = -1 THEN EXIT END;
      done[u] := TRUE;
      FOR e := 0 TO LAST (edges) DO
        WITH x = edges[e] DO
          IF x.from = u THEN
            w := x.weight + h[x.from] - h[x.to];
            <*ASSERT w >= 0*>
            IF dist[u] + w < dist[x.to] THEN dist[x.to] := dist[u] + w END
          END
        END
      END
    END
  END Dijkstra;

PROCEDURE AllPairs (n: CARDINAL; READONLY edges: ARRAY OF Edge): Matrix
  RAISES {NegativeCycle} =
  VAR
    h := NEW (REF ARRAY OF INTEGER, n);
    dist := NEW (REF ARRAY OF INTEGER, n);
    m := NEW (Matrix, n, n);
  BEGIN
    BellmanFord (n, edges, h^);
    FOR s := 0 TO n - 1 DO
      Dijkstra (n, edges, h^, s, dist^);
      FOR t := 0 TO n - 1 DO
        IF dist[t] = Infinity THEN
          m[s, t] := Infinity
        ELSE
          m[s, t] := dist[t] - h[s] + h[t]
        END
      END
    END;
    RETURN m
  END AllPairs;

PROCEDURE FloydWarshall (n: CARDINAL; READONLY edges: ARRAY OF Edge): Matrix =
  VAR m := NEW (Matrix, n, n);
  BEGIN
    FOR i := 0 TO n - 1 DO
      FOR j := 0 TO n - 1 DO
        IF i = j THEN m[i, j] := 0 ELSE m[i, j] := Infinity END
      END
    END;
    FOR e := 0 TO LAST (edges) DO
      WITH x = edges[e] DO m[x.from, x.to] := MIN (m[x.from, x.to], x.weight) END
    END;
    FOR k := 0 TO n - 1 DO
      FOR i := 0 TO n - 1 DO
        FOR j := 0 TO n - 1 DO
          IF m[i, k] # Infinity AND m[k, j] # Infinity
             AND m[i, k] + m[k, j] < m[i, j] THEN
            m[i, j] := m[i, k] + m[k, j]
          END
        END
      END
    END;
    RETURN m
  END FloydWarshall;

PROCEDURE Print (m: Matrix) =
  BEGIN
    IO.Put ("      ");
    FOR j := 0 TO LAST (m[0]) DO IO.Put (Fmt.Pad (Fmt.Int (j), 5)) END;
    IO.Put ("\n");
    FOR i := 0 TO LAST (m^) DO
      IO.Put (Fmt.Pad (Fmt.Int (i), 4) & ": ");
      FOR j := 0 TO LAST (m[0]) DO
        IF m[i, j] = Infinity THEN IO.Put ("    -")
        ELSE IO.Put (Fmt.Pad (Fmt.Int (m[i, j]), 5))
        END
      END;
      IO.Put ("\n")
    END
  END Print;

PROCEDURE Solve (title: TEXT; n: CARDINAL; READONLY edges: ARRAY OF Edge;
                 show: BOOLEAN) =
  VAR m: Matrix;
  BEGIN
    IO.Put (title & "\n");
    TRY
      m := AllPairs (n, edges);
      IF show THEN Print (m) END;
      IO.Put ("  the same as by Floyd-Warshall: "
                & Fmt.Bool (m^ = FloydWarshall (n, edges)^) & "\n")
    EXCEPT
      NegativeCycle => IO.Put ("  the graph has a cycle of negative weight\n")
    END
  END Solve;

VAR
  seed := 2026;
  big: Edges;

PROCEDURE Rand (n: INTEGER): INTEGER =
  BEGIN
    seed := (seed * 1103515245 + 12345) MOD 2147483648;
    RETURN seed DIV 65536 MOD n
  END Rand;

BEGIN
  Solve ("Distances of the graph of Wikipedia (vertices 0 to 3):", 4,
         ARRAY OF Edge {Edge {0, 2, -2}, Edge {2, 3, 2}, Edge {3, 1, -1},
                        Edge {1, 0, 4}, Edge {1, 2, 3}}, TRUE);
  Solve ("A graph with a negative cycle:", 3,
         ARRAY OF Edge {Edge {0, 1, 1}, Edge {1, 2, -3}, Edge {2, 0, 1}}, TRUE);

  (* a random graph with negative weights on the edges that go forward
     (i < j) only: a cycle needs an edge back, heavier than 59 edges
     forward can take away, so that there is no negative cycle *)
  big := NEW (Edges, 600);
  FOR e := 0 TO LAST (big^) DO
    WITH x = big[e] DO
      x.from := Rand (60);
      x.to := Rand (60);
      IF x.from < x.to THEN x.weight := Rand (40) - 15 ELSE x.weight := 900 + Rand (100) END
    END
  END;
  Solve ("A random graph of 60 vertices and 600 edges:", 60, big^, FALSE)
END Johnson.
