*&---------------------------------------------------------------------*
*& Report ZAM_OOP_INTRO_INHERITENCE
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT ZAM_OOP_INTRO_INHERITENCE.

class Engine definition.

  public section.
  methods move.

endclass.

class Engine implementation.

  method move.

    write:/ 'move the vehicle'.

  endmethod.


endclass.

class Bus definition inheriting from Engine.

  public section.
  methods move_left.

  private section.
  data: engine type string.

endclass.

class Bus implementation.

  method move_left.

    write:/ 'move left'.

  endmethod.

endclass.

start-of-selection.
data(ob_bus) = new bus( ).

ob_bus->move( ).
ob_bus->move_left( ).
