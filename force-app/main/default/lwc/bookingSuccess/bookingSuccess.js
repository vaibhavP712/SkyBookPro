import { LightningElement, api, wire } from "lwc";
import { NavigationMixin } from "lightning/navigation";
import getBookingDetails from "@salesforce/apex/MyBookingsController.getBookingDetails";

export default class BookingSuccess extends NavigationMixin(LightningElement) {
  @api bookingId;

  // CONFIRMED: "Go to Dashboard" targets myBookingsDashboard (part of
  // the SkyBook_Pro Lightning App). 'myBookingsDashboard' below assumes
  // the Custom Tab's API Name matches the component name exactly - if
  // you named the tab differently when adding it to the app, check
  // Setup > Tabs > myBookingsDashboard for the real "API Name" and use
  // that instead (it can differ from the component's own name).
  @api dashboardTabApiName = "myBookingsDashboard";

  booking;
  error;

  @wire(getBookingDetails, {
    bookingId: "$bookingId"
  })
  wiredBooking({ data, error }) {
    if (data) {
      this.booking = data;
      this.error = undefined;
    } else if (error) {
      this.error = error.body ? error.body.message : error.message;
    }
  }

  get passengerCount() {
    return this.booking ? this.booking.Number_of_Seats__c : 0;
  }

  /*---------------- BRD §13.4 action buttons ----------------*/

  handleViewBooking() {
    this[NavigationMixin.Navigate]({
      type: "standard__recordPage",
      attributes: {
        recordId: this.bookingId,
        objectApiName: "Booking__c",
        actionName: "view"
      }
    });
  }

  handleSearchAnother() {
    // Caught by skyBookApp's onsearchanother handler, which resets
    // the flow back to the search step.
    this.dispatchEvent(new CustomEvent("searchanother"));
  }

  handleGoDashboard() {
    // See dashboardTabApiName note above - this will only work once
    // that's pointed at a real tab/page API name.
    this[NavigationMixin.Navigate]({
      type: "standard__navItemPage",
      attributes: {
        apiName: this.dashboardTabApiName
      }
    });
  }
}
