part of 'tour.dart';

// Suggested lines for the business setup, by kind of business.
// Generated from one list so names, tips and keys stay in step.

// Money out is asked in themed steps, like the budget tour: where you work,
// supplies, running the business, then fees and marketing.

List<TourItem> _bizSpaceItems() => [
  TourItem('fixed.rent', L.bizFixedRent, L.bizFixedRentInfo, null),
  TourItem('fixed.utilities', L.bizFixedUtilities, L.bizFixedUtilitiesInfo, null),
  TourItem('fixed.insurance', L.bizFixedInsurance, L.bizFixedInsuranceInfo, null),
  TourItem('fixed.phone', L.bizFixedPhone, L.bizFixedPhoneInfo, null),
];

List<TourItem> _bizRunningItems() => [
  TourItem('fixed.software', L.bizFixedSoftware, L.bizFixedSoftwareInfo, null),
  TourItem('fixed.accounting', L.bizFixedAccounting, L.bizFixedAccountingInfo, null),
  TourItem('fixed.licenses', L.bizFixedLicenses, L.bizFixedLicensesInfo, null, yearly: true),
  TourItem('fixed.loan', L.bizFixedLoan, L.bizFixedLoanInfo, null),
  TourItem('fixed.pay', L.bizFixedPay, L.bizFixedPayInfo, null),
];

List<TourItem> _bizSellingItems(BizType t) => [
  TourItem('var.cardFees', L.bizVarCardFees, L.bizVarCardFeesInfo, null),
  if (t == BizType.online || t == BizType.services || t == BizType.other)
    TourItem('var.platform', L.bizVarPlatform, L.bizVarPlatformInfo, null),
  TourItem('var.marketing', L.bizVarMarketing, L.bizVarMarketingInfo, null),
];

/// Supplies for [t]: what gets used up doing the work.
List<TourItem> _bizSupplyItems(BizType t) => [
  for (final i in _bizVarItems(t))
    if (!const {'var.cardFees', 'var.platform', 'var.marketing'}.contains(i.key)) i,
];

List<TourItem> _bizVarItems(BizType t) => switch (t) {
  BizType.shop => [
    TourItem('var.stock', L.bizVarStock, L.bizVarStockInfo, null),
    TourItem('var.packaging', L.bizVarPackaging, L.bizVarPackagingInfo, null),
    TourItem('var.cardFees', L.bizVarCardFees, L.bizVarCardFeesInfo, null),
    TourItem('var.delivery', L.bizVarDelivery, L.bizVarDeliveryInfo, null),
    TourItem('var.marketing', L.bizVarMarketing, L.bizVarMarketingInfo, null),
  ],
  BizType.services => [
    TourItem('var.supplies', L.bizVarSupplies, L.bizVarSuppliesInfo, null),
    TourItem('var.travel', L.bizVarTravel, L.bizVarTravelInfo, null),
    TourItem('var.contractors', L.bizVarContractors, L.bizVarContractorsInfo, null),
    TourItem('var.cardFees', L.bizVarCardFees, L.bizVarCardFeesInfo, null),
    TourItem('var.marketing', L.bizVarMarketing, L.bizVarMarketingInfo, null),
  ],
  BizType.online => [
    TourItem('var.stock', L.bizVarStock, L.bizVarStockInfo, null),
    TourItem('var.shipping', L.bizVarShipping, L.bizVarShippingInfo, null),
    TourItem('var.platform', L.bizVarPlatform, L.bizVarPlatformInfo, null),
    TourItem('var.marketing', L.bizVarMarketing, L.bizVarMarketingInfo, null),
  ],
  BizType.sales => [
    TourItem('var.splits', L.bizVarSplits, L.bizVarSplitsInfo, null),
    TourItem('var.marketing', L.bizVarMarketing, L.bizVarMarketingInfo, null),
    TourItem('var.travel', L.bizVarTravel, L.bizVarTravelInfo, null),
  ],
  BizType.other => [
    TourItem('var.supplies', L.bizVarSupplies, L.bizVarSuppliesInfo, null),
    TourItem('var.cardFees', L.bizVarCardFees, L.bizVarCardFeesInfo, null),
    TourItem('var.marketing', L.bizVarMarketing, L.bizVarMarketingInfo, null),
  ],
};
