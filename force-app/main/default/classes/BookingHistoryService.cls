public with sharing class BookingHistoryService {

    @AuraEnabled(cacheable=true)
    public static List<Booking__c> getBookings() {

        return [

            SELECT Id,
                   Name,
                   Booking_Date__c,
                   Booking_Status__c,
                   Total_Amount__c,
                   Number_of_Seats__c,
                   Seat_Class__c,
                   Flight__c,
                   Flight__r.Name,
                   Passenger__c,
                   Passenger__r.Name

            FROM Booking__c

            ORDER BY CreatedDate DESC

        ];
    }

}