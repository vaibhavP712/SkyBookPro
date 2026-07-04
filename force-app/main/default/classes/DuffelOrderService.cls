public with sharing class DuffelOrderService {

   @AuraEnabled
public static Id createBooking(
    Id passengerId,
    String offerId,
    String airline,
    String origin,
    String destination,
    Datetime departureTime,
    Datetime arrivalTime,
    String flightNumber,
    Decimal totalAmount,
    String cabinClass,
    Integer numberOfSeats
) {

        if(passengerId == null){
            throw new AuraHandledException('Please select a passenger.');
        }

        if(String.isBlank(offerId)){
            throw new AuraHandledException('Offer Id is missing.');
        }

        if(numberOfSeats == null || numberOfSeats <= 0){
            numberOfSeats = 1;
        }

        if(String.isBlank(cabinClass)){
            cabinClass = 'Economy';
        }

        /*-----------------------------------
            Create Flight
        ------------------------------------*/

        Flight__c flight = new Flight__c();

flight.Amadeus_Offer_ID__c = offerId;
flight.Airline_Name__c = airline;
flight.Origin_Airport__c = origin;
flight.Destination_Airport__c = destination;

flight.Departure_DateTime__c = departureTime;
flight.Arrival_DateTime__c = arrivalTime;
flight.Flight_Number__c = flightNumber;

flight.Status__c = 'Active';

insert flight;

        /*-----------------------------------
            Create Booking
        ------------------------------------*/

        Booking__c booking = new Booking__c();

        booking.Passenger__c = passengerId;
        booking.Flight__c = flight.Id;

        booking.Booking_Date__c = Date.today();

        booking.Booking_Status__c = 'Confirmed';

        booking.Number_of_Seats__c = numberOfSeats;

        booking.Seat_Class__c = cabinClass;

        booking.Base_Fare__c = totalAmount;

        booking.Taxes_Fees__c = 0;

        insert booking;

        return booking.Id;

    }

}