(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Object serialization:
   https://rosettacode.org/wiki/Object_serialization *)

MODULE ObjectSerialization EXPORTS Main;

IMPORT IO, Fmt, Pickle, FileWr, FileRd, Wr, Rd, FS, OSError, Thread;

(* Pickles write any traced data to a writer and read it back, objects of
   subtypes, shared references and cycles included. Here a list of objects
   of a small hierarchy goes into a file and comes back from it; their
   methods work on the copies, since a pickle keeps the type of every
   object. *)

<*FATAL Pickle.Error, Wr.Failure, Rd.Failure, Rd.EndOfFile, Thread.Alerted,
        OSError.E*>

TYPE
  Animal = OBJECT
    name: TEXT;
    next: Animal := NIL;
  METHODS
    describe (): TEXT := DescribeAnimal;
  END;

  Dog = Animal OBJECT
    tricks: REF ARRAY OF TEXT;
  OVERRIDES
    describe := DescribeDog;
  END;

  Cat = Animal OBJECT
    lives: [0 .. 9];
    friend: Animal := NIL;
  OVERRIDES
    describe := DescribeCat;
  END;

PROCEDURE DescribeAnimal (a: Animal): TEXT =
  BEGIN
    RETURN "an animal called " & a.name
  END DescribeAnimal;

PROCEDURE DescribeDog (d: Dog): TEXT =
  VAR s := "a dog called " & d.name & " who can";
  BEGIN
    FOR i := 0 TO LAST (d.tricks^) DO
      IF i > 0 THEN s := s & " and" END;
      s := s & " " & d.tricks[i]
    END;
    RETURN s
  END DescribeDog;

PROCEDURE DescribeCat (c: Cat): TEXT =
  VAR s := "a cat called " & c.name & " with " & Fmt.Int (c.lives) & " lives";
  BEGIN
    IF c.friend # NIL THEN s := s & ", a friend of " & c.friend.name END;
    RETURN s
  END DescribeCat;

PROCEDURE Show (title: TEXT; first: Animal) =
  VAR a := first;
  BEGIN
    IO.Put (title & "\n");
    WHILE a # NIL DO
      IO.Put ("  " & a.describe () & "\n");
      a := a.next
    END
  END Show;

CONST File = "objects.dat";

VAR
  rex := NEW (Dog, name := "Rex", tricks := NEW (REF ARRAY OF TEXT, 2));
  tom := NEW (Cat, name := "Tom", lives := 9);
  generic := NEW (Animal, name := "Generic");
  copy: Animal;
  wr: Wr.T;
  rd: Rd.T;
  cat: Cat;

BEGIN
  rex.tricks[0] := "sit";
  rex.tricks[1] := "roll over";
  tom.friend := rex;
  rex.next := tom;
  tom.next := generic;

  Show ("Before:", rex);

  wr := FileWr.Open (File);
  Pickle.Write (wr, rex);
  Wr.Close (wr);

  rd := FileRd.Open (File);
  copy := Pickle.Read (rd);
  Rd.Close (rd);
  FS.DeleteFile (File);

  Show ("After reading them back:", copy);

  (* the friend of the cat is the same object as the first of the list *)
  cat := NARROW (copy.next, Cat);
  IO.Put ("the cat's friend is the dog of the list: "
            & Fmt.Bool (cat.friend = copy) & "\n");
  IO.Put ("the copies are new objects: " & Fmt.Bool (copy # rex) & "\n")
END ObjectSerialization.
