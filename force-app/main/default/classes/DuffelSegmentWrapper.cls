public class DuffelSegmentWrapper {

    @AuraEnabled public String segmentId;
    @AuraEnabled public String flightNumber;
    @AuraEnabled public String carrierCode;          // NEW
    @AuraEnabled public String origin;
    @AuraEnabled public String destination;
    @AuraEnabled public Datetime departureTime;
    @AuraEnabled public Datetime arrivalTime;
    @AuraEnabled public String operatingCarrierName;

}
