@AbapCatalog.sqlViewName: 'ZAM_CD_FN1'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Airline view with SQL functions'

define view zam_cds_airline_func
  as select from scarr as sc
    inner join sflight as sf
      on sc.carrid = sf.carrid
{
  key sc.carrid  as airline_code,
  key sf.connid  as connection_id,
  key sf.fldate  as flight_date,

      upper(sc.carrname)                       as airline_name_upper,
      lower(sc.carrname)                       as airline_name_lower,
      length(sc.carrname)                      as name_length,
      concat_with_space(sc.carrid, sc.currcode, 1) as code_and_currency,
      left(sc.url, 15)                         as url_prefix,
      division(sf.seatsocc * 100, sf.seatsmax, 2)  as occupancy_percent
}
