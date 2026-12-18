(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)

GENERIC MODULE Tree(Elem);

IMPORT Text;

PROCEDURE Insert (VAR t: T; v: Value) =
  BEGIN
    IF t = NIL THEN
      t := NEW(T, value := v);
    ELSE
      CASE Elem.Compare(v, t.value) OF
      | -1 => Insert(t.left, v);
      | 0 =>
      | 1 => Insert(t.right, v);
      END;
    END;
  END Insert;

PROCEDURE Member (t: T; v: Value): BOOLEAN =
  BEGIN
    WHILE t # NIL DO
      CASE Elem.Compare(v, t.value) OF
      | -1 => t := t.left;
      | 0 => RETURN TRUE;
      | 1 => t := t.right;
      END;
    END;
    RETURN FALSE;
  END Member;

PROCEDURE Map (t: T; f: PROCEDURE (v: Value): Value): T =
  VAR r: T;
  BEGIN
    IF t = NIL THEN RETURN NIL END;
    r := NEW(T, value := f(t.value));
    r.left := Map(t.left, f);
    r.right := Map(t.right, f);
    RETURN r;
  END Map;

PROCEDURE Size (t: T): CARDINAL =
  BEGIN
    IF t = NIL THEN RETURN 0 END;
    RETURN Size(t.left) + 1 + Size(t.right);
  END Size;

PROCEDURE Height (t: T): CARDINAL =
  BEGIN
    IF t = NIL THEN RETURN 0 END;
    RETURN 1 + MAX(Height(t.left), Height(t.right));
  END Height;

PROCEDURE Format (t: T): TEXT =
  BEGIN
    IF t = NIL THEN RETURN "." END;
    IF t.left = NIL AND t.right = NIL THEN RETURN Elem.Format(t.value) END;
    RETURN "(" & Format(t.left) & " " & Elem.Format(t.value) & " "
             & Format(t.right) & ")";
  END Format;

PROCEDURE InOrder (t: T): TEXT =
  VAR left, right: TEXT;
  BEGIN
    IF t = NIL THEN RETURN "" END;
    left := InOrder(t.left);
    right := InOrder(t.right);
    IF NOT Text.Empty(left) THEN left := left & " " END;
    IF NOT Text.Empty(right) THEN right := " " & right END;
    RETURN left & Elem.Format(t.value) & right;
  END InOrder;

BEGIN
END Tree.
