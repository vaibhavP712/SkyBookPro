public with sharing class DepartureReminderQueueable implements Queueable {
    
    public void execute(QueueableContext qc) {
        
        List<Booking__c> bookings = [
            SELECT Id,
            Name,
            Passenger__r.Email
            FROM Booking__c
            WHERE Passenger__r.Email != NULL
        ];
        
        List<Messaging.SingleEmailMessage> emails =
            new List<Messaging.SingleEmailMessage>();
        
        for (Booking__c booking : bookings) {
            
            Messaging.SingleEmailMessage mail =
                new Messaging.SingleEmailMessage();
            
            mail.setToAddresses(
                new String[] { booking.Passenger__r.Email }
            );
            
            mail.setSubject(
                'Flight Departure Reminder'
            );
            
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