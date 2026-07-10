import { LightningElement, wire } from "lwc";
import { NavigationMixin } from "lightning/navigation";

import getDashboardMetrics from "@salesforce/apex/DashboardController.getDashboardMetrics";

import getMyBookings from "@salesforce/apex/MyBookingsController.getMyBookings";

const COLUMNS = [
  {
    label: "Booking",
    fieldName: "Name"
  },

  {
    label: "Status",
    fieldName: "Booking_Status__c"
  },

  {
    label: "Seat Class",
    fieldName: "Seat_Class__c"
  },

  {
    label: "Amount",
    fieldName: "Total_Amount__c",
    type: "currency"
  }
];

export default class AgentDashboard extends NavigationMixin(LightningElement) {
  columns = COLUMNS;

  metrics = {};

  bookings = [];

  // CONFIRMED: tab API name for the flight search component in
  // SkyBook_Pro is skyBookApp.
  searchFlightTabApiName = "skyBookApp";

  // CONFIRMED: no "Create Walk-in Booking" Screen Flow exists in the
  // org, and building one is declarative admin work outside what a
  // code file can deliver. Redirecting this button to the existing
  // skyBookApp search+booking flow instead - this makes "Search New
  // Flight" and "Create Walk-in Booking" functionally identical for
  // now (both just open skyBookApp). If walk-in bookings ever need to
  // behave differently - e.g. skip search, jump straight to passenger
  // entry - that's a real Screen Flow (or a dedicated skyBookApp entry
  // mode) to build later, not something to fake further here.
  walkInBookingTabApiName = "skyBookApp";

  @wire(getDashboardMetrics)
  wiredMetrics({ data }) {
    if (data) {
      this.metrics = data;
    }
  }

  @wire(getMyBookings)
  wiredBookings({ data }) {
    if (data) {
      this.bookings = data.slice(0, 10);
    }
  }

  handleSearchFlight() {
    this[NavigationMixin.Navigate]({
      type: "standard__navItemPage",
      attributes: {
        apiName: this.searchFlightTabApiName
      }
    });
  }

  handleWalkInBooking() {
    this[NavigationMixin.Navigate]({
      type: "standard__navItemPage",
      attributes: {
        apiName: this.walkInBookingTabApiName
      }
    });
  }
}
