@isTest
private class DuffelOrderServiceTest {
  @isTest
  static void testCreateBookingWithRealPassengersAndSegments() {
    Account acc = TestDataFactory.createAccount('Test Airline Co');
    Contact passenger = TestDataFactory.createContact(
      acc.Id,
      'Primary',
      'Passenger'
    );

    List<Map<String, Object>> passengers = new List<Map<String, Object>>{
      new Map<String, Object>{
        'First_Name__c' => 'John',
        'Last_Name__c' => 'Doe',
        'Date_of_Birth__c' => '1990-01-01',
        'Passenger_Type__c' => 'Adult',
        'Meal_Preference__c' => 'Vegetarian;Jain'
      },
      new Map<String, Object>{
        'First_Name__c' => 'Jane',
        'Last_Name__c' => 'Doe',
        'Date_of_Birth__c' => '1992-05-05',
        'Passenger_Type__c' => 'Adult'
      }
    };

    List<Map<String, Object>> segments = new List<Map<String, Object>>{
      new Map<String, Object>{
        'origin' => 'DEL',
        'destination' => 'BOM',
        'flightNumber' => '6E-202',
        'carrierCode' => '6E',
        'departureTime' => '2026-08-01 10:00:00',
        'arrivalTime' => '2026-08-01 12:00:00'
      }
    };

    Test.startTest();

    Id bookingId = DuffelOrderService.createBooking(
      passenger.Id,
      'off_123',
      'IndiGo',
      'DEL',
      'BOM',
      Datetime.now().addDays(5),
      Datetime.now().addDays(5).addHours(2),
      '6E-202',
      5000,
      'Economy',
      2,
      JSON.serialize(passengers),
      JSON.serialize(segments)
    );

    Test.stopTest();

    Booking__c booking = [
      SELECT
        Id,
        Passenger__c,
        Number_of_Seats__c,
        Seat_Class__c,
        Booking_Status__c
      FROM Booking__c
      WHERE Id = :bookingId
    ];

    System.assertEquals(passenger.Id, booking.Passenger__c);
    System.assertEquals(2, booking.Number_of_Seats__c);
    System.assertEquals('Confirmed', booking.Booking_Status__c);

    List<Passenger_Detail__c> details = [
      SELECT First_Name__c, Last_Name__c, Passenger_Type__c
      FROM Passenger_Detail__c
      WHERE Booking__c = :bookingId
      ORDER BY First_Name__c
    ];

    System.assertEquals(
      2,
      details.size(),
      'Both real passengers should have been created, not padded stubs.'
    );
    System.assertEquals('Jane', details[0].First_Name__c);
    System.assertEquals('John', details[1].First_Name__c);

    List<Flight_Segment__c> flightSegments = [
      SELECT Origin__c, Destination__c, Flight_Number__c, Carrier_Code__c
      FROM Flight_Segment__c
      WHERE Booking__c = :bookingId
    ];

    System.assertEquals(1, flightSegments.size());
    System.assertEquals('DEL', flightSegments[0].Origin__c);
    System.assertEquals('6E', flightSegments[0].Carrier_Code__c);

    Flight__c flight = [
      SELECT Is_International__c
      FROM Flight__c
      WHERE Id = :booking.Flight__c
    ];

    System.assertEquals(
      false,
      flight.Is_International__c,
      'DEL->BOM is domestic per the current heuristic.'
    );
  }

  @isTest
  static void testCreateBookingWithBlankPassengersAndSegmentsPadsStubs() {
    Account acc = TestDataFactory.createAccount('Test Airline Co');
    Contact passenger = TestDataFactory.createContact(
      acc.Id,
      'Primary',
      'Passenger'
    );

    Test.startTest();

    Id bookingId = DuffelOrderService.createBooking(
      passenger.Id,
      'off_456',
      'Air India',
      'DEL',
      'JFK',
      Datetime.now().addDays(3),
      Datetime.now().addDays(3).addHours(15),
      'AI-101',
      42000,
      null,
      3,
      null,
      null
    );

    Test.stopTest();

    List<Passenger_Detail__c> details = [
      SELECT Id
      FROM Passenger_Detail__c
      WHERE Booking__c = :bookingId
    ];

    System.assertEquals(
      3,
      details.size(),
      'Should pad with stub passengers up to the seat count.'
    );

    List<Flight_Segment__c> segs = [
      SELECT Origin__c, Destination__c
      FROM Flight_Segment__c
      WHERE Booking__c = :bookingId
    ];

    System.assertEquals(
      1,
      segs.size(),
      'Should fall back to a single segment built from the primary flight fields.'
    );
    System.assertEquals('DEL', segs[0].Origin__c);
    System.assertEquals('JFK', segs[0].Destination__c);

    Flight__c flight = [
      SELECT Is_International__c
      FROM Flight__c
      WHERE Id IN (SELECT Flight__c FROM Booking__c WHERE Id = :bookingId)
    ];

    System.assertEquals(
      true,
      flight.Is_International__c,
      'DEL->JFK is international per the current heuristic.'
    );
  }

