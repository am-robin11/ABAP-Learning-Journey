*&---------------------------------------------------------------------*
*& Report ZAM_ALV_REPORT
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT zam_alv_report.

TYPE-POOLS: slis.

DATA: gt_flight   TYPE STANDARD TABLE OF sflight,
      gt_fieldcat TYPE slis_t_fieldcat_alv,
      gs_fieldcat TYPE slis_fieldcat_alv,
      gs_layout   TYPE slis_layout_alv.

START-OF-SELECTION.

* Step 1: Read data from database table
  SELECT *
    FROM sflight
    INTO TABLE gt_flight
    UP TO 100 ROWS.

  IF gt_flight IS INITIAL.
    MESSAGE 'No flight data found'
      TYPE 'S' DISPLAY LIKE 'E'.
    RETURN.
  ENDIF.

* Step 2: Generate Field Catalog automatically
  CALL FUNCTION 'REUSE_ALV_FIELDCATALOG_MERGE'
   EXPORTING
*     I_PROGRAM_NAME               =
*     I_INTERNAL_TABNAME           =
     I_STRUCTURE_NAME             = 'SFLIGHT'
*     I_CLIENT_NEVER_DISPLAY       = 'X'
*     I_INCLNAME                   =
*     I_BYPASSING_BUFFER           =
*     I_BUFFER_ACTIVE              =
    CHANGING
      ct_fieldcat                  = gt_fieldcat
   EXCEPTIONS
     INCONSISTENT_INTERFACE       = 1
     PROGRAM_ERROR                = 2
     OTHERS                       = 3
            .
  IF sy-subrc <> 0.
* Implement suitable error handling here
  ENDIF.


* Step 3: Customize Field Catalog
  LOOP AT gt_fieldcat INTO gs_fieldcat.

    IF gs_fieldcat-fieldname = 'MANDT'.
      gs_fieldcat-no_out = 'X'.
    ENDIF.

    IF gs_fieldcat-fieldname = 'CARRID'.
      gs_fieldcat-no_out = 'X'.
    ENDIF.

    MODIFY gt_fieldcat FROM gs_fieldcat
      INDEX sy-tabix.

  ENDLOOP.

* Step 4: Configure ALV Layout
  gs_layout-zebra = 'X'.
  gs_layout-colwidth_optimize = 'X'.


CALL FUNCTION 'REUSE_ALV_GRID_DISPLAY'
   EXPORTING
      i_callback_program = sy-repid
      is_layout          = gs_layout
      it_fieldcat        = gt_fieldcat
      i_save             = 'A'
* IMPORTING
*   E_EXIT_CAUSED_BY_CALLER           =
*   ES_EXIT_CAUSED_BY_USER            =
  TABLES
    t_outtab                          = gt_flight
 EXCEPTIONS
   PROGRAM_ERROR                     = 1
   OTHERS                            = 2
          .
IF sy-subrc <> 0.
* Implement suitable error handling here
ENDIF.