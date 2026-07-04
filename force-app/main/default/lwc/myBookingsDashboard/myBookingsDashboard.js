import { LightningElement, wire, track } from 'lwc';
import getMyBookings from '@salesforce/apex/MyBookingsController.getMyBookings';
import { refreshApex } from '@salesforce/apex';

const COLUMNS = [
    {
        label: 'Booking No',
        fieldName: 'Name'
    },
    {
        label: 'Booking Date',
        fieldName: 'Booking_Date__c',
        type: 'date'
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
    },
    {
        type: 'button',
        typeAttributes: {
            label: 'Cancel',
            name: 'cancel',
            variant: 'destructive',
            disabled: {
                fieldName: 'disableCancel'
            }
        }
    }
];

export default class MyBookingsDashboard extends LightningElement {

    columns = COLUMNS;

    bookings;
    error;

    wiredResult;

    @track selectedBooking;
    @track showModal = false;

    @wire(getMyBookings)
    wiredBookings(result) {

        this.wiredResult = result;

        if (result.data) {

            this.bookings = result.data.map(row => {
                return {
                    ...row,
                    disableCancel: row.Booking_Status__c === 'Cancelled'
                };
            });

            this.error = undefined;

        }
        else if (result.error) {

            this.error = result.error.body.message;
            this.bookings = undefined;

        }

    }

    handleRowAction(event) {

        const row = event.detail.row;

        // Safety check
        if (row.Booking_Status__c === 'Cancelled') {
            return;
        }

        if (event.detail.action.name === 'cancel') {

            this.selectedBooking = row;
            this.showModal = true;

        }

    }

    closeModal() {

        this.showModal = false;

    }

    async handleCancelled() {

        this.showModal = false;

        await refreshApex(this.wiredResult);

    }

}