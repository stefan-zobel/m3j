(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Floyd-Warshall algorithm:
   https://rosettacode.org/wiki/Floyd-Warshall_algorithm *)

MODULE FloydWarshall EXPORTS Main;

IMPORT IO, Fmt;

(* The distances of all pairs of vertices, with the next vertex on a
   shortest path to rebuild the paths. The edges may have negative
   weights; a negative cycle shows as a negative distance of a vertex to
   itself. *)

CONST
  Infinity = LAST (INTEGER) DIV 2;

TYPE
  Edge = RECORD from, to, weight: INTEGER END;
  Matrix = REF ARRAY OF ARRAY OF INTEGER;

PROCEDURE Solve (n: CARDINAL; READONLY edges: ARRAY OF Edge;
                 VAR dist, next: Matrix) =
  BEGIN
    dist := NEW (Matrix, n + 1, n + 1);     (* vertices 1 .. n *)
    next := NEW (Matrix, n + 1, n + 1);
    FOR i := 1 TO n DO
      FOR j := 1 TO n DO
        IF i = j THEN dist[i, j] := 0 ELSE dist[i, j] := Infinity END;
        next[i, j] := 0
      END
    END;
    FOR e := 0 TO LAST (edges) DO
      WITH x = edges[e] DO
        dist[x.from, x.to] := x.weight;
        next[x.from, x.to] := x.to
      END
    END;
    FOR k := 1 TO n DO
      FOR i := 1 TO n DO
        IF dist[i, k] # Infinity THEN
          FOR j := 1 TO n DO
            IF dist[k, j] # Infinity AND dist[i, k] + dist[k, j] < dist[i, j] THEN
              dist[i, j] := dist[i, k] + dist[k, j];
              next[i, j] := next[i, k]
            END
          END
        END
      END
    END
  END Solve;

PROCEDURE Path (next: Matrix; i, j: INTEGER): TEXT =
  VAR s := Fmt.Int (i);
  BEGIN
    WHILE i # j DO
      i := next[i, j];
      s := s & " -> " & Fmt.Int (i)
    END;
    RETURN s
  END Path;

PROCEDURE Show (n: CARDINAL; READONLY edges: ARRAY OF Edge) =
  VAR dist, next: Matrix; negative := FALSE;
  BEGIN
    Solve (n, edges, dist, next);
    FOR i := 1 TO n DO
      IF dist[i, i] < 0 THEN negative := TRUE END
    END;
    IF negative THEN
      IO.Put ("the graph has a cycle of negative weight\n");
      RETURN
    END;
    IO.Put ("pair     dist    path\n");
    FOR i := 1 TO n DO
      FOR j := 1 TO n DO
        IF i # j THEN
          IO.Put (Fmt.Int (i) & " -> " & Fmt.Int (j) & "  ");
          IF dist[i, j] = Infinity THEN
            IO.Put ("   none\n")
          ELSE
            IO.Put (Fmt.Pad (Fmt.Int (dist[i, j]), 4) & "     "
                      & Path (next, i, j) & "\n")
          END
        END
      END
    END
  END Show;

BEGIN
  Show (4, ARRAY OF Edge {Edge {1, 3, -2}, Edge {3, 4, 2}, Edge {4, 2, -1},
                          Edge {2, 1, 4}, Edge {2, 3, 3}});
  IO.Put ("\n");
  Show (5, ARRAY OF Edge {Edge {1, 2, 3}, Edge {2, 3, 4}, Edge {1, 3, 8},
                          Edge {4, 5, 1}});
  IO.Put ("\n");
  Show (3, ARRAY OF Edge {Edge {1, 2, 1}, Edge {2, 3, -3}, Edge {3, 1, 1}})
END FloydWarshall.
