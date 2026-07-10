@isTest
private class BookingTriggerHandlerTest {
  @isTest
  static void testBookingInsert() {
    Contact c = TestDataFactory.createContact();

    Test.startTest();

    Booking__c booking = new Booking__c(
      Passenger__c = c.Id,
      Number_of_Seats__c = 2
    );

    insert booking;

    Test.stopTest();

    Booking__c insertedBooking = [
      SELECT Id, Booking_Status__c
      FROM Booking__c
      WHERE Id = :booking.Id
    ];

    System.assertEquals('Draft', insertedBooking.Booking_Status__c);
  }

  // NEW: BRD §11.1 requires testing "all trigger events" - the
  // afterInsert -> Confirmed -> confirmation email path had no
  // coverage at all before this.
  @isTest
  static void testConfirmedBookingInsertSendsConfirmationEmail() {
    Contact c = TestDataFactory.createContact();

    Test.startTest();

    Booking__c booking = new Booking__c(
      Passenger__c = c.Id,
      Number_of_Seats__c = 1,
      Booking_Status__c = 'Confirmed'
    );

    insert booking;

    Test.stopTest();

    System.assert(
      Limits.getEmailInvocations() > 0,
      'Expected a confirmation email to be sent when a booking is inserted as Confirmed. ' +
      'Reminder: Flow 1 must be deactivated in the org, or this duplicates it.'
    );
  }

  @isTest
  static void testCancelBookingCreatesRefund() {
    Booking__c booking = TestDataFactory.createBooking();

    Test.startTest();

    booking.Booking_Status__c = 'Cancelled';
    update booking;

    Test.stopTest();

    Booking__c cancelled = [
      SELECT Id, Total_Amount__c
      FROM Booking__c
      WHERE Id = :booking.Id
    ];

    List<Refund__c> refunds = [
      SELECT Id, Refund_Amount__c, Refund_Status__c
      FROM Refund__c
      WHERE Booking__c = :booking.Id
    ];

    System.assertEquals(1, refunds.size());

    // Refund policy is currently a flat 100% of Total_Amount__c - see
    // the note in BookingTriggerHandler.afterUpdate.
    System.assertEquals(
      cancelled.Total_Amount__c,
      refunds[0].Refund_Amount__c,
      'Refund should equal 100% of Total_Amount__c per the current flat policy.'
    );

    // FIX regression guard: 'Pending' is not a valid picklist value;
    // must be 'Initiated' per BRD §4.2.
    System.assertEquals('Initiated', refunds[0].Refund_Status__c);
  }

  @isTest
  static void testCannotReconfirmCancelledBooking() {
    Booking__c booking = TestDataFactory.createBooking();

    booking.Booking_Status__c = 'Cancelled';
    update booking;

    Test.startTest();

    booking.Booking_Status__c = 'Confirmed';

    try {
      update booking;
      System.assert(false);
    } catch (Exception e) {
      System.assert(e.getMessage().contains('cannot be reconfirmed'));
    }

    Test.stopTest();
  }

  @isTest
  static void testSeatValidation() {
    Booking__c booking = TestDataFactory.createBooking();

    TestDataFactory.createPassengerDetail(booking.Id);

    Test.startTest();

    booking.Number_of_Seats__c = 0;

    try {
      update booking;
      System.assert(false);
    } catch (Exception e) {
      System.assert(e.getMessage().contains('Seats cannot be reduced'));
    }

    Test.stopTest();
  }
}
