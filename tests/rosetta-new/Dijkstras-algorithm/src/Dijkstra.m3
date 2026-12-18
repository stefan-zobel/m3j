(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Dijkstra's algorithm:
   https://rosettacode.org/wiki/Dijkstra%27s_algorithm *)

MODULE Dijkstra EXPORTS Main;

IMPORT IO, Fmt, Text;

(* The graph is a list of edges per vertex; the vertices still to settle
   are in a binary heap ordered by their distance, with the place of every
   vertex in the heap, so that a shorter distance moves it up. *)

CONST Infinity = LAST (INTEGER);

TYPE
  Edge = RECORD to, cost: INTEGER END;
  Vertex = RECORD
    name: TEXT;
    edges: REF ARRAY OF Edge := NIL;
    nEdges := 0;
  END;
  Graph = REF ARRAY OF Vertex;

PROCEDURE AddEdge (g: Graph; from, to, cost: INTEGER) =
  VAR bigger: REF ARRAY OF Edge;
  BEGIN
    WITH v = g[from] DO
      IF v.edges = NIL THEN
        v.edges := NEW (REF ARRAY OF Edge, 4)
      ELSIF v.nEdges = NUMBER (v.edges^) THEN
        bigger := NEW (REF ARRAY OF Edge, 2 * v.nEdges);
        SUBARRAY (bigger^, 0, v.nEdges) := v.edges^;
        v.edges := bigger
      END;
      v.edges[v.nEdges] := Edge {to, cost};
      INC (v.nEdges)
    END
  END AddEdge;

TYPE
  Heap = RECORD
    item: REF ARRAY OF INTEGER;     (* vertices *)
    place: REF ARRAY OF INTEGER;    (* where a vertex is, -1 if not there *)
    size := 0;
  END;

PROCEDURE Swap (VAR h: Heap; i, j: INTEGER) =
  VAR t := h.item[i];
  BEGIN
    h.item[i] := h.item[j];
    h.item[j] := t;
    h.place[h.item[i]] := i;
    h.place[h.item[j]] := j
  END Swap;

PROCEDURE Up (VAR h: Heap; READONLY dist: ARRAY OF INTEGER; i: INTEGER) =
  BEGIN
    WHILE i > 0 AND dist[h.item[(i - 1) DIV 2]] > dist[h.item[i]] DO
      Swap (h, i, (i - 1) DIV 2);
      i := (i - 1) DIV 2
    END
  END Up;

PROCEDURE Down (VAR h: Heap; READONLY dist: ARRAY OF INTEGER; i: INTEGER) =
  VAR c: INTEGER;
  BEGIN
    LOOP
      c := 2 * i + 1;
      IF c >= h.size THEN EXIT END;
      IF c + 1 < h.size AND dist[h.item[c + 1]] < dist[h.item[c]] THEN INC (c) END;
      IF dist[h.item[i]] <= dist[h.item[c]] THEN EXIT END;
      Swap (h, i, c);
      i := c
    END
  END Down;

(* The distances from source and the previous vertex on a shortest path. *)
PROCEDURE ShortestPaths (g: Graph; source: INTEGER;
                         VAR dist, prev: ARRAY OF INTEGER) =
  VAR h: Heap; u, v, d: INTEGER;
  BEGIN
    h.item := NEW (REF ARRAY OF INTEGER, NUMBER (g^));
    h.place := NEW (REF ARRAY OF INTEGER, NUMBER (g^));
    FOR i := 0 TO LAST (g^) DO
      dist[i] := Infinity;
      prev[i] := -1;
      h.item[i] := i;
      h.place[i] := i
    END;
    h.size := NUMBER (g^);
    dist[source] := 0;
    Up (h, dist, h.place[source]);
    WHILE h.size > 0 AND dist[h.item[0]] # Infinity DO
      u := h.item[0];
      Swap (h, 0, h.size - 1);
      DEC (h.size);
      h.place[u] := -1;
      Down (h, dist, 0);
      FOR e := 0 TO g[u].nEdges - 1 DO
        v := g[u].edges[e].to;
        d := dist[u] + g[u].edges[e].cost;
        IF h.place[v] >= 0 AND d < dist[v] THEN
          dist[v] := d;
          prev[v] := u;
          Up (h, dist, h.place[v])
        END
      END
    END
  END ShortestPaths;

PROCEDURE Path (g: Graph; READONLY prev: ARRAY OF INTEGER; v: INTEGER): TEXT =
  BEGIN
    IF prev[v] = -1 THEN RETURN g[v].name END;
    RETURN Path (g, prev, prev[v]) & " -> " & g[v].name
  END Path;

PROCEDURE Index (g: Graph; name: TEXT): INTEGER =
  BEGIN
    FOR i := 0 TO LAST (g^) DO
      IF Text.Equal (g[i].name, name) THEN RETURN i END
    END;
    RETURN -1
  END Index;

PROCEDURE Report (g: Graph; from: TEXT; READONLY targets: ARRAY OF TEXT) =
  VAR
    dist := NEW (REF ARRAY OF INTEGER, NUMBER (g^));
    prev := NEW (REF ARRAY OF INTEGER, NUMBER (g^));
    t: INTEGER;
  BEGIN
    ShortestPaths (g, Index (g, from), dist^, prev^);
    FOR i := 0 TO LAST (targets) DO
      t := Index (g, targets[i]);
      IO.Put ("  " & from & " to " & targets[i] & ": ");
      IF dist[t] = Infinity THEN
        IO.Put ("no path\n")
      ELSE
        IO.Put (Path (g, prev^, t) & " (" & Fmt.Int (dist[t]) & ")\n")
      END
    END
  END Report;

CONST
  Names = ARRAY OF TEXT {"a", "b", "c", "d", "e", "f"};

VAR
  g := NEW (Graph, NUMBER (Names));
  big: Graph;
  seed := 42;
  dist, prev: REF ARRAY OF INTEGER;
  sum, reached: INTEGER;

PROCEDURE Rand (n: INTEGER): INTEGER =
  BEGIN
    seed := (seed * 1103515245 + 12345) MOD 2147483648;
    RETURN seed DIV 65536 MOD n
  END Rand;

BEGIN
  FOR i := 0 TO LAST (Names) DO g[i].name := Names[i] END;
  AddEdge (g, 0, 1, 7);  AddEdge (g, 0, 2, 9);  AddEdge (g, 0, 5, 14);
  AddEdge (g, 1, 2, 10); AddEdge (g, 1, 3, 15); AddEdge (g, 2, 3, 11);
  AddEdge (g, 2, 5, 2);  AddEdge (g, 3, 4, 6);  AddEdge (g, 4, 5, 9);

  IO.Put ("Directed graph of the task:\n");
  Report (g, "a", ARRAY OF TEXT {"e", "f", "b", "a"});
  Report (g, "e", ARRAY OF TEXT {"a"});
  Report (g, "c", ARRAY OF TEXT {"e", "f"});

  (* a bigger random graph, checked against Bellman-Ford *)
  big := NEW (Graph, 2000);
  FOR i := 0 TO LAST (big^) DO big[i].name := Fmt.Int (i) END;
  FOR i := 1 TO 10000 DO AddEdge (big, Rand (2000), Rand (2000), 1 + Rand (100)) END;
  dist := NEW (REF ARRAY OF INTEGER, 2000);
  prev := NEW (REF ARRAY OF INTEGER, 2000);
  ShortestPaths (big, 0, dist^, prev^);
  sum := 0;
  reached := 0;
  FOR i := 0 TO 1999 DO
    IF dist[i] # Infinity THEN INC (sum, dist[i]); INC (reached) END
  END;
  IO.Put ("\nRandom graph of 2000 vertices and 10000 edges, from 0:\n");
  IO.Put ("  " & Fmt.Int (reached) & " vertices reached, sum of distances "
            & Fmt.Int (sum) & "\n  shortest path to 1999: ");
  IF dist[1999] = Infinity THEN IO.Put ("none\n")
  ELSE IO.Put (Path (big, prev^, 1999) & " (" & Fmt.Int (dist[1999]) & ")\n")
  END;

  (* Bellman-Ford for a check *)
  VAR bf := NEW (REF ARRAY OF INTEGER, 2000); changed := TRUE; d: INTEGER;
      same := TRUE;
  BEGIN
    FOR i := 0 TO 1999 DO bf[i] := Infinity END;
    bf[0] := 0;
    WHILE changed DO
      changed := FALSE;
      FOR u := 0 TO 1999 DO
        IF bf[u] # Infinity THEN
          FOR e := 0 TO big[u].nEdges - 1 DO
            d := bf[u] + big[u].edges[e].cost;
            IF d < bf[big[u].edges[e].to] THEN
              bf[big[u].edges[e].to] := d;
              changed := TRUE
            END
          END
        END
      END
    END;
    FOR i := 0 TO 1999 DO
      IF bf[i] # dist[i] THEN same := FALSE END
    END;
    IO.Put ("  the same distances as by Bellman-Ford: " & Fmt.Bool (same) & "\n")
  END
END Dijkstra.
