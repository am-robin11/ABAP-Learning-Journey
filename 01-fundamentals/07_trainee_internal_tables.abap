*&---------------------------------------------------------------------*
*& Report ZAM_TRAINEE
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT zam_trainee.

TYPES: BEGIN OF ty_trainee,
         mandt          TYPE mandt,
         t_id           TYPE z_de_tid1,
         t_name         TYPE z_de_tname1,
         t_department   TYPE z_de_tdept1,
         t_joining_date TYPE z_de_jdate1,
         t_salary       TYPE z_de_tsal1,
         t_curency      TYPE waers,
       END OF ty_trainee.
* Work Area - holds one record
DATA: ls_trainee TYPE ty_trainee.

* Internal Table - Holds multiple records

DATA: lt_trainee TYPE TABLE OF ty_trainee.

***********************************************************************
WRITE: / '==============Insert Trainee Data================='.
***********************************************************************

* Trainee 1
CLEAR ls_trainee.
ls_trainee-mandt          = sy-mandt.
ls_trainee-t_id           = '0001'.
ls_trainee-t_name         = 'Ajher'.
ls_trainee-t_department   = 'SAP'.
ls_trainee-t_salary       = '75000'.
ls_trainee-t_curency      = 'BDT'.
ls_trainee-t_joining_date = '20260201'.
APPEND ls_trainee TO lt_trainee.

* Trainee 2
CLEAR ls_trainee.
ls_trainee-mandt          = sy-mandt.
ls_trainee-t_id           = '0002'.
ls_trainee-t_name         = 'Ahnaf'.
ls_trainee-t_department   = 'SalesForce'.
ls_trainee-t_salary       = '75000'.
ls_trainee-t_curency      = 'BDT'.
ls_trainee-t_joining_date = '20260201'.
APPEND ls_trainee TO lt_trainee.

* Trainee 3
CLEAR ls_trainee.
ls_trainee-mandt          = sy-mandt.
ls_trainee-t_id           = '0003'.
ls_trainee-t_name         = 'Shabab'.
ls_trainee-t_department   = 'SalesForce'.
ls_trainee-t_salary       = '75000'.
ls_trainee-t_curency      = 'BDT'.
ls_trainee-t_joining_date = '20260201'.
APPEND ls_trainee TO lt_trainee.

* Trainee 4
CLEAR ls_trainee.
ls_trainee-mandt          = sy-mandt.
ls_trainee-t_id           = '0004'.
ls_trainee-t_name         = 'Altair'.
ls_trainee-t_department   = 'AI'.
ls_trainee-t_salary       = '75000'.
ls_trainee-t_curency      = 'BDT'.
ls_trainee-t_joining_date = '20260201'.
APPEND ls_trainee TO lt_trainee.

* Trainee 5
CLEAR ls_trainee.
ls_trainee-mandt          = sy-mandt.
ls_trainee-t_id           = '0005'.
ls_trainee-t_name         = 'Dalim'.
ls_trainee-t_department   = 'AI'.
ls_trainee-t_salary       = '75000'.
ls_trainee-t_curency      = 'BDT'.
ls_trainee-t_joining_date = '20260201'.
APPEND ls_trainee TO lt_trainee.

* Insert records into database
* (ACCEPTING DUPLICATE KEYS = skip rows that already exist, no dump)
INSERT ztrainee1 FROM TABLE @lt_trainee ACCEPTING DUPLICATE KEYS.

IF sy-subrc = 0.

  COMMIT WORK AND WAIT.

  WRITE: / 'Trainees inserted successfully'.
  WRITE: / 'Total records:', sy-dbcnt.

ELSE.

  " sy-subrc = 4: some rows were duplicates, but new rows were still
  " inserted, so they must be committed, not rolled back
  COMMIT WORK AND WAIT.

  WRITE: / 'Some trainees already exist (duplicate T_ID skipped).'.
  WRITE: / 'New records inserted:', sy-dbcnt.

ENDIF.

* Read trainee records
SELECT *
  FROM ztrainee1
  INTO TABLE @lt_trainee.

