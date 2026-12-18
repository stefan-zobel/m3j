(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Sort stability: https://rosettacode.org/wiki/Sort_stability *)

MODULE SortStability EXPORTS Main;

IMPORT IO, Entry, EntryArraySort, TextList, TextListSort, Text;

(* libm3 has two sorts: ArraySort, a generic quicksort for arrays, and
   ListSort, a generic sort of linked lists; the documentation of both says
   that they are not guaranteed to be stable. ArraySort is instantiated
   here for entries compared by their city alone. A merge sort of our own
   is stable. *)

CONST
  Data = ARRAY OF Entry.T {
    Entry.T {"UK", "London"},
    Entry.T {"US", "New York"},
    Entry.T {"US", "Birmingham"},
    Entry.T {"UK", "Birmingham"}};

PROCEDURE Show (title: TEXT; READONLY a: ARRAY OF Entry.T) =
  BEGIN
    IO.Put (title & "\n");
    FOR i := 0 TO LAST (a) DO IO.Put ("  " & a[i].country & " " & a[i].city & "\n") END
  END Show;

(* A stable merge sort: of equal elements the left one is taken first. *)
PROCEDURE StableSort (VAR a: ARRAY OF Entry.T) =
  VAR buf := NEW (REF ARRAY OF Entry.T, NUMBER (a));

  PROCEDURE Sort (lo, hi: INTEGER) =
    VAR mid, i, j, k: INTEGER;
    BEGIN
      IF hi - lo < 2 THEN RETURN END;
      mid := (lo + hi) DIV 2;
      Sort (lo, mid);
      Sort (mid, hi);
      i := lo; j := mid; k := lo;
      WHILE i < mid OR j < hi DO
        IF j = hi OR i < mid AND Entry.Compare (a[i], a[j]) <= 0 THEN
          buf[k] := a[i]; INC (i)
        ELSE
          buf[k] := a[j]; INC (j)
        END;
        INC (k)
      END;
      SUBARRAY (a, lo, hi - lo) := SUBARRAY (buf^, lo, hi - lo)
    END Sort;

  BEGIN
    Sort (0, NUMBER (a))
  END StableSort;

(* Many entries with few different cities: a stable sort keeps the numbers
   of the entries of every city in order. *)
PROCEDURE Stable (READONLY a: ARRAY OF Entry.T): BOOLEAN =
  BEGIN
    FOR i := 1 TO LAST (a) DO
      IF Text.Equal (a[i - 1].city, a[i].city)
         AND Text.Compare (a[i - 1].country, a[i].country) > 0 THEN
        RETURN FALSE
      END
    END;
    RETURN TRUE
  END Stable;

VAR
  a := NEW (REF ARRAY OF Entry.T, NUMBER (Data));
  many := NEW (REF ARRAY OF Entry.T, 300);
  copy := NEW (REF ARRAY OF Entry.T, 300);
  cities := ARRAY [0 .. 2] OF TEXT {"Oslo", "Bergen", "Molde"};
  list, l: TextList.T;

BEGIN
  a^ := Data;
  Show ("The data:", a^);
  StableSort (a^);
  Show ("Sorted by city with a stable merge sort:", a^);
  a^ := Data;
  EntryArraySort.Sort (a^);
  Show ("Sorted by city with ArraySort (quicksort):", a^);

  (* the country is a number of three digits in the order of the data *)
  FOR i := 0 TO LAST (many^) DO
    many[i] := Entry.T {Text.FromChar (VAL (ORD ('0') + i DIV 100, CHAR))
                          & Text.FromChar (VAL (ORD ('0') + i DIV 10 MOD 10, CHAR))
                          & Text.FromChar (VAL (ORD ('0') + i MOD 10, CHAR)),
                        cities[(i * 7) MOD 3]}
  END;
  copy^ := many^;
  StableSort (copy^);
  IO.Put ("300 entries of 3 cities, stable after the merge sort: ");
  IF Stable (copy^) THEN IO.Put ("yes\n") ELSE IO.Put ("no\n") END;
  copy^ := many^;
  EntryArraySort.Sort (copy^);
  IO.Put ("300 entries of 3 cities, stable after ArraySort:      ");
  IF Stable (copy^) THEN IO.Put ("yes\n") ELSE IO.Put ("no\n") END;

  (* ListSort on texts, by their whole value: equal texts are equal *)
  list := TextList.List3 ("pear", "apple", "fig");
  list := TextList.Append (list, TextList.List2 ("apple", "date"));
  list := TextListSort.Sort (list);
  IO.Put ("TextListSort:");
  l := list;
  WHILE l # NIL DO IO.Put (" " & l.head); l := l.tail END;
  IO.Put ("\n")
END SortStability.
