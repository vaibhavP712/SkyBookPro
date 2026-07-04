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

    public static Passenger_Detail__c createPassengerDetail(
        Id bookingId
    ) {

        Passenger_Detail__c pd =
            new Passenger_Detail__c(
                Booking__c = bookingId
            );

        if (
            Passenger_Detail__c.SObjectType
            .getDescribe()
            .fields
            .getMap()
            .containsKey('Passenger_Name__c')
        ) {
            pd.put(
                'Passenger_Name__c',
                'Test Passenger'
            );
        }

        insert pd;

        return pd;
    }

    public static Flight_Segment__c createFlightSegment(
        Id bookingId
    ) {

        Flight_Segment__c fs =
            new Flight_Segment__c(
                Booking__c = bookingId
            );

        if (
            Flight_Segment__c.SObjectType
            .getDescribe()
            .fields
            .getMap()
            .containsKey('Flight_Number__c')
        ) {
            fs.put(
                'Flight_Number__c',
                'AI101'
            );
        }

        insert fs;

        return fs;
    }

    public static Refund__c createRefund(
        Id bookingId
    ) {

        Refund__c refund =
            new Refund__c(
                Booking__c = bookingId
            );

        if (
            Refund__c.SObjectType
            .getDescribe()
            .fields
            .getMap()
            .containsKey('Refund_Amount__c')
        ) {
            refund.put(
                'Refund_Amount__c',
                1000
            );
        }

        insert refund;

        return refund;
    }
}