IF sy-subrc = 0.

  WRITE: / 'Trainee Details'.
  ULINE.

  LOOP AT lt_trainee INTO ls_trainee.

    WRITE: / 'Trainee ID:',   ls_trainee-t_id,
           / 'Name:',         ls_trainee-t_name,
           / 'Department:',   ls_trainee-t_department,
           / 'Salary:',       ls_trainee-t_salary CURRENCY ls_trainee-t_curency,
                              ls_trainee-t_curency,
           / 'Joining Date:', ls_trainee-t_joining_date DD/MM/YYYY.

    ULINE.
    CLEAR ls_trainee.

  ENDLOOP.

ELSE.

  WRITE: / 'No trainee records found'.

ENDIF.

***********************************************************************
WRITE: / '==============Trainee Details With ID 1=============='.
***********************************************************************

* Read one trainee
SELECT SINGLE *
  FROM ztrainee1
  INTO @ls_trainee
  WHERE t_id = '0001'.

IF sy-subrc = 0.

  WRITE: / 'Trainee ID:',   ls_trainee-t_id,
         / 'Name:',         ls_trainee-t_name,
         / 'Department:',   ls_trainee-t_department,
         / 'Salary:',       ls_trainee-t_salary CURRENCY ls_trainee-t_curency,
                            ls_trainee-t_curency,
         / 'Joining Date:', ls_trainee-t_joining_date DD/MM/YYYY.

ELSE.

  WRITE: / 'Trainee not found'.

ENDIF.

***********************************************************************
WRITE: / '==============Update Trainee With ID 1================'.
***********************************************************************

* Update one trainee
UPDATE ztrainee1
  SET t_salary     = '85000'
      t_department = 'SAP Functional'
  WHERE t_id = '0001'.

IF sy-subrc = 0.

  COMMIT WORK AND WAIT.

  WRITE: / 'Trainee updated successfully'.

  " Read the row back to confirm the change
  SELECT SINGLE *
    FROM ztrainee1
    INTO @ls_trainee
    WHERE t_id = '0001'.

  IF sy-subrc = 0.
    WRITE: / 'Trainee ID:',   ls_trainee-t_id,
           / 'Name:',         ls_trainee-t_name,
           / 'Department:',   ls_trainee-t_department,
           / 'Salary:',       ls_trainee-t_salary CURRENCY ls_trainee-t_curency,
                              ls_trainee-t_curency,
           / 'Joining Date:', ls_trainee-t_joining_date DD/MM/YYYY.
  ENDIF.

ELSE.

  ROLLBACK WORK.

  WRITE: / 'Update failed. Trainee ID 0001 not found'.

ENDIF.

***********************************************************************
WRITE: / '==============Delete Trainee With ID 3================'.
***********************************************************************

* Delete one trainee
DELETE FROM ztrainee1
  WHERE t_id = '0005'.

IF sy-subrc = 0.

  COMMIT WORK AND WAIT.

  WRITE: / 'Trainee deleted successfully'.
  WRITE: / 'Records deleted:', sy-dbcnt.

ELSE.

  ROLLBACK WORK.

  WRITE: / 'Delete failed. Trainee ID 0003 not found'.

ENDIF.

***********************************************************************
WRITE: / '==============Final Trainee List================'.
***********************************************************************

* Read all remaining trainees
CLEAR lt_trainee.

SELECT *
  FROM ztrainee1
  INTO TABLE @lt_trainee.

IF sy-subrc = 0.

  LOOP AT lt_trainee INTO ls_trainee.

    WRITE: / 'Trainee ID:',   ls_trainee-t_id,
           / 'Name:',         ls_trainee-t_name,
           / 'Department:',   ls_trainee-t_department,
           / 'Salary:',       ls_trainee-t_salary CURRENCY ls_trainee-t_curency,
                              ls_trainee-t_curency.

    ULINE.

  ENDLOOP.

ELSE.

  WRITE: / 'No trainee records left'.

ENDIF.