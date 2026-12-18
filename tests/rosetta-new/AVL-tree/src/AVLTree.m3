(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task AVL tree: https://rosettacode.org/wiki/AVL_tree *)

MODULE AVLTree EXPORTS Main;

IMPORT IO, Fmt;

TYPE
  Node = REF RECORD
    key: INTEGER;
    height: INTEGER := 1;
    left, right: Node := NIL;
  END;

PROCEDURE Height (n: Node): INTEGER =
  BEGIN
    IF n = NIL THEN RETURN 0 ELSE RETURN n.height END
  END Height;

PROCEDURE Update (n: Node) =
  BEGIN
    n.height := 1 + MAX (Height (n.left), Height (n.right))
  END Update;

PROCEDURE Balance (n: Node): INTEGER =
  BEGIN
    RETURN Height (n.left) - Height (n.right)
  END Balance;

PROCEDURE RotateRight (y: Node): Node =
  VAR x := y.left;
  BEGIN
    y.left := x.right;
    x.right := y;
    Update (y);
    Update (x);
    RETURN x
  END RotateRight;

PROCEDURE RotateLeft (x: Node): Node =
  VAR y := x.right;
  BEGIN
    x.right := y.left;
    y.left := x;
    Update (x);
    Update (y);
    RETURN y
  END RotateLeft;

(* Restore the balance of n after one of its subtrees changed by one. *)
PROCEDURE Rebalance (n: Node): Node =
  BEGIN
    Update (n);
    WITH b = Balance (n) DO
      IF b > 1 THEN
        IF Balance (n.left) < 0 THEN n.left := RotateLeft (n.left) END;
        RETURN RotateRight (n)
      ELSIF b < -1 THEN
        IF Balance (n.right) > 0 THEN n.right := RotateRight (n.right) END;
        RETURN RotateLeft (n)
      END
    END;
    RETURN n
  END Rebalance;

PROCEDURE Insert (n: Node; key: INTEGER): Node =
  BEGIN
    IF n = NIL THEN RETURN NEW (Node, key := key) END;
    IF key < n.key THEN
      n.left := Insert (n.left, key)
    ELSIF key > n.key THEN
      n.right := Insert (n.right, key)
    ELSE
      RETURN n                   (* no duplicates *)
    END;
    RETURN Rebalance (n)
  END Insert;

PROCEDURE Delete (n: Node; key: INTEGER): Node =
  VAR m: Node;
  BEGIN
    IF n = NIL THEN RETURN NIL END;
    IF key < n.key THEN
      n.left := Delete (n.left, key)
    ELSIF key > n.key THEN
      n.right := Delete (n.right, key)
    ELSIF n.left = NIL THEN
      RETURN n.right
    ELSIF n.right = NIL THEN
      RETURN n.left
    ELSE
      (* replace the key by its successor, the least key on the right *)
      m := n.right;
      WHILE m.left # NIL DO m := m.left END;
      n.key := m.key;
      n.right := Delete (n.right, m.key)
    END;
    RETURN Rebalance (n)
  END Delete;

PROCEDURE Contains (n: Node; key: INTEGER): BOOLEAN =
  BEGIN
    WHILE n # NIL DO
      IF key < n.key THEN
        n := n.left
      ELSIF key > n.key THEN
        n := n.right
      ELSE
        RETURN TRUE
      END
    END;
    RETURN FALSE
  END Contains;

PROCEDURE InOrder (n: Node) =
  BEGIN
    IF n # NIL THEN
      InOrder (n.left);
      IO.Put (" " & Fmt.Int (n.key));
      InOrder (n.right)
    END
  END InOrder;

(* Check the order and the balance of every node, and that the heights
   are right; returns the number of nodes. *)
PROCEDURE Check (n: Node; lo, hi: INTEGER): INTEGER =
  BEGIN
    IF n = NIL THEN RETURN 0 END;
    IF n.key < lo OR n.key > hi THEN IO.Put ("order broken\n") END;
    IF ABS (Balance (n)) > 1 THEN IO.Put ("balance broken\n") END;
    IF n.height # 1 + MAX (Height (n.left), Height (n.right)) THEN
      IO.Put ("height broken\n")
    END;
    RETURN 1 + Check (n.left, lo, n.key - 1) + Check (n.right, n.key + 1, hi)
  END Check;

(* Show the tree on its side: the right subtree above, the left below. *)
PROCEDURE Show (n: Node; depth: INTEGER) =
  BEGIN
    IF n # NIL THEN
      Show (n.right, depth + 1);
      FOR i := 1 TO depth DO IO.Put ("    ") END;
      IO.Put (Fmt.Int (n.key) & "(" & Fmt.Int (Balance (n)) & ")\n");
      Show (n.left, depth + 1)
    END
  END Show;

VAR
  root: Node := NIL;
  seed := 12345;
  count: INTEGER;

PROCEDURE Next (): INTEGER =
  (* a linear congruential generator, so that every run is the same *)
  BEGIN
    seed := (seed * 1103515245 + 12345) MOD 2147483648;
    RETURN seed DIV 65536
  END Next;

BEGIN
  FOR i := 1 TO 15 DO root := Insert (root, i) END;
  IO.Put ("After inserting 1 to 15 in order:\n");
  Show (root, 0);
  IO.Put ("height " & Fmt.Int (Height (root)) & "\n\n");

  FOR i := 1 TO 15 BY 2 DO root := Delete (root, i) END;
  IO.Put ("After deleting the odd keys:\n");
  Show (root, 0);
  IO.Put ("in order:");
  InOrder (root);
  IO.Put ("\n\n");

  root := NIL;
  count := 0;
  FOR i := 1 TO 10000 DO
    WITH k = Next () MOD 5000 DO
      IF NOT Contains (root, k) THEN INC (count) END;
      root := Insert (root, k)
    END
  END;
  IO.Put ("10000 random insertions: " & Fmt.Int (count) & " distinct keys, "
            & Fmt.Int (Check (root, FIRST (INTEGER), LAST (INTEGER)))
            & " nodes, height " & Fmt.Int (Height (root)) & "\n");
  FOR i := 0 TO 4999 BY 3 DO
    IF Contains (root, i) THEN DEC (count) END;
    root := Delete (root, i)
  END;
  IO.Put ("after deleting the multiples of 3: " & Fmt.Int (count) & " keys, "
            & Fmt.Int (Check (root, FIRST (INTEGER), LAST (INTEGER)))
            & " nodes, height " & Fmt.Int (Height (root)) & "\n")
END AVLTree.
