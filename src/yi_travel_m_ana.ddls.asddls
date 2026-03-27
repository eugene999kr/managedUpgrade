@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'extra entity'
@Metadata.allowExtensions: true
define view entity yi_travel_m_ana as select from ztravel_tech_m
{
    key agency_id as AgencyId,
    key currency_code as CurrencyCode, //group by 에 지정한 필드에 key를 제대로 지정하지 않으면 rendering할때 문제가 생긴다.
    @Semantics.amount.currencyCode: 'CurrencyCode'
    sum(total_price) as TotalPrice
}
//where currency_code = 'USD'

group by agency_id, currency_code

