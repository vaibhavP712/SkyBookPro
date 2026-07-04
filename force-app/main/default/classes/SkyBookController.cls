public with sharing class SkyBookController {

    /*
     * Search existing Contacts (Passengers)
     */
    @AuraEnabled(cacheable=true)
    public static List<Contact> searchPassengers(String searchTerm) {

        if (String.isBlank(searchTerm)) {
            return new List<Contact>();
        }

        String keyword = '%' + searchTerm + '%';

        return [
            SELECT Id,
                   Name,
                   Email,
                   Phone
            FROM Contact
            WHERE Name LIKE :keyword
               OR Email LIKE :keyword
            ORDER BY Name
            LIMIT 20
        ];
    }

    /*
     * My Bookings
     */
    @AuraEnabled(cacheable=true)
    public static List<Booking__c> getMyBookings() {

        return [
            SELECT Id,
                   Name,
                   Booking_Status__c,
                   Booking_Date__c,
                   Number_of_Seats__c,
                   Passenger__r.Name
            FROM Booking__c
            WHERE CreatedById = :UserInfo.getUserId()
            ORDER BY CreatedDate DESC
        ];
    }

}