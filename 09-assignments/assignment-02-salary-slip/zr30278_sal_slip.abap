*&---------------------------------------------------------------------*
*& Report ZR30278_SAL_SLIP
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT ZR30278_SAL_SLIP LINE-SIZE 120.

*---------------------------------------------------------------------*
* Selection screen
*---------------------------------------------------------------------*
SELECTION-SCREEN BEGIN OF BLOCK b01 WITH FRAME TITLE text-t01.

PARAMETERS:
  p_emp  TYPE zde_30278_eid
         MATCHCODE OBJECT zh30278_emp OBLIGATORY,
  p_year TYPE zde_30278_yr OBLIGATORY,
  p_mon  TYPE zde_30278_mon OBLIGATORY.

SELECTION-SCREEN END OF BLOCK b01.

SELECTION-SCREEN BEGIN OF BLOCK b02 WITH FRAME TITLE text-t02.

PARAMETERS p_check AS CHECKBOX DEFAULT 'X'.

SELECTION-SCREEN END OF BLOCK b02.

*---------------------------------------------------------------------*
* Application class
*---------------------------------------------------------------------*
CLASS lcl_salary_slip DEFINITION FINAL.

  PUBLIC SECTION.

    METHODS constructor
      IMPORTING
        iv_emp   TYPE zde_30278_eid
        iv_year  TYPE zde_30278_yr
        iv_month TYPE zde_30278_mon.

    METHODS validate
      RETURNING VALUE(rv_error) TYPE string.

    METHODS run
      IMPORTING iv_check TYPE abap_bool.

  PRIVATE SECTION.

    CONSTANTS gc_form TYPE tdsfname
      VALUE 'ZSF30278_SAL_SLIP'.

    DATA:
      mv_emp     TYPE zde_30278_eid,
      mv_year    TYPE zde_30278_yr,
      mv_month   TYPE zde_30278_mon,
      ms_emp     TYPE zt30278_emp,
      ms_salary  TYPE zt30278_salary,
      ms_header  TYPE zs30278_sf_head,
      mt_items   TYPE ztt30278_sf_item,
      ms_summary TYPE zs30278_sf_sum.

    METHODS calculate.

    METHODS prepare_interface.

    METHODS add_item
      IMPORTING
        iv_group  TYPE zde_30278_sf_group
        iv_label  TYPE zde_30278_sf_label
        iv_amount TYPE zde_30278_tot.

    METHODS display_check.

    METHODS execute_form.

ENDCLASS.

