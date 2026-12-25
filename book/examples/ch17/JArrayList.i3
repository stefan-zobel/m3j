(* The Java class java.util.ArrayList, as an interface. *)

<*EXTERNAL "java.util.ArrayList":JAVA*> INTERFACE JArrayList;

IMPORT Java, JavaObject;

TYPE T <: JavaObject.T;

PROCEDURE New (): T;
PROCEDURE add (self: T; e: REFANY): BOOLEAN;
PROCEDURE get (self: T; index: Java.Int): REFANY;
PROCEDURE size (self: T): Java.Int;
PROCEDURE toString (self: T): TEXT;

END JArrayList.
