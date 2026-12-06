REPORT zam_input_selec_opt.

TABLES: sflight,
        ztrainee1.

SELECTION-SCREEN : BEGIN OF BLOCK b1 WITH FRAME TITLE TEXT-001.
  SELECT-OPTIONS s_carrid FOR sflight-carrid.
SELECTION-SCREEN : END OF BLOCK b1.

SELECTION-SCREEN : BEGIN OF BLOCK b2 WITH FRAME TITLE TEXT-002.
  SELECT-OPTIONS s_tid FOR ztrainee1-t_id.
SELECTION-SCREEN : END OF BLOCK b2.

START-OF-SELECTION.

  SELECT *
    FROM sflight
    WHERE carrid IN @s_carrid
    INTO TABLE @DATA(lt_flights).

  LOOP AT lt_flights INTO DATA(ls_flight).
    WRITE: / ls_flight-carrid,
             ls_flight-connid,
             ls_flight-fldate.
  ENDLOOP.

  SELECT *
    FROM ztrainee1
    WHERE t_id IN @s_tid
    INTO TABLE @DATA(lt_trainees).

  LOOP AT lt_trainees INTO DATA(ls_trainee).
    WRITE: / ls_trainee-t_id,
             ls_trainee-t_name,
             ls_trainee-t_department.
  ENDLOOP.