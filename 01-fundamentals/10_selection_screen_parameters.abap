*&---------------------------------------------------------------------*
*& Report ZAM_INPUT
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT zam_input.

PARAMETERS p_name TYPE ztrainee1-t_name.

PARAMETERS:
  p_dept TYPE ztrainee1-t_department OBLIGATORY,
  p_curr TYPE ztrainee1-t_curency DEFAULT 'BDT'.

PARAMETERS Activate AS CHECKBOX.

  START-OF-SELECTION.

  WRITE: / 'Trainee Name:', p_name.
  WRITE: / 'Department:', p_dept.
  WRITE: / 'Currency:', p_curr.

IF Activate = 'X'.
    WRITE: / 'Show Active Trainees'.
ELSE.
    WRITE: / 'Show All Trainees'.
ENDIF.

PARAMETERS:
  p_male RADIOBUTTON GROUP g1 DEFAULT 'X',
  p_female  RADIOBUTTON GROUP g1,
  p_other  RADIOBUTTON GROUP g1.

IF p_male = 'X'.
    WRITE: / 'Selected: Male'.
  ELSEIF p_female = 'X'.
    WRITE: / 'Selected: Female'.
  ELSE.
    WRITE: / 'Selected: Other'.
  ENDIF.