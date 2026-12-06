REPORT zr30278_emp_pay.

TYPE-POOLS icon.

TABLES zt30278_emp.

*---------------------------------------------------------------------*
* Selection screen
*---------------------------------------------------------------------*
SELECTION-SCREEN BEGIN OF BLOCK b_emp
  WITH FRAME TITLE text-001.

SELECT-OPTIONS:
  s_emp  FOR zt30278_emp-emp_id,
  s_dept FOR zt30278_emp-department NO INTERVALS,
  s_stat FOR zt30278_emp-emp_status NO INTERVALS.

SELECTION-SCREEN END OF BLOCK b_emp.


SELECTION-SCREEN BEGIN OF BLOCK b_period
  WITH FRAME TITLE text-002.

PARAMETERS:
  p_year TYPE zt30278_salary-sal_year OBLIGATORY,
  p_mon  TYPE zt30278_salary-sal_month.

SELECTION-SCREEN END OF BLOCK b_period.


SELECTION-SCREEN BEGIN OF BLOCK b_output
  WITH FRAME TITLE text-003.

PARAMETERS:
  p_sum AS CHECKBOX DEFAULT space.

SELECTION-SCREEN END OF BLOCK b_output.

*---------------------------------------------------------------------*
* Application class definition
*---------------------------------------------------------------------*
CLASS lcl_payroll DEFINITION FINAL.

  PUBLIC SECTION.

    TYPES:
      ty_r_emp  TYPE RANGE OF zt30278_emp-emp_id,
      ty_r_dept TYPE RANGE OF zt30278_emp-department,
      ty_r_stat TYPE RANGE OF zt30278_emp-emp_status.

    METHODS constructor
      IMPORTING
        it_emp     TYPE ty_r_emp
        it_dept    TYPE ty_r_dept
        iv_year    TYPE zt30278_salary-sal_year
        iv_month   TYPE zt30278_salary-sal_month
        it_status  TYPE ty_r_stat
        iv_summary TYPE abap_bool.

    METHODS validate.
    METHODS run.

    CLASS-METHODS f4_employee
      IMPORTING
        iv_field TYPE dynfnam.

  PRIVATE SECTION.

    TYPES:
      BEGIN OF ty_summary,
        department TYPE zt30278_emp-department,
        emp_count  TYPE i,
        net_salary TYPE zs30278_pay-net_salary,
        currency   TYPE zt30278_salary-currency,
      END OF ty_summary,

      BEGIN OF ty_seen,
        department TYPE zt30278_emp-department,
        currency   TYPE zt30278_salary-currency,
        emp_id     TYPE zt30278_emp-emp_id,
      END OF ty_seen,

      BEGIN OF ty_caption,
        fieldname TYPE lvc_fname,
        label     TYPE scrtext_l,
      END OF ty_caption.

    TYPES ty_captions TYPE STANDARD TABLE OF ty_caption
                      WITH DEFAULT KEY.

    DATA:
      mt_emp     TYPE ty_r_emp,
      mt_dept    TYPE ty_r_dept,
      mt_status  TYPE ty_r_stat,
      mv_year    TYPE zt30278_salary-sal_year,
      mv_month   TYPE zt30278_salary-sal_month,
      mv_summary TYPE abap_bool,

      mt_pay     TYPE ztt30278_pay,

      mt_summary TYPE STANDARD TABLE OF ty_summary
                 WITH DEFAULT KEY,

      mo_alv     TYPE REF TO cl_salv_table.

    METHODS read_data.
    METHODS calculate.
    METHODS build_summary.

    METHODS display_detail
      RAISING cx_salv_error.

    METHODS display_summary
      RAISING cx_salv_error.

    METHODS on_link_click
      FOR EVENT link_click OF cl_salv_events_table
      IMPORTING row column.

ENDCLASS.

