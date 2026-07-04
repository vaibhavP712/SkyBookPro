public class BookingEmailService {
    public static void sendBookingConfirmationEmail(Set<Id> bookingIds) {
        if (bookingIds == null || bookingIds.isEmpty()) return;

        // Query bookings and the email field (adjust field names to your org)
        List<Booking__c> bookings = [
            SELECT Id, Name, Booking_Status__c, 
            //Customer_Email__c, 
            Total_Amount__c,
            Passenger__c, Passenger__r.Email
            FROM Booking__c
            WHERE Id IN :bookingIds
        ];

        List<Messaging.SingleEmailMessage> emails = new List<Messaging.SingleEmailMessage>();

        for (Booking__c b : bookings) {
            // Skip if no email available
            if (b.Passenger__r == null) continue;
            //String toEmail = b.Passenger__r.Email;
            if (String.isBlank(b.Passenger__r.Email)) continue;

            Messaging.SingleEmailMessage msg = new Messaging.SingleEmailMessage();
            msg.setToAddresses(new String[] { b.Passenger__r.Email });
           // msg.setSubject('Booking Confirmation - ' + (b.Name == null ? b.Id : b.Name));
            msg.setSubject('Booking Confirmation');
           String body = 'Hello,\n\n'
                + 'Your booking has been confirmed.\n\n'
                + 'Booking Id: ' + b.Id + '\n'
                + 'Status: ' + b.Booking_Status__c + '\n'
                + 'Amount: ' + (b.Total_Amount__c == null ? 'N/A' : String.valueOf(b.Total_Amount__c)) + '\n\n'
                + 'Thank you,\nYour Company';
            msg.setPlainTextBody(body);

            // Do not save as activity unless you want it on the contact/user record
            msg.setSaveAsActivity(false);

            emails.add(msg);
        }

        if (!emails.isEmpty()) {
            // Single call to send all messages in this transaction
            Messaging.sendEmail(emails);
        }
    }
}