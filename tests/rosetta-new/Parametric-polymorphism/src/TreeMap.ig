(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)

(* Functions from a tree of one type of values to a tree, or a value, of
   another.  From and To are instances of Tree. *)

GENERIC INTERFACE TreeMap(From, To);

PROCEDURE Map (t: From.T; f: PROCEDURE (v: From.Value): To.Value): To.T;
(* A new tree of the shape of t, which has f(v) where t has v. *)

PROCEDURE Fold (t: From.T;
                f: PROCEDURE (acc: To.Value; v: From.Value): To.Value;
                acc: To.Value): To.Value;
(* acc combined by f with each value of t, from left to right. *)

END TreeMap.
