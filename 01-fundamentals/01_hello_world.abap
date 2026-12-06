*&---------------------------------------------------------------------*
*& Report ZAM_HELLO
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT ZAM_HELLO.

DATA: lv_name TYPE string VALUE 'Ajher',
      lv_count TYPE i VALUE 3.
WRITE: / 'Hollow Knight'.
WRITE: / 'Elden Ring'.

WRITE: / 'Name' , lv_name.
WRITE: / 'Count' , lv_count.

* A comment beginning in column one
WRITE: / 'Welcome', lv_name, " Same output line
 / 'Packing stations:', lv_count.