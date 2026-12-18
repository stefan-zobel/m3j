(* Errors of CM3's front end that m3j's front end had too, fixed in m3j
   (cm3 cannot compile this program; its output is checked by hand):

   - WITH binds a name to a packed field or element that need not start
     at a byte: fields of packed records (also through a REF, nested and
     spanning bytes, a packed record itself), packed array elements at a
     constant index; also from a nested procedure and a nested WITH.
   - RETURN of an array constructor that a TRY EXCEPT ELSE absorbs.
   - Operations on constant small sets, folded by the front end, passed to
     a READONLY formal and, with negative elements, to a value formal.
   - Word.Divide and Long.Divide folded to a value beyond LAST(INTEGER).
   - BITSIZE, BYTESIZE and ADRSIZE of a type of size zero under EVAL.
   - An array constructor bound to a field of a record in NEW, other than
     the first binding.
   - = and # of open arrays whose elements are sets smaller than an
     integer.
   - The constant -0.0 is negative zero, as a default, an initial value, a
     constant and an element of a constructor.
   - = and # of records and arrays that hold floating-point numbers
     compare them as numbers: 0.0 equals -0.0, and a NaN equals nothing.
   - The U of a Unicode escape in a wide character or text literal may be
     written u. *)

MODULE Main;

IMPORT IO, Fmt, Word, Long, Text;

(* ---------------------------------------------------- WITH and packing *)

TYPE
  Color = {Red, Green, Blue};
  In = BITS 9 FOR RECORD a: BITS 4 FOR [0..15]; b: BITS 5 FOR [0..31] END;
  P = BITS 64 FOR RECORD
    x: BITS 3 FOR [0..7];
    y: BITS 5 FOR [0..31];
    s: BITS 6 FOR [0..63];
    c: BITS 2 FOR Color;
    f: BITS 1 FOR BOOLEAN;
    n: BITS 9 FOR In;        (* bits 17..25 *)
    z: BITS 38 FOR [0..16_3FFFFFFFFF];
  END;
  A = ARRAY [0..9] OF BITS 3 FOR [0..7];
  RP = REF P;

VAR
  gp: P;
  pa: A;

PROCEDURE Show (READONLY p: P) =
  BEGIN
    IO.Put(Fmt.Int(p.x) & " " & Fmt.Int(p.y) & " " & Fmt.Int(p.s) & " "
           & Fmt.Int(ORD(p.c)) & " " & Fmt.Bool(p.f) & " " & Fmt.Int(p.n.a)
           & " " & Fmt.Int(p.n.b) & " " & Fmt.Int(p.z) & "\n");
  END Show;

PROCEDURE Value (n: [0..31]) =
  BEGIN
    IO.Put("value " & Fmt.Int(n) & "\n");
  END Value;

PROCEDURE ReadOnly (READONLY n: [0..31]) =
  BEGIN
    IO.Put("readonly " & Fmt.Int(n) & "\n");
  END ReadOnly;

PROCEDURE Local () =
  VAR lp: P;
  BEGIN
    lp := gp;
    WITH w = lp.s DO w := 63 - w END;
    WITH c = lp.c, f = lp.f DO c := Color.Blue; f := NOT f END;
    Show(lp);
  END Local;

PROCEDURE Nested () =
  PROCEDURE Inc () = BEGIN INC(gp.y) END Inc;
  BEGIN
    WITH w = gp.y DO
      PROCEDURE Bump () = BEGIN INC(w, 2) END Bump;
      BEGIN
        Bump();
        Inc();
        IO.Put("nested " & Fmt.Int(w) & "\n");
        WITH u = w DO u := u + 10 END;
        Value(w);
        ReadOnly(w);
      END;
    END;
  END Nested;

PROCEDURE Ref () =
  VAR r := NEW(RP);
  BEGIN
    r^ := gp;
    WITH w = r.n, v = r^.y DO
      w.a := 9;
      w.b := 30;
      v := 1;
      IO.Put("in " & Fmt.Int(w.a) & " " & Fmt.Int(w.b) & "\n");
    END;
    Show(r^);
  END Ref;

