(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Bron-Kerbosch algorithm:
   https://rosettacode.org/wiki/Bron%E2%80%93Kerbosch_algorithm *)

MODULE BronKerbosch EXPORTS Main;

IMPORT IO, Fmt, Text;

(* The maximal cliques of an undirected graph, by the Bron-Kerbosch
   algorithm with a pivot: R is the clique so far, P the vertices that can
   extend it, X those that could too but whose cliques were found before.
   The vertices of a graph are at most 64, the sets are built in. *)

TYPE
  Vertex = [0 .. 63];
  Set = SET OF Vertex;

  Graph = RECORD
    n: CARDINAL;
    names: REF ARRAY OF TEXT;
    adj: ARRAY Vertex OF Set;
  END;

VAR found: CARDINAL;

PROCEDURE Count (s: Set): CARDINAL =
  VAR c := 0;
  BEGIN
    FOR v := FIRST (Vertex) TO LAST (Vertex) DO
      IF v IN s THEN INC (c) END
    END;
    RETURN c
  END Count;

PROCEDURE Report (READONLY g: Graph; r: Set) =
  VAR first := TRUE;
  BEGIN
    IO.Put ("  {");
    FOR v := 0 TO g.n - 1 DO
      IF v IN r THEN
        IF NOT first THEN IO.Put (", ") END;
        IO.Put (g.names[v]);
        first := FALSE
      END
    END;
    IO.Put ("}\n");
    INC (found)
  END Report;

PROCEDURE Search (READONLY g: Graph; r, p, x: Set) =
  VAR pivot := -1; best := -1;
  BEGIN
    IF p = Set {} THEN
      IF x = Set {} THEN Report (g, r) END;
      RETURN
    END;
    (* the pivot: the vertex of P + X with the most neighbours in P *)
    FOR u := 0 TO g.n - 1 DO
      IF u IN p + x THEN
        WITH c = Count (p * g.adj[u]) DO
          IF c > best THEN best := c; pivot := u END
        END
      END
    END;
    FOR v := 0 TO g.n - 1 DO
      IF v IN p - g.adj[pivot] THEN
        Search (g, r + Set {v}, p * g.adj[v], x * g.adj[v]);
        p := p - Set {v};
        x := x + Set {v}
      END
    END
  END Search;

PROCEDURE Make (READONLY names: ARRAY OF TEXT; READONLY edges: ARRAY OF TEXT): Graph =
  VAR g: Graph; a, b: INTEGER;

  PROCEDURE Find (name: TEXT): INTEGER =
    BEGIN
      FOR i := 0 TO LAST (names) DO
        IF Text.Equal (names[i], name) THEN RETURN i END
      END;
      <*ASSERT FALSE*>
    END Find;

  BEGIN
    g.n := NUMBER (names);
    g.names := NEW (REF ARRAY OF TEXT, g.n);
    g.names^ := names;
    FOR v := FIRST (Vertex) TO LAST (Vertex) DO g.adj[v] := Set {} END;
    FOR i := 0 TO LAST (edges) DO
      (* an edge is written "a-b" *)
      WITH dash = Text.FindChar (edges[i], '-') DO
        a := Find (Text.Sub (edges[i], 0, dash));
        b := Find (Text.Sub (edges[i], dash + 1))
      END;
      g.adj[a] := g.adj[a] + Set {b};
      g.adj[b] := g.adj[b] + Set {a}
    END;
    RETURN g
  END Make;

PROCEDURE Cliques (title: TEXT; READONLY g: Graph) =
  BEGIN
    IO.Put (title & "\n");
    found := 0;
    Search (g, Set {}, Set {0 .. g.n - 1}, Set {});
    IO.Put ("  " & Fmt.Int (found) & " maximal cliques\n")
  END Cliques;

VAR
  ring: Graph;

BEGIN
  Cliques ("The graph of the task:",
           Make (ARRAY OF TEXT {"a", "b", "c", "d", "e", "f"},
                 ARRAY OF TEXT {"a-b", "a-c", "b-c", "d-e", "d-f", "e-f"}));
  Cliques ("The graph of Wikipedia:",
           Make (ARRAY OF TEXT {"1", "2", "3", "4", "5", "6"},
                 ARRAY OF TEXT {"1-2", "1-5", "2-3", "2-5", "3-4", "4-5", "4-6"}));

  (* a ring of 12 where every vertex is joined to the next two: its
     maximal cliques are the triangles of three neighbours *)
  ring.n := 12;
  ring.names := NEW (REF ARRAY OF TEXT, 12);
  FOR v := FIRST (Vertex) TO LAST (Vertex) DO ring.adj[v] := Set {} END;
  FOR v := 0 TO 11 DO
    ring.names[v] := "v" & Fmt.Int (v);
    FOR d := 1 TO 2 DO
      ring.adj[v] := ring.adj[v] + Set {(v + d) MOD 12};
      ring.adj[(v + d) MOD 12] := ring.adj[(v + d) MOD 12] + Set {v}
    END
  END;
  Cliques ("A ring of 12, each vertex joined to the next two:", ring)
END BronKerbosch.
