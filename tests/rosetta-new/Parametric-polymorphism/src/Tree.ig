(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)

(* A binary search tree whose values are of the type Elem.T.  Elem
   exports

     TYPE T;
     PROCEDURE Compare (a, b: T): [-1 .. 1];
     PROCEDURE Format (a: T): TEXT;

   and each instance of Tree is a type of its own. *)

GENERIC INTERFACE Tree(Elem);

TYPE
  Value = Elem.T;
  T = REF Node;
  Node = RECORD
    value: Value;
    left, right: T := NIL;
  END;

PROCEDURE Insert (VAR t: T; v: Value);
(* Insert v into t, unless t has it already. *)

PROCEDURE Member (t: T; v: Value): BOOLEAN;

PROCEDURE Map (t: T; f: PROCEDURE (v: Value): Value): T;
(* A new tree of the shape of t, which has f(v) where t has v.  It is a
   search tree only if f keeps the order. *)

PROCEDURE Size (t: T): CARDINAL;

PROCEDURE Height (t: T): CARDINAL;

PROCEDURE Format (t: T): TEXT;
(* The shape of t: "(left value right)", "." for an empty tree, and the
   value alone for a leaf. *)

PROCEDURE InOrder (t: T): TEXT;
(* The values of t from left to right, separated by blanks. *)

END Tree.
