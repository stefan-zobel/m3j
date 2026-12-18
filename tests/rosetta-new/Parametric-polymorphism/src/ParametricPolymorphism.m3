(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Parametric polymorphism: https://rosettacode.org/wiki/Parametric_polymorphism *)

(* A binary tree that is parametric over the type of its values: the
   generic interface Tree(Elem) and its module, instantiated in the
   m3makefile for integers (IntTree) and texts (TextTree).  Tree.Map maps
   a tree to one of the same type; the generic TreeMap(From, To) maps a
   tree of one type to a tree of another, and folds it to a value:
   IntTextMap = TreeMap(IntTree, TextTree), and so on.  The signatures,
   for the instance IntTree:

     IntTree.Map: PROCEDURE (t: IntTree.T;
                             f: PROCEDURE (v: INTEGER): INTEGER): IntTree.T
     IntTextMap.Map: PROCEDURE (t: IntTree.T;
                                f: PROCEDURE (v: INTEGER): TEXT): TextTree.T *)

MODULE ParametricPolymorphism EXPORTS Main;

IMPORT IO, Fmt, Text, IntTree, TextTree, IntIntMap, IntTextMap, TextIntMap,
       TextTextMap;

PROCEDURE Square (v: INTEGER): INTEGER =
  BEGIN
    RETURN v * v;
  END Square;

PROCEDURE Negate (v: INTEGER): INTEGER =
  BEGIN
    RETURN -v;
  END Negate;

PROCEDURE Roman (v: INTEGER): TEXT =
  CONST
    Values = ARRAY OF INTEGER {100, 90, 50, 40, 10, 9, 5, 4, 1};
    Digits = ARRAY OF TEXT {"C", "XC", "L", "XL", "X", "IX", "V", "IV", "I"};
  VAR r := "";
  BEGIN
    FOR i := FIRST(Values) TO LAST(Values) DO
      WHILE v >= Values[i] DO
        r := r & Digits[i];
        DEC(v, Values[i]);
      END;
    END;
    RETURN r;
  END Roman;

PROCEDURE Sum (acc, v: INTEGER): INTEGER =
  BEGIN
    RETURN acc + v;
  END Sum;

PROCEDURE Join (acc: TEXT; v: INTEGER): TEXT =
  BEGIN
    IF Text.Empty(acc) THEN RETURN Roman(v) END;
    RETURN acc & "-" & Roman(v);
  END Join;

PROCEDURE Upper (w: TEXT): TEXT =
  VAR a := NEW(REF ARRAY OF CHAR, Text.Length(w));
  BEGIN
    Text.SetChars(a^, w);
    FOR i := FIRST(a^) TO LAST(a^) DO
      IF a[i] >= 'a' AND a[i] <= 'z' THEN
        a[i] := VAL(ORD(a[i]) - ORD('a') + ORD('A'), CHAR);
      END;
    END;
    RETURN Text.FromChars(a^);
  END Upper;

PROCEDURE Length (w: TEXT): INTEGER =
  BEGIN
    RETURN Text.Length(w);
  END Length;

PROCEDURE Letters (acc: INTEGER; w: TEXT): INTEGER =
  BEGIN
    RETURN acc + Text.Length(w);
  END Letters;

PROCEDURE Longest (acc: TEXT; w: TEXT): TEXT =
  BEGIN
    IF Text.Length(w) > Text.Length(acc) THEN RETURN w END;
    RETURN acc;
  END Longest;

PROCEDURE ShowInts (title: TEXT; t: IntTree.T) =
  BEGIN
    IO.Put(title & "\n");
    IO.Put("  shape:    " & IntTree.Format(t) & "\n");
    IO.Put("  in order: " & IntTree.InOrder(t) & "\n");
  END ShowInts;

PROCEDURE ShowTexts (title: TEXT; t: TextTree.T) =
  BEGIN
    IO.Put(title & "\n");
    IO.Put("  shape:    " & TextTree.Format(t) & "\n");
    IO.Put("  in order: " & TextTree.InOrder(t) & "\n");
  END ShowTexts;

CONST
  Numbers = ARRAY OF INTEGER {50, 30, 70, 20, 40, 60, 80, 35, 65, 30, 85};
  Words = ARRAY OF TEXT {"the", "quick", "brown", "fox", "jumps", "over",
                         "the", "lazy", "dog"};

VAR
  ints, squares, negated: IntTree.T := NIL;
  words, upper: TextTree.T := NIL;

BEGIN
  FOR i := FIRST(Numbers) TO LAST(Numbers) DO
    IntTree.Insert(ints, Numbers[i]);
  END;
  ShowInts("integers (30 is inserted twice):", ints);
  IO.Put("  size " & Fmt.Int(IntTree.Size(ints)) & ", height "
           & Fmt.Int(IntTree.Height(ints)) & "\n");
  IO.Put("  member 35: " & Fmt.Bool(IntTree.Member(ints, 35))
           & ", member 36: " & Fmt.Bool(IntTree.Member(ints, 36)) & "\n");

  squares := IntTree.Map(ints, Square);
  ShowInts("IntTree.Map(Square), INTEGER to INTEGER:", squares);
  negated := IntIntMap.Map(ints, Negate);
  ShowInts("IntIntMap.Map(Negate), the same shape, no longer in order:",
           negated);
  IO.Put("  member -35 by search: " & Fmt.Bool(IntTree.Member(negated, -35))
           & "\n");
  ShowTexts("IntTextMap.Map(Roman), INTEGER to TEXT:",
            IntTextMap.Map(ints, Roman));
  IO.Put("IntIntMap.Fold(Sum, 0): " & Fmt.Int(IntIntMap.Fold(ints, Sum, 0))
           & "\n");
  IO.Put("IntTextMap.Fold(Join, \"\"): " & IntTextMap.Fold(ints, Join, "")
           & "\n\n");

  FOR i := FIRST(Words) TO LAST(Words) DO
    TextTree.Insert(words, Words[i]);
  END;
  ShowTexts("texts (\"the\" is inserted twice):", words);
  IO.Put("  size " & Fmt.Int(TextTree.Size(words)) & ", height "
           & Fmt.Int(TextTree.Height(words)) & "\n");
  IO.Put("  member \"fox\": " & Fmt.Bool(TextTree.Member(words, "fox"))
           & ", member \"cat\": " & Fmt.Bool(TextTree.Member(words, "cat"))
           & "\n");
  upper := TextTree.Map(words, Upper);
  ShowTexts("TextTree.Map(Upper), TEXT to TEXT:", upper);
  ShowInts("TextIntMap.Map(Length), TEXT to INTEGER:",
           TextIntMap.Map(words, Length));
  IO.Put("TextIntMap.Fold(Letters, 0): "
           & Fmt.Int(TextIntMap.Fold(words, Letters, 0)) & "\n");
  IO.Put("TextTextMap.Fold(Longest, \"\"): \""
           & TextTextMap.Fold(words, Longest, "") & "\"\n");
END ParametricPolymorphism.