*---------------------------------------------------------------------*
* Application class implementation
*---------------------------------------------------------------------*
CLASS lcl_payroll IMPLEMENTATION.

  METHOD constructor.

    mt_emp     = it_emp.
    mt_dept    = it_dept.
    mt_status  = it_status.
    mv_year    = iv_year.
    mv_month   = iv_month.
    mv_summary = iv_summary.

  ENDMETHOD.


  METHOD validate.

    "Validate the salary year.
    IF mv_year < '1900' OR mv_year > '9999'.

      MESSAGE 'Enter a salary year from 1900 to 9999.'
        TYPE 'E'.

    ENDIF.

    "Initial NUMC month is 00 and means all months.
    IF mv_month IS NOT INITIAL AND
       ( mv_month < '01' OR mv_month > '12' ).

      MESSAGE 'Enter a month from 01 to 12, or leave blank.'
        TYPE 'E'.

    ENDIF.

    "Department allows multiple individual inclusions/exclusions.
    LOOP AT mt_dept INTO DATA(ls_dept).

      IF ls_dept-option <> 'EQ' OR
         ls_dept-high IS NOT INITIAL.

        MESSAGE 'Select individual departments; no ranges or patterns.'
          TYPE 'E'.

      ENDIF.

      IF ls_dept-sign <> 'I' AND ls_dept-sign <> 'E'.

        MESSAGE 'Department selection must include or exclude values.'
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

    "Status allows multiple individual inclusions/exclusions.
    LOOP AT mt_status INTO DATA(ls_status).

      IF ls_status-option <> 'EQ' OR
         ls_status-high IS NOT INITIAL.

        MESSAGE 'Select individual statuses; no ranges or patterns.'
          TYPE 'E'.

      ENDIF.

      IF ls_status-sign <> 'I' AND ls_status-sign <> 'E'.

        MESSAGE 'Status selection must include or exclude values.'
          TYPE 'E'.

      ENDIF.

      IF ls_status-low <> 'A' AND ls_status-low <> 'I'.

        MESSAGE 'Status must be A or I.'
          TYPE 'E'.

      ENDIF.

    ENDLOOP.

    "Validate explicitly included single employee IDs.
    "Employee intervals and patterns retain standard range semantics.
    DATA lt_exact TYPE ty_r_emp.

    LOOP AT mt_emp INTO DATA(ls_range).

      IF ls_range-sign = 'I' AND
         ls_range-option = 'EQ'.

        APPEND ls_range TO lt_exact.

      ENDIF.

    ENDLOOP.

    IF lt_exact IS NOT INITIAL.

      "One database read for all included individual employee IDs.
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

        IF mv_summary = abap_true.

          build_summary( ).
          display_summary( ).

        ELSE.

          display_detail( ).

        ENDIF.

      CATCH cx_sy_open_sql_db INTO DATA(lx_sql).

        DATA(lv_sql_text) = lx_sql->get_text( ).

        MESSAGE lv_sql_text TYPE 'S' DISPLAY LIKE 'E'.

      CATCH cx_sy_arithmetic_error INTO DATA(lx_math).

        DATA(lv_math_text) = lx_math->get_text( ).

        MESSAGE lv_math_text TYPE 'S' DISPLAY LIKE 'E'.

      CATCH cx_salv_error INTO DATA(lx_alv).

        DATA(lv_alv_text) = lx_alv->get_text( ).

        MESSAGE lv_alv_text TYPE 'S' DISPLAY LIKE 'E'.

    ENDTRY.

  ENDMETHOD.


  METHOD read_data.

    CLEAR mt_pay.

    SELECT
      e~emp_id,
      e~emp_name,
      e~department,
      e~designation,
      e~emp_status,
      e~join_date,
      e~email,
      e~phone,
      s~sal_year,
      s~sal_month,
      s~basic_salary,
      s~house_rent,
      s~medical_allow,
      s~transport_allow,
      s~bonus,
      s~tax,
      s~other_deduction,
      s~currency
      FROM zt30278_emp AS e
      INNER JOIN zt30278_salary AS s
        ON e~emp_id = s~emp_id
      WHERE e~emp_id IN @mt_emp
        AND e~department IN @mt_dept
        AND e~emp_status IN @mt_status
        AND s~sal_year = @mv_year
        AND ( s~sal_month = @mv_month OR @mv_month = '00' )
      INTO CORRESPONDING FIELDS OF TABLE @mt_pay.

    "Normal Open SQL handles the current client automatically.

  ENDMETHOD.


  METHOD calculate.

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

    ENDLOOP.

    SORT mt_pay BY department emp_id sal_year sal_month.

  ENDMETHOD.


  METHOD build_summary.

    DATA lt_seen TYPE SORTED TABLE OF ty_seen
                 WITH UNIQUE KEY department currency emp_id.

    DATA:
      ls_seen    TYPE ty_seen,
      ls_summary TYPE ty_summary.

    CLEAR mt_summary.

    LOOP AT mt_pay INTO DATA(ls_pay).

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

      "Every selected salary month contributes to payroll.
      <summary>-net_salary =
          <summary>-net_salary
        + ls_pay-net_salary.

      ls_seen-department = ls_pay-department.
      ls_seen-currency   = ls_pay-currency.
      ls_seen-emp_id     = ls_pay-emp_id.

      "Only a new employee/group combination increases the count.
      INSERT ls_seen INTO TABLE lt_seen.

      IF sy-subrc = 0.

        <summary>-emp_count = <summary>-emp_count + 1.

      ENDIF.

    ENDLOOP.

    SORT mt_summary BY department currency.

  ENDMETHOD.


  METHOD display_detail.

    cl_salv_table=>factory(
      IMPORTING
        r_salv_table = mo_alv
      CHANGING
        t_table      = mt_pay ).

    mo_alv->get_functions( )->set_all( abap_true ).

    mo_alv->get_display_settings( )->set_striped_pattern(
      abap_true ).

    mo_alv->get_display_settings( )->set_list_header(
      |Employee salary report - { mv_year }| ).

    DATA(lo_columns) = mo_alv->get_columns( ).

    lo_columns->set_optimize( abap_true ).

    "These employee fields are available in the details popup.
    lo_columns->get_column( 'JOIN_DATE' )->set_visible(
      abap_false ).

    lo_columns->get_column( 'EMAIL' )->set_visible(
      abap_false ).

    lo_columns->get_column( 'PHONE' )->set_visible(
      abap_false ).

    "The main output shows status text and an icon.
    lo_columns->get_column( 'EMP_STATUS' )->set_visible(
      abap_false ).

    DATA lo_column TYPE REF TO cl_salv_column_table.

    lo_column ?= lo_columns->get_column( 'STATUS_ICON' ).

    lo_column->set_icon( abap_true ).

    lo_column ?= lo_columns->get_column( 'EMP_ID' ).

    lo_column->set_cell_type(
      if_salv_c_cell_type=>hotspot ).

    DATA(lt_captions) = VALUE ty_captions(
      ( fieldname = 'EMP_ID'
        label = 'Employee ID' )
      ( fieldname = 'EMP_NAME'
        label = 'Employee name' )
      ( fieldname = 'DEPARTMENT'
        label = 'Department' )
      ( fieldname = 'DESIGNATION'
        label = 'Designation' )
      ( fieldname = 'STATUS_ICON'
        label = 'Indicator' )
      ( fieldname = 'STATUS_TEXT'
        label = 'Employment status' )
      ( fieldname = 'SAL_YEAR'
        label = 'Salary year' )
      ( fieldname = 'SAL_MONTH'
        label = 'Salary month' )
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
        label = 'Other deduction' )
      ( fieldname = 'GROSS_SALARY'
        label = 'Gross salary' )
      ( fieldname = 'TOTAL_DEDUCTION'
        label = 'Total deduction' )
      ( fieldname = 'NET_SALARY'
        label = 'Net salary' )
      ( fieldname = 'CURRENCY'
        label = 'Currency' ) ).

    LOOP AT lt_captions INTO DATA(ls_caption).

      DATA(lo_caption) =
        lo_columns->get_column( ls_caption-fieldname ).

      lo_caption->set_short_text( ls_caption-label(10) ).
      lo_caption->set_medium_text( ls_caption-label(20) ).
      lo_caption->set_long_text( ls_caption-label ).

    ENDLOOP.

    "Configure currency and totals for all monetary columns.
    DATA(lt_columns) = lo_columns->get( ).

    LOOP AT lt_columns INTO DATA(ls_column).

      CASE ls_column-columnname.

        WHEN 'BASIC_SALARY'
          OR 'HOUSE_RENT'
          OR 'MEDICAL_ALLOW'
          OR 'TRANSPORT_ALLOW'
          OR 'BONUS'
          OR 'TAX'
          OR 'OTHER_DEDUCTION'
          OR 'GROSS_SALARY'
          OR 'TOTAL_DEDUCTION'
          OR 'NET_SALARY'.

          ls_column-r_column->set_currency_column(
            'CURRENCY' ).

          mo_alv->get_aggregations( )->add_aggregation(
            columnname  = ls_column-columnname
            aggregation = if_salv_c_aggregation=>total ).

      ENDCASE.

    ENDLOOP.

    "Department grouping with subtotals.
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

    DATA lo_summary TYPE REF TO cl_salv_table.

    cl_salv_table=>factory(
      IMPORTING
        r_salv_table = lo_summary
      CHANGING
        t_table      = mt_summary ).

    lo_summary->get_functions( )->set_all( abap_true ).

    lo_summary->get_display_settings( )->set_striped_pattern(
      abap_true ).

    lo_summary->get_display_settings( )->set_list_header(
      |Department summary - selected salaries - { mv_year }| ).

    DATA(lo_columns) = lo_summary->get_columns( ).

    lo_columns->set_optimize( abap_true ).

    DATA(lo_department) =
      lo_columns->get_column( 'DEPARTMENT' ).

    lo_department->set_short_text( 'Department' ).
    lo_department->set_medium_text( 'Department' ).
    lo_department->set_long_text( 'Department' ).

    DATA(lo_count) =
      lo_columns->get_column( 'EMP_COUNT' ).

    lo_count->set_short_text( 'Employees' ).
    lo_count->set_medium_text( 'Unique employees' ).
    lo_count->set_long_text( 'Unique employee count' ).

    DATA(lo_net) =
      lo_columns->get_column( 'NET_SALARY' ).

    lo_net->set_short_text( 'Net salary' ).
    lo_net->set_medium_text( 'Net salary total' ).
    lo_net->set_long_text( 'Net salary total' ).

    lo_net->set_currency_column( 'CURRENCY' ).

    lo_summary->get_aggregations( )->add_aggregation(
      columnname  = 'NET_SALARY'
      aggregation = if_salv_c_aggregation=>total ).

    lo_summary->get_aggregations( )->add_aggregation(
      columnname  = 'EMP_COUNT'
      aggregation = if_salv_c_aggregation=>total ).

    lo_summary->display( ).

  ENDMETHOD.


  METHOD on_link_click.

    IF column <> 'EMP_ID' OR row < 1.
      RETURN.
    ENDIF.

    READ TABLE mt_pay INTO DATA(ls_pay) INDEX row.

    IF sy-subrc <> 0.
      RETURN.
    ENDIF.

    DATA:
      lt_employee TYPE STANDARD TABLE OF zt30278_emp,
      ls_employee TYPE zt30278_emp,
      lo_popup    TYPE REF TO cl_salv_table.

    "Reuse employee details already loaded by the join.
    MOVE-CORRESPONDING ls_pay TO ls_employee.

    ls_employee-mandt = sy-mandt.

    APPEND ls_employee TO lt_employee.

    TRY.

        cl_salv_table=>factory(
          IMPORTING
            r_salv_table = lo_popup
          CHANGING
            t_table      = lt_employee ).

        lo_popup->get_columns( )->set_optimize(
          abap_true ).

        lo_popup->get_columns( )->get_column(
          'MANDT' )->set_technical( abap_true ).

        lo_popup->get_display_settings( )->set_list_header(
          |Employee details - { ls_pay-emp_id }| ).

        lo_popup->set_screen_popup(
          start_column = 3
          end_column   = 150
          start_line   = 3
          end_line     = 12 ).

        lo_popup->display( ).

      CATCH cx_salv_error INTO DATA(lx_popup).

        DATA(lv_text) = lx_popup->get_text( ).

        MESSAGE lv_text TYPE 'S' DISPLAY LIKE 'E'.

    ENDTRY.

  ENDMETHOD.

ENDCLASS.

*---------------------------------------------------------------------*
* Report events
*---------------------------------------------------------------------*
DATA go_app TYPE REF TO lcl_payroll.


INITIALIZATION.

  p_year = sy-datum(4).


AT SELECTION-SCREEN ON VALUE-REQUEST FOR s_emp-low.

  lcl_payroll=>f4_employee(
    iv_field = 'S_EMP-LOW' ).


AT SELECTION-SCREEN ON VALUE-REQUEST FOR s_emp-high.

  lcl_payroll=>f4_employee(
    iv_field = 'S_EMP-HIGH' ).


AT SELECTION-SCREEN.

  CREATE OBJECT go_app
    EXPORTING
      it_emp     = s_emp[]
      it_dept    = s_dept[]
      iv_year    = p_year
      iv_month   = p_mon
      it_status  = s_stat[]
      iv_summary = p_sum.

  TRY.

      go_app->validate( ).

    CATCH cx_sy_open_sql_db.

      MESSAGE 'Employee validation could not read the database.'
        TYPE 'E'.

  ENDTRY.


START-OF-SELECTION.

  go_app->run( ).
