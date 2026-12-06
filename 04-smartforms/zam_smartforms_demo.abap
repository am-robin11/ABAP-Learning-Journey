*&---------------------------------------------------------------------*
*& Report ZAM_SMARTFORMS_DEMO
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT ZAM_SMARTFORMS_DEMO.

TABLES sflight.

*---------------------------------------------------------------------*
* Selection Screen
*---------------------------------------------------------------------*

SELECT-OPTIONS:
  s_carr FOR sflight-carrid,
  s_conn FOR sflight-connid,
  s_date FOR sflight-fldate.

*---------------------------------------------------------------------*
* Data Declaration
*---------------------------------------------------------------------*

DATA:
  lt_flight TYPE ztt_am_sflight,
  lv_fm      TYPE rs38l_fnam,
  ls_control TYPE ssfctrlop.

*---------------------------------------------------------------------*
* Start of Selection
*---------------------------------------------------------------------*

START-OF-SELECTION.

* Get Flight Data from Database

  SELECT *
    FROM sflight
    INTO TABLE lt_flight
    WHERE carrid IN s_carr
      AND connid IN s_conn
      AND fldate IN s_date.

* Check Data Availability

  IF lt_flight IS INITIAL.

    MESSAGE 'No Flight Data Found' TYPE 'I'.
    RETURN.

  ENDIF.

* Get Generated SmartForm Function Module

  CALL FUNCTION 'SSF_FUNCTION_MODULE_NAME'

    EXPORTING
      formname = 'ZAM_SF_FLIGHTSCHEDULE'

    IMPORTING
      fm_name  = lv_fm

    EXCEPTIONS
      no_form                  = 1
      no_function_module       = 2
      OTHERS                   = 3.

  IF sy-subrc <> 0.

    MESSAGE 'SmartForm Function Module Not Found'
      TYPE 'E'.

  ENDIF.

* Configure Print Preview

  ls_control-no_dialog = 'X'.
  ls_control-preview   = 'X'.

* Call SmartForm

  CALL FUNCTION lv_fm

    EXPORTING
      control_parameters = ls_control
      user_settings      = space
      it_flight         = lt_flight

    EXCEPTIONS
      formatting_error = 1
      internal_error   = 2
      send_error       = 3
      user_canceled    = 4
      OTHERS           = 5.

  IF sy-subrc <> 0.

    MESSAGE 'Error While Generating SmartForm'
      TYPE 'E'.

  ENDIF.