  @isTest
  static void testCreateBookingDefaultsCabinClassAndSeats() {
    Account acc = TestDataFactory.createAccount('Test Airline Co');
    Contact passenger = TestDataFactory.createContact(
      acc.Id,
      'Primary',
      'Passenger'
    );

    Test.startTest();

    Id bookingId = DuffelOrderService.createBooking(
      passenger.Id,
      'off_789',
      'Air India',
      'DEL',
      'BLR',
      Datetime.now().addDays(3),
      Datetime.now().addDays(3).addHours(3),
      'AI-505',
      4200,
      null,
      null,
      null,
      null
    );

    Test.stopTest();

    Booking__c booking = [
      SELECT Number_of_Seats__c, Seat_Class__c
      FROM Booking__c
      WHERE Id = :bookingId
    ];

    System.assertEquals(1, booking.Number_of_Seats__c);
    System.assertEquals('Economy', booking.Seat_Class__c);
  }

  @isTest
  static void testCreateBookingMissingPassengerThrows() {
    Boolean errorCaught = false;

    Test.startTest();
    try {
      DuffelOrderService.createBooking(
        null,
        'off_1',
        'IndiGo',
        'DEL',
        'BOM',
        Datetime.now().addDays(5),
        Datetime.now().addDays(5).addHours(2),
        '6E-1',
        3000,
        'Economy',
        1,
        null,
        null
      );
      System.assert(false, 'Expected an exception for a missing passenger.');
    } catch (AuraHandledException e) {
      errorCaught = true;
    }
    Test.stopTest();

    System.assert(errorCaught);
  }

  @isTest
  static void testCreateBookingMissingOfferIdThrows() {
    Account acc = TestDataFactory.createAccount('Test Airline Co');
    Contact passenger = TestDataFactory.createContact(
      acc.Id,
      'Primary',
      'Passenger'
    );
    Boolean errorCaught = false;

    Test.startTest();
    try {
      DuffelOrderService.createBooking(
        passenger.Id,
        '',
        'IndiGo',
        'DEL',
        'BOM',
        Datetime.now().addDays(5),
        Datetime.now().addDays(5).addHours(2),
        '6E-1',
        3000,
        'Economy',
        1,
        null,
        null
      );
      System.assert(false, 'Expected an exception for a missing offer id.');
    } catch (AuraHandledException e) {
      errorCaught = true;
    }
    Test.stopTest();

    System.assert(errorCaught);
  }

  // Verifies the try-catch/Savepoint rollback added to satisfy BRD
  // §8.3 ("handles DML exceptions and partial success"): a bad DOB
  // value fails partway through (after Flight__c + Booking__c already
  // inserted), and the whole transaction should roll back rather than
  // leaving an orphaned Flight__c/Booking__c behind.
  @isTest
  static void testCreateBookingRollsBackOnPartialFailure() {
    Account acc = TestDataFactory.createAccount('Test Airline Co');
    Contact passenger = TestDataFactory.createContact(
      acc.Id,
      'Primary',
      'Passenger'
    );

    List<Map<String, Object>> badPassengers = new List<Map<String, Object>>{
      new Map<String, Object>{
        'First_Name__c' => 'Bad',
        'Last_Name__c' => 'Data',
        'Date_of_Birth__c' => 'not-a-date',
        'Passenger_Type__c' => 'Adult'
      }
    };

    Boolean errorCaught = false;

    Test.startTest();
    try {
      DuffelOrderService.createBooking(
        passenger.Id,
        'off_bad',
        'IndiGo',
        'DEL',
        'BOM',
        Datetime.now().addDays(5),
        Datetime.now().addDays(5).addHours(2),
        '6E-1',
        3000,
        'Economy',
        1,
        JSON.serialize(badPassengers),
        null
      );
      System.assert(
        false,
        'Expected an exception for an unparseable Date_of_Birth__c.'
      );
    } catch (AuraHandledException e) {
      errorCaught = true;
    }
    Test.stopTest();

    System.assert(errorCaught);

    System.assertEquals(
      0,
      [SELECT COUNT() FROM Booking__c],
      'Booking__c should have been rolled back along with everything else.'
    );

    System.assertEquals(
      0,
      [SELECT COUNT() FROM Flight__c],
      'Flight__c should have been rolled back too - this is exactly what the savepoint is for.'
    );
  }
}
