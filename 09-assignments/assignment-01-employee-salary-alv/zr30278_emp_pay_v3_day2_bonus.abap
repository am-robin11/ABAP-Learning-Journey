REPORT zr30278_emp_pay.

TYPE-POOLS icon.
TABLES: zt30278_emp, zt30278_salary.

*---------------------------------------------------------------------*
* Selection screen
*---------------------------------------------------------------------*
SELECTION-SCREEN BEGIN OF BLOCK b_info WITH FRAME TITLE text-004.
SELECTION-SCREEN COMMENT /1(79) c_head.
SELECTION-SCREEN COMMENT /1(79) c_help.
SELECTION-SCREEN END OF BLOCK b_info.

SELECTION-SCREEN BEGIN OF BLOCK b_emp WITH FRAME TITLE text-001.
SELECT-OPTIONS:
  s_emp  FOR zt30278_emp-emp_id,
  s_dept FOR zt30278_emp-department NO INTERVALS,
  s_stat FOR zt30278_emp-emp_status NO INTERVALS.
SELECTION-SCREEN COMMENT /1(79) c_emp.
SELECTION-SCREEN COMMENT /1(79) c_stat.
SELECTION-SCREEN END OF BLOCK b_emp.

SELECTION-SCREEN BEGIN OF BLOCK b_period WITH FRAME TITLE text-002.
SELECT-OPTIONS:
  s_year FOR zt30278_salary-sal_year OBLIGATORY,
  s_mon  FOR zt30278_salary-sal_month.
SELECTION-SCREEN COMMENT /1(79) c_mon.
SELECTION-SCREEN END OF BLOCK b_period.

SELECTION-SCREEN BEGIN OF BLOCK b_output WITH FRAME TITLE text-003.
PARAMETERS:
  p_det  RADIOBUTTON GROUP out,
  p_sum  RADIOBUTTON GROUP out,
  p_both RADIOBUTTON GROUP out DEFAULT 'X'.
SELECTION-SCREEN COMMENT /1(79) c_mode.
SELECTION-SCREEN END OF BLOCK b_output.

*---------------------------------------------------------------------*
* Class definition
*---------------------------------------------------------------------*
CLASS lcl_payroll DEFINITION FINAL.

  PUBLIC SECTION.

    METHODS constructor
      IMPORTING
        iv_detail  TYPE abap_bool
        iv_summary TYPE abap_bool
        iv_both    TYPE abap_bool.

    METHODS: validate, run.

    CLASS-METHODS f4_employee
      IMPORTING iv_field TYPE dynfnam.

  PRIVATE SECTION.

    TYPES:
      BEGIN OF ty_summary,
        department      TYPE zt30278_emp-department,
        emp_count       TYPE i,
        bonus           TYPE p LENGTH 16 DECIMALS 2,
        gross_salary    TYPE p LENGTH 16 DECIMALS 2,
        total_deduction TYPE p LENGTH 16 DECIMALS 2,
        net_salary      TYPE p LENGTH 16 DECIMALS 2,
        currency        TYPE zt30278_salary-currency,
      END OF ty_summary,

      BEGIN OF ty_detail,
        field_name  TYPE c LENGTH 25,
        field_value TYPE string,
      END OF ty_detail,

      BEGIN OF ty_caption,
        fieldname TYPE lvc_fname,
        label     TYPE scrtext_l,
      END OF ty_caption,

      ty_captions TYPE STANDARD TABLE OF ty_caption
                  WITH DEFAULT KEY.

    DATA:
      mt_pay       TYPE ztt30278_pay,
      mt_summary   TYPE STANDARD TABLE OF ty_summary
                   WITH DEFAULT KEY,
      mv_detail    TYPE abap_bool,
      mv_summary   TYPE abap_bool,
      mv_emp_count TYPE i,
      mo_alv       TYPE REF TO cl_salv_table.

    METHODS: read_data, calculate, build_summary.

    METHODS set_captions
      IMPORTING
        io_columns  TYPE REF TO cl_salv_columns_table
        it_captions TYPE ty_captions
      RAISING
        cx_salv_not_found.

    METHODS prepare_display
      IMPORTING
        io_alv    TYPE REF TO cl_salv_table
        iv_title  TYPE string
        iv_handle TYPE salv_s_layout_key-handle
      RAISING
        cx_salv_error.

    METHODS display_detail
      RAISING cx_salv_error.

    METHODS display_summary
      RAISING cx_salv_error.

    METHODS on_link_click
      FOR EVENT link_click OF cl_salv_events_table
      IMPORTING row column.

