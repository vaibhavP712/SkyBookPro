public with sharing class cancelBooking {
@AuraEnabled
public static String cancelBooking(
    Id bookingId,
    String reason
) {

    Booking__c booking =
        [
            SELECT Id,
                   Booking_Status__c
            FROM Booking__c
            WHERE Id = :bookingId
            LIMIT 1
        ];

    booking.Booking_Status__c = 'Cancelled';

    update booking;

    return 'Success';
}}