public with sharing class BookingTriggerHandler {
    private static Boolean isRunning = false;
    
    public static void run(
        List<Booking__c> newList,
        Map<Id, Booking__c> oldMap)
        
    {
        if (isRunning) {
            return;
        }
        isRunning = true;
        
        try {
            if (Trigger.isBefore && Trigger.isInsert) {
                beforeInsert(newList);
            }
            
            if (Trigger.isBefore && Trigger.isUpdate) {
                beforeUpdate(oldMap, newList);
            }
            
            if (Trigger.isAfter && Trigger.isInsert) {
                afterInsert(newList);
            }
            
            if (Trigger.isAfter && Trigger.isUpdate) {
                afterUpdate(oldMap, newList);
            }
        } finally {
            isRunning = false;
        }
    }
    
    private static void beforeInsert(List<Booking__c> newList) {
        for (Booking__c b : newList) {
            b.Booking_Date__c = Date.today();
            b.Agent__c = UserInfo.getUserId();
            if (String.isBlank(b.Booking_Status__c)) {
                b.Booking_Status__c = 'Draft';
            }
        }
    }
    
    private static void beforeUpdate(Map<Id, Booking__c> oldMap, List<Booking__c> newList) {
        Set<Id> bookingIds = new Set<Id>();
        for (Booking__c b : newList) {
            bookingIds.add(b.Id);
        }
        
        Map<Id, Integer> passengerCountByBooking = new Map<Id, Integer>();
        for (AggregateResult ar : [
            SELECT Booking__c bookingId, COUNT(Id) passengerCount
            FROM Passenger_Detail__c
            WHERE Booking__c IN :bookingIds
            GROUP BY Booking__c
        ]) {
            passengerCountByBooking.put(
                (Id) ar.get('bookingId'),
                (Integer) ar.get('passengerCount')
            );
        }
        
        for (Booking__c newRec : newList) {
            Booking__c oldRec = oldMap.get(newRec.Id);
            
            if (oldRec.Booking_Status__c == 'Cancelled' && newRec.Booking_Status__c == 'Confirmed') {
                newRec.addError('A cancelled booking cannot be reconfirmed.');
            }
            
            Integer passengerCount = passengerCountByBooking.containsKey(newRec.Id)
                ? passengerCountByBooking.get(newRec.Id)
                : 0;
            
            if (newRec.Number_of_Seats__c != null && newRec.Number_of_Seats__c < passengerCount) {
                newRec.addError('Seats cannot be reduced below the number of passengers already added.');
            }
        }
    }
    
    private static void afterInsert(List<Booking__c> newList) {
        Set<Id> confirmedBookingIds = new Set<Id>();
        for (Booking__c b : newList) {
            if (b.Booking_Status__c == 'Confirmed') {
                confirmedBookingIds.add(b.Id);
            }
        }
        
        if (!confirmedBookingIds.isEmpty()) {
    try {
        BookingEmailService.sendBookingConfirmationEmail(confirmedBookingIds);
    } catch (Exception e) {
        System.debug('Email sending failed: ' + e.getMessage());
    }
}
    }
    
    private static void afterUpdate(Map<Id, Booking__c> oldMap, List<Booking__c> newList) {

    List<Refund__c> refundsToInsert = new List<Refund__c>();

    for (Booking__c newRec : newList) {

        Booking__c oldRec = oldMap.get(newRec.Id);

        if (oldRec.Booking_Status__c != 'Cancelled'
            && newRec.Booking_Status__c == 'Cancelled') {

            Refund__c r = new Refund__c();

            r.Booking__c = newRec.Id;
            r.Refund_Amount__c = newRec.Total_Amount__c;

            // Required field
            r.Requested_Date__c = Date.today();

            // Optional but useful
            r.Refund_Status__c = 'Pending';

            refundsToInsert.add(r);
        }
    }

    if (!refundsToInsert.isEmpty()) {
        insert refundsToInsert;
    }
}
}