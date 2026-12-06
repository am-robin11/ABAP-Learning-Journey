@AbapCatalog.sqlViewName: 'ZAM_CD_FL1'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS view for sflight table'
@Metadata.ignorePropagatedAnnotations: true

define view zam_cds_sflight01
with parameters car_id : s_carr_id

as select from sflight as sf
inner join scarr as sc
        on sf.carrid = sc.carrid

{
    key sf.carrid as airline_code,
    sf.connid as flight_connection_number,
    sf.planetype as plane_type,
    sf.seatsmax as maximum_s,
    sf.fldate as flight_date,
    
    sc.carrname as airline_name,
    sc.url as airline_url
    
}where sf.carrid = $parameters.car_id
