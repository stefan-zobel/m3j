(* The generic tables of the library: TextIntTbl. *)

MODULE Tables EXPORTS Main;

IMPORT IO, Fmt, TextIntTbl, TextArraySort;

VAR
  population := NEW (TextIntTbl.Default).init ();
  n: INTEGER;
  city: TEXT;

PROCEDURE Lookup (name: TEXT) =
  VAR thousands: INTEGER;
  BEGIN
    IF population.get (name, thousands) THEN
      IO.Put (name & ": " & Fmt.Int (thousands) & " thousand\n");
    ELSE
      IO.Put (name & ": unknown\n");
    END;
  END Lookup;

BEGIN
  EVAL population.put ("Zurich", 436);
  EVAL population.put ("Palo Alto", 68);
  EVAL population.put ("Ivrea", 23);
  EVAL population.put ("Cambridge", 118);
  IF population.put ("Ivrea", 24) THEN IO.Put ("Ivrea updated\n") END;
  Lookup ("Palo Alto");
  Lookup ("Cupertino");
  EVAL population.delete ("Cambridge", n);
  IO.Put (Fmt.Int (population.size ()) & " cities:\n");

  (* The iterator visits the entries in no particular order, so the
     program collects and sorts the keys. *)
  VAR
    cities := NEW (REF ARRAY OF TEXT, population.size ());
    i := 0;
    it := population.iterate ();
  BEGIN
    WHILE it.next (city, n) DO
      cities[i] := city;
      INC (i);
    END;
    TextArraySort.Sort (cities^);
    FOR j := 0 TO LAST (cities^) DO Lookup (cities[j]) END;
  END;
END Tables.
