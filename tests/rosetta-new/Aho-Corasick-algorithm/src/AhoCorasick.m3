(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Aho-Corasick algorithm:
   https://rosettacode.org/wiki/Aho%E2%80%93Corasick_algorithm *)

MODULE AhoCorasick EXPORTS Main;

IMPORT IO, Fmt, Text;

(* The automaton is a trie of the patterns with a failure link at every
   node, to the node of its longest proper suffix that is in the trie, and
   an output link to the nearest node on the failure links that ends a
   pattern. The links are made breadth first; the text is then read once,
   and every match is reported where it ends. *)

TYPE
  Node = RECORD
    next: ARRAY CHAR OF INTEGER;    (* -1: no edge *)
    fail: INTEGER;
    output: INTEGER;                (* the node of the next pattern by the links *)
    pattern: INTEGER;               (* the pattern ending here, or -1 *)
    depth: INTEGER;
  END;

  Automaton = RECORD
    nodes: REF ARRAY OF Node;
    size: CARDINAL;
    patterns: REF ARRAY OF TEXT;
  END;

PROCEDURE NewNode (VAR a: Automaton; depth: INTEGER): INTEGER =
  VAR bigger: REF ARRAY OF Node;
  BEGIN
    IF a.size = NUMBER (a.nodes^) THEN
      bigger := NEW (REF ARRAY OF Node, 2 * a.size);
      SUBARRAY (bigger^, 0, a.size) := a.nodes^;
      a.nodes := bigger
    END;
    WITH n = a.nodes[a.size] DO
      FOR c := FIRST (CHAR) TO LAST (CHAR) DO n.next[c] := -1 END;
      n.fail := 0;
      n.output := -1;
      n.pattern := -1;
      n.depth := depth
    END;
    INC (a.size);
    RETURN a.size - 1
  END NewNode;

PROCEDURE Build (READONLY patterns: ARRAY OF TEXT): Automaton =
  VAR
    a: Automaton;
    queue: REF ARRAY OF INTEGER;
    head, tail := 0;
    cur, nxt, f: INTEGER;
    c: CHAR;
  BEGIN
    a.nodes := NEW (REF ARRAY OF Node, 16);
    a.size := 0;
    a.patterns := NEW (REF ARRAY OF TEXT, NUMBER (patterns));
    a.patterns^ := patterns;
    EVAL NewNode (a, 0);
    FOR p := 0 TO LAST (patterns) DO
      cur := 0;
      FOR i := 0 TO Text.Length (patterns[p]) - 1 DO
        c := Text.GetChar (patterns[p], i);
        IF a.nodes[cur].next[c] = -1 THEN
          nxt := NewNode (a, i + 1);
          a.nodes[cur].next[c] := nxt
        END;
        cur := a.nodes[cur].next[c]
      END;
      a.nodes[cur].pattern := p
    END;
    queue := NEW (REF ARRAY OF INTEGER, a.size);
    FOR ch := FIRST (CHAR) TO LAST (CHAR) DO
      nxt := a.nodes[0].next[ch];
      IF nxt # -1 THEN queue[tail] := nxt; INC (tail) END
    END;
    WHILE head < tail DO
      cur := queue[head];
      INC (head);
      FOR ch := FIRST (CHAR) TO LAST (CHAR) DO
        nxt := a.nodes[cur].next[ch];
        IF nxt # -1 THEN
          f := a.nodes[cur].fail;
          WHILE f # 0 AND a.nodes[f].next[ch] = -1 DO f := a.nodes[f].fail END;
          IF a.nodes[f].next[ch] # -1 AND a.nodes[f].next[ch] # nxt THEN
            f := a.nodes[f].next[ch]
          ELSE
            f := 0
          END;
          a.nodes[nxt].fail := f;
          IF a.nodes[f].pattern # -1 THEN
            a.nodes[nxt].output := f
          ELSE
            a.nodes[nxt].output := a.nodes[f].output
          END;
          queue[tail] := nxt;
          INC (tail)
        END
      END
    END;
    RETURN a
  END Build;

PROCEDURE Search (READONLY a: Automaton; text: TEXT) =
  VAR cur := 0; c: CHAR; m, count := 0;
  BEGIN
    IO.Put ("in \"" & text & "\":\n");
    FOR i := 0 TO Text.Length (text) - 1 DO
      c := Text.GetChar (text, i);
      WHILE cur # 0 AND a.nodes[cur].next[c] = -1 DO cur := a.nodes[cur].fail END;
      IF a.nodes[cur].next[c] # -1 THEN cur := a.nodes[cur].next[c] END;
      IF a.nodes[cur].pattern # -1 THEN m := cur ELSE m := a.nodes[cur].output END;
      WHILE m # -1 DO
        WITH len = a.nodes[m].depth DO
          IO.Put ("  \"" & a.patterns[a.nodes[m].pattern] & "\" at "
                    & Fmt.Int (i - len + 1) & " .. " & Fmt.Int (i) & "\n")
        END;
        INC (count);
        m := a.nodes[m].output
      END
    END;
    IO.Put ("  " & Fmt.Int (count) & " matches\n")
  END Search;

(* All matches by trying every pattern at every place, for a check. *)
PROCEDURE Naive (READONLY patterns: ARRAY OF TEXT; text: TEXT): CARDINAL =
  VAR count := 0; len: INTEGER;
  BEGIN
    FOR p := 0 TO LAST (patterns) DO
      len := Text.Length (patterns[p]);
      FOR i := 0 TO Text.Length (text) - len DO
        IF Text.Equal (Text.Sub (text, i, len), patterns[p]) THEN INC (count) END
      END
    END;
    RETURN count
  END Naive;

CONST
  Patterns = ARRAY OF TEXT {"a", "ab", "bab", "bc", "bca", "c", "caa"};
  Words = ARRAY OF TEXT {"he", "she", "his", "hers"};

BEGIN
  Search (Build (Patterns), "abccab");
  IO.Put ("  by trying every pattern: " & Fmt.Int (Naive (Patterns, "abccab")) & "\n");
  Search (Build (Words), "ahishers");
  IO.Put ("  by trying every pattern: " & Fmt.Int (Naive (Words, "ahishers")) & "\n")
END AhoCorasick.
