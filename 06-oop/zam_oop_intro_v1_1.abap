*&---------------------------------------------------------------------*
*& Report ZAM_OOP_INTRO
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT ZAM_OOP_INTRO.

class Car definition.

  public section.
  methods get_car_name exporting car_name type string
                                 eng type string.
  methods set_car_name importing car_name type string
                                 eng type string.

  methods get_car_engine returning value(car_eng) type string.

  private section.
  data: car_model type string,
        engine type string.


endclass.

class Car implementation.

  method get_car_name.

    car_name = car_model.
    eng = engine.

  endmethod.

  method set_car_name.

*    car_model = car_name.
    me->car_model = car_name.
    me->engine = eng.

  endmethod.

  method get_car_engine.

    car_eng = engine.

  endmethod.


endclass.

start-of-selection.
data(ob_car1) = new Car( ).
data: car_name_ret type string,
      car_eng type string.

ob_car1->set_car_name(
  EXPORTING
    car_name = 'Honda'
    eng      = 'Hybrid'
).

ob_car1->get_car_name(
  IMPORTING
    car_name = car_name_ret
    eng      = car_eng
).

write:/ car_name_ret, '/', car_eng.


write:/ ob_car1->get_car_engine( ).
