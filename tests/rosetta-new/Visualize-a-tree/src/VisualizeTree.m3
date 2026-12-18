(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Visualize a tree: https://rosettacode.org/wiki/Visualize_a_tree *)

MODULE VisualizeTree EXPORTS Main;

IMPORT IO, Fmt, Text;

(* Two pictures: a tree with any number of children per node, drawn as an
   outline, and a binary search tree drawn top down, each node above the
   middle of its subtrees. *)

TYPE
  Tree = REF RECORD
    label: TEXT;
    children: REF ARRAY OF Tree := NIL;
  END;

PROCEDURE N (label: TEXT; c0, c1, c2: Tree := NIL): Tree =
  VAR t := NEW (Tree, label := label); n := 0;
  BEGIN
    IF c0 # NIL THEN INC (n) END;
    IF c1 # NIL THEN INC (n) END;
    IF c2 # NIL THEN INC (n) END;
    IF n > 0 THEN
      t.children := NEW (REF ARRAY OF Tree, n);
      t.children[0] := c0;
      IF n > 1 THEN t.children[1] := c1 END;
      IF n > 2 THEN t.children[2] := c2 END
    END;
    RETURN t
  END N;

PROCEDURE Outline (t: Tree; prefix: TEXT; last: BOOLEAN; root: BOOLEAN) =
  VAR more: TEXT;
  BEGIN
    IF root THEN
      IO.Put (t.label & "\n");
      more := ""
    ELSIF last THEN
      IO.Put (prefix & "`-- " & t.label & "\n");
      more := prefix & "    "
    ELSE
      IO.Put (prefix & "|-- " & t.label & "\n");
      more := prefix & "|   "
    END;
    IF t.children # NIL THEN
      FOR i := 0 TO LAST (t.children^) DO
        Outline (t.children[i], more, i = LAST (t.children^), FALSE)
      END
    END
  END Outline;

(* The binary tree: every node gets a column, its place in order, and a
   row, its depth; then the rows are drawn into a grid of characters. *)

TYPE
  BNode = REF RECORD
    key: INTEGER;
    left, right: BNode := NIL;
    col, row: INTEGER := 0;
  END;

PROCEDURE Insert (VAR t: BNode; key: INTEGER) =
  BEGIN
    IF t = NIL THEN
      t := NEW (BNode, key := key)
    ELSIF key < t.key THEN
      Insert (t.left, key)
    ELSE
      Insert (t.right, key)
    END
  END Insert;

CONST Width = 3;   (* the columns per key *)

VAR
  nextCol: INTEGER;
  maxRow: INTEGER;

PROCEDURE Place (t: BNode; row: INTEGER) =
  BEGIN
    IF t = NIL THEN RETURN END;
    Place (t.left, row + 1);
    t.col := nextCol;
    t.row := row;
    INC (nextCol, Width);
    maxRow := MAX (maxRow, row);
    Place (t.right, row + 1)
  END Place;

TYPE Grid = REF ARRAY OF ARRAY OF CHAR;

PROCEDURE PutText (g: Grid; row, col: INTEGER; t: TEXT) =
  BEGIN
    FOR i := 0 TO Text.Length (t) - 1 DO
      g[row, col + i] := Text.GetChar (t, i)
    END
  END PutText;

(* Every node is drawn on row 2 * depth, between lines of '_' that reach
   to above its children; the row below holds a '/' or a '\' right above
   each child. *)
PROCEDURE Draw (g: Grid; t: BNode) =
  VAR
    key := Fmt.Int (t.key);
    r := 2 * t.row;
    start := t.col + 1 - (Text.Length (key) - 1) DIV 2;
  BEGIN
    PutText (g, r, start, key);
    IF t.left # NIL THEN
      FOR c := t.left.col + 2 TO start - 1 DO g[r, c] := '_' END;
      g[r + 1, t.left.col + 1] := '/';
      Draw (g, t.left)
    END;
    IF t.right # NIL THEN
      FOR c := start + Text.Length (key) TO t.right.col DO g[r, c] := '_' END;
      g[r + 1, t.right.col + 1] := '\\';
      Draw (g, t.right)
    END
  END Draw;

PROCEDURE Picture (t: BNode) =
  VAR g: Grid; last: INTEGER;
  BEGIN
    nextCol := 0;
    maxRow := 0;
    Place (t, 0);
    g := NEW (Grid, 2 * maxRow + 1, nextCol + 2);
    FOR r := 0 TO LAST (g^) DO
      FOR c := 0 TO LAST (g[0]) DO g[r, c] := ' ' END
    END;
    Draw (g, t);
    FOR r := 0 TO LAST (g^) DO
      last := LAST (g[0]);
      WHILE last >= 0 AND g[r, last] = ' ' DO DEC (last) END;
      IO.Put (Text.FromChars (SUBARRAY (g[r], 0, last + 1)) & "\n")
    END
  END Picture;

CONST Keys = ARRAY OF INTEGER {50, 30, 70, 20, 40, 60, 80, 10, 35, 45, 65,
                               90, 85, 5, 100};

VAR
  tree := N ("Modula-3",
             N ("Types",
                N ("Ordinal", N ("INTEGER"), N ("Enumeration"), N ("Subrange")),
                N ("Structured", N ("ARRAY"), N ("RECORD"), N ("SET")),
                N ("Reference", N ("REF"), N ("OBJECT"))),
             N ("Statements",
                N ("Assignment"),
                N ("Control", N ("IF"), N ("CASE"), N ("LOOP")),
                N ("Exceptions", N ("TRY"), N ("RAISE"))),
             N ("Modules", N ("INTERFACE"), N ("MODULE"), N ("GENERIC")));
  bst: BNode := NIL;

BEGIN
  Outline (tree, "", TRUE, TRUE);
  IO.Put ("\n");
  FOR i := FIRST (Keys) TO LAST (Keys) DO Insert (bst, Keys[i]) END;
  Picture (bst)
END VisualizeTree.
