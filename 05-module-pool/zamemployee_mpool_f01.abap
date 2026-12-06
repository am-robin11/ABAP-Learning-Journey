*&---------------------------------------------------------------------*
*& Include          ZAMEMPLOYEE_MPOOL_F01
*&---------------------------------------------------------------------*
*&---------------------------------------------------------------------*
*& Form display_employee
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*& -->  p1        text
*& <--  p2        text
*&---------------------------------------------------------------------*
FORM display_employee .
  DATA ls_employee TYPE zemployee.

  IF gs_employee-emp_id IS INITIAL.

    MESSAGE 'Enter Employee ID' TYPE 'E'.

  ENDIF.

  SELECT SINGLE *
    FROM zemployee
    INTO ls_employee
    WHERE emp_id = gs_employee-emp_id.

  IF sy-subrc = 0.

    gs_employee = ls_employee.

    MESSAGE 'Employee data retrieved'
      TYPE 'S'.

  ELSE.

    MESSAGE 'Employee not found'
      TYPE 'E'.

  ENDIF.
ENDFORM.
