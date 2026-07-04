import { LightningElement, api, wire } from 'lwc';

import getRefundStatus
from '@salesforce/apex/getRefundStatus.getRefundStatus';

export default class RefundStatusTracker extends LightningElement {

    @api bookingId;

    status = 'Not Initiated';

    @wire(getRefundStatus, {
        bookingId: '$bookingId'
    })
    wiredStatus({ data, error }) {

        if (data) {

            this.status = data;

        } else if (error) {

            console.error(error);

        }

    }

    get initiatedClass() {

        return this.status === 'Not Initiated'
            ? 'slds-box slds-theme_warning'
            : 'slds-box slds-theme_success';

    }

    get processingClass() {

        return this.status === 'Processing'
            ? 'slds-box slds-theme_success'
            : 'slds-box';

    }

    get completedClass() {

        return this.status === 'Completed'
            ? 'slds-box slds-theme_success'
            : 'slds-box';

    }

}