PROCEDURE Packing () =
  BEGIN
    gp.x := 5; gp.y := 17; gp.s := 45; gp.c := Color.Green; gp.f := TRUE;
    gp.n.a := 3; gp.n.b := 21; gp.z := 16_123456789;
    Show(gp);
    WITH w = gp.y DO
      IO.Put(Fmt.Int(w) & "\n");
      w := 30;
      INC(w);
      IO.Put(Fmt.Int(w * 2) & "\n");
    END;
    Show(gp);
    WITH w = gp.s, x = gp.x DO w := w + x; x := 0 END;
    Show(gp);
    WITH w = gp.n DO
      WITH b = w.b DO b := b - 1 END;
      w.a := w.a + 1;
    END;
    Show(gp);
    WITH w = gp.z DO w := w + 1 END;
    Show(gp);
    Local();
    gp.y := 3;
    Nested();
    Show(gp);
    Ref();
    FOR i := 0 TO 9 DO pa[i] := i MOD 8 END;
    WITH e = pa[2], d = pa[7] DO e := 7; d := e - 1 END;
    FOR i := 0 TO 9 DO IO.Put(Fmt.Int(pa[i])) END;
    IO.Put("\n");
  END Packing;

(* ------------------------------------------------ RETURN in TRY ELSE *)

TYPE
  Arr2 = ARRAY [0..1] OF INTEGER;
  Big = ARRAY [0..9] OF INTEGER;
  Rec = RECORD a: Arr2; n: INTEGER END;

VAR g := 7;

PROCEDURE Side (x: INTEGER): INTEGER =
  BEGIN
    IO.Put("side " & Fmt.Int(x) & "\n");
    RETURN x;
  END Side;

PROCEDURE F (): Arr2 =
  BEGIN
    TRY RETURN Arr2{1, Side(g)} EXCEPT ELSE IO.Put("caught\n") END;
    RETURN Arr2{3, 4};
  END F;

PROCEDURE G (): Big =
  BEGIN
    TRY RETURN Big{Side(1), ..} EXCEPT ELSE IO.Put("caught\n") END;
    RETURN Big{5, ..};
  END G;

PROCEDURE H (): Rec =
  BEGIN
    TRY RETURN Rec{Arr2{Side(2), g}, 3} EXCEPT ELSE IO.Put("caught\n") END;
    RETURN Rec{Arr2{8, 9}, 10};
  END H;

PROCEDURE K (): Arr2 =
  BEGIN
    TRY
      TRY RETURN Arr2{Side(3), g} FINALLY IO.Put("finally\n") END;
    EXCEPT ELSE
      IO.Put("caught\n");
    END;
    RETURN Arr2{11, 12};
  END K;

PROCEDURE L (b: BOOLEAN): Arr2 =
  BEGIN
    TRY
      IF b THEN RETURN Arr2{Side(4), g} END;
    EXCEPT ELSE
      IO.Put("caught\n");
    END;
    RETURN Arr2{13, 14};
  END L;

PROCEDURE Returns () =
  VAR a: Arr2; b: Big; r: Rec;
  BEGIN
    a := F(); IO.Put(Fmt.Int(a[0]) & " " & Fmt.Int(a[1]) & "\n");
    b := G(); IO.Put(Fmt.Int(b[0]) & " " & Fmt.Int(b[9]) & "\n");
    r := H();
    IO.Put(Fmt.Int(r.a[0]) & " " & Fmt.Int(r.a[1]) & " " & Fmt.Int(r.n) & "\n");
    a := K(); IO.Put(Fmt.Int(a[0]) & " " & Fmt.Int(a[1]) & "\n");
    a := L(TRUE); IO.Put(Fmt.Int(a[0]) & " " & Fmt.Int(a[1]) & "\n");
    a := L(FALSE); IO.Put(Fmt.Int(a[0]) & " " & Fmt.Int(a[1]) & "\n");
  END Returns;

(* ------------------------------------------------ folded small sets *)

TYPE
  SS = SET OF [-5..20];
  E = {a, b, c, d, e};
  ES = SET OF [E.b..E.e];

PROCEDURE PutSet (s: SS) =
  BEGIN
    FOR i := -5 TO 20 DO
      IF i IN s THEN IO.Put(Fmt.Int(i) & " ") END;
    END;
    IO.Put("\n");
  END PutSet;

PROCEDURE PutSetRO (READONLY s: SS) =
  BEGIN
    IO.Put("ro ");
    PutSet(s);
  END PutSetRO;

PROCEDURE PutES (s: ES) =
  BEGIN
    FOR i := E.b TO E.e DO
      IF i IN s THEN IO.Put(Fmt.Int(ORD(i)) & " ") END;
    END;
    IO.Put("\n");
  END PutES;

