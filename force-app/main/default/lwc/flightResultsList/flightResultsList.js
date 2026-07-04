import { LightningElement, api } from 'lwc';

const COLUMNS = [

    {
        label: 'Airline',
        fieldName: 'airline'
    },

    {
        label: 'Origin',
        fieldName: 'origin'
    },

    {
        label: 'Destination',
        fieldName: 'destination'
    },

    {
        label: 'Amount',
        fieldName: 'totalAmount',
        type: 'currency'
    },

    {
        label: 'Currency',
        fieldName: 'totalCurrency'
    },

    {
        label: 'Cabin',
        fieldName: 'cabinClass'
    }

];

export default class FlightResultsList extends LightningElement {

    @api flights;

    columns = COLUMNS;

    handleRowSelection(event) {

        const selectedRows = event.detail.selectedRows;

        if(selectedRows.length > 0){

            this.dispatchEvent(

                new CustomEvent(

                    'selectflight',

                    {

                        detail : selectedRows[0]

                    }

                )

            );

        }

    }

}
