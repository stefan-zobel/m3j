(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Hash join: https://rosettacode.org/wiki/Hash_join *)

MODULE HashJoin EXPORTS Main;

IMPORT IO, Fmt, TextRefTbl, RefSeq;

(* The hash phase puts every row of the first table into a hash table,
   under the value of its join column; the rows with the same value go into
   a sequence, in their order. The join phase looks up the join column of
   every row of the second table. *)

TYPE
  Person = REF RECORD age: INTEGER; name: TEXT END;
  Nemesis = REF RECORD character, nemesis: TEXT END;

CONST
  Ages = ARRAY OF INTEGER {27, 18, 28, 18, 28};
  Names = ARRAY OF TEXT {"Jonah", "Alan", "Glory", "Popeye", "Alan"};
  Characters = ARRAY OF TEXT {"Jonah", "Jonah", "Alan", "Alan", "Glory", "Bob"};
  Nemeses = ARRAY OF TEXT {"Whales", "Spiders", "Ghosts", "Zombies", "Buffy",
                           "nobody"};

VAR
  a := NEW (REF ARRAY OF Person, NUMBER (Ages));
  b := NEW (REF ARRAY OF Nemesis, NUMBER (Characters));
  index := NEW (TextRefTbl.Default).init ();
  rows: REFANY;
  seq: RefSeq.T;
  count := 0;

PROCEDURE Row (p: Person; n: Nemesis) =
  BEGIN
    IO.Put (Fmt.Pad (Fmt.Int (p.age), 7, ' ', Fmt.Align.Left)
              & Fmt.Pad (p.name, 8, ' ', Fmt.Align.Left) & "| "
              & Fmt.Pad (n.character, 12, ' ', Fmt.Align.Left)
              & n.nemesis & "\n")
  END Row;

BEGIN
  FOR i := 0 TO LAST (Ages) DO
    a[i] := NEW (Person, age := Ages[i], name := Names[i])
  END;
  FOR i := 0 TO LAST (Characters) DO
    b[i] := NEW (Nemesis, character := Characters[i], nemesis := Nemeses[i])
  END;

  (* hash phase *)
  FOR i := 0 TO LAST (a^) DO
    IF index.get (a[i].name, rows) THEN
      seq := rows
    ELSE
      seq := NEW (RefSeq.T).init ();
      EVAL index.put (a[i].name, seq)
    END;
    seq.addhi (a[i])
  END;

  (* join phase *)
  IO.Put ("A.Age  A.Name  | B.Character B.Nemesis\n");
  IO.Put ("---------------+----------------------\n");
  FOR i := 0 TO LAST (b^) DO
    IF index.get (b[i].character, rows) THEN
      seq := rows;
      FOR j := 0 TO seq.size () - 1 DO
        Row (seq.get (j), b[i]);
        INC (count)
      END
    END
  END;
  IO.Put (Fmt.Int (count) & " rows\n")
END HashJoin.
