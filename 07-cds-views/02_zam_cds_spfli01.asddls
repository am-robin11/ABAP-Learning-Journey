@AbapCatalog.sqlViewName: 'ZAM_CD_SP1'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Flight schedule basic view'

define view zam_cds_spfli01
  as select from spfli
{
  key carrid   as airline_code,
  key connid   as connection_id,
      cityfrom as departure_city,
      cityto   as arrival_city,
      distance as flight_distance,
      distid   as distance_unit
}
