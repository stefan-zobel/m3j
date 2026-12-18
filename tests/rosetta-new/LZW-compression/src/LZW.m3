(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task LZW compression: https://rosettacode.org/wiki/LZW_compression *)

MODULE LZW EXPORTS Main;

IMPORT IO, Fmt, Text, TextIntTbl, IntSeq;

(* The dictionary starts with the 256 single characters; the compressor
   emits the code of the longest known prefix and adds that prefix plus the
   next character. The decompressor rebuilds the same dictionary from the
   codes, one step behind, with the special case of a code that is not yet
   in its dictionary (the "cScSc" case). *)

PROCEDURE Compress (s: TEXT): IntSeq.T =
  VAR
    dict := NEW (TextIntTbl.Default).init ();
    codes := NEW (IntSeq.T).init ();
    w := "";
    wc: TEXT;
    code, next := 256;
  BEGIN
    FOR c := 0 TO 255 DO EVAL dict.put (Text.FromChar (VAL (c, CHAR)), c) END;
    FOR i := 0 TO Text.Length (s) - 1 DO
      wc := w & Text.FromChar (Text.GetChar (s, i));
      IF dict.get (wc, code) THEN
        w := wc
      ELSE
        EVAL dict.get (w, code);
        codes.addhi (code);
        EVAL dict.put (wc, next);
        INC (next);
        w := Text.FromChar (Text.GetChar (s, i))
      END
    END;
    IF Text.Length (w) > 0 THEN
      EVAL dict.get (w, code);
      codes.addhi (code)
    END;
    RETURN codes
  END Compress;

PROCEDURE Decompress (codes: IntSeq.T): TEXT =
  VAR
    dict := NEW (REF ARRAY OF TEXT, 256 + codes.size ());
    size := 256;
    w, entry, result: TEXT;
    k: INTEGER;
  BEGIN
    IF codes.size () = 0 THEN RETURN "" END;
    FOR c := 0 TO 255 DO dict[c] := Text.FromChar (VAL (c, CHAR)) END;
    w := dict[codes.get (0)];
    result := w;
    FOR i := 1 TO codes.size () - 1 DO
      k := codes.get (i);
      IF k < size THEN
        entry := dict[k]
      ELSE
        entry := w & Text.Sub (w, 0, 1)    (* the code being defined now *)
      END;
      result := result & entry;
      dict[size] := w & Text.Sub (entry, 0, 1);
      INC (size);
      w := entry
    END;
    RETURN result
  END Decompress;

PROCEDURE Show (s: TEXT; list: BOOLEAN) =
  VAR codes := Compress (s); back := Decompress (codes);
  BEGIN
    IF list THEN
      IO.Put ("\"" & s & "\" ->");
      FOR i := 0 TO codes.size () - 1 DO IO.Put (" " & Fmt.Int (codes.get (i))) END;
      IO.Put ("\n")
    END;
    IO.Put ("  " & Fmt.Int (Text.Length (s)) & " characters, " & Fmt.Int (codes.size ())
              & " codes, decompressed equal: " & Fmt.Bool (Text.Equal (s, back)) & "\n")
  END Show;

VAR long := "";

BEGIN
  Show ("TOBEORNOTTOBEORTOBEORNOT", TRUE);
  Show ("aaaaaaaaaaaaaaaaaaaaaaaa", TRUE);
  Show ("abababababab", TRUE);
  Show ("", TRUE);
  FOR i := 1 TO 200 DO
    long := long & "The rain in Spain stays mainly in the plain. " & Fmt.Int (i MOD 7)
  END;
  IO.Put ("a long text:\n");
  Show (long, FALSE)
END LZW.
