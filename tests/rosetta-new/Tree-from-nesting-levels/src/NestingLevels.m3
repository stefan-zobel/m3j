(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Tree from nesting levels:
   https://rosettacode.org/wiki/Tree_from_nesting_levels *)

MODULE NestingLevels EXPORTS Main;

IMPORT IO, Fmt, Text;

(* A nested list is a list of items, each a number or a nested list. The
   number n of the input goes into a list nested n deep. *)

TYPE
  Item = OBJECT METHODS format (): TEXT END;

  Number = Item OBJECT
    n: INTEGER
  OVERRIDES
    format := FormatNumber
  END;

  List = Item OBJECT
    items: REF ARRAY OF Item := NIL;
    count: CARDINAL := 0;
  METHODS
    add (i: Item) := Add;
  OVERRIDES
    format := FormatList
  END;

PROCEDURE FormatNumber (x: Number): TEXT =
  BEGIN
    RETURN Fmt.Int (x.n)
  END FormatNumber;

PROCEDURE FormatList (l: List): TEXT =
  VAR s := "[";
  BEGIN
    FOR i := 0 TO l.count - 1 DO
      IF i > 0 THEN s := s & ", " END;
      s := s & l.items[i].format ()
    END;
    RETURN s & "]"
  END FormatList;

PROCEDURE Add (l: List; i: Item) =
  VAR bigger: REF ARRAY OF Item;
  BEGIN
    IF l.items = NIL THEN
      l.items := NEW (REF ARRAY OF Item, 4)
    ELSIF l.count = NUMBER (l.items^) THEN
      bigger := NEW (REF ARRAY OF Item, 2 * l.count);
      SUBARRAY (bigger^, 0, l.count) := l.items^;
      l.items := bigger
    END;
    l.items[l.count] := i;
    INC (l.count)
  END Add;

(* The lists that are open, from the outermost (depth 1) inwards. *)
PROCEDURE ToTree (READONLY levels: ARRAY OF CARDINAL): List =
  VAR
    open := NEW (REF ARRAY OF List, 1);
    depth := 1;
    bigger: REF ARRAY OF List;
    inner: List;
  BEGIN
    open[0] := NEW (List);
    FOR i := 0 TO LAST (levels) DO
      WITH n = levels[i] DO
        WHILE depth < n DO
          inner := NEW (List);
          open[depth - 1].add (inner);
          IF depth = NUMBER (open^) THEN
            bigger := NEW (REF ARRAY OF List, 2 * depth);
            SUBARRAY (bigger^, 0, depth) := open^;
            open := bigger
          END;
          open[depth] := inner;
          INC (depth)
        END;
        depth := MAX (n, 1);
        open[depth - 1].add (NEW (Number, n := n))
      END
    END;
    RETURN open[0]
  END ToTree;

(* The inverse: the depth of every number, which must be the number. *)
PROCEDURE Depths (l: List; depth: CARDINAL; VAR s: TEXT) =
  BEGIN
    FOR i := 0 TO l.count - 1 DO
      TYPECASE l.items[i] OF
      | Number (x) =>
          IF Text.Length (s) > 1 THEN s := s & ", " END;
          s := s & Fmt.Int (depth);
          IF x.n # depth THEN s := s & "(wrong)" END
      | List (sub) => Depths (sub, depth + 1, s)
      ELSE
      END
    END
  END Depths;

PROCEDURE Show (READONLY levels: ARRAY OF CARDINAL) =
  VAR s := "["; back := "["; tree: List;
  BEGIN
    FOR i := 0 TO LAST (levels) DO
      IF i > 0 THEN s := s & ", " END;
      s := s & Fmt.Int (levels[i])
    END;
    s := s & "]";
    tree := ToTree (levels);
    Depths (tree, 1, back);
    back := back & "]";
    IO.Put (Fmt.Pad (s, 26, ' ', Fmt.Align.Left) & " nests as "
              & tree.format () & "\n");
    IF NOT Text.Equal (s, back) THEN IO.Put ("  but its depths are " & back & "\n") END
  END Show;

BEGIN
  Show (ARRAY OF CARDINAL {});
  Show (ARRAY OF CARDINAL {1, 2, 4});
  Show (ARRAY OF CARDINAL {3, 1, 3, 1});
  Show (ARRAY OF CARDINAL {1, 2, 3, 1});
  Show (ARRAY OF CARDINAL {3, 2, 1, 3});
  Show (ARRAY OF CARDINAL {3, 3, 3, 1, 1, 3, 3, 3});
  Show (ARRAY OF CARDINAL {1, 5, 2, 6, 1})
END NestingLevels.