PROCEDURE PutESRO (READONLY s: ES) =
  BEGIN
    IO.Put("ro ");
    PutES(s);
  END PutESRO;

PROCEDURE R (): SS =
  BEGIN
    RETURN SS{-3, 4} + SS{-1, 20};
  END R;

PROCEDURE Sets () =
  VAR v: SS;
  BEGIN
    PutSet(SS{-3, 4} + SS{-1});
    PutSet(SS{-5..-2} - SS{-4});
    PutSet(SS{-5, 20} * SS{-5, 3, 20});
    PutSet(SS{-5, 1} / SS{1, 2});
    PutSet((SS{-3} + SS{-2}) + SS{-1});
    v := SS{-3, 4} + SS{-1};
    PutSet(v);
    PutSet(R());
    WITH w = SS{-3} + SS{-4} DO PutSet(w) END;
    IO.Put(Fmt.Bool(-3 IN SS{-3} + SS{-4}) & "\n");
    PutSetRO(SS{-3, 4} + SS{-1});
    PutSetRO(SS{1} + SS{2});
    PutSetRO(SS{1} / SS{});
    PutES(ES{E.c} + ES{E.e});
    PutES(ES{E.b..E.e} - ES{E.c});
    PutESRO(ES{E.c} + ES{E.d});
  END Sets;

(* ------------------------------------------------ folded Word.Divide *)

CONST
  WD1 = Word.Divide(-1, 3);
  WD2 = Word.Divide(-1, 1);
  WD3 = Word.Divide(-2, 2);
  WM = Word.Mod(-1, 7);
  LD1 = Long.Divide(-1L, 3L);
  LD2 = Long.Divide(-1L, 1L);

PROCEDURE Divides () =
  BEGIN
    IO.Put(Fmt.Unsigned(WD1, 10) & " " & Fmt.Unsigned(WD2, 10) & " "
           & Fmt.Unsigned(WD3, 10) & " " & Fmt.Int(WM) & "\n");
    IO.Put(Fmt.LongUnsigned(LD1, 10) & " " & Fmt.LongUnsigned(LD2, 10) & "\n");
  END Divides;

(* ------------------------------------------------ types of size zero *)

TYPE
  Empty = RECORD END;
  NoElements = ARRAY [1 .. 0] OF INTEGER;

PROCEDURE Sizes () =
  VAR n: INTEGER;
  BEGIN
    EVAL BITSIZE(Empty);
    EVAL BYTESIZE(Empty);
    EVAL ADRSIZE(Empty);
    EVAL BYTESIZE(NoElements);
    n := BYTESIZE(Empty);
    IO.Put(Fmt.Int(n) & " " & Fmt.Int(BITSIZE(NoElements)) & " "
           & Fmt.Int(BYTESIZE(INTEGER)) & "\n");
  END Sizes;

(* ------------------------------------- array constructors bound in NEW *)

TYPE
  Sample = REF RECORD
    id: INTEGER;
    w: ARRAY [0 .. 2] OF LONGREAL;
    v: ARRAY [0 .. 1] OF INTEGER;
  END;

PROCEDURE News () =
  VAR
    s := NEW(Sample, id := 7,
             w := ARRAY [0 .. 2] OF LONGREAL {1.5D0, 2.5D0, 3.5D0},
             v := ARRAY [0 .. 1] OF INTEGER {4, ..});
    t := NEW(Sample, v := ARRAY [0 .. 1] OF INTEGER {1, 2},
             w := ARRAY [0 .. 2] OF LONGREAL {0.5D0, ..}, id := 3);
  BEGIN
    IO.Put(Fmt.Int(s.id) & " " & Fmt.LongReal(s.w[0] + s.w[1] + s.w[2]) & " "
           & Fmt.Int(s.v[0] + s.v[1]) & "\n");
    IO.Put(Fmt.Int(t.id) & " " & Fmt.LongReal(t.w[0] + t.w[1] + t.w[2]) & " "
           & Fmt.Int(t.v[0] + t.v[1]) & "\n");
  END News;

(* ------------------------------------------ open arrays of small sets *)

TYPE
  Small = SET OF [0 .. 7];
  Letters = SET OF ['A' .. 'Z'];

