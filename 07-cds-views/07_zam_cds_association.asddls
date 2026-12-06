@AbapCatalog.sqlViewName: 'ZAM_CD_ASSOC'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS association demo'
@Metadata.ignorePropagatedAnnotations: true

define view zam_cds_association
  with parameters
    car_id : s_carr_id
  as select from sflight as sf
  association [0..1] to scarr as _sc
    on sf.carrid = _sc.carrid
{
  key sf.carrid    as airline_code,
      sf.connid    as flight_connection,
      sf.planetype as plane_type,

      _sc
}
where sf.carrid = $parameters.car_id
