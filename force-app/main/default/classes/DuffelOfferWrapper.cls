public class DuffelOfferWrapper {
    @AuraEnabled public String offerId;
    @AuraEnabled public String offerRequestId;
    @AuraEnabled public String airline;
    @AuraEnabled public String operatingCarrierName;

    @AuraEnabled public String origin;
    @AuraEnabled public String destination;
    @AuraEnabled public Datetime departureTime;
    @AuraEnabled public Datetime arrivalTime;
    @AuraEnabled public String flightNumber;

    @AuraEnabled public Decimal totalAmount;
    @AuraEnabled public String totalCurrency;
    @AuraEnabled public String cabinClass;
    @AuraEnabled public Datetime expiresAt;

    @AuraEnabled public List<DuffelSegmentWrapper> segments;
}
