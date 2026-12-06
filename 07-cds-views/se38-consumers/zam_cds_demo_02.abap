*&---------------------------------------------------------------------*
*& Report ZAM_CDS_DEMO_02
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT ZAM_CDS_DEMO_02.


SELECT * FROM zam_cds_flight_agg INTO TABLE @DATA(lt_agg).

LOOP AT lt_agg INTO DATA(ls_agg).
  WRITE:/ ls_agg-airline_code, ls_agg-number_of_flights,
          ls_agg-total_booked_seats, ls_agg-largest_capacity.
ENDLOOP.
