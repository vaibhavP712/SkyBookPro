import { LightningElement, track, api } from "lwc";

import searchFlightsApex from "@salesforce/apex/DuffelOfferRequestService.searchFlights";
import { ShowToastEvent } from "lightning/platformShowToastEvent";

const TRIP_TYPE_OPTIONS = [
  { label: "One-Way", value: "oneway" },
  { label: "Round-Trip", value: "roundtrip" }
];

export default class FlightSearchForm extends LightningElement {
  // NEW: BRD §13.1 - "for URL-param pre-fill scenario", previously
  // missing entirely.
  @api initialOrigin;
  @api initialDestination;

  @track tripType = "oneway";
  @track origin = "";
  @track destination = "";
  @track departureDate;
  @track returnDate;
  @track adults = 1;
  @track cabinClass = "economy";
  @track isLoading = false;

  tripTypeOptions = TRIP_TYPE_OPTIONS;

  connectedCallback() {
    if (this.initialOrigin) {
      this.origin = this.initialOrigin;
    }
    if (this.initialDestination) {
      this.destination = this.initialDestination;
    }
  }

  get isRoundTrip() {
    return this.tripType === "roundtrip";
  }

  get cabinOptions() {
    return [
      { label: "Economy", value: "economy" },
      { label: "Business", value: "business" },
      { label: "First", value: "first" }
    ];
  }

  // Matches the actual Booking_Date_Must_Be_Future validation rule
  // exactly (Flight__r.Departure_DateTime__c <= TODAY() -> Error), so
  // the earliest selectable date is tomorrow, not today.
  get minDepartureDate() {
    const tomorrow = new Date();
    tomorrow.setDate(tomorrow.getDate() + 1);
    return tomorrow.toISOString().slice(0, 10);
  }

  get minReturnDate() {
    return this.departureDate || this.minDepartureDate;
  }

  /*---------------- Field handlers ----------------*/

  handleTripTypeChange(event) {
    this.tripType = event.detail.value;
    if (this.tripType === "oneway") {
      this.returnDate = undefined;
    }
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

  handleReturnDate(event) {
    this.returnDate = event.target.value;
  }

  handleAdults(event) {
    this.adults = parseInt(event.target.value, 10);
  }

  handleCabinClass(event) {
    this.cabinClass = event.detail.value;
  }

  /*---------------- Validation - BRD §13.1 (previously missing entirely) ----------------*/

  validateForm() {
    if (!this.origin || !this.destination) {
      this.showError("Origin and Destination are required.");
      return false;
    }

    if (
      this.origin.trim().toUpperCase() === this.destination.trim().toUpperCase()
    ) {
      this.showError("Origin and Destination cannot be the same.");
      return false;
    }

    if (!this.departureDate) {
      this.showError("Departure Date is required.");
      return false;
    }

    const today = new Date();
    today.setHours(0, 0, 0, 0);
    const depDate = new Date(this.departureDate + "T00:00:00");

    if (depDate <= today) {
      this.showError("Departure date must be a future date.");
      return false;
    }

    if (this.isRoundTrip) {
      if (!this.returnDate) {
        this.showError("Return Date is required for a round-trip search.");
        return false;
      }
      if (this.returnDate < this.departureDate) {
        this.showError("Return date cannot be before the departure date.");
        return false;
      }
    }

    if (!this.adults || this.adults < 1) {
      this.showError("At least 1 passenger is required.");
      return false;
    }

    return true;
  }

  showError(message) {
    this.dispatchEvent(
      new ShowToastEvent({
        title: "Error",
        message,
        variant: "error"
      })
    );
  }

  /*---------------- Search ----------------*/

  searchFlights() {
    if (!this.validateForm()) {
      return;
    }

    this.isLoading = true;

    searchFlightsApex({
      origin: this.origin,
      destination: this.destination,
      departureDate: this.departureDate,
      adults: this.adults,
      cabinClass: this.cabinClass
    })
      .then((result) => {
        this.dispatchEvent(
          new CustomEvent("searchcomplete", {
            detail: {
              flights: result,
              adults: this.adults,
              cabinClass: this.cabinClass,
              tripType: this.tripType,
              returnDate: this.returnDate
            }
          })
        );
      })
      .catch((error) => {
        console.error(error);
        // FIX: was a browser alert() before - replaced with the
        // same ShowToastEvent pattern used everywhere else in
        // the app for consistency.
        this.showError("Unable to search flights.");
      })
      .finally(() => {
        this.isLoading = false;
      });
  }
}
