(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Eertree: https://rosettacode.org/wiki/Eertree *)

MODULE Eertree EXPORTS Main;

IMPORT IO, Fmt, Text;

(* An eertree (palindromic tree) has a node for every distinct palindrome
   in a string, and two roots: one of length -1 (the parent of the
   palindromes of one character) and one of length 0. An edge labelled c
   goes from the palindrome p to cpc; the suffix link of a node goes to its
   longest proper palindromic suffix. *)

CONST
  ImaginaryRoot = 0;   (* length -1 *)
  EmptyRoot = 1;       (* length 0 *)

TYPE
  Node = RECORD
    len: INTEGER;
    link: CARDINAL;
    edges: ARRAY CHAR OF CARDINAL;   (* 0: no edge, the roots are no child *)
    end: CARDINAL;                   (* where it ends when first seen *)
    count: CARDINAL;                 (* how often it ends at a place *)
  END;

  Tree = RECORD
    s: TEXT;
    nodes: REF ARRAY OF Node;
    size: CARDINAL;
    suffix: CARDINAL;   (* the longest palindromic suffix so far *)
  END;

PROCEDURE NewNode (VAR t: Tree; len: INTEGER; link: CARDINAL): CARDINAL =
  VAR bigger: REF ARRAY OF Node;
  BEGIN
    IF t.size = NUMBER (t.nodes^) THEN
      bigger := NEW (REF ARRAY OF Node, 2 * t.size);
      SUBARRAY (bigger^, 0, t.size) := t.nodes^;
      t.nodes := bigger
    END;
    WITH n = t.nodes[t.size] DO
      n.len := len;
      n.link := link;
      FOR c := FIRST (CHAR) TO LAST (CHAR) DO n.edges[c] := 0 END;
      n.count := 0
    END;
    INC (t.size);
    RETURN t.size - 1
  END NewNode;

(* The longest palindromic suffix x of s[0 .. i-1], reached from p along
   the suffix links, such that s[i] x s[i] is a palindrome too. *)
PROCEDURE Extendable (READONLY t: Tree; p: CARDINAL; i: CARDINAL): CARDINAL =
  VAR c := Text.GetChar (t.s, i);
  BEGIN
    LOOP
      WITH start = i - t.nodes[p].len - 1 DO
        IF start >= 0 AND Text.GetChar (t.s, start) = c THEN RETURN p END
      END;
      p := t.nodes[p].link
    END
  END Extendable;

PROCEDURE Build (s: TEXT): Tree =
  VAR t: Tree; c: CHAR; p, q, link: CARDINAL;
  BEGIN
    t.s := s;
    t.nodes := NEW (REF ARRAY OF Node, 16);
    t.size := 0;
    EVAL NewNode (t, -1, ImaginaryRoot);
    EVAL NewNode (t, 0, ImaginaryRoot);
    t.suffix := EmptyRoot;
    FOR i := 0 TO Text.Length (s) - 1 DO
      c := Text.GetChar (s, i);
      p := Extendable (t, t.suffix, i);
      q := t.nodes[p].edges[c];
      IF q = 0 THEN
        (* a new palindrome c x c; its suffix link is the longest palindromic
           suffix of it that is extendable by c too *)
        IF t.nodes[p].len = -1 THEN
          link := EmptyRoot
        ELSE
          link := t.nodes[Extendable (t, t.nodes[p].link, i)].edges[c]
        END;
        q := NewNode (t, t.nodes[p].len + 2, link);
        t.nodes[q].end := i;
        t.nodes[p].edges[c] := q
      END;
      INC (t.nodes[q].count);
      t.suffix := q
    END;
    RETURN t
  END Build;

PROCEDURE Palindrome (READONLY t: Tree; n: CARDINAL): TEXT =
  BEGIN
    WITH node = t.nodes[n] DO
      RETURN Text.Sub (t.s, node.end - node.len + 1, node.len)
    END
  END Palindrome;

(* Every palindrome as often as it occurs: a node occurs where it ends as
   the longest suffix, and wherever a node that links to it occurs. *)
PROCEDURE Occurrences (READONLY t: Tree): REF ARRAY OF CARDINAL =
  VAR occ := NEW (REF ARRAY OF CARDINAL, t.size);
  BEGIN
    FOR n := 0 TO t.size - 1 DO occ[n] := t.nodes[n].count END;
    (* children come after their suffix link: go backwards *)
    FOR n := t.size - 1 TO 2 BY -1 DO
      INC (occ[t.nodes[n].link], occ[n])
    END;
    RETURN occ
  END Occurrences;

PROCEDURE Show (s: TEXT) =
  VAR t := Build (s); occ := Occurrences (t); total := 0;
  BEGIN
    IO.Put ("\"" & s & "\": " & Fmt.Int (t.size - 2) & " distinct palindromes\n  ");
    FOR n := 2 TO t.size - 1 DO
      IF n > 2 THEN IO.Put (", ") END;
      IO.Put (Palindrome (t, n));
      IF occ[n] > 1 THEN IO.Put (" (" & Fmt.Int (occ[n]) & "x)") END;
      INC (total, occ[n])
    END;
    IO.Put ("\n  " & Fmt.Int (total) & " palindromic substrings in all\n")
  END Show;

BEGIN
  Show ("eertree");
  Show ("abacaba");
  Show ("mississippi");
  Show ("aaaa")
END Eertree.
