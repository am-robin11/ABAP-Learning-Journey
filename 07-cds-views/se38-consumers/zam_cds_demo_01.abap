*&---------------------------------------------------------------------*
*& Report ZAM_CDS_DEMO_01
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT ZAM_CDS_DEMO_01.

DATA: it_flight TYPE TABLE OF zam_cds_sflight01,
      wa_flight TYPE zam_cds_sflight01.

SELECT * FROM zam_cds_sflight01( car_id = 'AZ' ) INTO TABLE @it_flight.

CLEAR wa_flight.
LOOP AT it_flight INTO wa_flight.
  WRITE:/ wa_flight-airline_code, ' ',
          wa_flight-airline_name, ' ',
          wa_flight-flight_connection_number, ' ',
          wa_flight-plane_type, ' ',
          wa_flight-maximum_s.
ENDLOOP.
