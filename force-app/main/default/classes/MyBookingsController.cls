public with sharing class MyBookingsController {

    @AuraEnabled(cacheable=true)
    public static List<Booking__c> getMyBookings() {

        return [
            SELECT
                Id,
                Name,
                Booking_Date__c,
                Booking_Status__c,
                Seat_Class__c,
                Total_Amount__c,
                Flight__c,
                Flight__r.Name
            FROM Booking__c
            WHERE Agent__c = :UserInfo.getUserId()
            ORDER BY CreatedDate DESC
        ];
    }
    @AuraEnabled(cacheable=true)
public static Booking__c getBookingDetails(Id bookingId) {

    if (bookingId == null) {
        throw new AuraHandledException('Booking Id is required.');
    }

    return [
        SELECT
            Id,
            Name,
            Booking_Date__c,
            Booking_Status__c,
            Seat_Class__c,
            Number_of_Seats__c,
            Total_Amount__c,
            Base_Fare__c,
            Taxes_Fees__c,
            Flight__c,
            Flight__r.Name,
            Flight__r.Departure_DateTime__c,
            Passenger__c,
            Passenger__r.Name,
            Agent__c,
            Agent__r.Name
        FROM Booking__c
        WHERE Id = :bookingId
        LIMIT 1
    ];
}

}