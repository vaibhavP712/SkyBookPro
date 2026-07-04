public with sharing class PassengerDetailsController {

    @AuraEnabled
    public static void updateBookingStatus(Id bookingId, String status) {

        if (bookingId == null) {
            throw new AuraHandledException('Booking Id is required.');
        }

        if (String.isBlank(status)) {
            throw new AuraHandledException('Booking Status is required.');
        }

        Booking__c booking = [
            SELECT Id, Booking_Status__c
            FROM Booking__c
            WHERE Id = :bookingId
            LIMIT 1
        ];

        booking.Booking_Status__c = status;

        update booking;
    }

    @AuraEnabled(cacheable=true)
public static Booking__c getBookingSuccess(Id bookingId){

    return [

        SELECT Id,
               Name,
               Booking_Status__c,
               Seat_Class__c,
               Number_of_Seats__c,
               Base_Fare__c,
               Taxes_Fees__c,
               Total_Amount__c,
               Flight__r.Airline_Name__c,
               Flight__r.Origin_Airport__c,
               Flight__r.Destination_Airport__c,
               Flight__r.Departure_DateTime__c
        FROM Booking__c
        WHERE Id = :bookingId
        LIMIT 1

    ];

}

}