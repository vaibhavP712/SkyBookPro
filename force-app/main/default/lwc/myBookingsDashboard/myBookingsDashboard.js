import { LightningElement, wire, track } from "lwc";
import getMyBookings from "@salesforce/apex/MyBookingsController.getMyBookings";
import { refreshApex } from "@salesforce/apex";

export default class MyBookingsDashboard extends LightningElement {
  wiredResult;

  allBookings = [];

  bookings = [];

  error;

  @track selectedBooking;

  @track showModal = false;

  // FIX: "View Details" now drills into bookingDetailView inline
  // instead of navigating away to the standard record page - matches
  // the BRD's treatment of it as a row action alongside "Cancel
  // Booking" (which also opens inline, via cancellationModal), not a
  // page redirect. NavigationMixin import removed since nothing else
  // in this component uses it.
  @track showDetail = false;
  @track selectedDetailBookingId;

  selectedFilter = "All";

  @wire(getMyBookings)
  wiredBookings(result) {
    this.wiredResult = result;

    if (result.data) {
      this.allBookings = result.data.map((row) => {
        return {
          ...row,

          disableCancel: row.Booking_Status__c === "Cancelled",

          isConfirmed: row.Booking_Status__c === "Confirmed",

          isDraft: row.Booking_Status__c === "Draft",

          isCancelled: row.Booking_Status__c === "Cancelled"
        };
      });

      this.applyFilter();

      this.error = undefined;
    } else if (result.error) {
      this.error = result.error.body.message;

      this.bookings = [];
    }
  }

  /*---------------- Filter ----------------*/

  handleFilter(event) {
    this.selectedFilter = event.target.label;

    this.applyFilter();
  }

  applyFilter() {
    const today = new Date();

    let filtered = [...this.allBookings];

    if (this.selectedFilter === "Cancelled") {
      filtered = filtered.filter(
        (booking) => booking.Booking_Status__c === "Cancelled"
      );
    } else if (this.selectedFilter === "Upcoming") {
      filtered = filtered.filter(
        (booking) =>
          booking.Booking_Date__c &&
          new Date(booking.Booking_Date__c) >= today &&
          booking.Booking_Status__c !== "Cancelled"
      );
    } else if (this.selectedFilter === "Past") {
      filtered = filtered.filter(
        (booking) =>
          booking.Booking_Date__c && new Date(booking.Booking_Date__c) < today
      );
    }

    this.bookings = filtered;
  }

  /*---------------- View Details ----------------*/

  handleView(event) {
    this.selectedDetailBookingId = event.target.value;
    this.showDetail = true;
  }

  closeDetail() {
    this.showDetail = false;
    this.selectedDetailBookingId = undefined;
  }

  /*---------------- Cancel ----------------*/

  handleCancel(event) {
    const bookingId = event.target.value;

    const booking = this.bookings.find((b) => b.Id === bookingId);

    if (!booking || booking.Booking_Status__c === "Cancelled") {
      return;
    }

    this.selectedBooking = booking;

    this.showModal = true;
  }

  /*---------------- Close Modal ----------------*/

  closeModal() {
    this.showModal = false;
  }

  /*---------------- After Cancellation ----------------*/

  async handleCancelled() {
    this.showModal = false;

    await refreshApex(this.wiredResult);
  }
}
