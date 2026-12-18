(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Ukkonen's suffix tree construction:
   https://rosettacode.org/wiki/Ukkonen%E2%80%99s_suffix_tree_construction *)

MODULE Ukkonen EXPORTS Main;

IMPORT IO, Fmt, Text, TextSeq;

(* A suffix tree built in linear time by Ukkonen's algorithm, used to find
   the longest repeated substrings of the digits of pi. The children of a
   node are a list (first child, next sibling); an edge is a range of the
   text, and the end of every leaf is the end of the text so far. *)

CONST
  Root = 0;
  Leaf = -1;   (* the end of an edge that leads to a leaf *)

TYPE
  Ints = REF ARRAY OF INTEGER;

  Tree = OBJECT
    s: REF ARRAY OF CHAR;   (* the text, ending with a unique character *)
    start, end, link, child, sibling: Ints;
    size := 0;
    leafEnd := 0;
  END;

PROCEDURE Grow (VAR a: Ints) =
  VAR b := NEW (Ints, 2 * NUMBER (a^));
  BEGIN
    SUBARRAY (b^, 0, NUMBER (a^)) := a^;
    a := b
  END Grow;

PROCEDURE NewNode (t: Tree; start, end: INTEGER): INTEGER =
  BEGIN
    IF t.size = NUMBER (t.start^) THEN
      Grow (t.start); Grow (t.end); Grow (t.link); Grow (t.child);
      Grow (t.sibling)
    END;
    t.start[t.size] := start;
    t.end[t.size] := end;
    t.link[t.size] := Root;
    t.child[t.size] := -1;
    t.sibling[t.size] := -1;
    INC (t.size);
    RETURN t.size - 1
  END NewNode;

PROCEDURE EdgeEnd (t: Tree; n: INTEGER): INTEGER =
  BEGIN
    IF t.end[n] = Leaf THEN RETURN t.leafEnd ELSE RETURN t.end[n] END
  END EdgeEnd;

PROCEDURE EdgeLength (t: Tree; n: INTEGER): INTEGER =
  BEGIN
    RETURN EdgeEnd (t, n) - t.start[n] + 1
  END EdgeLength;

PROCEDURE Child (t: Tree; n: INTEGER; c: CHAR): INTEGER =
  VAR k := t.child[n];
  BEGIN
    WHILE k # -1 AND t.s[t.start[k]] # c DO k := t.sibling[k] END;
    RETURN k
  END Child;

PROCEDURE AddChild (t: Tree; n, k: INTEGER) =
  BEGIN
    t.sibling[k] := t.child[n];
    t.child[n] := k
  END AddChild;

PROCEDURE ReplaceChild (t: Tree; n, old, new: INTEGER) =
  VAR k := t.child[n];
  BEGIN
    t.sibling[new] := t.sibling[old];
    IF k = old THEN
      t.child[n] := new
    ELSE
      WHILE t.sibling[k] # old DO k := t.sibling[k] END;
      t.sibling[k] := new
    END
  END ReplaceChild;

PROCEDURE Build (READONLY text: ARRAY OF CHAR): Tree =
  VAR
    t := NEW (Tree);
    n := NUMBER (text);
    activeNode := Root;
    activeEdge := 0;
    activeLength := 0;
    remainder := 0;
    lastNew, next, split: INTEGER;
    c: CHAR;
  BEGIN
    t.s := NEW (REF ARRAY OF CHAR, n);
    t.s^ := text;
    t.start := NEW (Ints, 2 * n + 2);
    t.end := NEW (Ints, 2 * n + 2);
    t.link := NEW (Ints, 2 * n + 2);
    t.child := NEW (Ints, 2 * n + 2);
    t.sibling := NEW (Ints, 2 * n + 2);
    EVAL NewNode (t, -1, -1);
    FOR i := 0 TO n - 1 DO
      c := text[i];
      t.leafEnd := i;
      INC (remainder);
      lastNew := -1;
      WHILE remainder > 0 DO
        LOOP
          IF activeLength = 0 THEN activeEdge := i END;
          next := Child (t, activeNode, text[activeEdge]);
          IF next = -1 OR activeLength < EdgeLength (t, next) THEN EXIT END;
          (* walk down the edge and go on from its end *)
          INC (activeEdge, EdgeLength (t, next));
          DEC (activeLength, EdgeLength (t, next));
          activeNode := next
        END;
        IF next = -1 THEN
          AddChild (t, activeNode, NewNode (t, i, Leaf));
          IF lastNew # -1 THEN t.link[lastNew] := activeNode; lastNew := -1 END
        ELSIF text[t.start[next] + activeLength] = c THEN
          (* the suffix is already in the tree: the rest of this phase too *)
          IF lastNew # -1 AND activeNode # Root THEN
            t.link[lastNew] := activeNode;
            lastNew := -1
          END;
          INC (activeLength);
          EXIT
        ELSE
          split := NewNode (t, t.start[next], t.start[next] + activeLength - 1);
          ReplaceChild (t, activeNode, next, split);
          AddChild (t, split, NewNode (t, i, Leaf));
          INC (t.start[next], activeLength);
          AddChild (t, split, next);
          IF lastNew # -1 THEN t.link[lastNew] := split END;
          lastNew := split
        END;
        DEC (remainder);
        IF activeNode = Root AND activeLength > 0 THEN
          DEC (activeLength);
          activeEdge := i - remainder + 1
        ELSIF activeNode # Root THEN
          activeNode := t.link[activeNode]
        END
      END
    END;
    RETURN t
  END Build;

(* The longest repeated substrings are the labels of the deepest inner
   nodes. *)
PROCEDURE Deepest (t: Tree; n, depth: INTEGER; label: TEXT;
                   VAR best: INTEGER; found: TextSeq.T) =
  VAR k := t.child[n]; d: INTEGER; l: TEXT;
  BEGIN
    IF n # Root AND t.end[n] # Leaf THEN
      IF depth > best THEN
        best := depth;
        EVAL found.init ()
      END;
      IF depth = best THEN found.addhi (label) END
    END;
    WHILE k # -1 DO
      IF t.end[k] # Leaf THEN
        d := EdgeLength (t, k);
        l := label & Text.FromChars (SUBARRAY (t.s^, t.start[k], d));
        Deepest (t, k, depth + d, l, best, found)
      END;
      k := t.sibling[k]
    END
  END Deepest;

PROCEDURE Sorted (s: TextSeq.T): TEXT =
  VAR a := NEW (REF ARRAY OF TEXT, s.size ()); r := ""; x: TEXT; j: INTEGER;
  BEGIN
    FOR i := 0 TO s.size () - 1 DO
      x := s.get (i);
      j := i;
      WHILE j > 0 AND Text.Compare (a[j - 1], x) > 0 DO
        a[j] := a[j - 1];
        DEC (j)
      END;
      a[j] := x
    END;
    FOR i := 0 TO LAST (a^) DO
      IF i > 0 THEN r := r & " " END;
      r := r & a[i]
    END;
    RETURN r
  END Sorted;

PROCEDURE LongestRepeated (READONLY s: ARRAY OF CHAR; VAR len: INTEGER): TEXT =
  VAR text := NEW (REF ARRAY OF CHAR, NUMBER (s) + 1); found := NEW (TextSeq.T).init ();
  BEGIN
    SUBARRAY (text^, 0, NUMBER (s)) := s;
    text[NUMBER (s)] := '$';
    len := 0;
    Deepest (Build (text^), Root, 0, "", len, found);
    IF len = 0 THEN RETURN "(none)" END;
    RETURN Sorted (found)
  END LongestRepeated;

(* The same by comparing every pair of places, for a check. *)
PROCEDURE Naive (READONLY s: ARRAY OF CHAR): INTEGER =
  VAR best := 0; k: INTEGER;
  BEGIN
    FOR i := 0 TO LAST (s) DO
      FOR j := i + 1 TO LAST (s) DO
        k := 0;
        WHILE j + k <= LAST (s) AND s[i + k] = s[j + k] DO INC (k) END;
        best := MAX (best, k)
      END
    END;
    RETURN best
  END Naive;

(* The digits of pi by the spigot algorithm of Rabinowitz and Wagon. *)
PROCEDURE PiDigits (n: CARDINAL): REF ARRAY OF CHAR =
  VAR
    len := n * 10 DIV 3 + 2;
    a := NEW (Ints, len);
    out := NEW (REF ARRAY OF CHAR, n + 1);
    count := 0;
    nines := 0;
    predigit := 0;
    q, x: INTEGER;

  PROCEDURE Emit (d: INTEGER) =
    BEGIN
      IF count <= n THEN out[count] := VAL (ORD ('0') + d, CHAR) END;
      INC (count)
    END Emit;

  BEGIN
    FOR i := 0 TO len - 1 DO a[i] := 2 END;
    FOR j := 1 TO n + 1 DO
      q := 0;
      FOR i := len TO 1 BY -1 DO
        x := 10 * a[i - 1] + q * i;
        a[i - 1] := x MOD (2 * i - 1);
        q := x DIV (2 * i - 1)
      END;
      a[0] := q MOD 10;
      q := q DIV 10;
      IF q = 9 THEN
        INC (nines)
      ELSIF q = 10 THEN
        Emit (predigit + 1);
        FOR k := 1 TO nines DO Emit (0) END;
        predigit := 0;
        nines := 0
      ELSE
        IF j > 1 THEN Emit (predigit) END;
        predigit := q;
        FOR k := 1 TO nines DO Emit (9) END;
        nines := 0
      END
    END;
    RETURN out
  END PiDigits;

PROCEDURE Show (name: TEXT; READONLY s: ARRAY OF CHAR; check: BOOLEAN) =
  VAR len: INTEGER; r := LongestRepeated (s, len);
  BEGIN
    IO.Put (Fmt.Pad (name, 22, ' ', Fmt.Align.Left) & " length "
              & Fmt.Pad (Fmt.Int (len), 2) & ": " & r);
    IF check AND Naive (s) # len THEN IO.Put ("  (wrong!)") END;
    IO.Put ("\n")
  END Show;

VAR pi := PiDigits (2000);

BEGIN
  Show ("banana", ARRAY OF CHAR {'b', 'a', 'n', 'a', 'n', 'a'}, TRUE);
  Show ("mississippi", ARRAY OF CHAR {'m', 'i', 's', 's', 'i', 's', 's', 'i',
                                      'p', 'p', 'i'}, TRUE);
  Show ("abcde", ARRAY OF CHAR {'a', 'b', 'c', 'd', 'e'}, TRUE);
  IO.Put ("pi = " & Text.FromChars (SUBARRAY (pi^, 0, 1)) & "."
            & Text.FromChars (SUBARRAY (pi^, 1, 30)) & "...\n");
  Show ("first 10 decimals", SUBARRAY (pi^, 1, 10), TRUE);
  Show ("first 100 decimals", SUBARRAY (pi^, 1, 100), TRUE);
  Show ("first 1000 decimals", SUBARRAY (pi^, 1, 1000), TRUE);
  Show ("first 2000 decimals", SUBARRAY (pi^, 1, 2000), TRUE)
END Ukkonen.
