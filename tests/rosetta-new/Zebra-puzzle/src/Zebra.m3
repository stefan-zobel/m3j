(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Zebra puzzle: https://rosettacode.org/wiki/Zebra_puzzle *)

MODULE Zebra EXPORTS Main;

IMPORT IO, Fmt;

(* Every attribute is a permutation of the five houses: house[v] is the
   house (0 .. 4, from the left) of the value v. The permutations are tried
   attribute by attribute, and every rule is checked as soon as all its
   attributes are fixed, so that most permutations are cut off early. All
   solutions are counted. *)

TYPE
  Perm = ARRAY [0 .. 4] OF [0 .. 4];
  Color = {Red, Green, White, Yellow, Blue};
  Nation = {English, Swede, Dane, Norwegian, German};
  Drink = {Tea, Coffee, Milk, Beer, Water};
  Smoke = {PallMall, Dunhill, Blend, BlueMaster, Prince};
  Pet = {Dog, Birds, Cats, Horse, Zebra};

CONST
  ColorNames = ARRAY Color OF TEXT {"red", "green", "white", "yellow", "blue"};
  NationNames = ARRAY Nation OF TEXT {"English", "Swede", "Dane", "Norwegian", "German"};
  DrinkNames = ARRAY Drink OF TEXT {"tea", "coffee", "milk", "beer", "water"};
  SmokeNames = ARRAY Smoke OF TEXT {"Pall Mall", "Dunhill", "Blend", "Blue Master", "Prince"};
  PetNames = ARRAY Pet OF TEXT {"dog", "birds", "cats", "horse", "zebra"};

VAR
  perms: ARRAY [0 .. 119] OF Perm;
  nPerms := 0;
  color, nation, drink, smoke, pet: Perm;
  solutions := 0;
  checked := 0;

PROCEDURE MakePerms (VAR p: Perm; k: CARDINAL) =
  VAR t: [0 .. 4];
  BEGIN
    IF k = 5 THEN perms[nPerms] := p; INC (nPerms); RETURN END;
    FOR i := k TO 4 DO
      t := p[k]; p[k] := p[i]; p[i] := t;
      MakePerms (p, k + 1);
      t := p[k]; p[k] := p[i]; p[i] := t
    END
  END MakePerms;

PROCEDURE NextTo (a, b: INTEGER): BOOLEAN =
  BEGIN
    RETURN ABS (a - b) = 1
  END NextTo;

PROCEDURE Show () =
  VAR row: ARRAY [0 .. 4] OF TEXT;
  BEGIN
    IO.Put ("house  color   nation     drink   smoke        pet\n");
    FOR h := 0 TO 4 DO
      FOR c := FIRST (Color) TO LAST (Color) DO IF color[ORD (c)] = h THEN row[0] := ColorNames[c] END END;
      FOR c := FIRST (Nation) TO LAST (Nation) DO IF nation[ORD (c)] = h THEN row[1] := NationNames[c] END END;
      FOR c := FIRST (Drink) TO LAST (Drink) DO IF drink[ORD (c)] = h THEN row[2] := DrinkNames[c] END END;
      FOR c := FIRST (Smoke) TO LAST (Smoke) DO IF smoke[ORD (c)] = h THEN row[3] := SmokeNames[c] END END;
      FOR c := FIRST (Pet) TO LAST (Pet) DO IF pet[ORD (c)] = h THEN row[4] := PetNames[c] END END;
      IO.Put (Fmt.Pad (Fmt.Int (h + 1), 5, ' ', Fmt.Align.Left) & "  "
                & Fmt.Pad (row[0], 8, ' ', Fmt.Align.Left)
                & Fmt.Pad (row[1], 11, ' ', Fmt.Align.Left)
                & Fmt.Pad (row[2], 8, ' ', Fmt.Align.Left)
                & Fmt.Pad (row[3], 13, ' ', Fmt.Align.Left) & row[4] & "\n")
    END;
    FOR n := FIRST (Nation) TO LAST (Nation) DO
      IF nation[ORD (n)] = pet[ORD (Pet.Zebra)] THEN
        IO.Put ("The " & NationNames[n] & " owns the zebra.\n")
      END;
      IF nation[ORD (n)] = drink[ORD (Drink.Water)] THEN
        IO.Put ("The " & NationNames[n] & " drinks water.\n")
      END
    END
  END Show;

VAR p0 := Perm {0, 1, 2, 3, 4};

BEGIN
  MakePerms (p0, 0);
  FOR a := 0 TO nPerms - 1 DO
    color := perms[a];
    INC (checked);
    (* 6: the green house is immediately to the left of the white one *)
    IF color[ORD (Color.Green)] + 1 = color[ORD (Color.White)] THEN
      FOR b := 0 TO nPerms - 1 DO
        nation := perms[b];
        INC (checked);
        (* 2: the English man lives in the red house; 10: the Norwegian in the
           first house; 15: the Norwegian lives next to the blue house *)
        IF nation[ORD (Nation.English)] = color[ORD (Color.Red)]
           AND nation[ORD (Nation.Norwegian)] = 0
           AND NextTo (nation[ORD (Nation.Norwegian)], color[ORD (Color.Blue)]) THEN
          FOR c := 0 TO nPerms - 1 DO
            drink := perms[c];
            INC (checked);
            (* 4: the Dane drinks tea; 5: coffee in the green house;
               9: milk in the middle house *)
            IF drink[ORD (Drink.Tea)] = nation[ORD (Nation.Dane)]
               AND drink[ORD (Drink.Coffee)] = color[ORD (Color.Green)]
               AND drink[ORD (Drink.Milk)] = 2 THEN
              FOR d := 0 TO nPerms - 1 DO
                smoke := perms[d];
                INC (checked);
                (* 8: Dunhill in the yellow house; 13: the Blue Master smoker
                   drinks beer; 14: the German smokes Prince *)
                IF smoke[ORD (Smoke.Dunhill)] = color[ORD (Color.Yellow)]
                   AND smoke[ORD (Smoke.BlueMaster)] = drink[ORD (Drink.Beer)]
                   AND smoke[ORD (Smoke.Prince)] = nation[ORD (Nation.German)] THEN
                  FOR e := 0 TO nPerms - 1 DO
                    pet := perms[e];
                    INC (checked);
                    (* 3: the Swede has a dog; 7: the Pall Mall smoker has
                       birds; 11: the Blend smoker lives next to the cats;
                       12: the horse lives next to the Dunhill smoker *)
                    IF pet[ORD (Pet.Dog)] = nation[ORD (Nation.Swede)]
                       AND pet[ORD (Pet.Birds)] = smoke[ORD (Smoke.PallMall)]
                       AND NextTo (smoke[ORD (Smoke.Blend)], pet[ORD (Pet.Cats)])
                       AND NextTo (pet[ORD (Pet.Horse)], smoke[ORD (Smoke.Dunhill)]) THEN
                      INC (solutions);
                      Show ()
                    END
                  END
                END
              END
            END
          END
        END
      END
    END
  END;
  IO.Put (Fmt.Int (solutions) & " solution(s), " & Fmt.Int (checked) & " permutations tried\n")
END Zebra.
