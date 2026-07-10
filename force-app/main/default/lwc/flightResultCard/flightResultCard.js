import { LightningElement, api } from "lwc";

export default class FlightResultCard extends LightningElement {
  @api offer;

  // DuffelOfferWrapper has no `duration` field (flagged earlier as a
  // missing property vs BRD §8.3), so it's derived client-side here
  // from departureTime/arrivalTime. If you later support multi-leg
  // itineraries with layovers, this will need to move server-side.
  get durationLabel() {
    if (!this.offer || !this.offer.departureTime || !this.offer.arrivalTime) {
      return "";
    }

    const start = new Date(this.offer.departureTime);
    const end = new Date(this.offer.arrivalTime);
    const diffMinutes = Math.round((end - start) / 60000);

    if (diffMinutes < 0 || isNaN(diffMinutes)) {
      return "";
    }

    const hours = Math.floor(diffMinutes / 60);
    const minutes = diffMinutes % 60;

    return `${hours}h ${minutes}m`;
  }

  get seatClassLabel() {
    if (!this.offer || !this.offer.cabinClass) {
      return "Economy";
    }
    return (
      this.offer.cabinClass.charAt(0).toUpperCase() +
      this.offer.cabinClass.slice(1)
    );
  }

  handleSelect() {
    this.dispatchEvent(
      new CustomEvent("offerselected", {
        detail: this.offer
      })
    );
  }
}
