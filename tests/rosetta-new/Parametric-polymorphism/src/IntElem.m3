(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)

MODULE IntElem;

IMPORT Fmt;

PROCEDURE Compare (a, b: T): [-1 .. 1] =
  BEGIN
    IF a < b THEN RETURN -1 ELSIF a > b THEN RETURN 1 ELSE RETURN 0 END;
  END Compare;

PROCEDURE Format (a: T): TEXT =
  BEGIN
    RETURN Fmt.Int(a);
  END Format;

BEGIN
END IntElem.
