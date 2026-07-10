public with sharing class BookingTriggerHandler {
  private static Boolean isRunning = false;

  public static void run(List<Booking__c> newList, Map<Id, Booking__c> oldMap) {
    if (isRunning) {
      return;
    }
    isRunning = true;

    try {
      if (Trigger.isBefore && Trigger.isInsert) {
        beforeInsert(newList);
      }

      if (Trigger.isBefore && Trigger.isUpdate) {
        beforeUpdate(oldMap, newList);
      }

      if (Trigger.isAfter && Trigger.isInsert) {
        afterInsert(newList);
      }

      if (Trigger.isAfter && Trigger.isUpdate) {
        afterUpdate(oldMap, newList);
      }
    } finally {
      isRunning = false;
    }
  }

  private static void beforeInsert(List<Booking__c> newList) {
    for (Booking__c b : newList) {
      b.Booking_Date__c = Date.today();
      b.Agent__c = UserInfo.getUserId();
      if (String.isBlank(b.Booking_Status__c)) {
        b.Booking_Status__c = 'Draft';
      }
    }
  }

  private static void beforeUpdate(
    Map<Id, Booking__c> oldMap,
    List<Booking__c> newList
  ) {
    Set<Id> bookingIds = new Set<Id>();
    for (Booking__c b : newList) {
      bookingIds.add(b.Id);
    }

    Map<Id, Integer> passengerCountByBooking = new Map<Id, Integer>();
    for (AggregateResult ar : [
      SELECT Booking__c bookingId, COUNT(Id) passengerCount
      FROM Passenger_Detail__c
      WHERE Booking__c IN :bookingIds
      GROUP BY Booking__c
    ]) {
      passengerCountByBooking.put(
        (Id) ar.get('bookingId'),
        (Integer) ar.get('passengerCount')
      );
    }

    for (Booking__c newRec : newList) {
      Booking__c oldRec = oldMap.get(newRec.Id);

      if (
        oldRec.Booking_Status__c == 'Cancelled' &&
        newRec.Booking_Status__c == 'Confirmed'
      ) {
        newRec.addError('A cancelled booking cannot be reconfirmed.');
      }

      Integer passengerCount = passengerCountByBooking.containsKey(newRec.Id)
        ? passengerCountByBooking.get(newRec.Id)
        : 0;

      if (
        newRec.Number_of_Seats__c != null &&
        newRec.Number_of_Seats__c < passengerCount
      ) {
        newRec.addError(
          'Seats cannot be reduced below the number of passengers already added.'
        );
      }
    }
  }

  // Apex (via BookingEmailService) is now the single source of truth
  // for the confirmation email. Flow 1 ("Booking Confirmation
  // Notification", BRD Admin §6.2) does the same thing on the same
  // trigger event, confirmed active in this org, and must be
  // deactivated in Setup - see deployment note - or a customer gets
  // two confirmation emails per booking. If Flow 1 also creates a
  // follow-up Task or posts to Chatter as documented, decide separately
  // whether those pieces should be rebuilt in Apex or left declarative
  // once the Flow is off.
  private static void afterInsert(List<Booking__c> newList) {
    Set<Id> confirmedBookingIds = new Set<Id>();
    for (Booking__c b : newList) {
      if (b.Booking_Status__c == 'Confirmed') {
        confirmedBookingIds.add(b.Id);
      }
    }

    if (!confirmedBookingIds.isEmpty()) {
      try {
        BookingEmailService.sendBookingConfirmationEmail(confirmedBookingIds);
      } catch (Exception e) {
        System.debug('Email sending failed: ' + e.getMessage());
      }
    }
  }

  // Apex is now the single source of truth for refund creation. Flow 2
  // ("Cancellation & Refund Initiation", BRD Admin §6.2) does the same
  // thing on the same trigger event, confirmed active in this org, and
  // must be deactivated in Setup - see deployment note - or this and
  // the Flow will both fire and create two Refund__c records per
  // cancellation.
  //
  // Refund amount: BRD §9.1 says "Total_Amount * cancellation policy %"
  // but never defines a policy anywhere in either document. Per your
  // call, this is a flat 100% refund rather than an invented tiered
  // schedule - simplest thing that's actually defensible against what's
  // written.
  private static void afterUpdate(
    Map<Id, Booking__c> oldMap,
    List<Booking__c> newList
  ) {
    List<Refund__c> refundsToInsert = new List<Refund__c>();

    for (Booking__c newRec : newList) {
      Booking__c oldRec = oldMap.get(newRec.Id);

      if (
        oldRec.Booking_Status__c != 'Cancelled' &&
        newRec.Booking_Status__c == 'Cancelled'
      ) {
        Refund__c r = new Refund__c();

        r.Booking__c = newRec.Id;
        r.Refund_Amount__c = newRec.Total_Amount__c;
        r.Requested_Date__c = Date.today();

        // FIX: 'Pending' is not a valid Refund_Status__c picklist
        // value. BRD §4.2 defines it as Initiated / Processing /
        // Completed / Rejected.
        r.Refund_Status__c = 'Initiated';

        refundsToInsert.add(r);
      }
    }

    if (!refundsToInsert.isEmpty()) {
      insert refundsToInsert;
    }
  }
}
