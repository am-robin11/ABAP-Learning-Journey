REPORT zam_moduler_program_class.

DATA: lv_name   TYPE ztrainee1-t_name,
      lv_salary TYPE ztrainee1-t_salary.

START-OF-SELECTION.

  lv_name   = 'Ezio'.
  lv_salary = 95000.

  PERFORM display_trainee
    USING lv_name lv_salary.

  PERFORM increase_salary
    CHANGING lv_salary.

  ULINE.

  PERFORM display_trainee
    USING lv_name lv_salary.

*&---------------------------------------------------------------------*
*& Form display_trainee
*&---------------------------------------------------------------------*
FORM display_trainee
  USING p_name   TYPE ztrainee1-t_name
        p_salary TYPE ztrainee1-t_salary.

  WRITE: / 'Trainee Name:',   p_name.
  WRITE: / 'Trainee Salary:', p_salary.

ENDFORM.

*&---------------------------------------------------------------------*
*& Form increase_salary
*&---------------------------------------------------------------------*
FORM increase_salary
  CHANGING p_salary TYPE ztrainee1-t_salary.

  p_salary = p_salary + ( p_salary * 10 / 100 ).

ENDFORM.