(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Brace expansion: https://rosettacode.org/wiki/Brace_expansion *)

MODULE BraceExpansion EXPORTS Main;

IMPORT IO, Text, TextSeq;

(* A group {a,b,...} expands to its alternatives, each expanded in turn;
   a group without a comma at its own level, or without its closing brace,
   is no group and stays as it is. A backslash keeps the next character
   from being special, and both stay in the output. The expansions of a
   text are the products of the expansions of its parts, in order. *)

VAR s: TEXT; len: CARDINAL;

PROCEDURE Product (a, b: TextSeq.T): TextSeq.T =
  VAR r := NEW (TextSeq.T).init (a.size () * b.size ());
  BEGIN
    FOR i := 0 TO a.size () - 1 DO
      FOR j := 0 TO b.size () - 1 DO r.addhi (a.get (i) & b.get (j)) END
    END;
    RETURN r
  END Product;

PROCEDURE Append (a: TextSeq.T; t: TEXT): TextSeq.T =
  VAR r := NEW (TextSeq.T).init (a.size ());
  BEGIN
    FOR i := 0 TO a.size () - 1 DO r.addhi (a.get (i) & t) END;
    RETURN r
  END Append;

PROCEDURE One (t: TEXT): TextSeq.T =
  VAR r := NEW (TextSeq.T).init (1);
  BEGIN
    r.addhi (t);
    RETURN r
  END One;

(* The expansions of the text from pos up to a ',' or '}' of the group it
   is in (depth > 0), or to the end. *)
PROCEDURE Item (VAR pos: CARDINAL; depth: CARDINAL): TextSeq.T =
  VAR out := One (""); c: CHAR; g: TextSeq.T; save: CARDINAL;
  BEGIN
    WHILE pos < len DO
      c := Text.GetChar (s, pos);
      IF depth > 0 AND (c = ',' OR c = '}') THEN RETURN out END;
      IF c = '{' THEN
        save := pos;
        INC (pos);
        g := Group (pos, depth + 1);
        IF g # NIL THEN
          out := Product (out, g)
        ELSE
          pos := save + 1;
          out := Append (out, "{")
        END
      ELSIF c = '\\' AND pos + 1 < len THEN
        out := Append (out, Text.Sub (s, pos, 2));
        INC (pos, 2)
      ELSE
        out := Append (out, Text.FromChar (c));
        INC (pos)
      END
    END;
    RETURN out
  END Item;

(* After a '{': the alternatives up to the matching '}', or NIL if there is
   none. Without a comma it is the text in braces, expanded. *)
PROCEDURE Group (VAR pos: CARDINAL; depth: CARDINAL): TextSeq.T =
  VAR out := NEW (TextSeq.T).init (); comma := FALSE; g: TextSeq.T;
  BEGIN
    WHILE pos < len DO
      g := Item (pos, depth);
      IF pos >= len THEN RETURN NIL END;
      FOR i := 0 TO g.size () - 1 DO out.addhi (g.get (i)) END;
      IF Text.GetChar (s, pos) = '}' THEN
        INC (pos);
        IF comma THEN RETURN out END;
        g := NEW (TextSeq.T).init (out.size ());
        FOR i := 0 TO out.size () - 1 DO g.addhi ("{" & out.get (i) & "}") END;
        RETURN g
      END;
      comma := TRUE;                     (* a ',' *)
      INC (pos)
    END;
    RETURN NIL
  END Group;

PROCEDURE Expand (t: TEXT) =
  VAR pos: CARDINAL := 0; r: TextSeq.T;
  BEGIN
    s := t;
    len := Text.Length (t);
    r := Item (pos, 0);
    IO.Put (t & "\n");
    FOR i := 0 TO r.size () - 1 DO IO.Put ("    " & r.get (i) & "\n") END;
    IO.Put ("\n")
  END Expand;

BEGIN
  Expand ("~/{Downloads,Pictures}/*.{jpg,gif,png}");
  Expand ("It{{em,alic}iz,erat}e{d,}, please.");
  Expand ("{,{,gotta have{ ,\\, again\\, }}more }cowbell!");
  Expand ("{}} some }{,{\\\\{ edge, edge} \\,}{ cases, {here} \\\\\\\\\\}")
END BraceExpansion.
