@AbapCatalog.sqlViewName: 'ZAM_CD_JN1'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Flight with airline and route (joins)'

define view zam_cds_flight_join
  as select from sflight as sf
    inner join scarr as sc
      on sf.carrid = sc.carrid
    left outer join spfli as sp
      on  sf.carrid = sp.carrid
      and sf.connid = sp.connid
{
  key sf.carrid   as airline_code,
  key sf.connid   as connection_id,
  key sf.fldate   as flight_date,
      sc.carrname as airline_name,
      sp.cityfrom as departure_city,
      sp.cityto   as arrival_city,
      sf.price    as ticket_price,
      sf.currency as currency
}
