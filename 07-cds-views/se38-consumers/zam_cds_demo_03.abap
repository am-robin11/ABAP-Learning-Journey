*&---------------------------------------------------------------------*
*& Report ZAM_CDS_DEMO_03
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT ZAM_CDS_DEMO_03.

TYPES: BEGIN OF ds_association,
         airline_code      TYPE sflight-carrid,
         flight_connection TYPE sflight-connid,
         plane_type        TYPE sflight-planetype,
       END OF ds_association.

DATA: it_data TYPE TABLE OF ds_association,
      wa      TYPE ds_association.

SELECT airline_code, flight_connection, plane_type
  FROM zam_cds_association( car_id = 'AA' )
  INTO TABLE @it_data.

CLEAR wa.
LOOP AT it_data INTO wa.
  WRITE:/ wa-airline_code, ' ', wa-flight_connection, ' ', wa-plane_type.
ENDLOOP.
