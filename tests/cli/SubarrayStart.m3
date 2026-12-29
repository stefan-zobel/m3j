(* SUBARRAY of an array whose elements are not whole bytes has to start at
   a whole byte: a restriction of CM3 that m3j shares. A constant start
   that is not at one is a static error; each statement marked "error" is
   one, the others are legal. *)

MODULE SubarrayStart EXPORTS Main;

TYPE
  Nib = BITS 4 FOR [0 .. 15];
  Bit = BITS 1 FOR BOOLEAN;

VAR
  a: ARRAY [0 .. 7] OF Nib;
  bits: ARRAY [0 .. 31] OF Bit;

PROCEDURE P (<*UNUSED*> READONLY x: ARRAY OF Nib) = BEGIN END P;
PROCEDURE Q (<*UNUSED*> READONLY x: ARRAY OF Bit) = BEGIN END Q;

BEGIN
  P (SUBARRAY (a, 3, 2));                       (* error *)
  Q (SUBARRAY (bits, 12, 4));                   (* error *)
  SUBARRAY (a, 1, 2) := SUBARRAY (a, 4, 2);     (* error *)

  P (SUBARRAY (a, 2, 2));  Q (SUBARRAY (bits, 16, 3));
END SubarrayStart.
