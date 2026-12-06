@AbapCatalog.sqlViewName: 'ZAM_CD_AG1'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Flight statistics per airline'

define view zam_cds_flight_agg
  as select from sflight
{
  key carrid           as airline_code,
      count(*)         as number_of_flights,
      sum(seatsocc)    as total_booked_seats,
      max(seatsmax)    as largest_capacity,
      min(seatsmax)    as smallest_capacity,
      avg(seatsocc as abap.dec(15,2)) as avg_booked_seats
}
group by carrid
