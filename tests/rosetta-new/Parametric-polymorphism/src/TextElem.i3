(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)

(* Texts as the values of a Tree, in the order of Text.Compare. *)

INTERFACE TextElem;

TYPE T = TEXT;

PROCEDURE Compare (a, b: T): [-1 .. 1];

PROCEDURE Format (a: T): TEXT;
(* a in double quotes *)

END TextElem.
