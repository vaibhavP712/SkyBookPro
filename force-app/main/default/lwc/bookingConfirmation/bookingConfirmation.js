import { LightningElement, api, track } from 'lwc';

import createBooking from '@salesforce/apex/DuffelOrderService.createBooking';

import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class BookingConfirmation extends LightningElement {

    @api booking;

    @api passengers;

    @api bookingData;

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

            const bookingId = await createBooking({

                passengerId: this.bookingData.passengerId,

                offerId: this.bookingData.offerId,

                airline: this.bookingData.airline,

                origin: this.bookingData.origin,

                destination: this.bookingData.destination,

                departureTime: this.bookingData.departureTime,

                arrivalTime: this.bookingData.arrivalTime,

                flightNumber: this.bookingData.flightNumber,

                totalAmount: this.bookingData.totalAmount,

                cabinClass: this.bookingData.cabinClass,

                numberOfSeats: this.bookingData.numberOfSeats

            });

            this.dispatchEvent(

                new ShowToastEvent({

                    title: 'Success',

                    message: 'Booking Created Successfully',

                    variant: 'success'

                })

            );

            this.dispatchEvent(

                new CustomEvent(

                    'bookingconfirmed',

                    {

                        detail: bookingId

                    }

                )

            );

        }

        catch(error) {

            let message = 'Unknown Error';

            if(error.body){

                if(Array.isArray(error.body)){

                    message = error.body.map(e => e.message).join(', ');

                }

                else if(error.body.message){

                    message = error.body.message;

                }

            }

            else if(error.message){

                message = error.message;

            }

            this.dispatchEvent(

                new ShowToastEvent({

                    title:'Error',

                    message:message,

                    variant:'error'

                })

            );

        }

        finally{

            this.loading = false;

        }

    }

}