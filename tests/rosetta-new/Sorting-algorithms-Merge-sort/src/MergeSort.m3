(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Sorting algorithms/Merge sort:
   https://rosettacode.org/wiki/Sorting_algorithms/Merge_sort *)

MODULE MergeSort EXPORTS Main;

IMPORT IO, Fmt, Text;

(* Merge sort of an array, top down with one buffer of the same length,
   and of a linked list, bottom up without any extra storage. Both are
   stable: of equal keys the first stays first. *)

TYPE
  Item = RECORD key: INTEGER; name: TEXT END;

PROCEDURE SortArray (VAR a: ARRAY OF Item) =
  VAR buf := NEW (REF ARRAY OF Item, NUMBER (a));

  PROCEDURE Merge (lo, mid, hi: INTEGER) =
    (* a[lo .. mid-1] and a[mid .. hi-1] are sorted *)
    VAR i := lo; j := mid; k := lo;
    BEGIN
      WHILE i < mid AND j < hi DO
        IF a[j].key < a[i].key THEN
          buf[k] := a[j]; INC (j)
        ELSE
          buf[k] := a[i]; INC (i)
        END;
        INC (k)
      END;
      WHILE i < mid DO buf[k] := a[i]; INC (i); INC (k) END;
      WHILE j < hi DO buf[k] := a[j]; INC (j); INC (k) END;
      SUBARRAY (a, lo, hi - lo) := SUBARRAY (buf^, lo, hi - lo)
    END Merge;

  PROCEDURE Sort (lo, hi: INTEGER) =
    VAR mid: INTEGER;
    BEGIN
      IF hi - lo < 2 THEN RETURN END;
      mid := (lo + hi) DIV 2;
      Sort (lo, mid);
      Sort (mid, hi);
      Merge (lo, mid, hi)
    END Sort;

  BEGIN
    Sort (0, NUMBER (a))
  END SortArray;

TYPE
  List = REF RECORD key: INTEGER; next: List END;

(* Bottom up: merge runs of width 1, 2, 4, ... until one run is left. *)
PROCEDURE SortList (l: List): List =
  VAR
    width := 1;
    merges: INTEGER;
    p, q, e, tail, head: List;
    psize, qsize: INTEGER;
  BEGIN
    IF l = NIL THEN RETURN NIL END;
    LOOP
      p := l;
      head := NIL;
      tail := NIL;
      merges := 0;
      WHILE p # NIL DO
        INC (merges);
        q := p;
        psize := 0;
        WHILE psize < width AND q # NIL DO INC (psize); q := q.next END;
        qsize := width;
        WHILE psize > 0 OR qsize > 0 AND q # NIL DO
          IF psize = 0 THEN
            e := q; q := q.next; DEC (qsize)
          ELSIF qsize = 0 OR q = NIL OR p.key <= q.key THEN
            e := p; p := p.next; DEC (psize)
          ELSE
            e := q; q := q.next; DEC (qsize)
          END;
          IF tail = NIL THEN head := e ELSE tail.next := e END;
          tail := e
        END;
        p := q
      END;
      tail.next := NIL;
      l := head;
      IF merges <= 1 THEN RETURN l END;
      width := 2 * width
    END
  END SortList;

CONST
  Keys = ARRAY OF INTEGER {3, 1, 4, 1, 5, 9, 2, 6, 5, 3, 5, 8, 9, 7, 9};

VAR
  items := NEW (REF ARRAY OF Item, NUMBER (Keys));
  list: List := NIL;
  n: List;
  big: List := NIL;
  seed := 3;
  count, last: INTEGER;
  ok := TRUE;

BEGIN
  FOR i := 0 TO LAST (Keys) DO
    items[i] := Item {Keys[i], Text.FromChar (VAL (ORD ('a') + i, CHAR))}
  END;
  SortArray (items^);
  IO.Put ("array, stable (the letters give the original order):\n ");
  FOR i := 0 TO LAST (items^) DO
    IO.Put (" " & Fmt.Int (items[i].key) & items[i].name)
  END;
  IO.Put ("\n");

  FOR i := LAST (Keys) TO 0 BY -1 DO list := NEW (List, key := Keys[i], next := list) END;
  list := SortList (list);
  IO.Put ("linked list:\n ");
  n := list;
  WHILE n # NIL DO IO.Put (" " & Fmt.Int (n.key)); n := n.next END;
  IO.Put ("\n");

  FOR i := 1 TO 100001 DO
    seed := (seed * 1103515245 + 12345) MOD 2147483648;
    big := NEW (List, key := seed DIV 65536, next := big)
  END;
  big := SortList (big);
  count := 0;
  last := FIRST (INTEGER);
  n := big;
  WHILE n # NIL DO
    IF n.key < last THEN ok := FALSE END;
    last := n.key;
    INC (count);
    n := n.next
  END;
  IO.Put ("a list of 100001 random numbers: " & Fmt.Int (count)
            & " elements, sorted: " & Fmt.Bool (ok) & "\n")
END MergeSort.
