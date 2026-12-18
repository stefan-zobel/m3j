(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)

GENERIC MODULE TreeMap(From, To);

PROCEDURE Map (t: From.T; f: PROCEDURE (v: From.Value): To.Value): To.T =
  VAR r: To.T;
  BEGIN
    IF t = NIL THEN RETURN NIL END;
    r := NEW(To.T, value := f(t.value));
    r.left := Map(t.left, f);
    r.right := Map(t.right, f);
    RETURN r;
  END Map;

PROCEDURE Fold (t: From.T;
                f: PROCEDURE (acc: To.Value; v: From.Value): To.Value;
                acc: To.Value): To.Value =
  BEGIN
    IF t # NIL THEN
      acc := Fold(t.left, f, acc);
      acc := f(acc, t.value);
      acc := Fold(t.right, f, acc);
    END;
    RETURN acc;
  END Fold;

BEGIN
END TreeMap.
