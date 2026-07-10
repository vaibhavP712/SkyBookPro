public with sharing class searchPassengers {
  @AuraEnabled(cacheable=true)
  public static List<Contact> searchPassengers(String searchTerm) {
    if (String.isBlank(searchTerm)) {
      return new List<Contact>();
    }

    // FIX: BRD §8.4 specifies SOSL RETURNING both Contact and
    // Booking__c. Added Booking__c to the RETURNING clause to match
    // the spec - results[1] (the Booking__c matches) isn't surfaced
    // by this method yet since passengerDetailsForm only needs the
    // Contact half, but it's a natural fit for a future "universal
    // search" on agentDashboard if that's ever built.
    List<List<SObject>> results = [
      FIND :searchTerm + '*'
      IN ALL FIELDS
      RETURNING Contact(Id, Name, Email), Booking__c(Name, Booking_Status__c)
    ];

    return (List<Contact>) results[0];
  }
}
