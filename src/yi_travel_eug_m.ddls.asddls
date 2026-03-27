@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'test'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType: {
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity YI_TRAVEL_eug_M
  as select from ztravel_tech_m
  composition [0..*] of yi_booking_eug_m         as _Booking
  association [0..1] to /DMO/I_Agency            as _Agency   on $projection.AgencyId = _Agency.AgencyID
  association [0..1] to /DMO/I_Customer          as _Customer on $projection.CustomerId = _Customer.CustomerID
  association [0..1] to I_Currency               as _Currency on $projection.CurrencyCode = _Currency.Currency
  association [0..1] to /DMO/I_Overall_Status_VH as _Status   on $projection.OverallStatus = _Status.OverallStatus
{
  key travel_id       as TravelId,
      agency_id       as AgencyId,
      customer_id     as CustomerId,
      begin_date      as BeginDate,
      end_date        as EndDate,
      @Semantics.amount.currencyCode: 'CurrencyCode'
      booking_fee     as BookingFee,
      @Semantics.amount.currencyCode: 'CurrencyCode'
      total_price     as TotalPrice,
      currency_code   as CurrencyCode,
      description     as Description,
      overall_status  as OverallStatus,
      case overall_status   //criticallity필드를 지정하여 필드에 색을 지정한다. 상태에 따라서 1빨간색,2오랜지,3녹색 여기하고 consumption 에도 추가하고,
      when 'O' then 2
      when 'A' then 3
      when 'X' then 1
      else 0
      end as OverallStatusCriticality,
      
      @Semantics.user.createdBy: true  //자동으로 값 들어가게 
      created_by      as CreatedBy,
      @Semantics.systemDateTime.createdAt: true //자동으로 값 들어가게 
      created_at      as CreatedAt,
      @Semantics.user.localInstanceLastChangedBy: true //자동으로 값 들어가게 
      last_changed_by as LastChangedBy,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true //etag을 쓰려면 이렇게 함 
      last_changed_at as LastChangedAt,
      _Booking,
      _Agency,
      _Customer,
      _Currency,
      _Status
}
