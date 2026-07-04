import { LightningElement, track } from 'lwc';

import searchFlights from '@salesforce/apex/DuffelOfferRequestService.searchFlights';

export default class FlightSearchForm extends LightningElement {

    @track origin = '';

    @track destination = '';

    @track departureDate;

    @track adults = 1;

    @track cabinClass = 'economy';

    @track isLoading = false;

    get cabinOptions() {

        return [

            { label: 'Economy', value: 'economy' },

            { label: 'Premium Economy', value: 'premium_economy' },

            { label: 'Business', value: 'business' },

            { label: 'First', value: 'first' }

        ];

    }

    handleOrigin(event) {

        this.origin = event.target.value;

    }

    handleDestination(event) {

        this.destination = event.target.value;

    }

    handleDepartureDate(event) {

        this.departureDate = event.target.value;

    }

    handleAdults(event) {

        this.adults = parseInt(event.target.value, 10);

    }

    handleCabinClass(event) {

        this.cabinClass = event.detail.value;

    }

    searchFlights() {

        this.isLoading = true;

        searchFlights({

            origin: this.origin,

            destination: this.destination,

            departureDate: this.departureDate,

            adults: this.adults,

            cabinClass: this.cabinClass

        })

        .then(result => {

            this.dispatchEvent(

                new CustomEvent('searchcomplete', {

                    detail: result

                })

            );

        })

        .catch(error => {

            console.error(error);

            alert('Unable to search flights.');

        })

        .finally(() => {

            this.isLoading = false;

        });

    }

}