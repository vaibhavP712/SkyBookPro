import { LightningElement, api, wire } from 'lwc';

import getBookingDetails
from '@salesforce/apex/getBookingDetails.getBookingDetails';

export default class BookingSuccess extends LightningElement {

    @api bookingId;

    booking;

    @wire(getBookingDetails, { bookingId: '$bookingId' })
    wiredBooking({ data, error }) {

        if (data) {

            this.booking = data;

        }

        else if (error) {

            console.error(error);

        }

    }

}