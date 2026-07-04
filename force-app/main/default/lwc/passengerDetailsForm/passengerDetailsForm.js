import { LightningElement, api, track } from 'lwc';

import searchPassengers from '@salesforce/apex/SkyBookController.searchPassengers';
import createBooking from '@salesforce/apex/DuffelOrderService.createBooking';

import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class PassengerDetailsForm extends LightningElement {

    /* Flight Details received from parent */

    @api offerId;
    @api airline;
    @api origin;
    @api destination;
    @api totalAmount;
    @api cabinClass;

    @api departureTime;
    @api arrivalTime;
    @api flightNumber;

    @track searchKey = '';
    @track passengers = [];


    selectedPassenger;

    numberOfSeats = 1;

    /*---------------- Search ----------------*/

    handleSearch(event) {

        this.searchKey = event.target.value;

        if (this.searchKey.length < 2) {

            this.passengers = [];
            return;

        }

        searchPassengers({

            searchTerm: this.searchKey

        })

            .then(result => {

                this.passengers = result;

            })

            .catch(error => {

                console.error(error);

            });

    }

    /*---------------- Passenger Options ----------------*/

    get passengerOptions() {

        return this.passengers.map(passenger => {

            return {

                label:
                    passenger.Name +
                    ' (' +
                    passenger.Email +
                    ')',

                value: passenger.Id

            };

        });

    }

    /*---------------- Selection ----------------*/

    handlePassengerSelect(event) {

        this.selectedPassenger = event.detail.value;

    }

    handleSeatChange(event) {

        this.numberOfSeats =
            parseInt(event.target.value, 10);

    }

    /*---------------- Booking ----------------*/

    bookFlight() {

        if (!this.selectedPassenger) {

            this.dispatchEvent(

                new ShowToastEvent({

                    title: 'Error',

                    message: 'Please select a passenger.',

                    variant: 'error'

                })

            );

            return;

        }
        console.log('offerId:', this.offerId);
        console.log('departureTime:', this.departureTime);
        console.log('arrivalTime:', this.arrivalTime);
        console.log('flightNumber:', this.flightNumber);

        createBooking({

            passengerId: this.selectedPassenger,

            offerId: this.offerId,
            airline: this.airline,
            origin: this.origin,
            destination: this.destination,

            departureTime: this.departureTime,
            arrivalTime: this.arrivalTime,
            flightNumber: this.flightNumber,

            totalAmount: this.totalAmount,
            cabinClass: this.cabinClass,

            numberOfSeats: this.numberOfSeats

        })

            .then(result => {

                this.dispatchEvent(

                    new ShowToastEvent({

                        title: 'Success',

                        message: 'Booking Created Successfully',

                        variant: 'success'

                    })

                );

                console.log(result);

                this.dispatchEvent(

                    new CustomEvent(

                        'bookingcomplete',

                        {

                            detail: {

                                bookingId: result,

                                passengers: [

                                    {

                                        Name: this.passengers.find(
                                            p => p.Id === this.selectedPassenger
                                        )?.Name,

                                        Passenger_Type__c: 'Adult',

                                        Seat_Number__c: this.numberOfSeats,

                                        Meal_Preference__c: ''

                                    }

                                ]

                            }

                        }
                    )



                );

            })

            .catch(error => {

                console.error(JSON.stringify(error));

                let message = 'Unknown Error';

                if (error.body) {

                    if (Array.isArray(error.body)) {
                        message = error.body.map(e => e.message).join(', ');
                    } else if (error.body.message) {
                        message = error.body.message;
                    }

                } else if (error.message) {
                    message = error.message;
                }

                this.dispatchEvent(

                    new ShowToastEvent({

                        title: 'Error',

                        message: message,

                        variant: 'error'

                    })

                );

            });

    }

}