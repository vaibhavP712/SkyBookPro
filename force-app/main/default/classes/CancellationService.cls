public with sharing class CancellationService {

    @AuraEnabled
    public static void cancelBooking(Id bookingId, String reason) {

        if (bookingId == null) {
            throw new AuraHandledException('Booking Id is required.');
        }

        if (String.isBlank(reason)) {
            throw new AuraHandledException('Cancellation reason is required.');
        }

        Booking__c booking = [
            SELECT
                Id,
                Booking_Status__c,
                Cancellation_Reason__c
            FROM Booking__c
            WHERE Id = :bookingId
            LIMIT 1
        ];

        if (booking.Booking_Status__c == 'Cancelled') {
            throw new AuraHandledException('Booking is already cancelled.');
        }

        booking.Booking_Status__c = 'Cancelled';
        booking.Cancellation_Reason__c = reason;

        update booking;
    }

}