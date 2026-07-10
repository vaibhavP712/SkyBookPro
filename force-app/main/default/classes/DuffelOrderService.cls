public with sharing class DuffelOrderService {
  // The passengerDetailsForm now collects real per-seat passenger data
  // (First/Last Name, DOB, Type, Passport where applicable, Meal
  // Preference) instead of one stub. passengersJson/segmentsJson still
  // degrade gracefully to stubs/a single fallback segment if either is
  // blank, so this stays safe against any older caller.
  @AuraEnabled
  public static Id createBooking(
    Id passengerId,
    String offerId,
    String airline,
    String origin,
    String destination,
    Datetime departureTime,
    Datetime arrivalTime,
    String flightNumber,
    Decimal totalAmount,
    String cabinClass,
    Integer numberOfSeats,
    String passengersJson,
    String segmentsJson
  ) {
    if (passengerId == null) {
      throw new AuraHandledException('Please select a passenger.');
    }

    if (String.isBlank(offerId)) {
      throw new AuraHandledException('Offer Id is missing.');
    }

    if (numberOfSeats == null || numberOfSeats <= 0) {
      numberOfSeats = 1;
    }

    if (String.isBlank(cabinClass)) {
      cabinClass = 'Economy';
    }

    // FIX: BRD §8.3 requires "explicit DML with try-catch; handles
    // DML exceptions and partial success". Original method had no
    // try-catch at all - a failure partway through (e.g. the Booking
    // insert succeeding but a later DML failing) would leave an
    // orphaned Flight__c/Booking__c behind. Using a savepoint so the
    // whole multi-object transaction (Flight + Booking + Passenger
    // stubs + Segments) is atomic.
    Savepoint sp = Database.setSavepoint();

    try {
      /*-----------------------------------
                Create Flight
            ------------------------------------*/

      Flight__c flight = new Flight__c();

      flight.Amadeus_Offer_ID__c = offerId;
      flight.Airline_Name__c = airline;
      flight.Origin_Airport__c = origin;
      flight.Destination_Airport__c = destination;
      flight.Departure_DateTime__c = departureTime;
      flight.Arrival_DateTime__c = arrivalTime;
      flight.Flight_Number__c = flightNumber;
      flight.Status__c = 'Active';

      // Confirmed: Is_International__c is a real Checkbox field on
      // Flight__c (just undocumented in the Admin BRD §4.2 field
      // list). The Passport_Required_International validation rule
      // reads this, so it needs to be set here. How it's actually
      // derived elsewhere in the org (Flow, formula, manual) isn't
      // known - this heuristic is a placeholder until confirmed;
      // swap isLikelyInternational() for the real logic if it
      // differs.
      flight.Is_International__c = isLikelyInternational(origin, destination);

      insert flight;

      /*-----------------------------------
                Create Booking
            ------------------------------------*/

      Booking__c booking = new Booking__c();

      booking.Passenger__c = passengerId;
      booking.Flight__c = flight.Id;
      booking.Booking_Date__c = Date.today();
      booking.Booking_Status__c = 'Confirmed';
      booking.Number_of_Seats__c = numberOfSeats;
      booking.Seat_Class__c = cabinClass;
      booking.Base_Fare__c = totalAmount;
      booking.Taxes_Fees__c = 0;

      insert booking;

      // FIX: previously nothing below this point existed - only
      // Flight__c and Booking__c were ever created, despite BRD
      // §15.2 explicitly requiring Passenger_Detail__c and
      // Flight_Segment__c in the same transaction.

      String fallbackCarrierCode = buildFallbackCarrierCode(airline);

      insertPassengerDetails(booking.Id, passengersJson, numberOfSeats);

      insertFlightSegments(
        booking.Id,
        segmentsJson,
        origin,
        destination,
        flightNumber,
        fallbackCarrierCode,
        departureTime,
        arrivalTime
      );

      return booking.Id;
    } catch (Exception e) {
      Database.rollback(sp);
      throw new AuraHandledException(
        'Booking could not be created: ' + e.getMessage()
      );
    }
  }

  /*=======================================================
        Passenger_Detail__c (stub) creation - BRD §8.3/§15.2
    ========================================================*/
  private static void insertPassengerDetails(
    Id bookingId,
    String passengersJson,
    Integer numberOfSeats
  ) {
    List<Passenger_Detail__c> details = new List<Passenger_Detail__c>();

    if (String.isNotBlank(passengersJson)) {
      List<Object> rawList = (List<Object>) JSON.deserializeUntyped(
        passengersJson
      );

      for (Object rawItem : rawList) {
        Map<String, Object> p = (Map<String, Object>) rawItem;

        Passenger_Detail__c pd = new Passenger_Detail__c();
        pd.Booking__c = bookingId;

        // The multi-passenger form now sends First_Name__c/
        // Last_Name__c directly. Falling back to splitting a
        // combined "Name" key only for backward compatibility
        // with any older caller still sending that shape.
        String firstName = p.containsKey('First_Name__c')
          ? (String) p.get('First_Name__c')
          : null;
        String lastName = p.containsKey('Last_Name__c')
          ? (String) p.get('Last_Name__c')
          : null;

        if (String.isBlank(firstName) && p.containsKey('Name')) {
          String fullName = (String) p.get('Name');
          firstName = fullName;
          lastName = '';
          if (String.isNotBlank(fullName) && fullName.contains(' ')) {
            Integer idx = fullName.indexOf(' ');
            firstName = fullName.substring(0, idx);
            lastName = fullName.substring(idx + 1);
          }
        }

        // First_Name__c / Last_Name__c / Passenger_Type__c /
        // Date_of_Birth__c are all Required=Yes per BRD §4.2, so
        // every branch here must land on a non-null value.
        pd.First_Name__c = String.isBlank(firstName) ? 'Passenger' : firstName;
        pd.Last_Name__c = String.isBlank(lastName) ? '-' : lastName;
        pd.Passenger_Type__c = p.containsKey('Passenger_Type__c')
          ? (String) p.get('Passenger_Type__c')
          : 'Adult';

        Object dobRaw = p.get('Date_of_Birth__c');
        pd.Date_of_Birth__c = dobRaw != null
          ? Date.valueOf(String.valueOf(dobRaw))
          : Date.newInstance(1900, 1, 1); // placeholder - DOB isn't collected by the UI yet

        pd.Seat_Number__c = p.containsKey('Seat_Number__c')
          ? String.valueOf(p.get('Seat_Number__c'))
          : null;

        pd.Meal_Preference__c = p.containsKey('Meal_Preference__c')
          ? (String) p.get('Meal_Preference__c')
          : null;

        pd.Passport_Number__c = p.containsKey('Passport_Number__c')
          ? (String) p.get('Passport_Number__c')
          : null;

        details.add(pd);
      }
    }

    // The current passengerDetailsForm sends exactly one passenger
    // object no matter how many seats were booked (a known LWC gap
    // flagged separately). Pad with stubs so passenger-record count
    // matches Number_of_Seats__c instead of silently under-creating -
    // this keeps the Total_Passengers__c roll-up honest until the
    // multi-passenger form is built.
    Integer seatsNeeded = (numberOfSeats == null ||
      numberOfSeats < 1)
      ? 1
      : numberOfSeats;

    while (details.size() < seatsNeeded) {
      Passenger_Detail__c stub = new Passenger_Detail__c();
      stub.Booking__c = bookingId;
      stub.First_Name__c = 'Passenger';
      stub.Last_Name__c = String.valueOf(details.size() + 1);
      stub.Passenger_Type__c = 'Adult';
      stub.Date_of_Birth__c = Date.newInstance(1900, 1, 1);
      details.add(stub);
    }

    if (!details.isEmpty()) {
      insert details;
    }
  }

  /*=======================================================
        Flight_Segment__c creation - BRD §8.3/§15.2
    ========================================================*/
  private static void insertFlightSegments(
    Id bookingId,
    String segmentsJson,
    String fallbackOrigin,
    String fallbackDestination,
    String fallbackFlightNumber,
    String fallbackCarrierCode,
    Datetime fallbackDeparture,
    Datetime fallbackArrival
  ) {
    List<Flight_Segment__c> segments = new List<Flight_Segment__c>();

    if (String.isNotBlank(segmentsJson)) {
      List<Object> rawList = (List<Object>) JSON.deserializeUntyped(
        segmentsJson
      );

      Integer order = 1;

      for (Object rawItem : rawList) {
        Map<String, Object> s = (Map<String, Object>) rawItem;

        Flight_Segment__c fs = new Flight_Segment__c();
        fs.Booking__c = bookingId;
        fs.Segment_Order__c = order++;
        fs.Origin__c = (String) s.get('origin');
        fs.Destination__c = (String) s.get('destination');
        fs.Flight_Number__c = (String) s.get('flightNumber');

        String carrier = s.containsKey('carrierCode')
          ? (String) s.get('carrierCode')
          : null;
        fs.Carrier_Code__c = String.isNotBlank(carrier)
          ? carrier
          : fallbackCarrierCode;

        Object dep = s.get('departureTime');
        Object arr = s.get('arrivalTime');

        fs.Departure_DateTime__c = dep != null
          ? parseDatetime(String.valueOf(dep))
          : fallbackDeparture;

        fs.Arrival_DateTime__c = arr != null
          ? parseDatetime(String.valueOf(arr))
          : fallbackArrival;

        segments.add(fs);
      }
    }

    // No itemized segment data was passed up (flightResultCard/
    // passengerDetailsForm don't forward DuffelOfferWrapper.segments
    // today - only the top-level offer summary). Create a single
    // segment from the primary flight so every booking has at least
    // its one documented leg, per BRD §4.2's Master-Detail relationship.
    if (segments.isEmpty()) {
      Flight_Segment__c fs = new Flight_Segment__c();
      fs.Booking__c = bookingId;
      fs.Segment_Order__c = 1;
      fs.Origin__c = fallbackOrigin;
      fs.Destination__c = fallbackDestination;
      fs.Flight_Number__c = fallbackFlightNumber;
      fs.Carrier_Code__c = fallbackCarrierCode;
      fs.Departure_DateTime__c = fallbackDeparture;
      fs.Arrival_DateTime__c = fallbackArrival;
      segments.add(fs);
    }

    insert segments;
  }

  private static String buildFallbackCarrierCode(String airline) {
    // Carrier_Code__c is Required=Yes with no reliable source at the
    // top-level offer summary (DuffelOfferWrapper only has carrier
    // code nested inside individual segments). Deriving a rough
    // placeholder from the airline name rather than leaving it blank
    // and failing the insert - replace once real segment data flows
    // through end-to-end.
    if (String.isBlank(airline)) {
      return 'NA';
    }
    String code = airline.replaceAll('[^a-zA-Z]', '').toUpperCase();
    return code.length() > 5
      ? code.substring(0, 5)
      : (code.length() == 0 ? 'NA' : code);
  }

  private static Datetime parseDatetime(String raw) {
    try {
      return Datetime.valueOfGmt(raw.replace('T', ' ').replace('Z', ''));
    } catch (Exception e) {
      return null;
    }
  }

  // Mirrors the same placeholder heuristic used client-side in
  // passengerDetailsForm.js. Replace both once it's confirmed whether
  // Is_International__c is a real field and, if so, how it should
  // actually be derived (ideally from a proper airport/country
  // reference rather than a hardcoded domestic-code list).
  private static final Set<String> DOMESTIC_AIRPORT_CODES = new Set<String>{
    'DEL',
    'BOM',
    'BLR',
    'MAA',
    'CCU',
    'HYD',
    'GOI',
    'COK',
    'PNQ',
    'AMD',
    'JAI',
    'IXC',
    'GAU',
    'PAT',
    'LKO',
    'IXR',
    'BBI',
    'IXA',
    'ATQ',
    'VNS',
    'IDR',
    'RPR',
    'IXB',
    'STV',
    'NAG',
    'TRV',
    'VTZ'
  };

  private static Boolean isLikelyInternational(
    String origin,
    String destination
  ) {
    if (String.isBlank(origin) || String.isBlank(destination)) {
      return false;
    }
    Boolean originDomestic = DOMESTIC_AIRPORT_CODES.contains(
      origin.toUpperCase()
    );
    Boolean destinationDomestic = DOMESTIC_AIRPORT_CODES.contains(
      destination.toUpperCase()
    );
    return !(originDomestic && destinationDomestic);
  }
}
