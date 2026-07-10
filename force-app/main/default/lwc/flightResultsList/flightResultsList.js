import { LightningElement, api } from "lwc";

const SORT_OPTIONS = [
  { label: "Price", value: "totalAmount" },
  { label: "Duration", value: "duration" },
  { label: "Departure Time", value: "departureTime" }
];

const SORT_DIRECTION_OPTIONS = [
  { label: "Ascending", value: "asc" },
  { label: "Descending", value: "desc" }
];

export default class FlightResultsList extends LightningElement {
  // Kept the existing @api name "flights" (skyBookApp already binds
  // flights={flights} to this) rather than renaming to the BRD's
  // "flightOffers" - purely cosmetic, not worth a breaking change.
  @api flights = [];

  airlineFilter = "";
  maxPriceFilter;
  sortBy = "totalAmount";
  sortDirection = "asc";

  sortOptions = SORT_OPTIONS;
  sortDirectionOptions = SORT_DIRECTION_OPTIONS;

  get hasFlights() {
    return this.visibleFlights && this.visibleFlights.length > 0;
  }

  get maxPossiblePrice() {
    if (!this.flights || this.flights.length === 0) {
      return 100000;
    }
    return Math.max(...this.flights.map((f) => f.totalAmount || 0));
  }

  get visibleFlights() {
    if (!this.flights) {
      return [];
    }

    let result = [...this.flights];

    if (this.airlineFilter) {
      const term = this.airlineFilter.toLowerCase();
      result = result.filter(
        (f) => f.airline && f.airline.toLowerCase().includes(term)
      );
    }

    if (this.maxPriceFilter != null && this.maxPriceFilter > 0) {
      result = result.filter(
        (f) => (f.totalAmount || 0) <= this.maxPriceFilter
      );
    }

    result.sort((a, b) => {
      const aVal = this.sortValue(a);
      const bVal = this.sortValue(b);

      if (aVal < bVal) return this.sortDirection === "asc" ? -1 : 1;
      if (aVal > bVal) return this.sortDirection === "asc" ? 1 : -1;
      return 0;
    });

    return result;
  }

  sortValue(flight) {
    if (this.sortBy === "duration") {
      if (!flight.departureTime || !flight.arrivalTime) {
        return 0;
      }
      return new Date(flight.arrivalTime) - new Date(flight.departureTime);
    }

    if (this.sortBy === "departureTime") {
      return flight.departureTime
        ? new Date(flight.departureTime).getTime()
        : 0;
    }

    return flight.totalAmount || 0;
  }

  handleAirlineFilterChange(event) {
    this.airlineFilter = event.target.value;
  }

  handleMaxPriceChange(event) {
    this.maxPriceFilter = event.target.value;
  }

  handleSortByChange(event) {
    this.sortBy = event.detail.value;
  }

  handleSortDirectionChange(event) {
    this.sortDirection = event.detail.value;
  }

  handleOfferSelected(event) {
    // Re-dispatched as "selectflight" (not the BRD's "offerselected")
    // so skyBookApp's existing onselectflight handler keeps working
    // without changes. Rename both ends together later if you want
    // strict BRD event-name compliance.
    this.dispatchEvent(
      new CustomEvent("selectflight", {
        detail: event.detail
      })
    );
  }
}
