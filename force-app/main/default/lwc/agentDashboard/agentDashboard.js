import { LightningElement, wire } from 'lwc';

import getDashboardMetrics
from '@salesforce/apex/DashboardController.getDashboardMetrics';

import getMyBookings
from '@salesforce/apex/MyBookingsController.getMyBookings';

const COLUMNS = [

    {
        label: 'Booking',
        fieldName: 'Name'
    },

    {
        label: 'Status',
        fieldName: 'Booking_Status__c'
    },

    {
        label: 'Seat Class',
        fieldName: 'Seat_Class__c'
    },

    {
        label: 'Amount',
        fieldName: 'Total_Amount__c',
        type: 'currency'
    }

];

export default class AgentDashboard extends LightningElement {

    columns = COLUMNS;

    metrics = {};

    bookings = [];

    @wire(getDashboardMetrics)

    wiredMetrics({ data }) {

        if (data) {

            this.metrics = data;

        }

    }

    @wire(getMyBookings)

    wiredBookings({ data }) {

        if (data) {

            this.bookings = data.slice(0, 10);

        }

    }

    searchFlight() {

        console.log('Search New Flight');

    }

    walkInBooking() {

        console.log('Walk-in Booking');

    }

}