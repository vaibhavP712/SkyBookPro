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
            SELECT Id,
                   Booking_Status__c
            FROM Booking__c
            WHERE Id = :booking.Id
        ];

        System.assertEquals(
            'Draft',
            insertedBooking.Booking_Status__c
        );
    }

    @isTest
    static void testCancelBookingCreatesRefund() {

        Booking__c booking =
            TestDataFactory.createBooking();

        Test.startTest();

        booking.Booking_Status__c = 'Cancelled';
        update booking;

        Test.stopTest();

        List<Refund__c> refunds = [
            SELECT Id
            FROM Refund__c
            WHERE Booking__c = :booking.Id
        ];

        System.assertEquals(
            1,
            refunds.size()
        );
    }

    @isTest
    static void testCannotReconfirmCancelledBooking() {

        Booking__c booking =
            TestDataFactory.createBooking();

        booking.Booking_Status__c = 'Cancelled';
        update booking;

        Test.startTest();

        booking.Booking_Status__c = 'Confirmed';

        try {
            update booking;
            System.assert(false);
        }
        catch (Exception e) {
            System.assert(
                e.getMessage().contains(
                    'cannot be reconfirmed'
                )
            );
        }

        Test.stopTest();
    }

    @isTest
    static void testSeatValidation() {

        Booking__c booking =
            TestDataFactory.createBooking();

        TestDataFactory.createPassengerDetail(
            booking.Id
        );

        Test.startTest();

        booking.Number_of_Seats__c = 0;

        try {
            update booking;
            System.assert(false);
        }
        catch (Exception e) {
            System.assert(
                e.getMessage().contains(
                    'Seats cannot be reduced'
                )
            );
        }

        Test.stopTest();
    }
}