ENDCLASS.

*---------------------------------------------------------------------*
* Class implementation
*---------------------------------------------------------------------*
CLASS lcl_payroll IMPLEMENTATION.

  METHOD constructor.

    mv_detail  = iv_detail.
    mv_summary = iv_summary.

    IF iv_both = abap_true.
      mv_detail  = abap_true.
      mv_summary = abap_true.
    ENDIF.

  ENDMETHOD.


  METHOD validate.

    LOOP AT s_year INTO DATA(ls_year).

      IF ls_year-low < '1900' OR
         ls_year-low > '9999' OR
         ( ls_year-high IS NOT INITIAL AND
           ls_year-high < '1900' ).

        MESSAGE 'Salary years must be from 1900 to 9999.'
          TYPE 'E'.

      ENDIF.

      IF ( ls_year-option = 'BT' OR
           ls_year-option = 'NB' ) AND
         ls_year-high < ls_year-low.

        MESSAGE 'The ending year must not precede the starting year.'
          TYPE 'E'.

      ENDIF.

      IF ls_year-option = 'CP' OR ls_year-option = 'NP'.
        MESSAGE 'Use numeric years, not wildcard patterns.'
          TYPE 'E'.
      ENDIF.

    ENDLOOP.

    LOOP AT s_mon INTO DATA(ls_month).

      IF ls_month-low < '01' OR
         ls_month-low > '12' OR
         ( ls_month-high IS NOT INITIAL AND
           ls_month-high > '12' ).

        MESSAGE 'Months must be 01 to 12; leave empty for all months.'
          TYPE 'E'.

      ENDIF.

      IF ( ls_month-option = 'BT' OR
           ls_month-option = 'NB' ) AND
         ls_month-high < ls_month-low.

        MESSAGE 'The ending month must not precede the starting month.'
          TYPE 'E'.

      ENDIF.

      IF ls_month-option = 'CP' OR ls_month-option = 'NP'.
        MESSAGE 'Use numeric months, not wildcard patterns.'
          TYPE 'E'.
      ENDIF.

    ENDLOOP.

    LOOP AT s_dept INTO DATA(ls_dept).

      IF ls_dept-option <> 'EQ' OR
         ls_dept-high IS NOT INITIAL.

        MESSAGE 'Select individual departments; no ranges or patterns.'
          TYPE 'E'.

      ENDIF.

      IF ls_dept-low <> 'IT' AND
         ls_dept-low <> 'HR' AND
         ls_dept-low <> 'FIN' AND
         ls_dept-low <> 'ADM'.

        MESSAGE 'Department must be IT, HR, FIN or ADM.'
          TYPE 'E'.

      ENDIF.

    ENDLOOP.

    LOOP AT s_stat INTO DATA(ls_status).

      IF ls_status-option <> 'EQ' OR
         ls_status-high IS NOT INITIAL.

        MESSAGE 'Select individual statuses; no ranges or patterns.'
          TYPE 'E'.

      ENDIF.

      IF ls_status-low <> 'A' AND ls_status-low <> 'I'.
        MESSAGE 'Status must be A or I.'
          TYPE 'E'.
      ENDIF.

    ENDLOOP.

    "Validate exact included Employee IDs with one database read.
    DATA lt_exact TYPE RANGE OF zt30278_emp-emp_id.

    LOOP AT s_emp INTO DATA(ls_range)
         WHERE sign = 'I' AND option = 'EQ'.
      APPEND ls_range TO lt_exact.
    ENDLOOP.

    IF lt_exact IS NOT INITIAL.

      SELECT emp_id
        FROM zt30278_emp
        WHERE emp_id IN @lt_exact
        INTO TABLE @DATA(lt_ids).

      LOOP AT lt_exact INTO DATA(ls_exact).

        READ TABLE lt_ids
          WITH KEY emp_id = ls_exact-low
          TRANSPORTING NO FIELDS.

        IF sy-subrc <> 0.
          MESSAGE |Employee { ls_exact-low } does not exist.|
            TYPE 'E'.
        ENDIF.

      ENDLOOP.

    ENDIF.

  ENDMETHOD.


  METHOD f4_employee.

    TRY.

        SELECT emp_id, emp_name, department
          FROM zt30278_emp
          ORDER BY emp_id
          INTO TABLE @DATA(lt_employees).

        IF lt_employees IS INITIAL.
          MESSAGE 'No employee master records are available.'
            TYPE 'S' DISPLAY LIKE 'E'.
          RETURN.
        ENDIF.

        CALL FUNCTION 'F4IF_INT_TABLE_VALUE_REQUEST'
          EXPORTING
            retfield        = 'EMP_ID'
            dynpprog        = sy-repid
            dynpnr          = sy-dynnr
            dynprofield     = iv_field
            value_org       = 'S'
          TABLES
            value_tab       = lt_employees
          EXCEPTIONS
            parameter_error = 1
            no_values_found = 2
            OTHERS          = 3.

        IF sy-subrc <> 0.
          MESSAGE 'Employee input help could not be displayed.'
            TYPE 'S' DISPLAY LIKE 'E'.
        ENDIF.

      CATCH cx_sy_open_sql_db INTO DATA(lx_sql).

        DATA(lv_text) = lx_sql->get_text( ).
        MESSAGE lv_text TYPE 'S' DISPLAY LIKE 'E'.

    ENDTRY.

  ENDMETHOD.


  METHOD run.

    TRY.

        read_data( ).

        IF mt_pay IS INITIAL.
          MESSAGE 'No salary records match your selection.'
            TYPE 'S' DISPLAY LIKE 'E'.
          RETURN.
        ENDIF.

        calculate( ).

        IF mv_detail = abap_true.
          display_detail( ).
        ENDIF.

        IF mv_summary = abap_true.
          build_summary( ).
          display_summary( ).
        ENDIF.

      CATCH cx_sy_open_sql_db
            cx_sy_arithmetic_error
            cx_salv_error INTO DATA(lx_error).

        DATA(lv_text) = lx_error->get_text( ).
        MESSAGE lv_text TYPE 'S' DISPLAY LIKE 'E'.

    ENDTRY.

  ENDMETHOD.


  METHOD read_data.

    CLEAR mt_pay.

    SELECT
      e~emp_id, e~emp_name, e~department, e~designation,
      e~emp_status, e~join_date, e~email, e~phone,
      s~sal_year, s~sal_month, s~basic_salary, s~house_rent,
      s~medical_allow, s~transport_allow, s~bonus,
      s~tax, s~other_deduction, s~currency
      FROM zt30278_emp AS e
      INNER JOIN zt30278_salary AS s
        ON s~emp_id = e~emp_id
      WHERE e~emp_id     IN @s_emp
        AND e~department IN @s_dept
        AND e~emp_status IN @s_stat
        AND s~sal_year   IN @s_year
        AND s~sal_month  IN @s_mon
      INTO CORRESPONDING FIELDS OF TABLE @mt_pay.

  ENDMETHOD.


  METHOD calculate.

    DATA lt_ids TYPE STANDARD TABLE OF zt30278_emp-emp_id
                WITH DEFAULT KEY.

    LOOP AT mt_pay ASSIGNING FIELD-SYMBOL(<pay>).

      <pay>-gross_salary =
          CONV decfloat34( <pay>-basic_salary )
        + <pay>-house_rent
        + <pay>-medical_allow
        + <pay>-transport_allow
        + <pay>-bonus.

      <pay>-total_deduction =
          CONV decfloat34( <pay>-tax )
        + <pay>-other_deduction.

      <pay>-net_salary =
          <pay>-gross_salary
        - <pay>-total_deduction.

      CASE <pay>-emp_status.
        WHEN 'A'.
          <pay>-status_text = 'Active'.
          <pay>-status_icon = icon_green_light.
        WHEN 'I'.
          <pay>-status_text = 'Inactive'.
          <pay>-status_icon = icon_red_light.
        WHEN OTHERS.
          <pay>-status_text = 'Unknown'.
          <pay>-status_icon = icon_yellow_light.
      ENDCASE.

      APPEND <pay>-emp_id TO lt_ids.

    ENDLOOP.

    SORT lt_ids.
    DELETE ADJACENT DUPLICATES FROM lt_ids.
    mv_emp_count = lines( lt_ids ).

    SORT mt_pay BY department emp_id sal_year sal_month.

  ENDMETHOD.


  METHOD build_summary.

    DATA:
      lt_sorted   TYPE ztt30278_pay,
      ls_previous TYPE zs30278_pay,
      ls_summary  TYPE ty_summary.

    lt_sorted = mt_pay.
    SORT lt_sorted BY department currency emp_id.

    CLEAR mt_summary.

    LOOP AT lt_sorted INTO DATA(ls_pay).

      READ TABLE mt_summary
        ASSIGNING FIELD-SYMBOL(<summary>)
        WITH KEY
          department = ls_pay-department
          currency   = ls_pay-currency.

      IF sy-subrc <> 0.

        CLEAR ls_summary.
        ls_summary-department = ls_pay-department.
        ls_summary-currency   = ls_pay-currency.

        APPEND ls_summary TO mt_summary
          ASSIGNING <summary>.

      ENDIF.

      <summary>-bonus =
          <summary>-bonus + ls_pay-bonus.

      <summary>-gross_salary =
          <summary>-gross_salary + ls_pay-gross_salary.

      <summary>-total_deduction =
          <summary>-total_deduction + ls_pay-total_deduction.

      <summary>-net_salary =
          <summary>-net_salary + ls_pay-net_salary.

      "Count each employee once per department/currency group.
      IF ls_pay-department <> ls_previous-department OR
         ls_pay-currency   <> ls_previous-currency OR
         ls_pay-emp_id     <> ls_previous-emp_id.

        <summary>-emp_count = <summary>-emp_count + 1.

      ENDIF.

      ls_previous = ls_pay.

    ENDLOOP.

    SORT mt_summary BY department currency.

  ENDMETHOD.


  METHOD set_captions.

    DATA lv_position TYPE i.

    LOOP AT it_captions INTO DATA(ls_caption).

      lv_position = lv_position + 1.

      DATA(lo_column) =
        io_columns->get_column( ls_caption-fieldname ).

      lo_column->set_short_text( ls_caption-label(10) ).
      lo_column->set_medium_text( ls_caption-label(20) ).
      lo_column->set_long_text( ls_caption-label ).

      io_columns->set_column_position(
        columnname = ls_caption-fieldname
        position   = lv_position ).

    ENDLOOP.

  ENDMETHOD.


  METHOD prepare_display.

    io_alv->get_functions( )->set_all( abap_true ).
    io_alv->get_columns( )->set_optimize( abap_true ).

    io_alv->get_display_settings( )->set_striped_pattern(
      abap_true ).

    io_alv->get_display_settings( )->set_list_header(
      CONV #( iv_title ) ).

    DATA(lv_years) = |Custom year selection|.
    DATA(lv_months) = |All months|.

    IF lines( s_year[] ) = 1.

      READ TABLE s_year INDEX 1 INTO DATA(ls_year).

      IF ls_year-sign = 'I' AND ls_year-option = 'EQ'.
        lv_years = |Year { ls_year-low }|.
      ELSEIF ls_year-sign = 'I' AND ls_year-option = 'BT'.
        lv_years = |Years { ls_year-low }-{ ls_year-high }|.
      ENDIF.

    ENDIF.

    IF s_mon[] IS NOT INITIAL.

      lv_months = 'Custom month selection'.

      IF lines( s_mon[] ) = 1.

        READ TABLE s_mon INDEX 1 INTO DATA(ls_month).

        IF ls_month-sign = 'I' AND ls_month-option = 'EQ'.
          lv_months = |Month { ls_month-low }|.
        ELSEIF ls_month-sign = 'I' AND ls_month-option = 'BT'.
          lv_months = |Months { ls_month-low }-{ ls_month-high }|.
        ENDIF.

      ENDIF.

    ENDIF.

    DATA(lo_header) = NEW cl_salv_form_layout_grid( ).

    lo_header->create_header_information(
      row = 1 column = 1 text = iv_title ).

    lo_header->create_text(
      row = 2 column = 1
      text = |{ lv_years } / { lv_months }| ).

    lo_header->create_text(
      row = 3 column = 1
      text = |Employees: { mv_emp_count } / Salary records: { lines( mt_pay ) }| ).

    IF iv_handle = 'DET2'.

      lo_header->create_text(
        row = 4 column = 1
        text = 'Select Employee ID for details or Salary month for a salary slip.' ).

    ELSE.

      lo_header->create_text(
        row = 4 column = 1
        text = 'Payroll by department and currency.' ).

    ENDIF.

    io_alv->set_top_of_list( lo_header ).

    DATA(lo_footer) = NEW cl_salv_form_layout_grid( ).

    lo_footer->create_text(
      row = 1 column = 1
      text = repeat( val = '_' occ = 110 ) ).

    DATA(lo_meta) = lo_footer->create_text(
      row = 2 column = 1
      text = |Executed by: { sy-uname } / Date: { sy-datum DATE = USER }|
          && | / Total salary records: { lines( mt_pay ) }| ).

    DATA lo_footer_layout
      TYPE REF TO cl_salv_form_layout_data_grid.

    lo_footer_layout ?= lo_meta->get_layout_data( ).

    lo_footer_layout->set_h_align(
      if_salv_form_c_h_align=>right ).

    IF iv_handle = 'SUM2'.

      DATA(lo_groups) = lo_footer->create_text(
        row = 3 column = 1
        text = |Displayed department/currency groups: { lines( mt_summary ) }| ).

      lo_footer_layout ?= lo_groups->get_layout_data( ).

      lo_footer_layout->set_h_align(
        if_salv_form_c_h_align=>right ).

    ENDIF.

    io_alv->set_end_of_list( lo_footer ).

    DATA(lo_layout) = io_alv->get_layout( ).

    lo_layout->set_key(
      VALUE #( report = sy-repid handle = iv_handle ) ).

    lo_layout->set_save_restriction(
      if_salv_c_layout=>restrict_user_dependant ).

    lo_layout->set_default( abap_true ).

  ENDMETHOD.


  METHOD display_detail.

    cl_salv_table=>factory(
      IMPORTING r_salv_table = mo_alv
      CHANGING  t_table      = mt_pay ).

    prepare_display(
      io_alv    = mo_alv
      iv_title  = 'Employee Payroll Overview'
      iv_handle = 'DET2' ).

    DATA(lo_columns) = mo_alv->get_columns( ).

    lo_columns->get_column( 'EMP_STATUS' )->set_visible(
      abap_false ).
    lo_columns->get_column( 'JOIN_DATE' )->set_visible(
      abap_false ).
    lo_columns->get_column( 'EMAIL' )->set_visible(
      abap_false ).
    lo_columns->get_column( 'PHONE' )->set_visible(
      abap_false ).

    DATA lo_column TYPE REF TO cl_salv_column_table.

    lo_column ?= lo_columns->get_column( 'STATUS_ICON' ).
    lo_column->set_icon( abap_true ).
    lo_column->set_visible( abap_true ).

    "Existing hotspot: employee details popup.
    lo_column ?= lo_columns->get_column( 'EMP_ID' ).
    lo_column->set_cell_type(
      if_salv_c_cell_type=>hotspot ).

    "Assignment 02 bonus: open the selected monthly salary slip.
    lo_column ?= lo_columns->get_column( 'SAL_MONTH' ).
    lo_column->set_cell_type(
      if_salv_c_cell_type=>hotspot ).

    set_captions(
      io_columns = lo_columns
      it_captions = VALUE #(
        ( fieldname = 'EMP_ID'
          label = 'Employee ID' )
        ( fieldname = 'EMP_NAME'
          label = 'Employee name' )
        ( fieldname = 'DEPARTMENT'
          label = 'Department' )
        ( fieldname = 'DESIGNATION'
          label = 'Designation' )
        ( fieldname = 'STATUS_ICON'
          label = 'Status' )
        ( fieldname = 'STATUS_TEXT'
          label = 'Employment status' )
        ( fieldname = 'SAL_YEAR'
          label = 'Salary year' )
        ( fieldname = 'SAL_MONTH'
          label = 'Salary month' )
        ( fieldname = 'GROSS_SALARY'
          label = 'Gross salary' )
        ( fieldname = 'TOTAL_DEDUCTION'
          label = 'Total deduction' )
        ( fieldname = 'NET_SALARY'
          label = 'Net salary' )
        ( fieldname = 'CURRENCY'
          label = 'Currency' )
        ( fieldname = 'BASIC_SALARY'
          label = 'Basic salary' )
        ( fieldname = 'HOUSE_RENT'
          label = 'House rent' )
        ( fieldname = 'MEDICAL_ALLOW'
          label = 'Medical allowance' )
        ( fieldname = 'TRANSPORT_ALLOW'
          label = 'Transport allowance' )
        ( fieldname = 'BONUS'
          label = 'Bonus' )
        ( fieldname = 'TAX'
          label = 'Tax' )
        ( fieldname = 'OTHER_DEDUCTION'
          label = 'Other deduction' ) ) ).

    lo_column ?= lo_columns->get_column( 'EMP_ID' ).
    lo_column->set_key( abap_true ).

    lo_column ?= lo_columns->get_column( 'EMP_NAME' ).
    lo_column->set_key( abap_true ).

    lo_columns->set_key_fixation( abap_true ).

    DATA(lt_columns) = lo_columns->get( ).

    LOOP AT lt_columns INTO DATA(ls_column).

      CASE ls_column-columnname.

        WHEN 'BASIC_SALARY' OR 'HOUSE_RENT' OR 'MEDICAL_ALLOW'
          OR 'TRANSPORT_ALLOW' OR 'BONUS' OR 'TAX'
          OR 'OTHER_DEDUCTION' OR 'GROSS_SALARY'
          OR 'TOTAL_DEDUCTION' OR 'NET_SALARY'.

          ls_column-r_column->set_currency_column( 'CURRENCY' ).

          mo_alv->get_aggregations( )->add_aggregation(
            columnname  = ls_column-columnname
            aggregation = if_salv_c_aggregation=>total ).

      ENDCASE.

    ENDLOOP.

    mo_alv->get_sorts( )->add_sort(
      columnname = 'DEPARTMENT'
      position   = 1
      subtotal   = abap_true ).

    mo_alv->get_sorts( )->add_sort(
      columnname = 'EMP_ID'
      position   = 2 ).

    DATA(lo_events) = mo_alv->get_event( ).

    SET HANDLER me->on_link_click FOR lo_events.

    mo_alv->display( ).

  ENDMETHOD.


  METHOD display_summary.

    cl_salv_table=>factory(
      IMPORTING r_salv_table = DATA(lo_summary)
      CHANGING  t_table      = mt_summary ).

    prepare_display(
      io_alv    = lo_summary
      iv_title  = 'Department Payroll Summary'
      iv_handle = 'SUM2' ).

    DATA(lo_columns) = lo_summary->get_columns( ).

    set_captions(
      io_columns = lo_columns
      it_captions = VALUE #(
        ( fieldname = 'DEPARTMENT'
          label = 'Department' )
        ( fieldname = 'EMP_COUNT'
          label = 'Unique employees in group' )
        ( fieldname = 'BONUS'
          label = 'Total bonuses' )
        ( fieldname = 'GROSS_SALARY'
          label = 'Gross payroll' )
        ( fieldname = 'TOTAL_DEDUCTION'
          label = 'Total deductions' )
        ( fieldname = 'NET_SALARY'
          label = 'Net payroll' )
        ( fieldname = 'CURRENCY'
          label = 'Currency' ) ) ).

    DATA lt_money TYPE STANDARD TABLE OF lvc_fname
                  WITH DEFAULT KEY.

    lt_money = VALUE #(
      ( 'BONUS' )
      ( 'GROSS_SALARY' )
      ( 'TOTAL_DEDUCTION' )
      ( 'NET_SALARY' ) ).

    LOOP AT lt_money INTO DATA(lv_money).

      lo_columns->get_column( lv_money )->set_currency_column(
        'CURRENCY' ).

      lo_summary->get_aggregations( )->add_aggregation(
        columnname  = lv_money
        aggregation = if_salv_c_aggregation=>total ).

    ENDLOOP.

    lo_summary->display( ).

  ENDMETHOD.


  METHOD on_link_click.

    "Salary month hotspot: reuse the Assignment 02 driver.
    IF column = 'SAL_MONTH'.

      IF row < 1.
        RETURN.
      ENDIF.

      READ TABLE mt_pay
        INTO DATA(ls_slip)
        INDEX row.

      IF sy-subrc <> 0.
        RETURN.
      ENDIF.

      SUBMIT zr30278_sal_slip
        WITH p_emp   = ls_slip-emp_id
        WITH p_year  = ls_slip-sal_year
        WITH p_mon   = ls_slip-sal_month
        WITH p_check = space
        AND RETURN.

      RETURN.

    ENDIF.

    "Employee ID hotspot: preserve the existing details popup.
    IF column <> 'EMP_ID' OR row < 1.
      RETURN.
    ENDIF.

    READ TABLE mt_pay INTO DATA(ls_pay) INDEX row.

    IF sy-subrc <> 0.
      RETURN.
    ENDIF.

    DATA lt_detail TYPE STANDARD TABLE OF ty_detail
                   WITH DEFAULT KEY.

    lt_detail = VALUE #(
      ( field_name = 'Employee ID'
        field_value = |{ ls_pay-emp_id }| )
      ( field_name = 'Employee name'
        field_value = |{ ls_pay-emp_name }| )
      ( field_name = 'Department'
        field_value = |{ ls_pay-department }| )
      ( field_name = 'Designation'
        field_value = |{ ls_pay-designation }| )
      ( field_name = 'Employment status'
        field_value = |{ ls_pay-status_text }| )
      ( field_name = 'Joining date'
        field_value = |{ ls_pay-join_date DATE = USER }| )
      ( field_name = 'Email'
        field_value = |{ ls_pay-email }| )
      ( field_name = 'Phone'
        field_value = |{ ls_pay-phone }| ) ).

    TRY.

        cl_salv_table=>factory(
          IMPORTING r_salv_table = DATA(lo_popup)
          CHANGING  t_table      = lt_detail ).

        set_captions(
          io_columns = lo_popup->get_columns( )
          it_captions = VALUE #(
            ( fieldname = 'FIELD_NAME'
              label = 'Field' )
            ( fieldname = 'FIELD_VALUE'
              label = 'Value' ) ) ).

        lo_popup->get_columns( )->get_column(
          'FIELD_NAME' )->set_output_length( 25 ).

        lo_popup->get_columns( )->get_column(
          'FIELD_VALUE' )->set_output_length( 60 ).

        lo_popup->get_display_settings( )->set_list_header(
          |Employee details - { ls_pay-emp_id }| ).

        lo_popup->set_screen_popup(
          start_column = 10
          end_column   = 105
          start_line   = 5
          end_line     = 19 ).

        lo_popup->display( ).

      CATCH cx_salv_error INTO DATA(lx_error).

        DATA(lv_text) = lx_error->get_text( ).
        MESSAGE lv_text TYPE 'S' DISPLAY LIKE 'E'.

    ENDTRY.

  ENDMETHOD.

