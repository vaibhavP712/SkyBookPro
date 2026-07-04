import { LightningElement, track } from 'lwc';

export default class SkyBookApp extends LightningElement {

    @track flights = [];

    @track selectedFlight;

    bookingId;
    bookingRecord;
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

        this.bookingId = event.detail.bookingId;

        this.passengers = event.detail.passengers;

        this.bookingRecord = {

            Id: this.bookingId,
            Name: null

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