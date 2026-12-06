@AbapCatalog.sqlViewName: 'ZAM_CD_CS1'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Flight booking status with CASE'

define view zam_cds_flight_case
  as select from sflight
{
  key carrid  as airline_code,
  key connid  as connection_id,
  key fldate  as flight_date,
      seatsmax as max_seats,
      seatsocc as occupied_seats,

      // Searched CASE: conditions
      case
        when seatsocc = 0            then 'Empty'
        when seatsocc < seatsmax     then 'Available'
        else                              'Full'
      end as booking_status,

      // Simple CASE: compare one field to values
      case planetype
        when '747-400' then 'Jumbo'
        when 'A380-800' then 'Super Jumbo'
        else 'Standard'
      end as plane_category
}
