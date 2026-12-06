*&---------------------------------------------------------------------*
*& Report ZAM_FM_PRACTICE
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT ZAM_FM_PRACTICE.


* DATA: lv_id         TYPE ztrainee1-t_id VALUE '0001',
*     lv_name       TYPE ztrainee1-t_name,
*      lv_department TYPE ztrainee1-t_department,
*      lv_salary     TYPE ztrainee1-t_salary,
*      lv_curency    TYPE ztrainee1-t_curency.

PARAMETERS: p_id  TYPE ztrainee1-t_id OBLIGATORY,
            p_pct TYPE i DEFAULT 10.

DATA: lv_name       TYPE ztrainee1-t_name,
      lv_department TYPE ztrainee1-t_department,
      lv_salary     TYPE ztrainee1-t_salary,
      lv_curency    TYPE ztrainee1-t_curency.

START-OF-SELECTION.

  IF p_pct <= 0.
    WRITE: / 'Raise percentage must be greater than 0'.
    RETURN.
  ENDIF.

  " --- 1. Read the trainee ---
  CALL FUNCTION 'Z_GET_TRAINEE'
    EXPORTING
      iv_id         = p_id
    IMPORTING
      ev_name       = lv_name
      ev_department = lv_department
      ev_salary     = lv_salary
      ev_curency    = lv_curency
    EXCEPTIONS
      not_found     = 1
      OTHERS        = 2.

  IF sy-subrc <> 0.
    WRITE: / 'Trainee not found for ID:', p_id.
    RETURN.
  ENDIF.

  WRITE: / 'Before update'.
  WRITE: / 'ID:',         p_id.
  WRITE: / 'Name:',       lv_name.
  WRITE: / 'Department:', lv_department.
  WRITE: / 'Salary:',     lv_salary CURRENCY lv_curency, lv_curency.

  ULINE.

  " --- 2. Give a raise of p_pct percent ---
  lv_salary = lv_salary + ( lv_salary * p_pct / 100 ).

  CALL FUNCTION 'Z_UPDATE_TRAINEE_SALARY'
    EXPORTING
      iv_id          = p_id
      iv_new_salary  = lv_salary
    EXCEPTIONS
      not_found      = 1
      invalid_salary = 2
      OTHERS         = 3.

  IF sy-subrc = 0.
    COMMIT WORK.
    WRITE: / 'Salary updated successfully (+', p_pct, '%)'.
  ELSE.
    ROLLBACK WORK.
    WRITE: / 'Update failed, sy-subrc =', sy-subrc.
    RETURN.
  ENDIF.

  ULINE.

  " --- 3. Read again to confirm the database changed ---
  CLEAR: lv_name, lv_department, lv_salary, lv_curency.

  CALL FUNCTION 'Z_GET_TRAINEE'
    EXPORTING
      iv_id         = p_id
    IMPORTING
      ev_name       = lv_name
      ev_department = lv_department
      ev_salary     = lv_salary
      ev_curency    = lv_curency
    EXCEPTIONS
      OTHERS        = 1.

  WRITE: / 'After update'.
  WRITE: / 'Name:',   lv_name.
  WRITE: / 'Salary:', lv_salary CURRENCY lv_curency, lv_curency.
