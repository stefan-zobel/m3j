(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)

(* Integers as the values of a Tree. *)

INTERFACE IntElem;

TYPE T = INTEGER;

PROCEDURE Compare (a, b: T): [-1 .. 1];

PROCEDURE Format (a: T): TEXT;

END IntElem.
