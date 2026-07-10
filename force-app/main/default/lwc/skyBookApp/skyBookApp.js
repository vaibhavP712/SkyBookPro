import { LightningElement, track } from "lwc";

export default class SkyBookApp extends LightningElement {
  @track flights = [];

  @track selectedFlight;

  bookingId;
  bookingRecord;
  bookingData;
  passengers = [];
  selectedAdults = 1;
  selectedCabinClass = "economy";

  showSearch = true;
  showResults = false;
  showPassenger = false;
  showConfirmation = false;
  showSuccess = false;

  /*---------------- Search Completed ----------------*/

  handleSearchComplete(event) {
    this.flights = event.detail.flights;

    this.selectedAdults = event.detail.adults;

    this.selectedCabinClass = event.detail.cabinClass;

    this.showSearch = false;

    this.showResults = true;
  }

  /*---------------- Flight Selected ----------------*/

  handleFlightSelection(event) {
    this.selectedFlight = event.detail;

    this.showResults = false;
    this.showPassenger = true;
  }

  /*---------------- Booking Completed ----------------*/

  handleBookingComplete(event) {
    this.bookingData = event.detail;

    this.bookingData.cabinClass = this.selectedCabinClass;

    this.bookingData.numberOfSeats = this.selectedAdults;

    this.passengers = event.detail.passengers;

    this.bookingRecord = {
      Name: "Pending Confirmation",

      Total_Amount__c: event.detail.totalAmount,

      // Always use the cabin selected on Flight Search
      Seat_Class__c: this.selectedCabinClass,

      // Seats selected on Flight Search
      Number_of_Seats__c: this.selectedAdults,

      Booking_Status__c: "Draft",

      Base_Fare__c: event.detail.totalAmount,

      Taxes_Fees__c: 0
    };

    this.showPassenger = false;
    this.showConfirmation = true;
  }

  handleBookingConfirmed(event) {
    this.bookingId = event.detail;

    this.showConfirmation = false;
    this.showSuccess = true;
  }

  /*---------------- Search Another Flight (BRD §13.4) ----------------*/

  handleSearchAnother() {
    this.flights = [];
    this.selectedFlight = undefined;

    this.bookingId = undefined;
    this.bookingRecord = undefined;
    this.bookingData = undefined;
    this.passengers = [];

    this.selectedAdults = 1;
    this.selectedCabinClass = "economy";

    this.showSearch = true;
    this.showResults = false;
    this.showPassenger = false;
    this.showConfirmation = false;
    this.showSuccess = false;
  }
}
