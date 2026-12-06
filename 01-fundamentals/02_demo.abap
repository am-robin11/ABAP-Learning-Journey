*&---------------------------------------------------------------------*
*& Report ZAM_DEMO
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT ZAM_DEMO.

* I am showing how to insert an input and also if-else condition

PARAMETERS: p_name(50) TYPE c DEFAULT 'How many endings are there in Elden Ring?',
 p_qty TYPE i DEFAULT 1.
START-OF-SELECTION.
 WRITE: / 'Question:', p_name,
 / 'Answer:', p_qty,
 / 'Run date:', sy-datum.

 IF p_qty = 6.
   WRITE: / 'Correct Answer'.
 ELSE .
   WRITE: / 'Wrong Answer. Git Gud!'.
 ENDIF.