PROCEDURE SetArrays () =
  VAR
    a := NEW(REF ARRAY OF Letters, 3);
    b := NEW(REF ARRAY OF Letters, 3);
    c := NEW(REF ARRAY OF Small, 5);
    d := NEW(REF ARRAY OF Small, 5);
  BEGIN
    a[0] := Letters {'A'};
    a[1] := Letters {'B', 'Z'};
    a[2] := Letters {};
    b^ := a^;
    FOR i := 0 TO 4 DO c[i] := Small {i, 7 - i} END;
    d^ := c^;
    IO.Put(Fmt.Bool(a^ = b^) & " " & Fmt.Bool(c^ = d^) & " "
           & Fmt.Bool(a^ # b^) & " " & Fmt.Bool(c^ # d^) & "\n");
    b[1] := Letters {'B'};
    d[3] := Small {};
    IO.Put(Fmt.Bool(a^ = b^) & " " & Fmt.Bool(c^ = d^) & " "
           & Fmt.Bool(a^ # b^) & " " & Fmt.Bool(c^ # d^) & "\n");
  END SetArrays;

(* ---------------------------------------------------- negative zero *)

CONST
  NegR = -0.0;
  NegL = -0.0D0;
  NegX = -0.0X0;

TYPE
  Zeros = RECORD r: REAL := -0.0; l: LONGREAL := NegL END;

(* the sign of a zero, from 1 divided by it *)
PROCEDURE Sign (x: LONGREAL): TEXT =
  BEGIN
    IF 1.0D0 / x < 0.0D0 THEN RETURN "-" ELSE RETURN "+" END;
  END Sign;

PROCEDURE NegativeZeros () =
  VAR
    r: REAL := NegR;
    l := NegL;
    x: EXTENDED := NegX;
    z: Zeros;
    a := ARRAY [0 .. 1] OF REAL {NegR, 0.0};
  BEGIN
    IO.Put(Sign(FLOAT(r, LONGREAL)) & Sign(l) & Sign(FLOAT(x, LONGREAL))
           & Sign(FLOAT(NegR, LONGREAL)) & Sign(FLOAT(-NegR, LONGREAL))
           & Sign(FLOAT(z.r, LONGREAL)) & Sign(z.l)
           & Sign(FLOAT(a[0], LONGREAL)) & Sign(FLOAT(a[1], LONGREAL)) & "\n");
  END NegativeZeros;

(* ------------------------------------- floating-point numbers compared *)

TYPE
  FA = ARRAY [0 .. 2] OF REAL;
  FL = ARRAY [0 .. 1] OF LONGREAL;
  FR = RECORD a: FA; l: LONGREAL END;

PROCEDURE FloatEquality () =
  VAR
    zero := 0.0;
    lzero := 0.0D0;
    nan := zero / zero;
    lnan := lzero / lzero;
    a := FA {1.0, 0.0, 2.0};
    b := FA {1.0, NegR, 2.0};
    c := FA {1.0, nan, 2.0};
    o := NEW(REF ARRAY OF REAL, 3);
    l := FL {NegL, 3.0D0};
    m := FL {0.0D0, 3.0D0};
    n := FL {lnan, 3.0D0};
    r := FR {a, 0.0D0};
    s := FR {b, NegL};
    t := FR {c, 0.0D0};
  BEGIN
    o^ := c;
    IO.Put(Fmt.Bool(a = b) & " " & Fmt.Bool(a # b) & " " & Fmt.Bool(c = c)
           & " " & Fmt.Bool(c # c) & " " & Fmt.Bool(o^ = c) & " "
           & Fmt.Bool(l = m) & " " & Fmt.Bool(n = n) & "\n");
    IO.Put(Fmt.Bool(r = s) & " " & Fmt.Bool(t = t) & " " & Fmt.Bool(t # t)
           & "\n");
  END FloatEquality;

(* ---------------------------------------------------- Unicode escapes *)

PROCEDURE UnicodeEscapes () =
  VAR
    a := W'\u0000E9';
    b := W'\U0000e9';
    t := W"caf\u0000E9 \U002603";
  BEGIN
    IO.Put(Fmt.Int(ORD(a)) & " " & Fmt.Bool(a = b) & " "
           & Fmt.Int(ORD(Text.GetWideChar(t, 3))) & " "
           & Fmt.Int(ORD(Text.GetWideChar(t, 5))) & "\n");
  END UnicodeEscapes;

BEGIN
  Packing();
  Returns();
  Sets();
  Divides();
  Sizes();
  News();
  SetArrays();
  NegativeZeros();
  FloatEquality();
  UnicodeEscapes();
END Main.
