public with sharing class BookingArchiveBatch
implements Database.Batchable<SObject> {

    public Database.QueryLocator start(
        Database.BatchableContext bc
    ) {

        return Database.getQueryLocator(
            [
                SELECT Id
                FROM Booking__c
                WHERE Booking_Date__c < LAST_N_YEARS:2
                AND Booking_Status__c IN ('Completed','Cancelled')
            ]
        );
    }

    public void execute(
        Database.BatchableContext bc,
        List<Booking__c> scope
    ) {

        List<Booking__c> bookingsToUpdate =
            new List<Booking__c>();

        for (Booking__c booking : scope) {

            Booking__c b = new Booking__c(
                Id = booking.Id
            );

            // Replace Archive__c with your actual archive flag field
            b.put('Archive__c', true);

            bookingsToUpdate.add(b);
        }

        if (!bookingsToUpdate.isEmpty()) {
            update bookingsToUpdate;
        }
    }

    public void finish(
        Database.BatchableContext bc
    ) {
        System.debug('Booking archive batch completed.');
    }
}