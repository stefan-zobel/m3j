(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Doubly-linked list/Element insertion:
   https://rosettacode.org/wiki/Doubly-linked_list/Element_insertion
   (with the definition of the list and its traversal) *)

MODULE DoublyLinkedList EXPORTS Main;

IMPORT IO, Fmt, Text;

(* The list is a ring with a head node that holds no value: the head's next
   is the first element and its prev the last, so that inserting and
   removing need no special case at either end. *)

TYPE
  Node = REF RECORD
    value: TEXT;
    prev, next: Node;
  END;

  List = Node;

PROCEDURE NewList (): List =
  VAR head := NEW (Node, value := NIL);
  BEGIN
    head.prev := head;
    head.next := head;
    RETURN head
  END NewList;

PROCEDURE InsertAfter (n: Node; value: TEXT): Node =
  VAR new := NEW (Node, value := value, prev := n, next := n.next);
  BEGIN
    n.next.prev := new;
    n.next := new;
    RETURN new
  END InsertAfter;

PROCEDURE InsertBefore (n: Node; value: TEXT): Node =
  BEGIN
    RETURN InsertAfter (n.prev, value)
  END InsertBefore;

PROCEDURE Append (l: List; value: TEXT): Node =
  BEGIN
    RETURN InsertBefore (l, value)
  END Append;

PROCEDURE Remove (n: Node) =
  BEGIN
    n.prev.next := n.next;
    n.next.prev := n.prev;
    n.prev := NIL;
    n.next := NIL
  END Remove;

PROCEDURE Find (l: List; value: TEXT): Node =
  VAR n := l.next;
  BEGIN
    WHILE n # l DO
      IF Text.Equal (n.value, value) THEN RETURN n END;
      n := n.next
    END;
    RETURN NIL
  END Find;

PROCEDURE Length (l: List): CARDINAL =
  VAR n := l.next; count := 0;
  BEGIN
    WHILE n # l DO INC (count); n := n.next END;
    RETURN count
  END Length;

PROCEDURE Forward (l: List): TEXT =
  VAR n := l.next; s := "";
  BEGIN
    WHILE n # l DO
      s := s & n.value;
      n := n.next;
      IF n # l THEN s := s & " <-> " END
    END;
    RETURN "[" & s & "]"
  END Forward;

PROCEDURE Backward (l: List): TEXT =
  VAR n := l.prev; s := "";
  BEGIN
    WHILE n # l DO
      s := s & n.value;
      n := n.prev;
      IF n # l THEN s := s & " <-> " END
    END;
    RETURN "[" & s & "]"
  END Backward;

PROCEDURE Show (title: TEXT; l: List) =
  BEGIN
    IO.Put (title & "\n");
    IO.Put ("  forward:  " & Forward (l) & "\n");
    IO.Put ("  backward: " & Backward (l) & "\n");
    IO.Put ("  length:   " & Fmt.Int (Length (l)) & "\n")
  END Show;

VAR
  l := NewList ();
  a, b: Node;
  n: Node;

BEGIN
  Show ("An empty list:", l);

  a := Append (l, "A");
  b := Append (l, "B");
  Show ("After appending A and B:", l);

  EVAL InsertAfter (a, "C");
  Show ("After inserting C after A:", l);

  EVAL InsertBefore (l.next, "first");
  EVAL InsertAfter (l.prev, "last");
  EVAL InsertBefore (b, "D");
  Show ("After inserting first, last, and D before B:", l);

  n := Find (l, "C");
  IF n # NIL THEN Remove (n) END;
  Remove (l.next);
  Show ("After removing C and the first element:", l);

  IF Find (l, "C") = NIL THEN IO.Put ("C is no longer in the list\n") END;

  (* walk to the middle from both ends at once *)
  a := l.next;
  b := l.prev;
  WHILE a # b AND a.next # b DO a := a.next; b := b.prev END;
  IO.Put ("the middle: " & a.value);
  IF a # b THEN IO.Put (" and " & b.value) END;
  IO.Put ("\n")
END DoublyLinkedList.
