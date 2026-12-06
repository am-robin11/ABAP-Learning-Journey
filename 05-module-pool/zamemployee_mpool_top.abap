*&---------------------------------------------------------------------*
*& Include ZAMEMPLOYEE_MPOOL_TOP                    - Module Pool      ZAMEMPLOYEE_MPOOL
*&---------------------------------------------------------------------*
PROGRAM ZAMEMPLOYEE_MPOOL.

DATA: gs_employee TYPE zemployee,
      gv_okcode   TYPE sy-ucomm,    "Keep Function Code of the screen
      gv_ucomm    TYPE sy-ucomm.    "Keep temporary copy of the function code
