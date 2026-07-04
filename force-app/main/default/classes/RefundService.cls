public with sharing class RefundService {

    @AuraEnabled(cacheable=true)
    public static Refund__c getRefundStatus(Id bookingId) {

        if (bookingId == null) {
            throw new AuraHandledException('Booking Id is required.');
        }

        List<Refund__c> refunds = [
            SELECT Id,
                   Name,
                   Refund_Status__c,
                   Refund_Amount__c,
                   Requested_Date__c,
                   Completed_Date__c,
                   Refund_Reference__c,
                   Booking__c
            FROM Refund__c
            WHERE Booking__c = :bookingId
            LIMIT 1
        ];

        if(refunds.isEmpty()){
            return null;
        }

        return refunds[0];
    }

}