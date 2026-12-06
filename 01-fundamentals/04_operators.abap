*&---------------------------------------------------------------------*
*& Report ZAM_OPERATORS
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT ZAM_OPERATORS.

DATA: lv_name TYPE string VALUE 'Ajher',
      lv_mark1 TYPE i VALUE 11,
      lv_mark2 TYPE i VALUE 9,
      lv_total TYPE i,
      lv_average TYPE p LENGTH 8 DECIMALS 2.

WRITE: / '-- Arithmetic Operator'.
lv_total = lv_mark1 + lv_mark2.
WRITE: / 'Addition: ', lv_total.

lv_total = 50.
lv_total += 10.

WRITE: / 'Addition: ', lv_total.

IF lv_mark1 > lv_mark2.
     WRITE: / 'Mark 1 is greater than Mark 2'.
ENDIF.

IF lv_mark1 <> lv_mark2.
     WRITE: / 'Both Marks are different'.
ENDIF.

WRITE: / '--Logical Operator--'.

IF lv_mark1 > 50 AND lv_mark2 > 10.
  WRITE: / 'Both Condiions are TRUE'.
ENDIF.