(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Graph colouring: https://rosettacode.org/wiki/Graph_colouring *)

MODULE GraphColouring EXPORTS Main;

IMPORT IO, Fmt, Text, Scan, Lex, FloatMode;

(* The graphs are given as in the task: "a-b" is an edge, a single number a
   node without edges. The colouring is greedy, in the order of Welsh and
   Powell: the nodes of the most edges first, each with the least colour
   that none of its neighbours has. Then the colouring is checked. *)

CONST MaxNode = 20;

TYPE
  Node = [0 .. MaxNode];
  Nodes = SET OF Node;
  Graph = RECORD
    nodes: Nodes;
    adj: ARRAY Node OF Nodes;
    edges: CARDINAL;
    text: TEXT;
  END;

PROCEDURE Parse (t: TEXT): Graph =
  VAR g: Graph; i := 0; j, dash, a, b: INTEGER; word: TEXT; n := Text.Length (t);
  BEGIN
    g.nodes := Nodes {};
    g.edges := 0;
    g.text := t;
    FOR v := FIRST (Node) TO LAST (Node) DO g.adj[v] := Nodes {} END;
    WHILE i < n DO
      WHILE i < n AND Text.GetChar (t, i) = ' ' DO INC (i) END;
      j := i;
      WHILE j < n AND Text.GetChar (t, j) # ' ' DO INC (j) END;
      IF j > i THEN
        word := Text.Sub (t, i, j - i);
        TRY
          dash := Text.FindChar (word, '-');
          IF dash < 0 THEN
            g.nodes := g.nodes + Nodes {Scan.Int (word)}
          ELSE
            a := Scan.Int (Text.Sub (word, 0, dash));
            b := Scan.Int (Text.Sub (word, dash + 1));
            g.nodes := g.nodes + Nodes {a, b};
            IF NOT b IN g.adj[a] THEN INC (g.edges) END;
            g.adj[a] := g.adj[a] + Nodes {b};
            g.adj[b] := g.adj[b] + Nodes {a}
          END
        EXCEPT
          Lex.Error, FloatMode.Trap => IO.Put ("bad word: " & word & "\n")
        END
      END;
      i := j
    END;
    RETURN g
  END Parse;

PROCEDURE Degree (READONLY g: Graph; v: Node): CARDINAL =
  VAR d := 0;
  BEGIN
    FOR u := FIRST (Node) TO LAST (Node) DO
      IF u IN g.adj[v] THEN INC (d) END
    END;
    RETURN d
  END Degree;

CONST Colours = ARRAY OF TEXT {"red", "green", "blue", "yellow", "cyan",
                                 "magenta", "white", "black"};

PROCEDURE Colour (READONLY g: Graph) =
  VAR
    order: ARRAY [0 .. MaxNode] OF Node;
    n := 0;
    colour: ARRAY Node OF INTEGER;
    used: SET OF [0 .. 15];
    c, x, j, maxColour := 0;
    ok := TRUE;
  BEGIN
    FOR v := FIRST (Node) TO LAST (Node) DO
      colour[v] := -1;
      IF v IN g.nodes THEN order[n] := v; INC (n) END
    END;
    (* the most edges first; equal degrees by number (insertion sort is stable) *)
    FOR i := 1 TO n - 1 DO
      x := order[i];
      j := i;
      WHILE j > 0 AND Degree (g, order[j - 1]) < Degree (g, x) DO
        order[j] := order[j - 1];
        DEC (j)
      END;
      order[j] := x
    END;
    FOR i := 0 TO n - 1 DO
      WITH v = order[i] DO
        used := SET OF [0 .. 15] {};
        FOR u := FIRST (Node) TO LAST (Node) DO
          IF u IN g.adj[v] AND colour[u] >= 0 THEN used := used + SET OF [0 .. 15] {colour[u]} END
        END;
        c := 0;
        WHILE c IN used DO INC (c) END;
        colour[v] := c;
        maxColour := MAX (maxColour, c)
      END
    END;
    FOR v := FIRST (Node) TO LAST (Node) DO
      FOR u := FIRST (Node) TO LAST (Node) DO
        IF u IN g.adj[v] AND colour[u] = colour[v] THEN ok := FALSE END
      END
    END;

    IO.Put ("graph: " & g.text & "\n");
    IO.Put ("  nodes " & Fmt.Int (n) & ", edges " & Fmt.Int (g.edges)
              & ", colours " & Fmt.Int (maxColour + 1) & ", valid: " & Fmt.Bool (ok) & "\n");
    IO.Put ("  ");
    FOR v := FIRST (Node) TO LAST (Node) DO
      IF v IN g.nodes THEN IO.Put (" " & Fmt.Int (v) & ":" & Colours[colour[v]]) END
    END;
    IO.Put ("\n")
  END Colour;

BEGIN
  Colour (Parse ("0-1 1-2 2-0 3"));
  Colour (Parse ("1-6 1-7 1-8 2-5 2-7 2-8 3-5 3-6 3-8 4-5 4-6 4-7"));
  Colour (Parse ("1-4 1-6 1-8 3-2 3-6 3-8 5-2 5-4 5-8 7-2 7-4 7-6"));
  Colour (Parse ("1-6 7-1 8-1 5-2 2-7 2-8 3-5 6-3 3-8 4-5 4-6 4-7"));
  (* the Petersen graph needs three colours *)
  Colour (Parse ("0-1 1-2 2-3 3-4 4-0 0-5 1-6 2-7 3-8 4-9 5-7 7-9 9-6 6-8 8-5"))
END GraphColouring.
