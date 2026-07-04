public with sharing class getBookingDetails {
@AuraEnabled(cacheable=true)
public static Booking__c getBookingDetails(
    Id bookingId
) {

    return [
        SELECT Id,
       Name,
       Booking_Status__c,
       Number_of_Seats__c,
       Seat_Class__c,
       Total_Amount__c,
       Passenger__r.Name,
               (
                   SELECT Id, 
                   		Full_Passenger_Name__c
                   FROM Passenger_Details__r
               ),
               (
                   SELECT Id,
                          Flight_Number__c
                   FROM Flight_Segments__r
               )
        FROM Booking__c
        WHERE Id = :bookingId
        LIMIT 1
    ];
}}