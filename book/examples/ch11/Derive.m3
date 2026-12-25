(* Symbolic differentiation: expressions as trees of objects. *)

MODULE Derive EXPORTS Main;

IMPORT IO, Fmt, Math;

TYPE
  Level = {Sum, Product, Atom};   (* how strongly an expression binds *)

  Expr = OBJECT
  METHODS
    eval (x: LONGREAL): LONGREAL;
    derive (): Expr;
    text (): TEXT;
    level (): Level := AtomLevel;
  END;

  Const = Expr OBJECT
    value: LONGREAL;
  OVERRIDES
    eval := ConstEval;
    derive := ConstDerive;
    text := ConstText;
  END;

  Var = Expr OBJECT
  OVERRIDES
    eval := VarEval;
    derive := VarDerive;
    text := VarText;
  END;

  Binary = Expr OBJECT
    left, right: Expr;
  END;

  Sum = Binary OBJECT
  OVERRIDES
    eval := SumEval;
    derive := SumDerive;
    text := SumText;
    level := SumLevel;
  END;

  Product = Binary OBJECT
  OVERRIDES
    eval := ProductEval;
    derive := ProductDerive;
    text := ProductText;
    level := ProductLevel;
  END;

  Function = {Sin, Cos, Exp};

  Call = Expr OBJECT
    function: Function;
    arg: Expr;
  OVERRIDES
    eval := CallEval;
    derive := CallDerive;
    text := CallText;
  END;

CONST FunctionNames = ARRAY Function OF TEXT {"sin", "cos", "exp"};

VAR x := NEW (Var);             (* the variable; one object suffices *)

(* The constructors simplify: they fold constants and drop neutral
   elements, so that derivatives do not fill up with 0 + and 1 *. *)

PROCEDURE C (value: LONGREAL): Expr =
  BEGIN
    RETURN NEW (Const, value := value);
  END C;

PROCEDURE IsConst (e: Expr; VAR value: LONGREAL): BOOLEAN =
  BEGIN
    TYPECASE e OF
    | Const (c) => value := c.value; RETURN TRUE;
    ELSE RETURN FALSE;
    END;
  END IsConst;

PROCEDURE Add (a, b: Expr): Expr =
  VAR va, vb: LONGREAL;
  BEGIN
    WITH ca = IsConst (a, va), cb = IsConst (b, vb) DO
      IF ca AND cb THEN RETURN C (va + vb) END;
      IF ca AND va = 0.0D0 THEN RETURN b END;
      IF cb AND vb = 0.0D0 THEN RETURN a END;
    END;
    RETURN NEW (Sum, left := a, right := b);
  END Add;

PROCEDURE Mul (a, b: Expr): Expr =
  VAR va, vb: LONGREAL;
  BEGIN
    WITH ca = IsConst (a, va), cb = IsConst (b, vb) DO
      IF ca AND cb THEN RETURN C (va * vb) END;
      IF ca AND va = 0.0D0 OR cb AND vb = 0.0D0 THEN RETURN C (0.0D0) END;
      IF ca AND va = 1.0D0 THEN RETURN b END;
      IF cb AND vb = 1.0D0 THEN RETURN a END;
    END;
    RETURN NEW (Product, left := a, right := b);
  END Mul;

PROCEDURE Apply (f: Function; arg: Expr): Expr =
  BEGIN
    RETURN NEW (Call, function := f, arg := arg);
  END Apply;

(* Paren returns the text of e, in parentheses if it binds less strongly
   than an operand at the given level must. *)
PROCEDURE Paren (e: Expr; level: Level): TEXT =
  BEGIN
    IF e.level () < level THEN
      RETURN "(" & e.text () & ")";
    ELSE
      RETURN e.text ();
    END;
  END Paren;

PROCEDURE AtomLevel (<*UNUSED*> self: Expr): Level =
  BEGIN RETURN Level.Atom END AtomLevel;

PROCEDURE ConstEval (self: Const; <*UNUSED*> x: LONGREAL): LONGREAL =
  BEGIN RETURN self.value END ConstEval;

