*&---------------------------------------------------------------------*
*& Report ZAM_STUDENTRESULTS
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT ZAM_STUDENTRESULTS.

*----------------------------------------------------------------------*
* 1. DATA TYPE DEFINITIONS (Blueprints)
*----------------------------------------------------------------------*
" Define a custom structured type to act as a blueprint for our data
TYPES: BEGIN OF ty_result,
         id   TYPE n LENGTH 4, " 4-character numeric text (retains leading zeros)
         mark TYPE i,           " Integer to store the score/mark
       END OF ty_result.

*----------------------------------------------------------------------*
* 2. DATA DECLARATIONS (Memory Allocation)
*----------------------------------------------------------------------*
DATA ls_result  TYPE ty_result.       " Work Area / Structure (holds 1 row of data)
DATA lt_results TYPE TABLE OF ty_result. " Internal Table (dynamic array holding multiple rows)

*----------------------------------------------------------------------*
* 3. POPULATING THE DATA
*----------------------------------------------------------------------*
" Record 1: Original input record
ls_result-id   = '0012'.
ls_result-mark = 65.
APPEND ls_result TO lt_results. " Insert into the internal table

" Record 2: Clear the work area structure and add a second student
CLEAR ls_result.
ls_result-id   = '0013'.
ls_result-mark = 88.
APPEND ls_result TO lt_results.

" Record 3: Add a third student
CLEAR ls_result.
ls_result-id   = '0014'.
ls_result-mark = 42.
APPEND ls_result TO lt_results.

*----------------------------------------------------------------------*
* 4. DISPLAYING HEADERS FOR SCREEN OUTPUT
*----------------------------------------------------------------------*
WRITE: / 'Student ID' COLOR COL_HEADING, 15 'Score Mark' COLOR COL_HEADING.
ULINE. " Prints a horizontal line under the headers

*----------------------------------------------------------------------*
* 5. CORE FUNCTIONALITIES & DISPLAY TECHNIQUES
*----------------------------------------------------------------------*

" Functionality A: Displaying a single specific structure (The original requirement)
" Note: ls_result currently holds the LAST appended record (ID 0014)
WRITE: / 'Single Row (Current Work Area State):' COLOR COL_TOTAL.
WRITE: / ls_result-id, 15 ls_result-mark.
ULINE.

" Functionality B: Looping through an entire Internal Table
" This reads the table row-by-row, moves it to the work area, and prints it
WRITE: / 'Looping Through All Records:' COLOR COL_TOTAL.

LOOP AT lt_results INTO ls_result.
  WRITE: / ls_result-id, 15 ls_result-mark.
ENDLOOP.
ULINE.

" Functionality C: Reading a single specific row by index (e.g., Row #2)
WRITE: / 'Reading specific Row Index #2:' COLOR COL_TOTAL.

READ TABLE lt_results INTO ls_result INDEX 2.
IF sy-subrc = 0. " sy-subrc = 0 means the record was found successfully
  WRITE: / ls_result-id, 15 ls_result-mark.
ELSE.
  WRITE: / 'Record not found.'.
ENDIF.