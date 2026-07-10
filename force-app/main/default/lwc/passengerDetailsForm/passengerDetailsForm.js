import { LightningElement, api, track } from "lwc";

// Swapped from SkyBookController.searchPassengers (SOQL LIKE) to the
// standalone searchPassengers class (SOSL) - this is the one that
// actually matches BRD §8.4's SOSL requirement. SkyBookController is now
// fully dead (see deployment note) since this was its only remaining
// caller.
import searchPassengers from "@salesforce/apex/searchPassengers.searchPassengers";

import { ShowToastEvent } from "lightning/platformShowToastEvent";

// INTERIM HEURISTIC - see note to the team: a validation rule
// (Passport_Required_International) checks Flight__r.Is_International__c,
// but that field is never defined in the documented Flight__c field list
// (Admin BRD §4.2 lists all 9 fields and it isn't one of them). Until
// it's confirmed whether that field actually exists, this domestic-code
// allow-list decides whether to show the Passport Number input. It is
// NOT authoritative - replace with a real Country/IATA reference (e.g. a
// Custom Metadata Type) once the Is_International__c question is settled.
const DOMESTIC_AIRPORT_CODES = new Set([
  "DEL",
  "BOM",
  "BLR",
  "MAA",
  "CCU",
  "HYD",
  "GOI",
  "COK",
  "PNQ",
  "AMD",
  "JAI",
  "IXC",
  "GAU",
  "PAT",
  "LKO",
  "IXR",
  "BBI",
  "IXA",
  "ATQ",
  "VNS",
  "IDR",
  "RPR",
  "IXB",
  "STV",
  "NAG",
  "TRV",
  "VTZ"
]);

const PASSENGER_TYPE_OPTIONS = [
  { label: "Adult", value: "Adult" },
  { label: "Child", value: "Child" },
  { label: "Infant", value: "Infant" }
];

// Confirmed multi-select per docx §13.3 - the Admin PDF's "Picklist"
// (single-select) label for this field was stale. Same 4 documented
// values, just multiple selectable.
const MEAL_OPTIONS = [
  { label: "Vegetarian", value: "Vegetarian" },
  { label: "Non-Veg", value: "Non-Veg" },
  { label: "Vegan", value: "Vegan" },
  { label: "Jain", value: "Jain" }
];

export default class PassengerDetailsForm extends LightningElement {
  /* Flight Details received from parent */
  @api offerId;
  @api airline;
  @api origin;
  @api destination;
  @api totalAmount;
  @api cabinClass;

  @api defaultSeats;
  @api departureTime;
  @api arrivalTime;
  @api flightNumber;
  @api segments;

  @track searchKey = "";
  @track searchResults = [];
  @track passengerForms = [];

  selectedPassenger;
  numberOfSeats = 1;

  passengerTypeOptions = PASSENGER_TYPE_OPTIONS;
  mealOptions = MEAL_OPTIONS;

  connectedCallback() {
    if (this.defaultSeats) {
      this.numberOfSeats = this.defaultSeats;
    }
    this.rebuildPassengerForms();
  }

  /*---------------- Primary passenger search ----------------*/

  handleSearch(event) {
    this.searchKey = event.target.value;

    if (this.searchKey.length < 2) {
      this.searchResults = [];
      return;
    }

    searchPassengers({ searchTerm: this.searchKey })
      .then((result) => {
        this.searchResults = result;
      })
      .catch((error) => {
        console.error(error);
      });
  }

  get hasSearchResults() {
    return this.searchResults && this.searchResults.length > 0;
  }

  get passengerOptions() {
    return this.searchResults.map((c) => {
      return {
        label: c.Name + (c.Email ? " (" + c.Email + ")" : ""),
        value: c.Id
      };
    });
  }

  handlePassengerSelect(event) {
    this.selectedPassenger = event.detail.value;
  }

  /*---------------- Seat count drives sub-form count (BRD §13.3) ----------------*/

  handleSeatChange(event) {
    const seats = parseInt(event.target.value, 10);
    this.numberOfSeats = isNaN(seats) || seats < 1 ? 1 : seats;
    this.rebuildPassengerForms();
  }