ENDCLASS.

*---------------------------------------------------------------------*
* Report events
*---------------------------------------------------------------------*
DATA go_app TYPE REF TO lcl_payroll.

INITIALIZATION.

  s_year-sign   = 'I'.
  s_year-option = 'EQ'.
  s_year-low    = sy-datum(4).
  APPEND s_year.

  c_head = 'EMPLOYEE PAYROLL | Selection and reporting'.
  c_help = 'Choose employee filters and a salary period, then press F8 to execute.'.
  c_emp  = 'Blank employee filters include all. Use F4 on Employee ID for input help.'.
  c_stat = 'Departments: IT / HR / FIN / ADM. Status: A = Active; I = Inactive.'.
  c_mon  = 'Use From/To or multiple selections. Month: 01-12; empty means all.'.
  c_mode = 'Both: detail opens first; press Back (F3) to continue to the summary.'.


AT SELECTION-SCREEN ON VALUE-REQUEST FOR s_emp-low.
  lcl_payroll=>f4_employee( iv_field = 'S_EMP-LOW' ).


AT SELECTION-SCREEN ON VALUE-REQUEST FOR s_emp-high.
  lcl_payroll=>f4_employee( iv_field = 'S_EMP-HIGH' ).


AT SELECTION-SCREEN.

  CREATE OBJECT go_app
    EXPORTING
      iv_detail  = p_det
      iv_summary = p_sum
      iv_both    = p_both.

  TRY.

      go_app->validate( ).

    CATCH cx_sy_open_sql_db.

      MESSAGE 'Employee validation could not read the database.'
        TYPE 'E'.

  ENDTRY.


START-OF-SELECTION.
  go_app->run( ).
