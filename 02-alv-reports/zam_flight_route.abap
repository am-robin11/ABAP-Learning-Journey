REPORT zam_flight_route.

TYPE-POOLS: slis.
TABLES: sflight, spfli.

DATA: gt_flight   TYPE STANDARD TABLE OF zam_flight_route,
      gt_fieldcat TYPE slis_t_fieldcat_alv,
      gs_fieldcat TYPE slis_fieldcat_alv,
      gs_layout   TYPE slis_layout_alv,
      gv_repid    TYPE sy-repid.

SELECTION-SCREEN BEGIN OF BLOCK b1 WITH FRAME TITLE text-001.
  SELECT-OPTIONS: s_carrid FOR sflight-carrid,
                  s_connid FOR sflight-connid,
                  s_fldate FOR sflight-fldate,
                  s_city   FOR spfli-cityfrom.
SELECTION-SCREEN END OF BLOCK b1.

START-OF-SELECTION.

* Read each dated flight with its matching route
  SELECT f~carrid, f~connid, f~fldate,
         r~cityfrom, r~cityto, r~airpfrom, r~airpto,
         f~price, f~currency, f~seatsmax, f~seatsocc
    FROM sflight AS f
    INNER JOIN spfli AS r
      ON f~carrid = r~carrid
     AND f~connid = r~connid
    WHERE f~carrid   IN @s_carrid
      AND f~connid   IN @s_connid
      AND f~fldate   IN @s_fldate
      AND r~cityfrom IN @s_city
    INTO CORRESPONDING FIELDS OF TABLE @gt_flight.

  IF gt_flight IS INITIAL.
    MESSAGE 'No flights found for your selection.'
      TYPE 'S' DISPLAY LIKE 'E'.
    RETURN.
  ENDIF.

* Calculate available seats for each flight
  LOOP AT gt_flight INTO DATA(ls_flight).
    ls_flight-freeseats = ls_flight-seatsmax - ls_flight-seatsocc.
    MODIFY gt_flight FROM ls_flight INDEX sy-tabix.
  ENDLOOP.

  SORT gt_flight BY carrid fldate connid.

* Build the column descriptions from the SE11 structure
  CALL FUNCTION 'REUSE_ALV_FIELDCATALOG_MERGE'
    EXPORTING
      i_structure_name       = 'ZAM_FLIGHT_ROUTE'
    CHANGING
      ct_fieldcat            = gt_fieldcat
    EXCEPTIONS
      inconsistent_interface = 1
      program_error          = 2
      OTHERS                 = 3.

  IF sy-subrc <> 0 OR gt_fieldcat IS INITIAL.
    MESSAGE 'Could not build the field catalog for ZAM_FLIGHT_ROUTE.'
      TYPE 'S' DISPLAY LIKE 'E'.
    RETURN.
  ENDIF.

* Set headings and aggregation options
  LOOP AT gt_fieldcat INTO gs_fieldcat.
    gs_fieldcat-ddictxt = 'L'.

    IF gs_fieldcat-fieldname = 'CARRID'.
      gs_fieldcat-seltext_l = 'Airline ID'.
    ELSEIF gs_fieldcat-fieldname = 'CONNID'.
      gs_fieldcat-seltext_l = 'Connection ID'.
    ELSEIF gs_fieldcat-fieldname = 'FLDATE'.
      gs_fieldcat-seltext_l = 'Flight Date'.
    ELSEIF gs_fieldcat-fieldname = 'CITYFROM'.
      gs_fieldcat-seltext_l = 'Departure City'.
    ELSEIF gs_fieldcat-fieldname = 'CITYTO'.
      gs_fieldcat-seltext_l = 'Destination City'.
    ELSEIF gs_fieldcat-fieldname = 'AIRPFROM'.
      gs_fieldcat-seltext_l = 'Departure Airport'.
    ELSEIF gs_fieldcat-fieldname = 'AIRPTO'.
      gs_fieldcat-seltext_l = 'Destination Airport'.
    ELSEIF gs_fieldcat-fieldname = 'PRICE'.
      gs_fieldcat-seltext_l = 'Ticket Price'.
      gs_fieldcat-no_sum = 'X'.
    ELSEIF gs_fieldcat-fieldname = 'CURRENCY'.
      gs_fieldcat-seltext_l = 'Currency'.
    ELSEIF gs_fieldcat-fieldname = 'SEATSMAX'.
      gs_fieldcat-seltext_l = 'Maximum Seats'.
    ELSEIF gs_fieldcat-fieldname = 'SEATSOCC'.
      gs_fieldcat-seltext_l = 'Occupied Seats'.
      gs_fieldcat-do_sum = 'X'.
    ELSEIF gs_fieldcat-fieldname = 'FREESEATS'.
      gs_fieldcat-seltext_l = 'Available Seats'.
    ENDIF.

    MODIFY gt_fieldcat FROM gs_fieldcat INDEX sy-tabix.
  ENDLOOP.

* Use a styled footer for the grand total
  gs_layout-zebra = 'X'.
  gs_layout-colwidth_optimize = 'X'.
  gs_layout-no_totalline = 'X'.
  gv_repid = sy-repid.

  CALL FUNCTION 'REUSE_ALV_GRID_DISPLAY'
    EXPORTING
      i_callback_program          = gv_repid
      i_callback_html_end_of_list = 'SHOW_SEAT_TOTAL'
      i_html_height_end           = 6
      is_layout                   = gs_layout
      it_fieldcat                 = gt_fieldcat
    TABLES
      t_outtab                    = gt_flight
    EXCEPTIONS
      program_error               = 1
      OTHERS                      = 2.

  IF sy-subrc <> 0.
    MESSAGE 'Could not display the ALV grid.'
      TYPE 'S' DISPLAY LIKE 'E'.
  ENDIF.

FORM show_seat_total USING io_footer TYPE REF TO cl_dd_document.
  DATA: ls_footer_flight TYPE zam_flight_route,
        lv_total        TYPE i,
        lv_text         TYPE sdydo_text_element.

  LOOP AT gt_flight INTO ls_footer_flight.
    lv_total = lv_total + ls_footer_flight-seatsocc.
  ENDLOOP.

  lv_text = |Occupied seats for selected flights: { lv_total NUMBER = USER }|.

  CALL METHOD io_footer->add_text
    EXPORTING
      text         = lv_text
      sap_color    = cl_dd_area=>list_heading_int
      sap_emphasis = cl_dd_area=>strong.
ENDFORM.
