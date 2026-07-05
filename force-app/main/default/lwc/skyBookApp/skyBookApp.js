import { LightningElement, track } from 'lwc';

export default class SkyBookApp extends LightningElement {

    @track flights = [];

    @track selectedFlight;

    bookingId;
    bookingRecord;
    bookingData;
    passengers = [];

    showSearch = true;
    showResults = false;
    showPassenger = false;
    showConfirmation = false;
    showSuccess = false;


    /*---------------- Search Completed ----------------*/

    handleSearchComplete(event) {

        this.flights = event.detail;

        this.showSearch = false;
        this.showResults = true;

    }


    /*---------------- Flight Selected ----------------*/

    handleFlightSelection(event) {

        this.selectedFlight = event.detail;

        this.showResults = false;
        this.showPassenger = true;

    }


    /*---------------- Booking Completed ----------------*/

    handleBookingComplete(event) {

    this.bookingData = event.detail;

    this.passengers = event.detail.passengers;

    this.bookingRecord = {

        Name: 'Pending Confirmation',

        Total_Amount__c: event.detail.totalAmount,

        Seat_Class__c: event.detail.cabinClass,

        Number_of_Seats__c: event.detail.numberOfSeats,

        Booking_Status__c: 'Draft',

        Base_Fare__c: event.detail.totalAmount,

        Taxes_Fees__c: 0

    };

    this.showPassenger = false;

    this.showConfirmation = true;

}



    handleBookingConfirmed(event) {

    this.bookingId = event.detail;

    this.showConfirmation = false;

    this.showSuccess = true;

}

}