public with sharing class getRefundStatus {
@AuraEnabled(cacheable=true)
public static String getRefundStatus(
    Id bookingId
) {

    List<Refund__c> refunds =
        [
            SELECT Refund_Status__c
            FROM Refund__c
            WHERE Booking__c = :bookingId
            LIMIT 1
        ];

    if(refunds.isEmpty()) {
        return 'Not Initiated';
    }

    return refunds[0].Refund_Status__c;
}}