*&---------------------------------------------------------------------*
*& Report ZAM_ABAP_LOOPS_
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT ZAM_ABAP_LOOPS_.

DATA lv_mark TYPE i VALUE 80.
IF lv_mark >= 80.
 WRITE / 'Excellent'.
ELSEIF lv_mark >= 50.
 WRITE / 'Pass'.
ELSE.
 WRITE / 'Retry'.
ENDIF.

DATA: lv_counter TYPE i VALUE 1,
      lv_text    TYPE string.

" 1. DO Loop: Run a fixed number of times
DO 3 TIMES.
  WRITE: / 'DO pass number:', sy-index.
ENDDO.

ULINE.

" 2. WHILE Loop: Run while a condition is true
WHILE lv_counter <= 3.
  WRITE: / 'WHILE counter value:', lv_counter.
  lv_counter = lv_counter + 1.
ENDWHILE.

ULINE.

" 3. LOOP AT: Process rows in an internal table
DATA: lt_list TYPE TABLE OF string.

APPEND 'Apple'  TO lt_list.
APPEND 'Banana' TO lt_list.

LOOP AT lt_list INTO lv_text.
  WRITE: / 'LOOP AT value:', lv_text.
ENDLOOP.

ULINE.

" ---------------------------------------


DATA: lv_number  TYPE i,
      lt_numbers TYPE TABLE OF i,
      lv_index   TYPE i VALUE 1. " Start at first row

" Populate the table (Lines 41-48 in your screen)
lv_number = 10. APPEND lv_number TO lt_numbers.
lv_number = 20. APPEND lv_number TO lt_numbers.
lv_number = 30. APPEND lv_number TO lt_numbers.

" Loop while the index is less than or equal to total table rows
WHILE lv_index <= lines( lt_numbers ).
  READ TABLE lt_numbers INTO lv_number INDEX lv_index.
  WRITE: / 'Value', lv_number.

  lv_index = lv_index + 1. " Move to next row
ENDWHILE.

ULINE.

" Repeat exactly the number of times as there are rows in the table
DO lines( lt_numbers ) TIMES.
  " sy-index automatically tracks the current loop pass (1, 2, 3...)
  READ TABLE lt_numbers INTO lv_number INDEX sy-index.
  WRITE: / 'Value', lv_number.
ENDDO.