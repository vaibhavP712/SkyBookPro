import { LightningElement, api, wire } from "lwc";

// This wires to the standalone `getBookingDetails` Apex class - it was
// dead code (nothing called it) because bookingDetailView was never
// built, but its SOQL (with Passenger_Details__r / Flight_Segments__r
// subqueries) is exactly what this screen needs, so it's being
// reactivated here rather than writing a new Apex method.
import getBookingDetails from "@salesforce/apex/getBookingDetails.getBookingDetails";

export default class BookingDetailView extends LightningElement {
  @api bookingId;

  booking;
  error;

  @wire(getBookingDetails, { bookingId: "$bookingId" })
  wiredBooking({ data, error }) {
    if (data) {
      this.booking = data;
      this.error = undefined;
    } else if (error) {
      this.booking = undefined;
      this.error = error.body ? error.body.message : error.message;
    }
  }

  get passengers() {
    return this.booking && this.booking.Passenger_Details__r
      ? this.booking.Passenger_Details__r
      : [];
  }

  get segments() {
    return this.booking && this.booking.Flight_Segments__r
      ? this.booking.Flight_Segments__r
      : [];
  }

  get hasPassengers() {
    return this.passengers.length > 0;
  }

  get hasSegments() {
    return this.segments.length > 0;
  }
}
