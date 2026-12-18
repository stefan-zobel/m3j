(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)

(* The element of the sort: a country and a city, compared by the city
   alone, so that entries of the same city are equal for the sort. *)

INTERFACE Entry;

TYPE T = RECORD country, city: TEXT END;

CONST Brand = "Entry";

PROCEDURE Compare (READONLY a, b: T): [-1 .. 1];

END Entry.
