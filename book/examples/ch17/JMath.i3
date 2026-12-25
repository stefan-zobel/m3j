(* Static methods of Java classes. *)

INTERFACE JMath;

IMPORT Java;

<*EXTERNAL "java.lang.Math.hypot":JAVA*>
PROCEDURE Hypot (x, y: LONGREAL): LONGREAL;

<*EXTERNAL "java.lang.Integer.toBinaryString":JAVA*>
PROCEDURE Binary (i: Java.Int): TEXT;

<*EXTERNAL "java.lang.Integer.parseInt":JAVA*>
PROCEDURE ParseInt (s: TEXT): Java.Int;

END JMath.
