*&---------------------------------------------------------------------*
*& Report ZAM_DATATYPES
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT ZAM_DATATYPES.

DATA lv_tasks TYPE i VALUE 42.
DATA lv_price TYPE p LENGTH 8 DECIMALS 2 VALUE '12.50'.
DATA lv_pi TYPE f VALUE '3.14159'.
DATA lv_code TYPE c LENGTH 3 VALUE 'AB'.
DATA lv_title TYPE string VALUE 'ABAP Day 1'.
DATA lv_id TYPE n LENGTH 4 VALUE '0012'.
DATA lv_date TYPE d VALUE '20261109'.
DATA lv_time TYPE t VALUE '093000'.

" Printing each variable on a new line (/)
WRITE: / 'Tasks:', lv_tasks,
       / 'Price:', lv_price,
* Broken Pi Value
       / 'Pi:',    lv_pi,
" This forces the output to display exactly 5 decimal places without exponential notation
       / 'Pi:', |{ lv_pi DECIMALS = 5 }|,
       / 'Code:',  lv_code,
       / 'Title:', lv_title,
       / 'ID:',    lv_id,
       / 'Date:',  lv_date,
       / 'Time:',  lv_time.