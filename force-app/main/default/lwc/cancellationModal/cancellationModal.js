import { LightningElement, api, track } from 'lwc';

import cancelBooking
from '@salesforce/apex/CancellationService.cancelBooking';

import { ShowToastEvent }
from 'lightning/platformShowToastEvent';

export default class CancellationModal
extends LightningElement {

    @api bookingId;

    @api bookingName;

    @api bookingStatus;

    @track isOpen = true;

    reason = '';

    

    close() {

        this.isOpen = false;

    }

    handleReason(event) {

        this.reason = event.target.value;

    }

    confirmCancellation() {

        if (!this.reason) {

            this.dispatchEvent(

                new ShowToastEvent({

                    title: 'Error',

                    message:
                        'Cancellation reason is required.',

                    variant: 'error'

                })

            );

            return;

        }

        cancelBooking({

            bookingId: this.bookingId,

            reason: this.reason

        })

        .then(() => {

            this.dispatchEvent(

                new ShowToastEvent({

                    title: 'Success',

                    message:
                        'Booking cancelled successfully.',

                    variant: 'success'

                })

            );

            this.close();

            this.dispatchEvent(

                new CustomEvent(

                    'cancelled'

                )

            );

        })

        .catch(error => {

            this.dispatchEvent(

                new ShowToastEvent({

                    title: 'Error',

                    message:
                        error.body.message,

                    variant: 'error'

                })

            );

        });

    }

}