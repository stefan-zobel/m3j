(* BITS FOR cannot be applied to a type that is or contains a traced
   reference: a restriction of CM3 that m3j shares (2.2.5 leaves the sizes
   allowed to the implementation). Each type marked "error" is one; the
   others are legal. *)

MODULE PackedTraced EXPORTS Main;

TYPE
  W   = [0 .. BITSIZE (ADDRESS) - 1];
  O   = OBJECT END;
  Rec = RECORD r: REFANY;  n: INTEGER END;
  U   = UNTRACED REF INTEGER;

  P1 = BITS NUMBER (W) FOR REFANY;                    (* error *)
  P2 = BITS NUMBER (W) FOR TEXT;                      (* error *)
  P3 = BITS NUMBER (W) FOR O;                         (* error *)
  P4 = BITS BITSIZE (Rec) FOR Rec;                    (* error *)
  P5 = ARRAY [0 .. 3] OF BITS NUMBER (W) FOR REFANY;  (* error *)

  Q1 = BITS NUMBER (W) FOR U;
  Q2 = BITS NUMBER (W) FOR PROCEDURE ();
  Q3 = RECORD b: BITS 8 FOR [0 .. 255];  r: REFANY;  c: BITS 4 FOR [0 .. 15] END;

VAR
  p1: P1;  p2: P2;  p3: P3;  p4: P4;  p5: P5;
  q1: Q1;  q2: Q2;  q3: Q3;

BEGIN
  EVAL p1;  EVAL p2;  EVAL p3;  EVAL p4;  EVAL p5;
  EVAL q1;  EVAL q2;  EVAL q3;
END PackedTraced.