  // Preserves already-entered data for existing rows when the seat
  // count changes; only adds/removes rows at the end.
  rebuildPassengerForms() {
    const current = this.passengerForms;
    const next = [];

    for (let i = 0; i < this.numberOfSeats; i++) {
      if (current[i]) {
        next.push(current[i]);
      } else {
        next.push({
          key: "passenger-" + i,
          index: i,
          displayIndex: i + 1,
          firstName: "",
          lastName: "",
          dob: "",
          passengerType: "Adult",
          passportNumber: "",
          mealPreference: [],
          hasError: false,
          boxClass: "slds-box slds-m-bottom_small"
        });
      }
    }

    this.passengerForms = next;
  }

  /*---------------- International-route heuristic (see class-level note) ----------------*/

  get isInternationalRoute() {
    if (!this.origin || !this.destination) {
      return false;
    }
    const originDomestic = DOMESTIC_AIRPORT_CODES.has(
      this.origin.toUpperCase()
    );
    const destinationDomestic = DOMESTIC_AIRPORT_CODES.has(
      this.destination.toUpperCase()
    );
    return !(originDomestic && destinationDomestic);
  }

  /*---------------- Sub-form field handlers ----------------*/

  handleFirstNameChange(event) {
    this.updatePassengerField(event, "firstName", event.target.value);
  }

  handleLastNameChange(event) {
    this.updatePassengerField(event, "lastName", event.target.value);
  }

  handleDobChange(event) {
    this.updatePassengerField(event, "dob", event.target.value);
  }

  handlePassengerTypeChange(event) {
    this.updatePassengerField(event, "passengerType", event.detail.value);
  }

  handlePassportChange(event) {
    this.updatePassengerField(event, "passportNumber", event.target.value);
  }

  handleMealChange(event) {
    this.updatePassengerField(event, "mealPreference", event.detail.value);
  }

  updatePassengerField(event, field, value) {
    const index = parseInt(event.target.dataset.index, 10);
    this.passengerForms = this.passengerForms.map((p) => {
      if (p.index === index) {
        return {
          ...p,
          [field]: value,
          hasError: false,
          boxClass: "slds-box slds-m-bottom_small"
        };
      }
      return p;
    });
  }

  /*---------------- @api validateAllPassengers() - BRD §13.3 ----------------*/

  @api
  validateAllPassengers() {
    let allValid = true;

    this.passengerForms = this.passengerForms.map((p) => {
      const missingCore = !p.firstName || !p.lastName || !p.dob;
      const missingPassport = this.isInternationalRoute && !p.passportNumber;
      const hasError = missingCore || missingPassport;

      if (hasError) {
        allValid = false;
      }

      return {
        ...p,
        hasError,
        boxClass: hasError
          ? "slds-box slds-m-bottom_small slds-theme_error slds-theme_alert-texture"
          : "slds-box slds-m-bottom_small"
      };
    });

    return allValid;
  }

  /*---------------- Continue ----------------*/

  bookFlight() {
    if (!this.selectedPassenger) {
      this.dispatchEvent(
        new ShowToastEvent({
          title: "Error",
          message: "Please select a passenger on file to link this booking to.",
          variant: "error"
        })
      );
      return;
    }

    if (!this.validateAllPassengers()) {
      this.dispatchEvent(
        new ShowToastEvent({
          title: "Error",
          message: "Please complete all required passenger details.",
          variant: "error"
        })
      );
      return;
    }

    const passengerPayload = this.passengerForms.map((p) => {
      return {
        First_Name__c: p.firstName,
        Last_Name__c: p.lastName,
        Date_of_Birth__c: p.dob,
        Passenger_Type__c: p.passengerType,
        Passport_Number__c: p.passportNumber || null,
        // Semicolon-joined: Salesforce's standard storage format
        // for multi-select picklist values via API/Apex.
        Meal_Preference__c:
          (p.mealPreference || []).length > 0
            ? p.mealPreference.join(";")
            : null
      };
    });

    this.dispatchEvent(
      new CustomEvent("bookingcomplete", {
        detail: {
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
          numberOfSeats: this.numberOfSeats,
          segments: this.segments,
          passengers: passengerPayload
        }
      })
    );
  }
}
