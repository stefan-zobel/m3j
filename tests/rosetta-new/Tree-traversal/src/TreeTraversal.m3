(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Tree traversal: https://rosettacode.org/wiki/Tree_traversal *)

MODULE TreeTraversal EXPORTS Main;

IMPORT IO, Fmt;

(*         1
          / \
         /   \
        /     \
       2       3
      / \     /
     4   5   6
    /       / \
   7       8   9    *)

TYPE
  Node = REF RECORD
    value: INTEGER;
    left, right: Node;
  END;

  Visitor = PROCEDURE (n: Node);

PROCEDURE T (value: INTEGER; left, right: Node := NIL): Node =
  BEGIN
    RETURN NEW (Node, value := value, left := left, right := right)
  END T;

PROCEDURE Print (n: Node) =
  BEGIN
    IO.Put (" " & Fmt.Int (n.value))
  END Print;

(* The recursive traversals. *)

PROCEDURE Preorder (n: Node; visit: Visitor) =
  BEGIN
    IF n # NIL THEN
      visit (n);
      Preorder (n.left, visit);
      Preorder (n.right, visit)
    END
  END Preorder;

PROCEDURE Inorder (n: Node; visit: Visitor) =
  BEGIN
    IF n # NIL THEN
      Inorder (n.left, visit);
      visit (n);
      Inorder (n.right, visit)
    END
  END Inorder;

PROCEDURE Postorder (n: Node; visit: Visitor) =
  BEGIN
    IF n # NIL THEN
      Postorder (n.left, visit);
      Postorder (n.right, visit);
      visit (n)
    END
  END Postorder;

(* The level order, with a queue in an array. *)

PROCEDURE LevelOrder (root: Node; visit: Visitor) =
  VAR
    queue := NEW (REF ARRAY OF Node, 16);
    head, tail := 0;
    n: Node;

  PROCEDURE Enqueue (child: Node) =
    VAR bigger: REF ARRAY OF Node;
    BEGIN
      IF child = NIL THEN RETURN END;
      IF tail = NUMBER (queue^) THEN
        bigger := NEW (REF ARRAY OF Node, 2 * tail);
        SUBARRAY (bigger^, 0, tail) := queue^;
        queue := bigger
      END;
      queue[tail] := child;
      INC (tail)
    END Enqueue;

  BEGIN
    Enqueue (root);
    WHILE head < tail DO
      n := queue[head];
      INC (head);
      visit (n);
      Enqueue (n.left);
      Enqueue (n.right)
    END
  END LevelOrder;

(* The same depth-first orders without recursion, with an explicit stack
   of the nodes and of what is left to do for each. *)

TYPE
  Order = {Pre, In, Post};
  Step = {Enter, Left, Right};

PROCEDURE Iterative (root: Node; order: Order; visit: Visitor) =
  VAR
    nodes: ARRAY [0 .. 63] OF Node;
    steps: ARRAY [0 .. 63] OF Step;
    sp := 0;
    n: Node;
  BEGIN
    IF root = NIL THEN RETURN END;
    nodes[0] := root;
    steps[0] := Step.Enter;
    sp := 1;
    WHILE sp > 0 DO
      n := nodes[sp - 1];
      CASE steps[sp - 1] OF
      | Step.Enter =>
          IF order = Order.Pre THEN visit (n) END;
          steps[sp - 1] := Step.Left;
          IF n.left # NIL THEN
            nodes[sp] := n.left; steps[sp] := Step.Enter; INC (sp)
          END
      | Step.Left =>
          IF order = Order.In THEN visit (n) END;
          steps[sp - 1] := Step.Right;
          IF n.right # NIL THEN
            nodes[sp] := n.right; steps[sp] := Step.Enter; INC (sp)
          END
      | Step.Right =>
          IF order = Order.Post THEN visit (n) END;
          DEC (sp)
      END
    END
  END Iterative;

VAR
  tree := T (1, T (2, T (4, T (7)), T (5)), T (3, T (6, T (8), T (9))));

BEGIN
  IO.Put ("preorder:   "); Preorder (tree, Print); IO.Put ("\n");
  IO.Put ("inorder:    "); Inorder (tree, Print); IO.Put ("\n");
  IO.Put ("postorder:  "); Postorder (tree, Print); IO.Put ("\n");
  IO.Put ("level-order:"); LevelOrder (tree, Print); IO.Put ("\n");
  IO.Put ("\nwithout recursion:\n");
  IO.Put ("preorder:   "); Iterative (tree, Order.Pre, Print); IO.Put ("\n");
  IO.Put ("inorder:    "); Iterative (tree, Order.In, Print); IO.Put ("\n");
  IO.Put ("postorder:  "); Iterative (tree, Order.Post, Print); IO.Put ("\n")
END TreeTraversal.
