&---------------------------------------------------------------------
& Report ZAM_DAY3
&---------------------------------------------------------------------
&
&---------------------------------------------------------------------
REPORT ZAM_DAY3.

DATA lt_trainee TYPE STANDARD TABLE OF ztrainee1,
      ls_trainee TYPE ztrainee1.

SELECT 
  FROM ztrainee1
  INTO TABLE lt_trainee.


READ TABLE lt_trainee INTO ls_trainee
     WITH KEY t_id = '0001'.

IF sy-subrc = 0.

  WRITE  'Trainee Found'.

  WRITE  'ID',           ls_trainee-t_id.
  WRITE  'Name',         ls_trainee-t_name.
  WRITE  'Department',   ls_trainee-t_department.
  WRITE  'Joining Date', ls_trainee-t_joining_date.
  WRITE  'Salary',       ls_trainee-t_salary CURRENCY ls_trainee-t_curency,
                            ls_trainee-t_curency.

ELSE.

  WRITE  'Trainee Not Found'.

ENDIF.

ULINE.

 --- Update salary ---

IF sy-subrc = 0.

  ls_trainee-t_salary = 100000.

  MODIFY lt_trainee FROM ls_trainee
    INDEX sy-tabix.

  UPDATE ztrainee1
    SET t_salary = @ls_trainee-t_salary
    WHERE t_id   = @ls_trainee-t_id.

  IF sy-subrc = 0.
    COMMIT WORK.
    WRITE  'Salary updated successfully'.
    WRITE  'New Salary', ls_trainee-t_salary CURRENCY ls_trainee-t_curency,
                            ls_trainee-t_curency.
  ELSE.
    ROLLBACK WORK.
    WRITE  'Update failed'.
  ENDIF.

ELSE.

  WRITE  'Trainee Not Found'.

ENDIF.

ULINE.

 --- Sorted table ---

SORT lt_trainee BY t_salary DESCENDING.

WRITE  'Trainees sorted by Salary (High to Low)'.
ULINE.

WRITE 1  'ID',
        8  'Name',
        30 'Department',
        50 'Joining Date',
        65 'Salary'.
ULINE.

LOOP AT lt_trainee INTO ls_trainee.

  WRITE 1  ls_trainee-t_id,
          8  ls_trainee-t_name,
          30 ls_trainee-t_department,
          50 ls_trainee-t_joining_date,
          65 ls_trainee-t_salary CURRENCY ls_trainee-t_curency,
          ls_trainee-t_curency.

ENDLOOP.

ULINE.
WRITE  'Total trainees', lines( lt_trainee ).