PROCEDURE ConstDerive (<*UNUSED*> self: Const): Expr =
  BEGIN RETURN C (0.0D0) END ConstDerive;

PROCEDURE ConstText (self: Const): TEXT =
  BEGIN RETURN Fmt.LongReal (self.value) END ConstText;

PROCEDURE VarEval (<*UNUSED*> self: Var; x: LONGREAL): LONGREAL =
  BEGIN RETURN x END VarEval;

PROCEDURE VarDerive (<*UNUSED*> self: Var): Expr =
  BEGIN RETURN C (1.0D0) END VarDerive;

PROCEDURE VarText (<*UNUSED*> self: Var): TEXT =
  BEGIN RETURN "x" END VarText;

PROCEDURE SumEval (self: Sum; x: LONGREAL): LONGREAL =
  BEGIN RETURN self.left.eval (x) + self.right.eval (x) END SumEval;

PROCEDURE SumDerive (self: Sum): Expr =
  BEGIN
    RETURN Add (self.left.derive (), self.right.derive ());
  END SumDerive;

PROCEDURE SumText (self: Sum): TEXT =
  BEGIN
    RETURN self.left.text () & " + " & self.right.text ();
  END SumText;

PROCEDURE SumLevel (<*UNUSED*> self: Sum): Level =
  BEGIN RETURN Level.Sum END SumLevel;

PROCEDURE ProductEval (self: Product; x: LONGREAL): LONGREAL =
  BEGIN RETURN self.left.eval (x) * self.right.eval (x) END ProductEval;

PROCEDURE ProductDerive (self: Product): Expr =
  BEGIN
    (* (u v)' = u' v + u v' *)
    RETURN Add (Mul (self.left.derive (), self.right),
                Mul (self.left, self.right.derive ()));
  END ProductDerive;

PROCEDURE ProductText (self: Product): TEXT =
  BEGIN
    RETURN Paren (self.left, Level.Product) & " * "
             & Paren (self.right, Level.Product);
  END ProductText;

PROCEDURE ProductLevel (<*UNUSED*> self: Product): Level =
  BEGIN RETURN Level.Product END ProductLevel;

PROCEDURE CallEval (self: Call; x: LONGREAL): LONGREAL =
  VAR a := self.arg.eval (x);
  BEGIN
    CASE self.function OF
    | Function.Sin => RETURN Math.sin (a);
    | Function.Cos => RETURN Math.cos (a);
    | Function.Exp => RETURN Math.exp (a);
    END;
  END CallEval;

PROCEDURE CallDerive (self: Call): Expr =
  VAR outer: Expr;              (* the derivative of the function *)
  BEGIN
    CASE self.function OF
    | Function.Sin => outer := Apply (Function.Cos, self.arg);
    | Function.Cos => outer := Mul (C (-1.0D0), Apply (Function.Sin, self.arg));
    | Function.Exp => outer := self;
    END;
    RETURN Mul (outer, self.arg.derive ());   (* the chain rule *)
  END CallDerive;

PROCEDURE CallText (self: Call): TEXT =
  BEGIN
    RETURN FunctionNames[self.function] & "(" & self.arg.text () & ")";
  END CallText;

PROCEDURE Show (f: Expr) =
  CONST h = 1.0D-6;
  VAR f1 := f.derive ();
  BEGIN
    IO.Put ("f(x)  = " & f.text () & "\n");
    IO.Put ("f'(x) = " & f1.text () & "\n");
    IO.Put ("f'(1) = " & Fmt.LongReal (f1.eval (1.0D0), Fmt.Style.Fix, 6)
              & ", numerically "
              & Fmt.LongReal ((f.eval (1.0D0 + h) - f.eval (1.0D0 - h))
                                / (2.0D0 * h), Fmt.Style.Fix, 6) & "\n");
  END Show;

BEGIN
  Show (Add (Mul (Mul (x, x), x), Mul (C (2.0D0), x)));
  IO.Put ("\n");
  Show (Mul (Apply (Function.Sin, x), Apply (Function.Exp, x)));
  IO.Put ("\n");
  Show (Apply (Function.Cos, Mul (C (3.0D0), Mul (x, x))));
END Derive.
