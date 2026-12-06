CLASS LHC_ZR_TRAVEL_REQ_AM DEFINITION INHERITING FROM CL_ABAP_BEHAVIOR_HANDLER.
  PRIVATE SECTION.
    METHODS:
      GET_GLOBAL_AUTHORIZATIONS FOR GLOBAL AUTHORIZATION
        IMPORTING
          REQUEST requested_authorizations FOR ZrTravelReqAm
        RESULT result,

      setDefaults FOR DETERMINE ON MODIFY
        IMPORTING keys FOR ZrTravelReqAm~setDefaults,

      validateInput FOR VALIDATE ON SAVE
        IMPORTING keys FOR ZrTravelReqAm~validateInput,

      Approve FOR MODIFY
        IMPORTING keys FOR ACTION ZrTravelReqAm~Approve RESULT result.
ENDCLASS.

CLASS LHC_ZR_TRAVEL_REQ_AM IMPLEMENTATION.

  METHOD GET_GLOBAL_AUTHORIZATIONS.
  ENDMETHOD.

  METHOD setDefaults.
    READ ENTITIES OF ZR_TRAVEL_REQ_AM IN LOCAL MODE
      ENTITY ZrTravelReqAm
      FIELDS ( Status CurrencyCode )
      WITH CORRESPONDING #( keys )
      RESULT DATA(requests).

    IF requests IS INITIAL.
      RETURN.
    ENDIF.

    MODIFY ENTITIES OF ZR_TRAVEL_REQ_AM IN LOCAL MODE
      ENTITY ZrTravelReqAm
      UPDATE FIELDS ( Status CurrencyCode )
      WITH VALUE #(
        FOR request IN requests
        (
          %tky = request-%tky

          Status = COND #(
            WHEN request-Status IS INITIAL
            THEN 'N'
            ELSE request-Status )

          CurrencyCode = COND #(
            WHEN request-CurrencyCode IS INITIAL
            THEN 'BDT'
            ELSE request-CurrencyCode )
        )
      )
      REPORTED DATA(default_messages).

    reported = CORRESPONDING #( DEEP default_messages ).
  ENDMETHOD.

      METHOD validateInput.
    READ ENTITIES OF ZR_TRAVEL_REQ_AM IN LOCAL MODE
      ENTITY ZrTravelReqAm
      FIELDS ( EmployeeID Destination Purpose CurrencyCode EstimatedCost )
      WITH CORRESPONDING #( keys )
      RESULT DATA(requests).

    LOOP AT requests INTO DATA(request).

      "Clear old messages for this validation
      APPEND VALUE #( %tky        = request-%tky
                      %state_area = 'VALIDATE_INPUT' )
        TO reported-zrtravelreqam.

      IF request-EmployeeID IS INITIAL.
        APPEND VALUE #( %tky = request-%tky ) TO failed-zrtravelreqam.
        APPEND VALUE #(
          %tky        = request-%tky
          %state_area = 'VALIDATE_INPUT'
          %msg        = new_message_with_text(
                          severity = if_abap_behv_message=>severity-error
                          text     = 'Employee ID is required' )
          %element-employeeid = if_abap_behv=>mk-on )
          TO reported-zrtravelreqam.
      ENDIF.

      IF request-Destination IS INITIAL.
        APPEND VALUE #( %tky = request-%tky ) TO failed-zrtravelreqam.
        APPEND VALUE #(
          %tky        = request-%tky
          %state_area = 'VALIDATE_INPUT'
          %msg        = new_message_with_text(
                          severity = if_abap_behv_message=>severity-error
                          text     = 'Destination is required' )
          %element-destination = if_abap_behv=>mk-on )
          TO reported-zrtravelreqam.
      ENDIF.

      IF request-Purpose IS INITIAL.
        APPEND VALUE #( %tky = request-%tky ) TO failed-zrtravelreqam.
        APPEND VALUE #(
          %tky        = request-%tky
          %state_area = 'VALIDATE_INPUT'
          %msg        = new_message_with_text(
                          severity = if_abap_behv_message=>severity-error
                          text     = 'Purpose is required' )
          %element-purpose = if_abap_behv=>mk-on )
          TO reported-zrtravelreqam.
      ENDIF.

      IF request-CurrencyCode IS INITIAL.
        APPEND VALUE #( %tky = request-%tky ) TO failed-zrtravelreqam.
        APPEND VALUE #(
          %tky        = request-%tky
          %state_area = 'VALIDATE_INPUT'
          %msg        = new_message_with_text(
                          severity = if_abap_behv_message=>severity-error
                          text     = 'Currency code is required' )
          %element-currencycode = if_abap_behv=>mk-on )
          TO reported-zrtravelreqam.
      ENDIF.

      "Estimated cost must be greater than 500 (empty, 0, 499, 500 are rejected)
      IF request-EstimatedCost <= 500.
        APPEND VALUE #( %tky = request-%tky ) TO failed-zrtravelreqam.
        APPEND VALUE #(
          %tky        = request-%tky
          %state_area = 'VALIDATE_INPUT'
          %msg        = new_message_with_text(
                          severity = if_abap_behv_message=>severity-error
                          text     = 'Estimated cost must be greater than 500.' )
          %element-estimatedcost = if_abap_behv=>mk-on )
          TO reported-zrtravelreqam.
      ENDIF.

    ENDLOOP.
  ENDMETHOD.

    METHOD Approve.
    "Read the selected requests
    READ ENTITIES OF ZR_TRAVEL_REQ_AM IN LOCAL MODE
      ENTITY ZrTravelReqAm
      FIELDS ( Status )
      WITH CORRESPONDING #( keys )
      RESULT DATA(requests)
      FAILED DATA(read_failed)
      REPORTED DATA(read_reported).

    APPEND LINES OF read_failed-ZrTravelReqAm
      TO failed-ZrTravelReqAm.

    APPEND LINES OF read_reported-ZrTravelReqAm
      TO reported-ZrTravelReqAm.

    "Prepare changes for requests that can be approved
    DATA updates TYPE TABLE FOR UPDATE ZR_TRAVEL_REQ_AM.

    LOOP AT requests INTO DATA(request).

      IF request-Status <> 'N'.

        APPEND VALUE #(
          %tky = request-%tky
        ) TO failed-ZrTravelReqAm.

        APPEND VALUE #(
          %tky = request-%tky
          %msg = new_message_with_text(
            severity = if_abap_behv_message=>severity-error
            text     = 'Only a new request can be approved.'
          )
        ) TO reported-ZrTravelReqAm.

        CONTINUE.

      ENDIF.

      APPEND VALUE #(
        %tky   = request-%tky
        Status = 'A'
      ) TO updates.

    ENDLOOP.

    IF updates IS INITIAL.
      RETURN.
    ENDIF.

    "Apply the status changes through RAP
    MODIFY ENTITIES OF ZR_TRAVEL_REQ_AM IN LOCAL MODE
      ENTITY ZrTravelReqAm
      UPDATE FIELDS ( Status )
      WITH updates
      FAILED DATA(update_failed)
      REPORTED DATA(update_reported).

    APPEND LINES OF update_failed-ZrTravelReqAm
      TO failed-ZrTravelReqAm.

    APPEND LINES OF update_reported-ZrTravelReqAm
      TO reported-ZrTravelReqAm.

    "Read the updated data for the action response
    READ ENTITIES OF ZR_TRAVEL_REQ_AM IN LOCAL MODE
      ENTITY ZrTravelReqAm
      ALL FIELDS
      WITH CORRESPONDING #( updates )
      RESULT DATA(updated_requests).

    result = VALUE #(
      FOR updated IN updated_requests
      WHERE ( Status = 'A' )
      (
        %tky   = updated-%tky
        %param = updated
      )
    ).

  ENDMETHOD.

ENDCLASS.