*---------------------------------------------------------------------*
* Implementation
*---------------------------------------------------------------------*
CLASS lcl_salary_slip IMPLEMENTATION.

  METHOD constructor.

    mv_emp   = iv_emp.
    mv_year  = iv_year.
    mv_month = iv_month.

  ENDMETHOD.


  METHOD validate.

    CLEAR:
      ms_emp,
      ms_salary.

    IF mv_emp IS INITIAL.
      rv_error = 'Enter an employee ID.'.
      RETURN.
    ENDIF.

    IF mv_year IS INITIAL.
      rv_error = 'Enter a salary year greater than 0000.'.
      RETURN.
    ENDIF.

    IF mv_month < '01' OR mv_month > '12'.
      rv_error = 'Salary month must be between 01 and 12.'.
      RETURN.
    ENDIF.

    SELECT SINGLE *
      FROM zt30278_emp
      WHERE emp_id = @mv_emp
      INTO @ms_emp.

    IF sy-subrc <> 0.
      rv_error = |Employee { mv_emp } does not exist.|.
      RETURN.
    ENDIF.

    SELECT SINGLE *
      FROM zt30278_salary
      WHERE emp_id    = @mv_emp
        AND sal_year  = @mv_year
        AND sal_month = @mv_month
      INTO @ms_salary.

    IF sy-subrc <> 0.
      rv_error =
        |No salary record for { mv_emp }, { mv_month }/{ mv_year }.|.
      RETURN.
    ENDIF.

    IF ms_salary-currency IS INITIAL.
      rv_error = 'The salary record has no currency. Maintain it first.'.
      RETURN.
    ENDIF.

  ENDMETHOD.


  METHOD run.

    TRY.

        "Recheck and reload immediately before preparing output.
        DATA(lv_error) = validate( ).

        IF lv_error IS NOT INITIAL.
          MESSAGE lv_error TYPE 'S' DISPLAY LIKE 'E'.
          RETURN.
        ENDIF.

        calculate( ).
        prepare_interface( ).

        IF iv_check = abap_true.
          display_check( ).
        ELSE.
          execute_form( ).
        ENDIF.

      CATCH cx_sy_open_sql_db
            cx_sy_arithmetic_error
            cx_sy_dyn_call_error INTO DATA(lx_error).

        DATA(lv_text) = lx_error->get_text( ).
        MESSAGE lv_text TYPE 'S' DISPLAY LIKE 'E'.

    ENDTRY.

  ENDMETHOD.


  METHOD calculate.

    CLEAR ms_summary.

    ms_summary-currency = ms_salary-currency.

    ms_summary-gross_salary =
        CONV decfloat34( ms_salary-basic_salary )
      + ms_salary-house_rent
      + ms_salary-medical_allow
      + ms_salary-transport_allow
      + ms_salary-bonus.

    ms_summary-total_deduction =
        CONV decfloat34( ms_salary-tax )
      + ms_salary-other_deduction.

    ms_summary-net_salary =
        ms_summary-gross_salary
      - ms_summary-total_deduction.

  ENDMETHOD.


  METHOD prepare_interface.

    CLEAR:
      ms_header,
      mt_items.

    ms_header-emp_id      = ms_emp-emp_id.
    ms_header-emp_name    = ms_emp-emp_name.
    ms_header-department  = ms_emp-department.
    ms_header-designation = ms_emp-designation.
    ms_header-emp_status  = ms_emp-emp_status.
    ms_header-sal_year    = ms_salary-sal_year.
    ms_header-sal_month   = ms_salary-sal_month.
    ms_header-currency    = ms_salary-currency.
    ms_header-print_date  = sy-datum.

    CASE ms_emp-emp_status.
      WHEN 'A'.
        ms_header-status_text = 'Active'.
      WHEN 'I'.
        ms_header-status_text = 'Inactive'.
      WHEN OTHERS.
        ms_header-status_text = 'Unknown'.
    ENDCASE.

    add_item(
      iv_group  = 'Earnings'
      iv_label  = 'Basic salary'
      iv_amount = CONV #( ms_salary-basic_salary ) ).

    add_item(
      iv_group  = 'Earnings'
      iv_label  = 'House rent'
      iv_amount = CONV #( ms_salary-house_rent ) ).

    add_item(
      iv_group  = 'Earnings'
      iv_label  = 'Medical allowance'
      iv_amount = CONV #( ms_salary-medical_allow ) ).

    add_item(
      iv_group  = 'Earnings'
      iv_label  = 'Transport allowance'
      iv_amount = CONV #( ms_salary-transport_allow ) ).

    add_item(
      iv_group  = 'Earnings'
      iv_label  = 'Bonus'
      iv_amount = CONV #( ms_salary-bonus ) ).

    add_item(
      iv_group  = 'Deductions'
      iv_label  = 'Tax'
      iv_amount = CONV #( ms_salary-tax ) ).

    add_item(
      iv_group  = 'Deductions'
      iv_label  = 'Other deduction'
      iv_amount = CONV #( ms_salary-other_deduction ) ).

  ENDMETHOD.


  METHOD add_item.

    APPEND VALUE #(
      item_group = iv_group
      item_label = iv_label
      amount     = iv_amount
      currency   = ms_salary-currency
    ) TO mt_items.

  ENDMETHOD.


  METHOD display_check.

    WRITE: / 'SALARY SLIP - DATA VERIFICATION'.
    ULINE.

    WRITE:
      / 'Employee ID:', ms_header-emp_id,
      / 'Name:',        ms_header-emp_name,
      / 'Department:',  ms_header-department,
      / 'Designation:', ms_header-designation,
      / 'Status:',      ms_header-status_text,
      / 'Period:',      ms_header-sal_month,
                        '/', ms_header-sal_year,
      / 'Currency:',    ms_header-currency,
      / 'Print date:',  ms_header-print_date.

    SKIP.
    ULINE.

    WRITE:
      / 'Category',
        16 'Component',
        60 'Amount',
        90 'Currency'.

    ULINE.

    LOOP AT mt_items INTO DATA(ls_item).

      WRITE:
        / ls_item-item_group,
          16 ls_item-item_label,
          60 ls_item-amount CURRENCY ls_item-currency,
          90 ls_item-currency.

    ENDLOOP.

    ULINE.

    WRITE:
      / 'Gross salary:',
        60 ms_summary-gross_salary
           CURRENCY ms_summary-currency,
      / 'Total deduction:',
        60 ms_summary-total_deduction
           CURRENCY ms_summary-currency,
      / 'Net salary:',
        60 ms_summary-net_salary
           CURRENCY ms_summary-currency.

    SKIP.

    WRITE:
      / 'Prepared component rows:', lines( mt_items ),
      / 'Verification output only; the Smart Form supplies the final layout.'.

  ENDMETHOD.


  METHOD execute_form.

    DATA:
      lv_fm_name TYPE rs38l_fnam,
      ls_control TYPE ssfctrlop.

    CALL FUNCTION 'SSF_FUNCTION_MODULE_NAME'
      EXPORTING
        formname           = gc_form
      IMPORTING
        fm_name            = lv_fm_name
      EXCEPTIONS
        no_form            = 1
        no_function_module = 2
        OTHERS             = 3.

    IF sy-subrc <> 0.
      MESSAGE 'Smart Form is not ready. Use Data check only for now.'
        TYPE 'S' DISPLAY LIKE 'E'.
      RETURN.
    ENDIF.

    ls_control-preview = abap_true.

    CALL FUNCTION lv_fm_name
      EXPORTING
        control_parameters = ls_control
        user_settings      = abap_true
        is_header          = ms_header
        it_items           = mt_items
        is_summary         = ms_summary
      EXCEPTIONS
        formatting_error   = 1
        internal_error     = 2
        send_error         = 3
        user_canceled      = 4
        OTHERS             = 5.

        DATA(lv_subrc) = sy-subrc.

    CASE lv_subrc.
      WHEN 0.
        "Form processing completed.

      WHEN 4.
        MESSAGE 'Salary slip output canceled.' TYPE 'S'.

      WHEN OTHERS.

        IF sy-msgid IS NOT INITIAL.

          MESSAGE ID sy-msgid
            TYPE 'S'
            NUMBER sy-msgno
            WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4
            DISPLAY LIKE 'E'.

        ELSE.

          DATA(lv_error_text) =
            |Smart Form failed; return code { lv_subrc }.|.

          MESSAGE lv_error_text TYPE 'S' DISPLAY LIKE 'E'.

        ENDIF.

    ENDCASE.

  ENDMETHOD.

ENDCLASS.

*---------------------------------------------------------------------*
* Report events
*---------------------------------------------------------------------*
DATA go_app TYPE REF TO lcl_salary_slip.

INITIALIZATION.

  p_year = sy-datum(4).
  p_mon  = sy-datum+4(2).


AT SELECTION-SCREEN.

  go_app = NEW lcl_salary_slip(
    iv_emp   = p_emp
    iv_year  = p_year
    iv_month = p_mon ).

  TRY.

      DATA(gv_error) = go_app->validate( ).

      IF gv_error IS NOT INITIAL.
        MESSAGE gv_error TYPE 'E'.
      ENDIF.

    CATCH cx_sy_open_sql_db.

      MESSAGE 'Unable to read employee or salary data.'
        TYPE 'E'.

  ENDTRY.


START-OF-SELECTION.

  IF go_app IS NOT BOUND.
    go_app = NEW lcl_salary_slip(
      iv_emp   = p_emp
      iv_year  = p_year
      iv_month = p_mon ).
  ENDIF.

  go_app->run( iv_check = p_check ).
