(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Boruvka algorithm:
   https://rosettacode.org/wiki/Bor%C5%AFvka_algorithm *)

MODULE Boruvka EXPORTS Main;

IMPORT IO, Fmt;

(* Boruvka's algorithm builds a minimum spanning forest in rounds: in every
   round each component picks its cheapest edge to another component, and
   all these edges are added. Equal weights are told apart by the number of
   the edge, so that no cycle can form. The components are kept by
   union-find. The weight is compared with that of Kruskal's algorithm. *)

TYPE
  Edge = RECORD u, v, w: INTEGER END;
  Edges = REF ARRAY OF Edge;

  UnionFind = REF ARRAY OF INTEGER;

PROCEDURE NewUF (n: CARDINAL): UnionFind =
  VAR uf := NEW (UnionFind, n);
  BEGIN
    FOR i := 0 TO n - 1 DO uf[i] := i END;
    RETURN uf
  END NewUF;

PROCEDURE Find (uf: UnionFind; x: INTEGER): INTEGER =
  BEGIN
    WHILE uf[x] # x DO
      uf[x] := uf[uf[x]];
      x := uf[x]
    END;
    RETURN x
  END Find;

(* Whether edge a is cheaper than edge b (b = -1: no edge yet). *)
PROCEDURE Cheaper (e: Edges; a, b: INTEGER): BOOLEAN =
  BEGIN
    RETURN b = -1 OR e[a].w < e[b].w OR e[a].w = e[b].w AND a < b
  END Cheaper;

PROCEDURE MST (n: CARDINAL; e: Edges; VAR chosen: ARRAY OF BOOLEAN;
               show: BOOLEAN): INTEGER =
  VAR
    uf := NewUF (n);
    cheapest := NEW (REF ARRAY OF INTEGER, n);
    components := n;
    total := 0;
    round := 0;
    progress := TRUE;
    a, b: INTEGER;
  BEGIN
    FOR i := 0 TO LAST (e^) DO chosen[i] := FALSE END;
    WHILE components > 1 AND progress DO
      INC (round);
      FOR i := 0 TO n - 1 DO cheapest[i] := -1 END;
      FOR i := 0 TO LAST (e^) DO
        a := Find (uf, e[i].u);
        b := Find (uf, e[i].v);
        IF a # b THEN
          IF Cheaper (e, i, cheapest[a]) THEN cheapest[a] := i END;
          IF Cheaper (e, i, cheapest[b]) THEN cheapest[b] := i END
        END
      END;
      progress := FALSE;
      FOR c := 0 TO n - 1 DO
        WITH i = cheapest[c] DO
          IF i # -1 THEN
            a := Find (uf, e[i].u);
            b := Find (uf, e[i].v);
            IF a # b THEN
              uf[a] := b;
              chosen[i] := TRUE;
              INC (total, e[i].w);
              DEC (components);
              progress := TRUE
            END
          END
        END
      END;
      IF show THEN
        IO.Put ("  after round " & Fmt.Int (round) & ": " & Fmt.Int (components)
                  & " component");
        IF components # 1 THEN IO.Put ("s") END;
        IO.Put ("\n")
      END
    END;
    RETURN total
  END MST;

PROCEDURE Kruskal (n: CARDINAL; e: Edges): INTEGER =
  VAR order := NEW (REF ARRAY OF INTEGER, NUMBER (e^)); uf := NewUF (n);
      total := 0; x, j: INTEGER;
  BEGIN
    FOR i := 0 TO LAST (order^) DO order[i] := i END;
    FOR i := 1 TO LAST (order^) DO      (* insertion sort by weight *)
      x := order[i];
      j := i;
      WHILE j > 0 AND e[order[j - 1]].w > e[x].w DO
        order[j] := order[j - 1];
        DEC (j)
      END;
      order[j] := x
    END;
    FOR k := 0 TO LAST (order^) DO
      WITH i = order[k], a = Find (uf, e[i].u), b = Find (uf, e[i].v) DO
        IF a # b THEN uf[a] := b; INC (total, e[i].w) END
      END
    END;
    RETURN total
  END Kruskal;

CONST
  Names = ARRAY OF CHAR {'A', 'B', 'C', 'D', 'E', 'F', 'G'};

VAR
  wiki := NEW (Edges, 11);
  chosen: REF ARRAY OF BOOLEAN;
  total: INTEGER;
  big: Edges;
  seed := 99;

PROCEDURE Rand (n: INTEGER): INTEGER =
  BEGIN
    seed := (seed * 1103515245 + 12345) MOD 2147483648;
    RETURN seed DIV 65536 MOD n
  END Rand;

BEGIN
  wiki^ := ARRAY OF Edge {
    Edge {0, 1, 7}, Edge {0, 3, 5}, Edge {1, 2, 8}, Edge {1, 3, 9},
    Edge {1, 4, 7}, Edge {2, 4, 5}, Edge {3, 4, 15}, Edge {3, 5, 6},
    Edge {4, 5, 8}, Edge {4, 6, 9}, Edge {5, 6, 11}};
  chosen := NEW (REF ARRAY OF BOOLEAN, NUMBER (wiki^));
  IO.Put ("The graph of Wikipedia (A to G):\n");
  total := MST (7, wiki, chosen^, TRUE);
  IO.Put ("  edges:");
  FOR i := 0 TO LAST (wiki^) DO
    IF chosen[i] THEN
      IO.Put (" " & Fmt.Char (Names[wiki[i].u]) & Fmt.Char (Names[wiki[i].v])
                & "(" & Fmt.Int (wiki[i].w) & ")")
    END
  END;
  IO.Put ("\n  weight " & Fmt.Int (total) & ", by Kruskal "
            & Fmt.Int (Kruskal (7, wiki)) & "\n");

  big := NEW (Edges, 5000);
  FOR i := 0 TO LAST (big^) DO
    big[i] := Edge {Rand (1000), Rand (1000), 1 + Rand (50)}
  END;
  chosen := NEW (REF ARRAY OF BOOLEAN, NUMBER (big^));
  IO.Put ("A random graph of 1000 vertices and 5000 edges:\n");
  total := MST (1000, big, chosen^, TRUE);
  IO.Put ("  weight " & Fmt.Int (total) & ", by Kruskal "
            & Fmt.Int (Kruskal (1000, big)) & "\n")
END Boruvka.
