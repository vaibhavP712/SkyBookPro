public with sharing class DepartureReminderQueueable implements Queueable {
  public void execute(QueueableContext qc) {
    // FIX: original query had no departure-date filter and no status
    // filter, so it emailed every booking in the org on every run,
    // confirmed or not, regardless of when it departs. This now
    // matches the BRD §8.4 SOQL exactly: tomorrow's confirmed
    // departures only.
    List<Booking__c> bookings = [
      SELECT Id, Name, Passenger__r.Email
      FROM Booking__c
      WHERE
        Flight__r.Departure_DateTime__c = TOMORROW
        AND Booking_Status__c = 'Confirmed'
        AND Passenger__r.Email != NULL
    ];

    List<Messaging.SingleEmailMessage> emails = new List<Messaging.SingleEmailMessage>();

    for (Booking__c booking : bookings) {
      Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();

      mail.setToAddresses(new List<String>{ booking.Passenger__r.Email });

      mail.setSubject('Flight Departure Reminder');

      mail.setPlainTextBody(
        'Reminder: Your flight booking ' +
          booking.Name +
          ' is scheduled to depart tomorrow.'
      );

      mail.setSaveAsActivity(false);

      emails.add(mail);
    }

    if (!emails.isEmpty()) {
      Messaging.sendEmail(emails);
    }
  }
}
