import { LightningElement, api, track } from 'lwc';
import updateBookingStatus from '@salesforce/apex/PassengerDetailsController.updateBookingStatus';

export default class BookingConfirmation extends LightningElement {

    @api booking;
    @api passengers;

    @track loading = false;
    @track termsAccepted = false;

    handleTerms(event) {
        this.termsAccepted = event.target.checked;
    }

    get disableButton() {
        return !this.termsAccepted || this.loading;
    }

    async confirmBooking() {

        if (!this.termsAccepted) {
            return;
        }

        this.loading = true;

        try {

            await updateBookingStatus({
                bookingId: this.booking.Id,
                status: 'Confirmed'
            });

            this.dispatchEvent(
                new CustomEvent('success', {
                    detail: this.booking.Id
                })
            );

        }
        catch (error) {

            this.dispatchEvent(
                new CustomEvent('error', {
                    detail: error.body ? error.body.message : error.message
                })
            );

        }
        finally {
            this.loading = false;
        }

    }

}