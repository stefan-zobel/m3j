(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)

MODULE Entry;

IMPORT Text;

PROCEDURE Compare (READONLY a, b: T): [-1 .. 1] =
  BEGIN
    RETURN Text.Compare (a.city, b.city)
  END Compare;

BEGIN
END Entry.
