(* The frequencies of the words of the standard input, counted in a binary
   search tree. *)

MODULE WordFreq EXPORTS Main;

IMPORT IO, Fmt, Text, TextWr, Wr, ASCII, Thread;

<*FATAL Wr.Failure, Thread.Alerted*>

TYPE
  Tree = REF Node;
  Node = RECORD
    word: TEXT;
    count: CARDINAL := 1;
    left, right: Tree := NIL;
  END;
  Nodes = REF ARRAY OF Tree;

VAR
  root: Tree := NIL;
  distinct := 0;                (* the number of nodes *)

(* Count adds one occurrence of word to the tree t. *)
PROCEDURE Count (VAR t: Tree; word: TEXT) =
  BEGIN
    IF t = NIL THEN
      t := NEW (Tree, word := word);
      INC (distinct);
    ELSE
      CASE Text.Compare (word, t.word) OF
      | -1 => Count (t.left, word);
      | 0 => INC (t.count);
      | 1 => Count (t.right, word);
      END;
    END;
  END Count;

(* CountWords counts the words of line, in small letters. *)
PROCEDURE CountWords (line: TEXT) =
  VAR
    i := 0;
    end := Text.Length (line);
    wr := TextWr.New ();
  BEGIN
    WHILE i < end DO
      WHILE i < end AND NOT Text.GetChar (line, i) IN ASCII.Letters DO
        INC (i);
      END;
      IF i < end THEN
        WHILE i < end AND Text.GetChar (line, i) IN ASCII.Letters DO
          Wr.PutChar (wr, ASCII.Lower[Text.GetChar (line, i)]);
          INC (i);
        END;
        Count (root, TextWr.ToText (wr));
      END;
    END;
  END CountWords;

(* Collect stores the nodes of t into nodes, in alphabetical order, from
   the index next on. *)
PROCEDURE Collect (t: Tree; nodes: Nodes; VAR next: CARDINAL) =
  BEGIN
    IF t # NIL THEN
      Collect (t.left, nodes, next);
      nodes[next] := t;
      INC (next);
      Collect (t.right, nodes, next);
    END;
  END Collect;

(* SortByCount sorts the nodes by decreasing count, by insertion; nodes
   with equal counts keep their order. *)
PROCEDURE SortByCount (nodes: Nodes) =
  BEGIN
    FOR i := 1 TO LAST (nodes^) DO
      VAR
        t := nodes[i];
        j := i;
      BEGIN
        WHILE j > 0 AND nodes[j - 1].count < t.count DO
          nodes[j] := nodes[j - 1];
          DEC (j);
        END;
        nodes[j] := t;
      END;
    END;
  END SortByCount;

VAR
  nodes: Nodes;
  n: CARDINAL := 0;

BEGIN
  TRY
    WHILE NOT IO.EOF () DO CountWords (IO.GetLine ()) END;
  EXCEPT
    IO.Error => IO.Put ("cannot read the input\n");
  END;
  nodes := NEW (Nodes, distinct);
  Collect (root, nodes, n);
  IO.Put (Fmt.Int (distinct) & " different words, the first five:");
  FOR i := 0 TO 4 DO IO.Put (" " & nodes[i].word) END;
  IO.Put ("\n");
  SortByCount (nodes);
  FOR i := 0 TO 7 DO
    IO.Put (Fmt.Pad (Fmt.Int (nodes[i].count), 3) & "  " & nodes[i].word
              & "\n");
  END;
END WordFreq.
