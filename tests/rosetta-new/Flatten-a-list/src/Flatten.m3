(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Flatten a list: https://rosettacode.org/wiki/Flatten_a_list *)

MODULE Flatten EXPORTS Main;

IMPORT IO, Fmt, Text, RefList;

(* A nested list is a RefList.T whose elements are numbers (REF INTEGER)
   or nested lists. It is read from its written form, flattened by
   recursion, and flattened again with a stack of the lists still to
   walk, in place of the recursion. *)

TYPE Int = REF INTEGER;

EXCEPTION Syntax;

(* --------------------------------------------------------- reading *)

VAR src: TEXT; pos: CARDINAL;

PROCEDURE Peek (): CHAR =
  BEGIN
    WHILE pos < Text.Length (src) AND Text.GetChar (src, pos) = ' ' DO INC (pos) END;
    IF pos < Text.Length (src) THEN RETURN Text.GetChar (src, pos) END;
    RETURN '\000'
  END Peek;

PROCEDURE ReadItem (): REFANY RAISES {Syntax} =
  VAR n: Int;
  BEGIN
    CASE Peek () OF
    | '[' => RETURN ReadList ()
    | '0' .. '9' =>
        n := NEW (Int);
        n^ := 0;
        WHILE pos < Text.Length (src) AND Text.GetChar (src, pos) IN SET OF CHAR {'0' .. '9'} DO
          n^ := 10 * n^ + ORD (Text.GetChar (src, pos)) - ORD ('0');
          INC (pos)
        END;
        RETURN n
    ELSE RAISE Syntax
    END
  END ReadItem;

PROCEDURE ReadList (): RefList.T RAISES {Syntax} =
  VAR items: RefList.T := NIL;
  BEGIN
    INC (pos);                       (* the '[' *)
    IF Peek () = ']' THEN INC (pos); RETURN NIL END;
    LOOP
      items := RefList.Cons (ReadItem (), items);
      CASE Peek () OF
      | ',' => INC (pos)
      | ']' => INC (pos); EXIT
      ELSE RAISE Syntax
      END
    END;
    RETURN RefList.ReverseD (items)
  END ReadList;

PROCEDURE Parse (t: TEXT): RefList.T RAISES {Syntax} =
  BEGIN
    src := t;
    pos := 0;
    IF Peek () # '[' THEN RAISE Syntax END;
    RETURN ReadList ()
  END Parse;

(* --------------------------------------------------------- writing *)

PROCEDURE Format (x: REFANY): TEXT =
  VAR s := "["; l: RefList.T;
  BEGIN
    TYPECASE x OF
    | NULL => RETURN "[]"
    | Int (n) => RETURN Fmt.Int (n^)
    | RefList.T (list) =>
        l := list;
        WHILE l # NIL DO
          s := s & Format (l.head);
          l := l.tail;
          IF l # NIL THEN s := s & ", " END
        END;
        RETURN s & "]"
    ELSE RETURN "?"
    END
  END Format;

(* ------------------------------------------------------- flattening *)

PROCEDURE FlattenRec (x: RefList.T): RefList.T =
  VAR result: RefList.T := NIL;

  PROCEDURE Walk (l: RefList.T) =
    BEGIN
      WHILE l # NIL DO
        TYPECASE l.head OF
        | NULL =>                         (* an empty list *)
        | RefList.T (sub) => Walk (sub)
        ELSE result := RefList.Cons (l.head, result)
        END;
        l := l.tail
      END
    END Walk;

  BEGIN
    Walk (x);
    RETURN RefList.ReverseD (result)
  END FlattenRec;

PROCEDURE FlattenIter (x: RefList.T): RefList.T =
  VAR
    result: RefList.T := NIL;
    stack := RefList.List1 (x);      (* the rests of the lists to walk *)
    l: RefList.T;
  BEGIN
    WHILE stack # NIL DO
      l := stack.head;
      stack := stack.tail;
      IF l # NIL THEN
        stack := RefList.Cons (l.tail, stack);
        TYPECASE l.head OF
        | NULL =>
        | RefList.T (sub) => stack := RefList.Cons (sub, stack)
        ELSE result := RefList.Cons (l.head, result)
        END
      END
    END;
    RETURN RefList.ReverseD (result)
  END FlattenIter;

PROCEDURE Show (t: TEXT) =
  VAR l: RefList.T;
  BEGIN
    TRY
      l := Parse (t);
      IO.Put (Format (l) & "\n  -> " & Format (FlattenRec (l)) & "\n");
      IO.Put ("  -> " & Format (FlattenIter (l)) & " (without recursion)\n")
    EXCEPT
      Syntax => IO.Put (t & ": syntax error at " & Fmt.Int (pos) & "\n")
    END
  END Show;

BEGIN
  Show ("[[1], 2, [[3, 4], 5], [[[]]], [[[6]]], 7, 8, []]");
  Show ("[]");
  Show ("[[[[[[[[[[42]]]]]]]]]]");
  Show ("[1, [2, [3, [4, [5]]]], [[[6], 7], 8], 9]");
  Show ("[1, [2, 3]")
END Flatten.
