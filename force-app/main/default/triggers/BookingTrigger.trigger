trigger BookingTrigger on Booking__c(
  before insert,
  before update,
  after insert,
  after update
) {
  BookingTriggerHandler.run(Trigger.new, Trigger.oldMap);
}
