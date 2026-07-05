import { LightningElement, api, wire } from 'lwc';
import getBookingDetails from '@salesforce/apex/MyBookingsController.getBookingDetails';

export default class BookingSuccess extends LightningElement {

    @api bookingId;

    booking;
    error;

    @wire(getBookingDetails, {
        bookingId: '$bookingId'
    })
    wiredBooking({ data, error }) {

        if (data) {

            this.booking = data;
            this.error = undefined;

        }
        else if (error) {

            this.error = error.body
                ? error.body.message
                : error.message;

        }

    }

    get passengerCount() {

        return this.booking
            ? this.booking.Number_of_Seats__c
            : 0;

    }

}