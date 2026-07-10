@isTest
public class TestDataFactory {
  public static Contact createContact() {
    Contact c = new Contact(
      LastName = 'Test Passenger',
      Email = 'test@test.com'
    );

    insert c;
    return c;
  }

  public static Booking__c createBooking() {
    Contact c = createContact();

    Booking__c booking = new Booking__c(
      Passenger__c = c.Id,
      Number_of_Seats__c = 1,
      Booking_Status__c = 'Draft'
    );

    insert booking;

    return booking;
  }

  // NEW: BRD §11.2 requires createAccount(String) and
  // createFlight(String, String, DateTime) - both were missing
  // entirely. Added here as new methods; the zero-arg createContact()/
  // createBooking() above are left untouched since existing tests
  // depend on them. These BRD-signature overloads are added alongside
  // rather than replacing anything.

  public static Account createAccount(String name) {
    Account a = new Account(Name = name);
    insert a;
    return a;
  }

  public static Contact createContact(
    Id accountId,
    String firstName,
    String lastName
  ) {
    Contact c = new Contact(
      AccountId = accountId,
      FirstName = firstName,
      LastName = lastName,
      Email = (firstName +
        '.' +
        lastName +
        '@test.com')
        .replaceAll(' ', '')
        .toLowerCase()
    );
    insert c;
    return c;
  }

  public static Flight__c createFlight(
    String origin,
    String destination,
    Datetime departure
  ) {
    Flight__c f = new Flight__c(
      Origin_Airport__c = origin,
      Destination_Airport__c = destination,
      Departure_DateTime__c = departure,
      Arrival_DateTime__c = departure.addHours(2),
      Flight_Number__c = 'TST-100',
      Airline_Name__c = 'Test Airline',
      Status__c = 'Active'
    );
    insert f;
    return f;
  }

  public static Booking__c createBooking(
    Id contactId,
    Id flightId,
    Integer seats
  ) {
    Booking__c b = new Booking__c(
      Passenger__c = contactId,
      Flight__c = flightId,
      Number_of_Seats__c = seats,
      Booking_Status__c = 'Draft'
    );
    insert b;
    return b;
  }

  public static Passenger_Detail__c createPassengerDetail(Id bookingId) {
    Passenger_Detail__c pd = new Passenger_Detail__c(Booking__c = bookingId);

    if (
      Passenger_Detail__c.SObjectType
        .getDescribe()
        .fields
        .getMap()
        .containsKey('Passenger_Name__c')
    ) {
      pd.put('Passenger_Name__c', 'Test Passenger');
    }

    insert pd;

    return pd;
  }

  public static Flight_Segment__c createFlightSegment(Id bookingId) {
    Flight_Segment__c fs = new Flight_Segment__c(Booking__c = bookingId);

    if (
      Flight_Segment__c.SObjectType
        .getDescribe()
        .fields
        .getMap()
        .containsKey('Flight_Number__c')
    ) {
      fs.put('Flight_Number__c', 'AI101');
    }

    insert fs;

    return fs;
  }

  public static Refund__c createRefund(Id bookingId) {
    Refund__c refund = new Refund__c(Booking__c = bookingId);

    if (
      Refund__c.SObjectType
        .getDescribe()
        .fields
        .getMap()
        .containsKey('Refund_Amount__c')
    ) {
      refund.put('Refund_Amount__c', 1000);
    }

    insert refund;

    return refund;
  }
}
