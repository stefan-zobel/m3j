(* Priority queues: collections of items with integer priorities, from
   which the item with the smallest priority is taken first. *)

INTERFACE PQueue;

EXCEPTION Empty;

TYPE
  T <: Public;
  Public = OBJECT
  METHODS
    init (): T;
    (* Make the queue empty and return it. *)

    insert (priority: INTEGER; item: REFANY);
    (* Add "item" with the given priority. *)

    deleteMin (VAR priority: INTEGER): REFANY RAISES {Empty};
    (* Remove an item with the smallest priority, set "priority" to its
       priority and return it.  Items with the same priority come out in
       the order in which they were inserted. *)

    size (): CARDINAL;
    (* Return the number of items in the queue. *)
  END;

END PQueue.
