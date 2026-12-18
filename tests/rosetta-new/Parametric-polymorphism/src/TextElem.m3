(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)

MODULE TextElem;

IMPORT Text;

PROCEDURE Compare (a, b: T): [-1 .. 1] =
  BEGIN
    RETURN Text.Compare(a, b);
  END Compare;

PROCEDURE Format (a: T): TEXT =
  BEGIN
    RETURN "\"" & a & "\"";
  END Format;

BEGIN
END TextElem.
